// Test to verify exact logging format compliance
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define PGSIZE 4096

int main(int argc, char *argv[]) {
    printf("\n=== LOGGING FORMAT VERIFICATION TEST ===\n\n");
    
    printf("Expected formats per specification:\n");
    printf("1. INIT-LAZYMAP: [PID X] INIT-LAZYMAP text=[0xA,0xB) data=[0xC,0xD) heap_start=0xE stack_top=0xF\n");
    printf("2. PAGEFAULT: [PID X] PAGEFAULT va=0xV access=<read|write|exec> cause=<heap|stack|exec|swap>\n");
    printf("3. ALLOC: [PID X] ALLOC va=0xV\n");
    printf("4. LOADEXEC: [PID X] LOADEXEC va=0xV\n");
    printf("5. RESIDENT: [PID X] RESIDENT va=0xV seq=S\n");
    printf("6. MEMFULL: [PID X] MEMFULL\n");
    printf("7. VICTIM: [PID X] VICTIM va=0xV seq=S algo=FIFO\n");
    printf("8. EVICT: [PID X] EVICT va=0xV state=<clean|dirty>\n");
    printf("9. DISCARD: [PID X] DISCARD va=0xV\n");
    printf("10. SWAPOUT: [PID X] SWAPOUT va=0xV slot=N\n");
    printf("11. SWAPIN: [PID X] SWAPIN va=0xV slot=N\n");
    printf("12. SWAPFULL: [PID X] SWAPFULL\n");
    printf("13. KILL invalid: [PID X] KILL invalid-access va=0xV access=<read|write|exec>\n");
    printf("14. KILL swap: [PID X] KILL swap-exhausted\n");
    printf("15. SWAPCLEANUP: [PID X] SWAPCLEANUP freed_slots=K\n");
    
    printf("\n--- Testing INIT-LAZYMAP (logged at exec) ---\n");
    printf("Should have been logged when this process started\n");
    printf("Check above for: [PID %d] INIT-LAZYMAP ...\n", getpid());
    
    printf("\n--- Testing PAGEFAULT + ALLOC + RESIDENT (heap) ---\n");
    char *p1 = sbrk(PGSIZE);
    if(p1 != (char*)-1) {
        printf("Allocating heap page, should log:\n");
        printf("  [PID X] PAGEFAULT va=0xVVVV access=write cause=heap\n");
        printf("  [PID X] ALLOC va=0xVVVV\n");
        printf("  [PID X] RESIDENT va=0xVVVV seq=N\n");
        p1[0] = 'H';  // Touch to trigger page fault
    }
    
    printf("\n--- Testing PAGEFAULT + ALLOC + RESIDENT (stack) ---\n");
    printf("Should have logged when stack pages were allocated\n");
    
    printf("\n--- Testing Invalid Access ---\n");
    int pid = fork();
    if(pid == 0) {
        printf("Child attempting invalid access...\n");
        char *invalid = sbrk(0) + (300 * PGSIZE);
        *invalid = 'X';  // Should log KILL invalid-access
        printf("ERROR: Should not reach here!\n");
        exit(1);
    } else {
        wait(0);
        printf("Child was killed (check logs above)\n");
        printf("Should see: [PID X] KILL invalid-access va=0xVVVV access=write\n");
    }
    
    printf("\n--- Testing LOADEXEC ---\n");
    printf("Already triggered when loading this program's text/data\n");
    printf("Check logs above for:\n");
    printf("  [PID X] PAGEFAULT va=0xVVVV access=read cause=exec\n");
    printf("  [PID X] LOADEXEC va=0xVVVV\n");
    printf("  [PID X] RESIDENT va=0xVVVV seq=N\n");
    
    printf("\n--- Testing MEMFULL, VICTIM, EVICT (requires filling memory) ---\n");
    printf("Run memstress or fulltest to see eviction logs\n");
    printf("Expected sequence:\n");
    printf("  [PID X] MEMFULL\n");
    printf("  [PID X] VICTIM va=0xVVVV seq=N algo=FIFO\n");
    printf("  [PID X] EVICT va=0xVVVV state=clean OR state=dirty\n");
    printf("  [PID X] DISCARD va=0xVVVV (if clean)\n");
    printf("  [PID X] SWAPOUT va=0xVVVV slot=N (if dirty)\n");
    
    printf("\n--- Testing SWAPCLEANUP (on exit) ---\n");
    printf("Will be logged when this process exits\n");
    printf("Expected: [PID %d] SWAPCLEANUP freed_slots=N\n", getpid());
    
    printf("\n=== ALL LOGGING FORMATS DESCRIBED ===\n");
    printf("Check console output above to verify actual logs match specification\n\n");
    
    exit(0);
}
