#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  printf("demandtest: starting demand paging test\n");
  
  // Test 1: Access code (should trigger LOADEXEC)
  printf("demandtest: test 1 - accessing code\n");
  
  // Test 2: Allocate heap memory (should trigger ALLOC)
  printf("demandtest: test 2 - allocating heap\n");
  char *heap = sbrk(4096);  // Allocate one page
  if(heap == (char*)-1){
    printf("demandtest: sbrk failed\n");
    exit(1);
  }
  heap[0] = 'A';  // Touch the page
  heap[4095] = 'B';
  printf("demandtest: heap allocated and accessed\n");
  
  // Test 3: Stack growth
  printf("demandtest: test 3 - testing stack\n");
  char stack_array[100];
  stack_array[0] = 'X';
  stack_array[99] = 'Y';
  printf("demandtest: stack accessed, values: %c %c\n", stack_array[0], stack_array[99]);
  
  printf("demandtest: all tests passed\n");
  exit(0);
}
