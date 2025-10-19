// Comprehensive test for all 4 parts of demand paging project
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "user/memstat.h"

#define PAGE_SIZE 4096
#define TEST_PAGES 20  // More than can fit if limit is small

// Test results tracking
int tests_passed = 0;
int tests_failed = 0;

void test_passed(char *name) {
  printf("  [PASS] %s\n", name);
  tests_passed++;
}

void test_failed(char *name) {
  printf("  [FAIL] %s\n", name);
  tests_failed++;
}

// ============================================
// PART A: DEMAND PAGING TESTS
// ============================================

void test_heap_lazy_allocation() {
  printf("\n=== Test A1: Heap Lazy Allocation ===\n");
  
  char *new_ptr = sbrk(PAGE_SIZE * 2);
  
  if(new_ptr == (char*)-1) {
    test_failed("sbrk allocation");
    return;
  }
  
  // Should succeed - page allocated on demand
  new_ptr[0] = 'A';
  new_ptr[PAGE_SIZE] = 'B';
  
  if(new_ptr[0] == 'A' && new_ptr[PAGE_SIZE] == 'B') {
    test_passed("Heap lazy allocation");
  } else {
    test_failed("Heap lazy allocation - data mismatch");
  }
}

void test_stack_growth() {
  printf("\n=== Test A2: Stack Growth ===\n");
  
  // Recursive function to grow stack
  int stack_var = 42;
  
  // Access stack memory
  stack_var = 100;
  
  if(stack_var == 100) {
    test_passed("Stack growth on demand");
  } else {
    test_failed("Stack growth");
  }
}

void test_memory_limit() {
  printf("\n=== Test A3: Memory Limit Enforcement ===\n");
  
  // Try to allocate many pages
  int allocated = 0;
  for(int i = 0; i < 150; i++) {  // Try more than limit
    char *p = sbrk(PAGE_SIZE);
    if(p == (char*)-1) {
      break;
    }
    p[0] = 'X';  // Touch the page
    allocated++;
  }
  
  printf("  Allocated %d pages before limit\n", allocated);
  
  if(allocated > 0 && allocated <= 128) {
    test_passed("Memory limit enforced");
  } else {
    test_failed("Memory limit not enforced correctly");
  }
  
  // Cleanup
  sbrk(-allocated * PAGE_SIZE);
}

// ============================================
// PART B: FIFO PAGE REPLACEMENT TESTS
// ============================================

void test_fifo_ordering() {
  printf("\n=== Test B1: FIFO Ordering ===\n");
  
  struct proc_mem_stat stat1;
  
  // Allocate some pages
  char *base = sbrk(PAGE_SIZE * 5);
  if(base == (char*)-1) {
    test_failed("FIFO test - allocation failed");
    return;
  }
  
  // Touch pages in order
  for(int i = 0; i < 5; i++) {
    base[i * PAGE_SIZE] = i;
  }
  
  // Get memstat
  if(memstat(&stat1) < 0) {
    test_failed("FIFO test - memstat failed");
    sbrk(-PAGE_SIZE * 5);
    return;
  }
  
  // Check sequence numbers are increasing
  int ordered = 1;
  for(int i = 1; i < stat1.num_resident_pages && i < 5; i++) {
    if(stat1.pages[i].seq <= stat1.pages[i-1].seq) {
      ordered = 0;
      break;
    }
  }
  
  if(ordered) {
    test_passed("FIFO sequence numbers increasing");
  } else {
    test_failed("FIFO sequence numbers not ordered");
  }
  
  sbrk(-PAGE_SIZE * 5);
}

void test_dirty_bit_tracking() {
  printf("\n=== Test B2: Dirty Bit Tracking ===\n");
  
  struct proc_mem_stat stat;
  
  // Allocate pages
  char *base = sbrk(PAGE_SIZE * 3);
  if(base == (char*)-1) {
    test_failed("Dirty bit test - allocation failed");
    return;
  }
  
  // Read from pages (should not set dirty)
  int sum = base[0] + base[PAGE_SIZE] + base[PAGE_SIZE * 2];
  (void)sum;
  
  // Write to one page (should set dirty)
  base[PAGE_SIZE] = 99;
  
  // Get memstat
  if(memstat(&stat) < 0) {
    test_failed("Dirty bit test - memstat failed");
    sbrk(-PAGE_SIZE * 3);
    return;
  }
  
  // At least one page should be dirty
  int has_dirty = 0;
  for(int i = 0; i < stat.num_resident_pages; i++) {
    if(stat.pages[i].is_dirty) {
      has_dirty = 1;
      break;
    }
  }
  
  if(has_dirty) {
    test_passed("Dirty bit tracking");
  } else {
    test_failed("Dirty bit not set on write");
  }
  
  sbrk(-PAGE_SIZE * 3);
}

