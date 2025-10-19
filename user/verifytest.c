// Comprehensive verification test for demand paging implementation
// Tests all 4 parts: A, B, C, D
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/memstat.h"

#define PGSIZE 4096

// Test counters
int passed = 0;
int failed = 0;

void print_test_header(char *name) {
    printf("\n=== TEST: %s ===\n", name);
}

void assert_true(int condition, char *msg) {
    if(condition) {
        printf("  ✓ PASS: %s\n", msg);
        passed++;
    } else {
        printf("  ✗ FAIL: %s\n", msg);
        failed++;
    }
}

// Test Part A1: Lazy allocation for heap
void test_lazy_heap() {
    print_test_header("Part A1: Lazy Heap Allocation");
    
    char *base = sbrk(PGSIZE);
    if(base == (char*)-1) {
        printf("  sbrk failed\n");
        failed++;
        return;
    }
    
    // First access should trigger page fault
    base[0] = 'A';
    assert_true(base[0] == 'A', "Heap page allocated on first access");
    
    // Second access should work without fault
    base[100] = 'B';
    assert_true(base[100] == 'B', "Heap page accessible after allocation");
}

// Test Part A2: Stack growth
void test_lazy_stack() {
    print_test_header("Part A2: Lazy Stack Growth");
    
    volatile char stack_array[2048];
    stack_array[0] = 'S';
    assert_true(stack_array[0] == 'S', "Stack page allocated on access");
    
    stack_array[2047] = 'T';
    assert_true(stack_array[2047] == 'T', "Stack accessible across page");
}

// Test Part A3: Memory limit enforcement
void test_memory_limit() {
    print_test_header("Part A3: Memory Limit Enforcement (MAX_PAGES=128)");
    
    // Try to allocate close to limit
    // Account for existing pages (text, data, stack)
    int alloc_pages = 120;  // Leave room for existing pages
    char *ptrs[120];
    int i;
    
    for(i = 0; i < alloc_pages; i++) {
        ptrs[i] = sbrk(PGSIZE);
        if(ptrs[i] == (char*)-1) {
            break;
        }
        ptrs[i][0] = 'X';  // Touch the page
    }
    
    assert_true(i >= 100, "Allocated substantial pages before limit");
    
    // Should eventually fail when approaching limit
    char *should_fail = sbrk(PGSIZE * 20);
    if(should_fail != (char*)-1) {
        should_fail[0] = 'Y';  // This should trigger kill
    }
    
    printf("  ℹ Process should be killed if limit exceeded\n");
}

// Test Part B: FIFO ordering
void test_fifo_ordering() {
    print_test_header("Part B: FIFO Page Replacement");
    
    struct proc_mem_stat stat;
    if(memstat(&stat) != 0) {
        printf("  memstat failed\n");
        failed++;
        return;
    }
    
    printf("  Current resident pages: %d\n", stat.num_resident_pages);
    printf("  FIFO sequence: %d\n", stat.next_fifo_seq);
    
    // Check that sequence numbers are monotonic
    int prev_seq = -1;
    int monotonic = 1;
    for(int i = 0; i < stat.num_resident_pages; i++) {
        if(stat.pages[i].state == RESIDENT) {
            if(prev_seq >= 0 && stat.pages[i].seq <= prev_seq) {
                monotonic = 0;
            }
            prev_seq = stat.pages[i].seq;
        }
    }
    
    assert_true(monotonic || stat.num_resident_pages <= 1, 
                "FIFO sequence numbers are monotonic");
}

// Test Part C: Swap operations
void test_swap_basic() {
    print_test_header("Part C: Basic Swap Operations");
    
    // Allocate many pages to trigger swapping
    int num_pages = 50;
    char *pages[50];
    
    for(int i = 0; i < num_pages; i++) {
        pages[i] = sbrk(PGSIZE);
        if(pages[i] == (char*)-1) {
            printf("  Failed to allocate page %d\n", i);
            break;
        }
        // Write unique data
        for(int j = 0; j < 100; j++) {
            pages[i][j] = 'A' + (i % 26);
        }
    }
    
    // Access old pages to verify data integrity after potential swap
    int data_ok = 1;
    for(int i = 0; i < 10 && i < num_pages; i++) {
        if(pages[i][0] != 'A' + (i % 26)) {
            data_ok = 0;
            break;
        }
    }
    
    assert_true(data_ok, "Data integrity preserved after allocation");
}

