// Swap test - allocate many pages to trigger swapping
#include "kernel/types.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  printf("Swap Test: Allocating many pages to trigger swapping\n");
  
  // Allocate 50 pages (200 KB) - enough to trigger swapping
  char *ptrs[50];
  for(int i = 0; i < 50; i++) {
    ptrs[i] = sbrk(4096);  // Allocate one page
    if(ptrs[i] == (char*)-1) {
      printf("sbrk failed at iteration %d\n", i);
      break;
    }
    // Touch the page to force allocation
    ptrs[i][0] = i;
    ptrs[i][4095] = i;
    printf("Allocated page %d at %p\n", i, ptrs[i]);
  }
  
  // Now access the pages again
  printf("Accessing pages again (may trigger SWAPIN)\n");
  for(int i = 0; i < 50; i++) {
    if(ptrs[i] == (char*)-1) break;
    printf("Page %d: %d\n", i, ptrs[i][0]);
  }
  
  printf("Swap test complete\n");
  exit(0);
}
