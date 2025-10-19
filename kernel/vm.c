#include "param.h"
#include "types.h"
#include "memlayout.h"
#include "elf.h"
#include "riscv.h"
#include "defs.h"
#include "spinlock.h"
#include "proc.h"
#include "fs.h"
#include "sleeplock.h"
#include "file.h"

/*
 * the kernel's page table.
 */
pagetable_t kernel_pagetable;

extern char etext[];  // kernel.ld sets this to end of kernel code.

extern char trampoline[]; // trampoline.S

// Make a direct-map page table for the kernel.
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t) kalloc();
  memset(kpgtbl, 0, PGSIZE);

  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);

  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);

  // map kernel text executable and read-only.
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);

  // map kernel data and the physical RAM we'll make use of.
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);

  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);

  // allocate and map a kernel stack for each process.
  proc_mapstacks(kpgtbl);
  
  return kpgtbl;
}

// add a mapping to the kernel page table.
// only used when booting.
// does not flush TLB or enable paging.
void
kvmmap(pagetable_t kpgtbl, uint64 va, uint64 pa, uint64 sz, int perm)
{
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    panic("kvmmap");
}

// Initialize the kernel_pagetable, shared by all CPUs.
void
kvminit(void)
{
  kernel_pagetable = kvmmake();
}

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));

  // flush stale entries from the TLB.
  sfence_vma();
}

// Return the address of the PTE in page table pagetable
// that corresponds to virtual address va.  If alloc!=0,
// create any required page-table pages.
//
// The risc-v Sv39 scheme has three levels of page-table
// pages. A page-table page contains 512 64-bit PTEs.
// A 64-bit virtual address is split into five fields:
//   39..63 -- must be zero.
//   30..38 -- 9 bits of level-2 index.
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
  if(va >= MAXVA)
    panic("walk");

  for(int level = 2; level > 0; level--) {
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
}

// Look up a virtual address, return the physical address,
// or 0 if not mapped.
// Can only be used to look up user pages.
uint64
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    return 0;

  pte = walk(pagetable, va, 0);
  if(pte == 0)
    return 0;
  if((*pte & PTE_V) == 0)
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}

// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa.
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    panic("mappages: size not aligned");

  if(size == 0)
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
      return -1;
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    pa += PGSIZE;
  }
  return 0;
}

// Forward declarations
void removepage_metadata(struct proc *p, uint64 va);

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
  if(pagetable == 0)
    return 0;
  memset(pagetable, 0, PGSIZE);
  return pagetable;
}

// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
  uint64 a;
  pte_t *pte;
  struct proc *p = myproc();

  if((va % PGSIZE) != 0)
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
      continue;   
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    
    // Remove from page tracking
    if(p) {
      removepage_metadata(p, a);
    }
  }
}

// Allocate PTEs and physical memory to grow a process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
uint64
uvmalloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
{
  char *mem;
  uint64 a;
  struct proc *p = myproc();

  if(newsz < oldsz)
    return oldsz;

  oldsz = PGROUNDUP(oldsz);
  for(a = oldsz; a < newsz; a += PGSIZE){
    // Check if we've hit the page limit
    if(p && p->num_pages >= MAX_PAGES) {
      printf("[PID %d] KILL: Memory limit exceeded in uvmalloc\n", p->pid);
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    
    mem = kalloc();
    if(mem == 0){
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    memset(mem, 0, PGSIZE);
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
      kfree(mem);
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    
    // If page is writable, set dirty bit since we can't trap writes
    if(xperm & PTE_W) {
      pte_t *pte = walk(pagetable, a, 0);
      if(pte) *pte |= PTE_D;
    }
    
    // Track the page if we have a process context
    if(p) {
      if(addpage_metadata(p, a, 0, 0) != 0) {
        // Failed to track - unmap and fail
        uvmunmap(pagetable, a, 1, 1);
        uvmdealloc(pagetable, a, oldsz);
        printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
        return 0;
      }
    }
  }
  return newsz;
}

// Deallocate user pages to bring the process size from oldsz to
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
  if(newsz >= oldsz)
    return oldsz;

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if(pte & PTE_V){
      panic("freewalk: leaf");
    }
  }
  kfree((void*)pagetable);
}

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
  if(sz > 0)
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
}

// Given a parent process's page table, copy
// its memory into a child's page table.
// Copies both the page table and the
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int
uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    if((pte = walk(old, i, 0)) == 0)
      continue;   // page table entry hasn't been allocated
    if((*pte & PTE_V) == 0)
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
      kfree(mem);
      goto err;
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
  return -1;
}

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
  if(pte == 0)
    panic("uvmclear");
  *pte &= ~PTE_U;
}