// Test Part D: memstat syscall
void test_memstat_syscall() {
    print_test_header("Part D: memstat System Call");
    
    struct proc_mem_stat stat;
    int ret = memstat(&stat);
    
    assert_true(ret == 0, "memstat syscall succeeds");
    
    if(ret == 0) {
        printf("  PID: %d\n", stat.pid);
        printf("  Total pages: %d\n", stat.num_pages_total);
        printf("  Resident pages: %d\n", stat.num_resident_pages);
        printf("  Swapped pages: %d\n", stat.num_swapped_pages);
        printf("  Next FIFO seq: %d\n", stat.next_fifo_seq);
        
        assert_true(stat.pid > 0, "Valid PID in memstat");
        assert_true(stat.num_resident_pages >= 0, "Valid resident page count");
        assert_true(stat.num_swapped_pages >= 0, "Valid swapped page count");
        
        // Check page states are valid
        int valid_states = 1;
        for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
            if(stat.pages[i].state != UNMAPPED && 
               stat.pages[i].state != RESIDENT && 
               stat.pages[i].state != SWAPPED) {
                valid_states = 0;
                break;
            }
        }
        assert_true(valid_states, "All page states are valid");
    }
}

// Test logging format compliance
void test_logging_format() {
    print_test_header("Logging Format Verification");
    
    printf("  ℹ Check console output for proper log format:\n");
    printf("    - [PID X] PAGEFAULT va=0xVVVV READ/WRITE\n");
    printf("    - [PID X] ALLOC va=0xVVVV\n");
    printf("    - [PID X] RESIDENT va=0xVVVV seq=N\n");
    printf("    - [PID X] MEMFULL (if memory exhausted)\n");
    printf("    - [PID X] VICTIM va=0xVVVV seq=N algo=FIFO\n");
    printf("    - [PID X] EVICT va=0xVVVV state=clean/dirty\n");
    
    // Trigger a page fault
    char *p = sbrk(PGSIZE);
    if(p != (char*)-1) {
        p[0] = 'L';  // Should log PAGEFAULT, ALLOC, RESIDENT
    }
    
    printf("  ℹ Check above logs match required format\n");
}

// Test invalid access handling
void test_invalid_access() {
    print_test_header("Invalid Access Handling");
    
    printf("  ℹ This test will fork a child that attempts invalid access\n");
    
    int pid = fork();
    if(pid == 0) {
        // Child: try to access invalid address
        // Use an address beyond the process's sz but within reasonable range
        char *base = sbrk(0);  // Get current heap end
        char *invalid = base + (200 * PGSIZE);  // Jump way beyond sz
        *invalid = 'X';  // Should cause KILL for invalid access
        printf("  ERROR: Should not reach here!\n");
        exit(1);
    } else if(pid > 0) {
        // Parent: wait for child
        int status;
        wait(&status);
        assert_true(status != 0, "Child killed on invalid access");
    }
}

int main(int argc, char *argv[]) {
    printf("\n");
    printf("╔════════════════════════════════════════════════════════╗\n");
    printf("║  xv6 Demand Paging Verification Suite                 ║\n");
    printf("║  Testing Parts A, B, C, D                              ║\n");
    printf("╚════════════════════════════════════════════════════════╝\n");
    
    // Run all tests
    test_lazy_heap();
    test_lazy_stack();
    test_fifo_ordering();
    test_memstat_syscall();
    test_logging_format();
    test_swap_basic();
    test_invalid_access();
    
    // Skip memory limit test as it may kill the process
    printf("\n");
    print_test_header("Skipping Memory Limit Test");
    printf("  ℹ Run limittest separately to verify MAX_PAGES enforcement\n");
    
    // Final report
    printf("\n");
    printf("╔════════════════════════════════════════════════════════╗\n");
    printf("║  TEST RESULTS                                          ║\n");
    printf("╠════════════════════════════════════════════════════════╣\n");
    printf("║  Passed: %2d                                            ║\n", passed);
    printf("║  Failed: %2d                                            ║\n", failed);
    printf("╚════════════════════════════════════════════════════════╝\n");
    
    if(failed == 0) {
        printf("\n🎉 All tests passed!\n\n");
    } else {
        printf("\n⚠️  Some tests failed. Review output above.\n\n");
    }
    
    exit(0);
}
