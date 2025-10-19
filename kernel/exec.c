#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "sleeplock.h"
#include "proc.h"
#include "defs.h"
#include "elf.h"
#include "fs.h"
#include "file.h"
#include "fcntl.h"
#include "stat.h"

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    int perm = 0;
    if(flags & 0x1)
      perm = PTE_X;
    if(flags & 0x2)
      perm |= PTE_W;
    return perm;
}

//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
  char *s, *last;
  int i, off;
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();

  begin_op();

  // Open the executable file.
  if((ip = namei(path)) == 0){
    end_op();
    return -1;
  }
  ilock(ip);

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    goto bad;

  if((pagetable = proc_pagetable(p)) == 0)
    goto bad;

  // Initialize demand paging metadata
  p->num_segments = 0;
  p->num_pages = 0;
  p->next_seq = 1;
  p->text_start = 0xffffffffffffffff;
  p->text_end = 0;
  p->data_end = 0;
  p->swap_used = 0;
  
  // Initialize swap bitmap
  for(int j = 0; j < MAX_SWAP_SLOTS/8; j++) {
    p->swap_bitmap[j] = 0;
  }

  // Store program segments for demand paging (no actual loading)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
      continue;
    if(ph.memsz < ph.filesz)
      goto bad;
    if(ph.vaddr + ph.memsz < ph.vaddr)
      goto bad;
    if(ph.vaddr % PGSIZE != 0)
      goto bad;
    
    // Store segment info for lazy loading
    if(p->num_segments >= MAX_PROG_SEGS)
      goto bad;
    
    p->segments[p->num_segments].vaddr = ph.vaddr;
    p->segments[p->num_segments].filesz = ph.filesz;
    p->segments[p->num_segments].memsz = ph.memsz;
    p->segments[p->num_segments].offset = ph.off;
    p->segments[p->num_segments].perm = flags2perm(ph.flags);
    p->num_segments++;

    // Track text/data boundaries
    if(ph.vaddr < p->text_start)
      p->text_start = ph.vaddr;
    uint64 seg_end = ph.vaddr + ph.memsz;
    if(seg_end > p->data_end)
      p->data_end = seg_end;
    if(ph.flags & ELF_PROG_FLAG_EXEC) {
      if(seg_end > p->text_end)
        p->text_end = seg_end;
    }

    // Update sz but DON'T allocate pages
    if(ph.vaddr + ph.memsz > sz)
      sz = ph.vaddr + ph.memsz;
  }

  // Keep inode reference for demand loading
  p->exec_inode = idup(ip);
  
  iunlockput(ip);
  end_op();
  ip = 0;

  // Create swap file for this process
  // Format: /pgswp00023 (using PID with 5 digits)
  char swapname[32];
  swapname[0] = '/';
  swapname[1] = 'p';
  swapname[2] = 'g';
  swapname[3] = 's';
  swapname[4] = 'w';
  swapname[5] = 'p';
  
  // Convert PID to 5-digit string with leading zeros
  int pid_val = p->pid;
  for(int k = 10; k >= 6; k--) {
    swapname[k] = '0' + (pid_val % 10);
    pid_val /= 10;
  }
  swapname[11] = '\0';
  
  begin_op();
  struct inode *swapip = create(swapname, T_FILE, 0, 0);
  if(swapip == 0) {
    end_op();
    goto bad;
  }
  
  // Allocate and initialize swap file
  struct file *swapf = filealloc();
  if(swapf == 0) {
    iunlockput(swapip);
    end_op();
    goto bad;
  }
  
  swapf->type = FD_INODE;
  swapf->ip = swapip;
  swapf->off = 0;
  swapf->readable = 1;
  swapf->writable = 1;
  iunlock(swapip);
  end_op();
  
  p->swapfile = swapf;
  safestrcpy(p->swappath, swapname, sizeof(p->swappath));

  p = myproc();
  uint64 oldsz = p->sz;
  
  // Log INIT-LAZYMAP with text/data/heap/stack boundaries
  uint64 heap_start = PGROUNDUP(p->data_end);
  
  // Allocate guard page and user stack
  // DON'T allocate actual pages - just reserve virtual space
  sz = PGROUNDUP(sz);
  sz = sz + (USERSTACK+1)*PGSIZE;  // Reserve space for guard + stack
  
  // Allocate only the guard page (make it inaccessible)
  char *guard_mem = kalloc();
  if(guard_mem == 0)
    goto bad;
  memset(guard_mem, 0, PGSIZE);
  if(mappages(pagetable, sz-(USERSTACK+1)*PGSIZE, PGSIZE, (uint64)guard_mem, 0) != 0){
    kfree(guard_mem);
    goto bad;
  }

  sp = sz;
  stackbase = sp - USERSTACK*PGSIZE;
  p->stack_bottom = stackbase;
  
  // Log initialization
  printf("[PID %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
         p->pid, p->text_start, p->text_end, p->text_end, p->data_end, heap_start, sz);

  // Allocate top stack page for arguments (where sp will initially point)
  // We need to allocate this eagerly to copy arguments
  uint64 top_stack_page = PGROUNDDOWN(sp - 1);
  char *stack_mem = kalloc();
  if(stack_mem == 0)
    goto bad;
  memset(stack_mem, 0, PGSIZE);
  if(mappages(pagetable, top_stack_page, PGSIZE, (uint64)stack_mem, PTE_R|PTE_W|PTE_U) != 0){
    kfree(stack_mem);
    goto bad;
  }
  // Track this page
  addpage_metadata(p, top_stack_page, 0, 0);

  // Copy argument strings into stack
  for(argc = 0; argv[argc]; argc++) {
    if(argc >= MAXARG)
      goto bad;
    sp -= strlen(argv[argc]) + 1;
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    if(sp < stackbase)
      goto bad;
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
      goto bad;
    ustack[argc] = sp;
  }
  ustack[argc] = 0;

  // push a copy of ustack[], the array of argv[] pointers.
  sp -= (argc+1) * sizeof(uint64);
  sp -= sp % 16;
  if(sp < stackbase)
    goto bad;
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    goto bad;

  // a0 and a1 contain arguments to user main(argc, argv)
  p->trapframe->a1 = sp;

  // Save program name for debugging.
  for(last=s=path; *s; s++)
    if(*s == '/')
      last = s+1;
  safestrcpy(p->name, last, sizeof(p->name));

  // Create swap file
  safestrcpy(p->swappath, "/pgswp", sizeof(p->swappath));
  char pidstr[16];
  int pid_temp = p->pid;
  int pidlen = 0;
  char pidbuf[16];
  if(pid_temp == 0) {
    pidbuf[pidlen++] = '0';
  } else {
    while(pid_temp > 0) {
      pidbuf[pidlen++] = '0' + (pid_temp % 10);
      pid_temp /= 10;
    }
  }
  // Reverse pidstr
  for(i = 0; i < pidlen; i++) {
    pidstr[i] = pidbuf[pidlen - 1 - i];
  }
  pidstr[pidlen] = '\0';
  
  int swappath_len = strlen(p->swappath);
  for(i = 0; i < pidlen && swappath_len < 31; i++) {
    p->swappath[swappath_len++] = pidstr[i];
  }
  p->swappath[swappath_len] = '\0';
    
  // Commit to the user image.
  oldpagetable = p->pagetable;
  p->pagetable = pagetable;
  p->sz = sz;
  p->trapframe->epc = elf.entry;  // initial program counter
  p->trapframe->sp = sp; // initial stack pointer
  proc_freepagetable(oldpagetable, oldsz);

  return argc; // this ends up in a0, the first argument to main(argc, argv)

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    end_op();
  }
  return -1;
}
