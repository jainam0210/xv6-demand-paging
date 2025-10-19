#include "kernel/types.h"
#include "user/user.h"

// Allocate many pages and touch them to trigger replacement when RAM is tight.
int
main(int argc, char *argv[])
{
  int target = 4096; // pages desired; override via argv
  if(argc > 1) target = atoi(argv[1]);
  if(target < 1) target = 1;

  // Grow lazily in chunks to avoid a single large sbrk() failure.
  int total = 0;
  int chunk = 256; // pages per attempt; will back off if needed
  char *base = (char*)-1;
  while(total < target){
    if(chunk > target - total) chunk = target - total;
    char *p = sbrklazy(chunk * 4096);
    if(p == (char*)-1){
      if(chunk == 1) break; // can't grow further
      chunk /= 2;           // back off and retry smaller
      if(chunk == 0) break;
      continue;
    }
    if(base == (char*)-1) base = p;
    total += chunk;
  }

  if(total == 0){
    printf("evicttest: sbrk failed\n");
    exit(1);
  }

  int step = 1;
  int touched = 0;
  for(int i=0;i<total;i+=step){
    base[i*4096] = (char)(i & 0xFF); // write to mark dirty and fault-in
    touched++;
    if((i % 64) == 0 && i/2 < total){
      volatile char c = base[(i/2)*4096];
      (void)c;
    }
  }
  printf("evicttest finished, touched=%d/%d pages\n", touched, total);
  exit(0);
}