// Copy from kernel to user.
// Copy len bytes from src to virtual address dstva in a given page table.
// Return 0 on success, -1 on error.
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while(len > 0){
    va0 = PGROUNDDOWN(dstva);
    if(va0 >= MAXVA)
      return -1;

    // Do not fault-in or allocate pages here. If the page isn't
    // already mapped, try to soft-fault valid pages; otherwise return -1.
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0){
    // Soft validation based on process layout; only fault if valid range.
      struct proc *p = myproc();
      int valid = 0;
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
        valid = 1; // exec text/data (respects shrinking)
      else if(p->stack_bottom > 0) {
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
          valid = 1; // heap
        else if(va0 > p->stack_bottom && va0 < p->sz)
          valid = 1; // stack
      }
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
        valid = 1; // heap (no stack_bottom set)
      if(valid){
        // attempt to handle page fault for write
        if(vmfault(pagetable, va0, 1) == 0)
          return -1;
        pa0 = walkaddr(pagetable, va0);
        if(pa0 == 0)
          return -1;
      }else{
        return -1;
      }
    }

    pte = walk(pagetable, va0, 0);
    // forbid copyout over read-only user text pages.
    if((*pte & PTE_W) == 0)
      return -1;
    
    // Mark page as dirty since we're writing to it
    *pte |= PTE_D;
      
    n = PGSIZE - (dstva - va0);
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);

    len -= n;
    src += n;
    dstva = va0 + PGSIZE;
  }
  return 0;
}

// Copy from user to kernel.
// Copy len bytes to dst from virtual address srcva in a given page table.
// Return 0 on success, -1 on error.
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    va0 = PGROUNDDOWN(srcva);
    // Try to soft-fault valid but unmapped pages; otherwise return -1.
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0){
      struct proc *p = myproc();
      int valid = 0;
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
        valid = 1; // exec text/data (respects shrinking)
      else if(p->stack_bottom > 0) {
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
          valid = 1; // heap
        else if(va0 > p->stack_bottom && va0 < p->sz)
          valid = 1; // stack
      }
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
        valid = 1; // heap (no stack_bottom set)
      if(valid){
        if(vmfault(pagetable, va0, 0) == 0)
          return -1;
        pa0 = walkaddr(pagetable, va0);
        if(pa0 == 0)
          return -1;
      }else{
        return -1;
      }
    }
    n = PGSIZE - (srcva - va0);
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);

    len -= n;
    dst += n;
    srcva = va0 + PGSIZE;
  }
  return 0;
}

// Copy a null-terminated string from user to kernel.
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    va0 = PGROUNDDOWN(srcva);
    // Only fault-in executable text/data pages for syscall strings.
    // Never allocate heap/stack here; treat them as invalid if unmapped.
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0){
      struct proc *p = myproc();
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end)){
        if(vmfault(pagetable, va0, 0) == 0)
          return -1;
        pa0 = walkaddr(pagetable, va0);
        if(pa0 == 0)
          return -1;
      } else {
        return -1;
      }
    }
    n = PGSIZE - (srcva - va0);
    if(n > max)
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
        got_null = 1;
        break;
      } else {
        *dst = *p;
      }
      --n;
      --max;
      p++;
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    return 0;
  } else {
    return -1;
  }
}

