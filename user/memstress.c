#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define PAGES_TO_ALLOC 30  // Allocate 30 pages (120 KB)

int
main(int argc, char *argv[])
{
  printf("memstress: starting memory stress test\n");
  printf("memstress: will allocate %d pages to trigger replacement\n", PAGES_TO_ALLOC);
  
  char *pages[PAGES_TO_ALLOC];
  int i, j;
  
  // Allocate many pages
  for(i = 0; i < PAGES_TO_ALLOC; i++) {
    pages[i] = sbrk(4096);  // Allocate one page
    if(pages[i] == (char*)-1) {
      printf("memstress: sbrk failed at page %d\n", i);
      exit(1);
    }
    
    // Touch the page to force allocation
    pages[i][0] = 'A' + (i % 26);
    pages[i][4095] = 'Z' - (i % 26);
    
    if(i % 5 == 0) {
      printf("memstress: allocated %d pages\n", i + 1);
    }
  }
  
  printf("memstress: all %d pages allocated\n", PAGES_TO_ALLOC);
  
  // Now access pages in a pattern to trigger replacements
  printf("memstress: accessing pages to trigger evictions\n");
  for(j = 0; j < 3; j++) {
    for(i = 0; i < PAGES_TO_ALLOC; i += 3) {
      // Access the page
      char c = pages[i][0];
      pages[i][100] = c + 1;
    }
    printf("memstress: completed access pattern %d\n", j + 1);
  }
  
  printf("memstress: test complete\n");
  exit(0);
}
