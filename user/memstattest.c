// Test memstat system call
#include "kernel/types.h"
#include "user/user.h"
#include "user/memstat.h"

int
main(int argc, char *argv[])
{
  struct proc_mem_stat stat;
  
  printf("Testing memstat system call\n");
  
  if(memstat(&stat) < 0) {
    printf("memstat failed\n");
    exit(1);
  }
  
  printf("PID: %d\n", stat.pid);
  printf("Total pages: %d\n", stat.num_pages_total);
  printf("Resident pages: %d\n", stat.num_resident_pages);
  printf("Swapped pages: %d\n", stat.num_swapped_pages);
  printf("Next FIFO seq: %d\n", stat.next_fifo_seq);
  
  printf("\nFirst 10 pages:\n");
  for(int i = 0; i < 10 && i < stat.num_pages_total; i++) {
    printf("  va=0x%x state=%d dirty=%d seq=%d slot=%d\n",
           stat.pages[i].va,
           stat.pages[i].state,
           stat.pages[i].is_dirty,
           stat.pages[i].seq,
           stat.pages[i].swap_slot);
  }
  
  printf("\nmemstat test complete\n");
  exit(0);
}