// allocate and map user memory if process is referencing a page
// that was lazily allocated in sys_sbrk().
// returns 0 if va is invalid or already mapped, or if
// out of physical memory, and physical address if successful.
uint64
vmfault(pagetable_t pagetable, uint64 va, int is_write)
{
  struct proc *p = myproc();
  uint64 va_page = PGROUNDDOWN(va);
  // Reject addresses at or above MAXVA early to avoid walk() panic.
  if (va_page >= MAXVA) {
    printf("[PID %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va_page, is_write ? "write" : "read");
    setkilled(p);
    return 0;
  }
  
  // Determine access type
  char *access_type = is_write ? "write" : "read";

  // Check if already mapped; if so, enforce permissions for this access.
  pte_t *mpte = walk(pagetable, va_page, 0);
  if(mpte && (*mpte & PTE_V) && (*mpte & PTE_U)){
    if(is_write && ((*mpte & PTE_W) == 0)){
      // Write to a read-only page (e.g., text/trampoline) -> kill.
      printf("[PID %d] KILL write-protect va=0x%lx\n", p->pid, va_page);
      setkilled(p);
      return 0;
    }
    // For readable/executable faults, nothing to do here; return.
    return 0;
  }

  // Check if page is swapped out
  struct pageinfo *pg = findpage_metadata(p, va_page);
  if(pg && pg->swapped && pg->swap_slot >= 0) {
    // Log page fault for swap
    printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=swap\n", p->pid, va_page, access_type);
    // Page is in swap - reload it
    char *mem = kalloc();
    if(mem == 0) {
      // Try eviction
      if(try_evict_page(p) == 0) {
        mem = kalloc();
      }
      if(mem == 0) {
        printf("[PID %d] Out of memory for SWAPIN va=0x%lx\n", p->pid, va_page);
        setkilled(p);
        return 0;
      }
    }
    
    // Read page from swap
    if(swap_in_page(p, pg->swap_slot, mem) != 0) {
      kfree(mem);
      printf("[PID %d] Failed to read from swap slot %d\n", p->pid, pg->swap_slot);
      setkilled(p);
      return 0;
    }
    
    // Log SWAPIN
    printf("[PID %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va_page, pg->swap_slot);
    
    // Free the swap slot
    int old_slot = pg->swap_slot;
    free_swap_slot(p, old_slot);
    
    // Determine permissions
    int perm = PTE_U;
    struct progseg *seg = find_segment(p, va_page);
    if(seg) {
      perm |= seg->perm;
    } else {
      perm |= PTE_R | PTE_W;  // Default for heap/stack
    }
    
    // Map the page
    if(mappages(pagetable, va_page, PGSIZE, (uint64)mem, perm) != 0) {
      kfree(mem);
      printf("[PID %d] Failed to map swapped-in page va=0x%lx\n", p->pid, va_page);
      setkilled(p);
      return 0;
    }
    
    // Set dirty bit if this is a write access
    if(is_write && (perm & PTE_W)) {
      pte_t *pte = walk(pagetable, va_page, 0);
      if(pte) *pte |= PTE_D;
    }
    
    // Update metadata
    pg->swapped = 0;
    pg->swap_slot = -1;
    pg->seq = p->next_seq++;
    pg->dirty = 0;
    
    // Log RESIDENT
    printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va_page, pg->seq);
    
    return (uint64)mem;
  }

  // Validate access - check if va is in valid range
  int is_valid = 0;

  // Check if in text/data segments AND below p->sz (respects shrinking)
  if(va_page >= p->text_start && va_page < PGROUNDUP(p->data_end) && va_page < p->sz) {
    is_valid = 1;
  }
  // Check if in heap (between data_end and start of stack region), excluding the guard page
  else if(p->stack_bottom > 0) {
    uint64 guard = p->stack_bottom - PGSIZE;
    if(va_page >= PGROUNDUP(p->data_end) && va_page < p->stack_bottom && va_page != guard){
      is_valid = 1;
    }
    // Check if in stack (strictly above stack_bottom to exclude guard)
    if(va_page > p->stack_bottom && va_page < p->sz) {
      is_valid = 1;
    }
  }
  // Fallback for processes without stack_bottom set (e.g., before exec)
  // Heap is between data_end and p->sz
  else if(va_page >= PGROUNDUP(p->data_end) && va_page < p->sz) {
    is_valid = 1;
  }

  if(!is_valid) {
    printf("[PID %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va_page, access_type);
    setkilled(p);
    return 0;
  }

  // Try to load page from executable if in text/data
  if(va_page >= p->text_start && va_page < PGROUNDUP(p->data_end)) {
    // Log page fault for exec
    printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=exec\n", p->pid, va_page, access_type);
    if(load_page_from_exec(p, va_page) == 0) {
      // Success - page loaded and tracked
      return walkaddr(pagetable, va_page);
    }
    // Failed to load
    printf("[PID %d] Failed to load page from exec at va=0x%lx\n", p->pid, va_page);
    setkilled(p);
    return 0;
  }

  // Allocate zero-filled page for heap or stack
  // Determine if heap or stack
  char *cause;
  if(p->stack_bottom > 0 && va_page > p->stack_bottom && va_page < p->sz) {
    cause = "stack";
  } else {
    cause = "heap";
  }
  printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=%s\n", p->pid, va_page, access_type, cause);
  
  int perm = PTE_W | PTE_R;  // Heap/stack are read-write
  if(allocate_zero_page(p, va_page, perm) == 0) {
    // Set dirty bit if this is a write access
    if(is_write) {
      pte_t *pte = walk(pagetable, va_page, 0);
      if(pte) *pte |= PTE_D;
    }
    return walkaddr(pagetable, va_page);
  }

  // Out of memory
  printf("[PID %d] Out of memory for va=0x%lx\n", p->pid, va_page);
  setkilled(p);
  return 0;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
  if (va >= MAXVA) {
    return 0;
  }
  pte_t *pte = walk(pagetable, va, 0);
  if (pte == 0) {
    return 0;
  }
  // Consider a page "mapped" for user only if it's valid and user-accessible.
  if ((*pte & PTE_V) && (*pte & PTE_U)){
    return 1;
  }
  return 0;
}

// Add page metadata for FIFO tracking. If metadata is full, reuse
// an old non-resident (unmapped) or swapped entry to avoid killing the process.
int
addpage_metadata(struct proc *p, uint64 va, int swapped, int dirty)
{
  // Fast path: still have room
  if(p->num_pages < MAX_PAGES) {
    p->pages[p->num_pages].va = va;
    p->pages[p->num_pages].seq = p->next_seq++;
    p->pages[p->num_pages].swapped = swapped;
    p->pages[p->num_pages].dirty = dirty;
    p->pages[p->num_pages].swap_slot = -1;
    p->num_pages++;
    printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va, p->pages[p->num_pages-1].seq);
    return 0;
  }

  // Slow path: metadata full. Find a slot we can safely reuse.
  // Prefer an entry that is currently NOT mapped (i.e., evicted) or is swapped.
  int reuse_index = -1;
  uint64 oldest_seq = (uint64)-1;

  for(int i = 0; i < p->num_pages; i++) {
    int can_reuse = 0;
    // Check if page is swapped or not mapped in the page table
    if(p->pages[i].swapped) {
      can_reuse = 1;
    } else {
      pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
      if(pte == 0 || ((*pte & PTE_V) == 0)) {
        can_reuse = 1;
      }
    }
    if(can_reuse && p->pages[i].seq < oldest_seq) {
      oldest_seq = p->pages[i].seq;
      reuse_index = i;
    }
  }

  if(reuse_index == -1) {
    // As a last resort, reuse the globally oldest entry.
    oldest_seq = (uint64)-1;
    for(int i = 0; i < p->num_pages; i++) {
      if(p->pages[i].seq < oldest_seq) {
        oldest_seq = p->pages[i].seq;
        reuse_index = i;
      }
    }
  }

  // Overwrite the chosen slot with the new page's metadata.
  p->pages[reuse_index].va = va;
  p->pages[reuse_index].seq = p->next_seq++;
  p->pages[reuse_index].swapped = swapped;
  p->pages[reuse_index].dirty = dirty;
  p->pages[reuse_index].swap_slot = -1;

  printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va, p->pages[reuse_index].seq);
  return 0;
}