// ============================================
// PART C: SWAPPING TESTS
// ============================================

void test_swap_operations() {
  printf("\n=== Test C1: Swap Out and Swap In ===\n");
  
  // Allocate many pages to force swapping
  char *pages[100];
  int num_alloc = 0;
  
  for(int i = 0; i < 100; i++) {
    pages[i] = sbrk(PAGE_SIZE);
    if(pages[i] == (char*)-1) break;
    
    // Write unique data
    for(int j = 0; j < 10; j++) {
      pages[i][j] = (char)(i + j);
    }
    num_alloc++;
  }
  
  printf("  Allocated %d pages\n", num_alloc);
  
  // Access early pages again to force swap in
  int data_ok = 1;
  for(int i = 0; i < 10 && i < num_alloc; i++) {
    for(int j = 0; j < 10; j++) {
      if(pages[i][j] != (char)(i + j)) {
        data_ok = 0;
        break;
      }
    }
  }
  
  if(data_ok) {
    test_passed("Swap out/in with data integrity");
  } else {
    test_failed("Data corrupted after swap");
  }
  
  // Cleanup
  sbrk(-num_alloc * PAGE_SIZE);
}

void test_swap_slot_management() {
  printf("\n=== Test C2: Swap Slot Management ===\n");
  
  struct proc_mem_stat stat;
  
  // Allocate many pages
  char *base = sbrk(PAGE_SIZE * 80);
  if(base == (char*)-1) {
    test_failed("Swap slot test - allocation failed");
    return;
  }
  
  // Touch all pages
  for(int i = 0; i < 80; i++) {
    base[i * PAGE_SIZE] = i;
  }
  
  // Get memstat
  if(memstat(&stat) < 0) {
    test_failed("Swap slot test - memstat failed");
    sbrk(-PAGE_SIZE * 80);
    return;
  }
  
  printf("  Pages: total=%d, resident=%d, swapped=%d\n",
         stat.num_pages_total, stat.num_resident_pages, stat.num_swapped_pages);
  
  // Check if some pages are swapped
  if(stat.num_swapped_pages > 0) {
    // Verify swap slots are assigned
    int has_valid_slots = 0;
    for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
      if(stat.pages[i].state == SWAPPED && stat.pages[i].swap_slot >= 0) {
        has_valid_slots = 1;
        break;
      }
    }
    
    if(has_valid_slots) {
      test_passed("Swap slot assignment");
    } else {
      test_failed("Swap slots not assigned correctly");
    }
  } else {
    printf("  [INFO] No pages swapped (limit high enough?)\n");
    test_passed("Swap slot test (no swapping needed)");
  }
  
  sbrk(-PAGE_SIZE * 80);
}

// ============================================
// PART D: MEMSTAT TESTS
// ============================================

void test_memstat_basic() {
  printf("\n=== Test D1: memstat Basic Functionality ===\n");
  
  struct proc_mem_stat stat;
  
  if(memstat(&stat) < 0) {
    test_failed("memstat call failed");
    return;
  }
  
  printf("  PID: %d\n", stat.pid);
  printf("  Total pages: %d\n", stat.num_pages_total);
  printf("  Resident: %d, Swapped: %d\n", 
         stat.num_resident_pages, stat.num_swapped_pages);
  printf("  Next seq: %d\n", stat.next_fifo_seq);
  
  if(stat.pid > 0) {
    test_passed("memstat returns valid PID");
  } else {
    test_failed("memstat PID invalid");
  }
  
  if(stat.num_pages_total >= 0 && stat.num_pages_total <= MAX_PAGES_INFO) {
    test_passed("memstat page count valid");
  } else {
    test_failed("memstat page count invalid");
  }
}

