// Simple test to verify memory limit
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define PAGE_SIZE 4096

int main(int argc, char *argv[]) {
  printf("\n=== Memory Limit Test ===\n");
  
  int allocated = 0;
  
  // Try to allocate 200 pages
  for(int i = 0; i < 200; i++) {
    char *p = sbrk(PAGE_SIZE);
    if(p == (char*)-1) {
      printf("sbrk failed at allocation %d\n", i);
      break;
    }
    
    // Touch the page to force allocation
    printf("Touching page %d at address 0x%lx\n", i, (uint64)p);
    p[0] = (char)i;
    
    // Verify we can read it back
    if(p[0] != (char)i) {
      printf("ERROR: Data mismatch on page %d\n", i);
      break;
    }
    
    allocated++;
    
    if(allocated % 10 == 0) {
      printf("Successfully allocated %d pages\n", allocated);
    }
  }
  
  printf("\nTotal allocated: %d pages\n", allocated);
  
  if(allocated > 128) {
    printf("FAIL: Allocated more than 128 pages!\n");
  } else if(allocated == 128) {
    printf("PASS: Stopped at exactly 128 pages\n");
  } else {
    printf("INFO: Stopped at %d pages\n", allocated);
  }
  
  exit(0);
}