// Remove page metadata
void
removepage_metadata(struct proc *p, uint64 va)
{
  // Find the page in the array
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].va == va) {
      // Found it - remove by shifting remaining entries
      for(int j = i; j < p->num_pages - 1; j++) {
        p->pages[j] = p->pages[j + 1];
      }
      p->num_pages--;
      return;
    }
  }
}

// Find page metadata
struct pageinfo*
findpage_metadata(struct proc *p, uint64 va)
{
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].va == va) {
      return &p->pages[i];
    }
  }
  return 0;
}

// Find segment containing given virtual address
struct progseg*
find_segment(struct proc *p, uint64 va)
{
  for(int i = 0; i < p->num_segments; i++) {
    uint64 seg_start = p->segments[i].vaddr;
    uint64 seg_end = seg_start + p->segments[i].memsz;
    if(va >= seg_start && va < seg_end) {
      return &p->segments[i];
    }
  }
  return 0;
}

// Load a page from the executable file
int
load_page_from_exec(struct proc *p, uint64 va)
{
  if(p->exec_inode == 0) {
    return -1;
  }

  // Find which segment contains this address
  struct progseg *seg = 0;
  for(int i = 0; i < p->num_segments; i++) {
    if(va >= p->segments[i].vaddr && 
       va < p->segments[i].vaddr + p->segments[i].memsz) {
      seg = &p->segments[i];
      break;
    }
  }

  if(seg == 0) {
    return -1;
  }

  // Allocate physical page
  char *mem = kalloc();
  if(mem == 0) {
    // Try to evict a page to free memory
    if(try_evict_page(p) == 0) {
      // Eviction succeeded, try allocation again
      mem = kalloc();
    }
    if(mem == 0) {
      // Still no memory available
      return -1;
    }
  }
  memset(mem, 0, PGSIZE);

  // Calculate offset within segment
  uint64 seg_offset = va - seg->vaddr;
  uint64 file_offset = seg->offset + seg_offset;
  
  // Read from file if within filesz
  if(seg_offset < seg->filesz) {
    uint read_size = PGSIZE;
    if(seg_offset + PGSIZE > seg->filesz) {
      read_size = seg->filesz - seg_offset;
    }
    
    ilock(p->exec_inode);
    int n = readi(p->exec_inode, 0, (uint64)mem, file_offset, read_size);
    iunlock(p->exec_inode);
    
    if(n != read_size) {
      kfree(mem);
      return -1;
    }
  }
  // Rest is already zeroed from memset

  // Map the page with appropriate permissions
  int perm = PTE_U | PTE_R | seg->perm;
  if(mappages(p->pagetable, va, PGSIZE, (uint64)mem, perm) != 0) {
    kfree(mem);
    return -1;
  }

  // Log LOADEXEC
  printf("[PID %d] LOADEXEC va=0x%lx\n", p->pid, va);
  
  // Add to page tracking
  if(addpage_metadata(p, va, 0, 0) != 0) {
    // Failed to add metadata (limit reached)
    // Unmap and free the page
    uvmunmap(p->pagetable, va, 1, 1);
    printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
    return -1;
  }

  return 0;
}

