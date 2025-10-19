#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "memstat.h"
#include "vm.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0;  // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if(t == SBRK_EAGER || n < 0) {
    if(growproc(n) < 0) {
      return -1;
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
      return -1;
    if(addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if(n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64
sys_memstat(void)
{
  uint64 addr;
  struct proc *p = myproc();
  
  // Get user address
  argaddr(0, &addr);
  
  // Create kernel structure
  struct proc_mem_stat stat;
  
  // Fill basic info
  stat.pid = p->pid;
  stat.next_fifo_seq = p->next_seq;
  
  // Count pages and fill page info
  stat.num_pages_total = 0;
  stat.num_resident_pages = 0;
  stat.num_swapped_pages = 0;
  
  // Report tracked pages (up to MAX_PAGES_INFO)
  int reported = 0;
  for(int i = 0; i < p->num_pages && reported < MAX_PAGES_INFO; i++) {
    stat.pages[reported].va = p->pages[i].va;
    stat.pages[reported].seq = p->pages[i].seq;
    
    // Check dirty bit from page table entry if page is resident
    if(!p->pages[i].swapped) {
      pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
      if(pte && (*pte & PTE_V)) {
        stat.pages[reported].is_dirty = (*pte & PTE_D) ? 1 : 0;
      } else {
        stat.pages[reported].is_dirty = p->pages[i].dirty;
      }
    } else {
      stat.pages[reported].is_dirty = p->pages[i].dirty;
    }
    
    stat.pages[reported].swap_slot = p->pages[i].swap_slot;
    
    if(p->pages[i].swapped) {
      stat.pages[reported].state = SWAPPED;
      stat.num_swapped_pages++;
    } else {
      stat.pages[reported].state = RESIDENT;
      stat.num_resident_pages++;
    }
    
    reported++;
  }
  
  stat.num_pages_total = p->num_pages;
  
  // Copy to user space
  if(copyout(p->pagetable, addr, (char*)&stat, sizeof(stat)) < 0)
    return -1;
    
  return 0;
}