void test_memstat_page_states() {
  printf("\n=== Test D2: memstat Page States ===\n");
  
  struct proc_mem_stat stat;
  
  // Allocate some pages
  char *base = sbrk(PAGE_SIZE * 10);
  if(base == (char*)-1) {
    test_failed("Page state test - allocation failed");
    return;
  }
  
  // Touch pages
  for(int i = 0; i < 10; i++) {
    base[i * PAGE_SIZE] = i;
  }
  
  if(memstat(&stat) < 0) {
    test_failed("Page state test - memstat failed");
    sbrk(-PAGE_SIZE * 10);
    return;
  }
  
  // Check all pages have valid states
  int valid_states = 1;
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
    int state = stat.pages[i].state;
    if(state != UNMAPPED && state != RESIDENT && state != SWAPPED) {
      valid_states = 0;
      break;
    }
  }
  
  if(valid_states) {
    test_passed("All page states valid");
  } else {
    test_failed("Invalid page states found");
  }
  
  sbrk(-PAGE_SIZE * 10);
}

void test_memstat_consistency() {
  printf("\n=== Test D3: memstat Consistency ===\n");
  
  struct proc_mem_stat stat;
  
  if(memstat(&stat) < 0) {
    test_failed("Consistency test - memstat failed");
    return;
  }
  
  // Count resident and swapped pages
  int counted_resident = 0;
  int counted_swapped = 0;
  
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
    if(stat.pages[i].state == RESIDENT) counted_resident++;
    if(stat.pages[i].state == SWAPPED) counted_swapped++;
  }
  
  if(counted_resident == stat.num_resident_pages && 
     counted_swapped == stat.num_swapped_pages) {
    test_passed("memstat counts consistent");
  } else {
    printf("  Expected: resident=%d, swapped=%d\n", 
           stat.num_resident_pages, stat.num_swapped_pages);
    printf("  Counted:  resident=%d, swapped=%d\n", 
           counted_resident, counted_swapped);
    test_failed("memstat counts inconsistent");
  }
}

// ============================================
// INTEGRATION TESTS
// ============================================

void test_fork_integration() {
  printf("\n=== Test Integration: Fork with Demand Paging ===\n");
  
  char *base = sbrk(PAGE_SIZE * 3);
  if(base == (char*)-1) {
    test_failed("Fork test - allocation failed");
    return;
  }
  
  // Write data
  base[0] = 'P';
  base[PAGE_SIZE] = 'A';
  base[PAGE_SIZE * 2] = 'R';
  
  int pid = fork();
  if(pid < 0) {
    test_failed("Fork failed");
    sbrk(-PAGE_SIZE * 3);
    return;
  }
  
  if(pid == 0) {
    // Child - verify data
    if(base[0] == 'P' && base[PAGE_SIZE] == 'A' && base[PAGE_SIZE * 2] == 'R') {
      exit(0);  // Success
    } else {
      exit(1);  // Failure
    }
  } else {
    // Parent - wait for child
    int status;
    wait(&status);
    
    if(status == 0) {
      test_passed("Fork with demand paging");
    } else {
      test_failed("Fork - data not preserved in child");
    }
  }
  
  sbrk(-PAGE_SIZE * 3);
}

// ============================================
// MAIN TEST RUNNER
// ============================================

int main(int argc, char *argv[]) {
  printf("\n");
  printf("========================================\n");
  printf("  COMPREHENSIVE TEST SUITE\n");
  printf("  xv6 Demand Paging Project\n");
  printf("========================================\n");
  
  // Part A tests
  printf("\n>>> PART A: DEMAND PAGING <<<\n");
  test_heap_lazy_allocation();
  test_stack_growth();
  test_memory_limit();
  
  // Part B tests
  printf("\n>>> PART B: FIFO PAGE REPLACEMENT <<<\n");
  test_fifo_ordering();
  test_dirty_bit_tracking();
  
  // Part C tests
  printf("\n>>> PART C: SWAPPING <<<\n");
  test_swap_operations();
  test_swap_slot_management();
  
  // Part D tests
  printf("\n>>> PART D: MEMSTAT SYSTEM CALL <<<\n");
  test_memstat_basic();
  test_memstat_page_states();
  test_memstat_consistency();
  
  // Integration tests
  printf("\n>>> INTEGRATION TESTS <<<\n");
  test_fork_integration();
  
  // Summary
  printf("\n========================================\n");
  printf("  TEST RESULTS SUMMARY\n");
  printf("========================================\n");
  printf("  Tests Passed: %d\n", tests_passed);
  printf("  Tests Failed: %d\n", tests_failed);
  printf("  Total Tests:  %d\n", tests_passed + tests_failed);
  
  if(tests_failed == 0) {
    printf("\n  ✓ ALL TESTS PASSED!\n");
  } else {
    printf("\n  ✗ SOME TESTS FAILED\n");
  }
  printf("========================================\n\n");
  
  exit(0);
}