// Allocate a zero-filled page
int
allocate_zero_page(struct proc *p, uint64 va, int perm)
{
  // If there's already a PTE present, don't try to remap.
  // If it's not user-accessible, refuse allocation for user fault.
  pte_t *existing = walk(p->pagetable, va, 0);
  if(existing && (*existing & PTE_V)){
    if((*existing & PTE_U) == 0){
      // Likely a guard or kernel-only mapping: do not convert it.
      return -1;
    }
    // Already mapped and user-accessible; nothing to do.
    return 0;
  }

  char *mem = kalloc();
  if(mem == 0) {
    // Try to evict a page to free memory
    if(try_evict_page(p) == 0) {
      // Eviction succeeded, try allocation again
      mem = kalloc();
    }
    if(mem == 0) {
      // Still no memory available
      return -1;
    }
  }
  memset(mem, 0, PGSIZE);

  if(mappages(p->pagetable, va, PGSIZE, (uint64)mem, PTE_U | perm) != 0) {
    kfree(mem);
    return -1;
  }

  // Log ALLOC
  printf("[PID %d] ALLOC va=0x%lx\n", p->pid, va);
  
  // Add to page tracking
  if(addpage_metadata(p, va, 0, 0) != 0) {
    // Failed to add metadata (limit reached)
    // Unmap and free the page
    uvmunmap(p->pagetable, va, 1, 1);
    printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
    return -1;
  }

  return 0;
}

// Find the FIFO victim page (oldest currently resident/mapped page)
struct pageinfo*
find_fifo_victim(struct proc *p)
{
  if(p->num_pages == 0) {
    return 0;
  }

  struct pageinfo *victim = 0;
  uint64 min_seq = (uint64)-1;

  // Candidate must be mapped in the page table (resident) and not swapped
  for(int i = 0; i < p->num_pages; i++) {
    if(p->pages[i].swapped)
      continue;
    pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
    if(pte == 0 || ((*pte & PTE_V) == 0))
      continue; // not currently mapped
    if(p->pages[i].seq < min_seq) {
      min_seq = p->pages[i].seq;
      victim = &p->pages[i];
    }
  }

  return victim;
}

// Check if a page is dirty (has been written to)
int
is_page_dirty(pagetable_t pagetable, uint64 va)
{
  pte_t *pte = walk(pagetable, va, 0);
  if(pte == 0 || (*pte & PTE_V) == 0) {
    return 0;
  }
  
  // Check software-maintained dirty bit (PTE_D)
  // Set by trap handler on write access
  return (*pte & PTE_D) != 0;
}

// Evict a page from memory
int
evict_page(struct proc *p, uint64 va)
{
  pte_t *pte = walk(p->pagetable, va, 0);
  if(pte == 0 || (*pte & PTE_V) == 0) {
    return -1; // Page not mapped
  }
  
  uint64 pa = PTE2PA(*pte);
  int dirty = is_page_dirty(p->pagetable, va);
  
  // Determine if page has backing in executable
  int has_backing = 0;
  struct progseg *seg = find_segment(p, va);
  if(seg && va < seg->vaddr + seg->filesz) {
    has_backing = 1;  // Page is in text/data segment with file backing
  }
  
  // Handle dirty pages or pages without backing
  if(dirty || !has_backing) {
    // Must write to swap
    char *page_data = (char*)pa;
    int slot = swap_out_page(p, va, page_data);
    if(slot < 0) {
      // swap_out_page already logged SWAPFULL
      p->killed = 1;
      return -1;
    }
    
    // Update page metadata
    struct pageinfo *pg = findpage_metadata(p, va);
    if(pg) {
      pg->swapped = 1;
      pg->swap_slot = slot;
      pg->dirty = dirty;
    }
    
    // Log EVICT with dirty/clean status
    printf("[PID %d] EVICT va=0x%lx state=dirty\n", p->pid, va);
  } else {
    // Clean page with backing - can discard
    printf("[PID %d] EVICT va=0x%lx state=clean\n", p->pid, va);
    printf("[PID %d] DISCARD va=0x%lx\n", p->pid, va);
    
    // Update page metadata - not in swap, can reload from exec
    struct pageinfo *pg = findpage_metadata(p, va);
    if(pg) {
      pg->swapped = 0;
      pg->swap_slot = -1;
      pg->dirty = 0;
    }
  }
  
  // Free the physical page
  kfree((void*)pa);
  
  // Mark PTE as invalid
  *pte = 0;
  
  return 0;
}

// Try to free a page by evicting using FIFO
// Returns 0 on success, -1 on failure
int
try_evict_page(struct proc *p)
{
  // Log memory full
  printf("[PID %d] MEMFULL\n", p->pid);
  
  // Find FIFO victim
  struct pageinfo *victim = find_fifo_victim(p);
  if(victim == 0) {
    printf("[PID %d] No victim page found\n", p->pid);
    return -1;
  }
  
  // Log victim selection
  printf("[PID %d] VICTIM va=0x%lx seq=%ld algo=FIFO\n", p->pid, victim->va, victim->seq);
  
  // Evict the victim page
  if(evict_page(p, victim->va) != 0) {
    printf("[PID %d] Failed to evict victim va=0x%lx\n", p->pid, victim->va);
    return -1;
  }
  
  return 0;
}

// Swap slot management functions

// Find a free swap slot
int
find_free_swap_slot(struct proc *p)
{
  for(int i = 0; i < MAX_SWAP_SLOTS; i++) {
    int byte = i / 8;
    int bit = i % 8;
    if((p->swap_bitmap[byte] & (1 << bit)) == 0) {
      return i;
    }
  }
  return -1;  // No free slot
}

// Mark swap slot as used
void
mark_swap_slot_used(struct proc *p, int slot)
{
  int byte = slot / 8;
  int bit = slot % 8;
  p->swap_bitmap[byte] |= (1 << bit);
  p->swap_used++;
}

// Free a swap slot
void
free_swap_slot(struct proc *p, int slot)
{
  if(slot < 0 || slot >= MAX_SWAP_SLOTS)
    return;
  int byte = slot / 8;
  int bit = slot % 8;
  p->swap_bitmap[byte] &= ~(1 << bit);
  p->swap_used--;
}

// Write page to swap file
int
swap_out_page(struct proc *p, uint64 va, char *page_data)
{
  if(p->swapfile == 0)
    return -1;
  
  // Find free swap slot
  int slot = find_free_swap_slot(p);
  if(slot < 0) {
    printf("[PID %d] SWAPFULL\n", p->pid);
    return -1;
  }
  
  // Write page to swap file at slot position
  p->swapfile->off = slot * PGSIZE;
  int wn = filewrite(p->swapfile, (uint64)page_data, PGSIZE);
  if(wn != PGSIZE) {
    return -1;
  }
  
  // Mark slot as used
  mark_swap_slot_used(p, slot);
  
  // Log swap out
  printf("[PID %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, va, slot);
  
  return slot;
}

// Read page from swap file
int
swap_in_page(struct proc *p, int slot, char *page_data)
{
  if(p->swapfile == 0 || slot < 0 || slot >= MAX_SWAP_SLOTS)
    return -1;
  
  // Read page from swap file at slot position
  p->swapfile->off = slot * PGSIZE;
  int rn = fileread(p->swapfile, (uint64)page_data, PGSIZE);
  if(rn != PGSIZE) {
    return -1;
  }
  
  return 0;
}

