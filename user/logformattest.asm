
user/_logformattest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/stat.h"
#include "user/user.h"

#define PGSIZE 4096

int main(int argc, char *argv[]) {
   0:	1101                	addi	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	1000                	addi	s0,sp,32
    printf("\n=== LOGGING FORMAT VERIFICATION TEST ===\n\n");
   a:	00001517          	auipc	a0,0x1
   e:	b2650513          	addi	a0,a0,-1242 # b30 <malloc+0xfc>
  12:	16f000ef          	jal	980 <printf>
    
    printf("Expected formats per specification:\n");
  16:	00001517          	auipc	a0,0x1
  1a:	b4a50513          	addi	a0,a0,-1206 # b60 <malloc+0x12c>
  1e:	163000ef          	jal	980 <printf>
    printf("1. INIT-LAZYMAP: [PID X] INIT-LAZYMAP text=[0xA,0xB) data=[0xC,0xD) heap_start=0xE stack_top=0xF\n");
  22:	00001517          	auipc	a0,0x1
  26:	b6650513          	addi	a0,a0,-1178 # b88 <malloc+0x154>
  2a:	157000ef          	jal	980 <printf>
    printf("2. PAGEFAULT: [PID X] PAGEFAULT va=0xV access=<read|write|exec> cause=<heap|stack|exec|swap>\n");
  2e:	00001517          	auipc	a0,0x1
  32:	bc250513          	addi	a0,a0,-1086 # bf0 <malloc+0x1bc>
  36:	14b000ef          	jal	980 <printf>
    printf("3. ALLOC: [PID X] ALLOC va=0xV\n");
  3a:	00001517          	auipc	a0,0x1
  3e:	c1650513          	addi	a0,a0,-1002 # c50 <malloc+0x21c>
  42:	13f000ef          	jal	980 <printf>
    printf("4. LOADEXEC: [PID X] LOADEXEC va=0xV\n");
  46:	00001517          	auipc	a0,0x1
  4a:	c2a50513          	addi	a0,a0,-982 # c70 <malloc+0x23c>
  4e:	133000ef          	jal	980 <printf>
    printf("5. RESIDENT: [PID X] RESIDENT va=0xV seq=S\n");
  52:	00001517          	auipc	a0,0x1
  56:	c4650513          	addi	a0,a0,-954 # c98 <malloc+0x264>
  5a:	127000ef          	jal	980 <printf>
    printf("6. MEMFULL: [PID X] MEMFULL\n");
  5e:	00001517          	auipc	a0,0x1
  62:	c6a50513          	addi	a0,a0,-918 # cc8 <malloc+0x294>
  66:	11b000ef          	jal	980 <printf>
    printf("7. VICTIM: [PID X] VICTIM va=0xV seq=S algo=FIFO\n");
  6a:	00001517          	auipc	a0,0x1
  6e:	c7e50513          	addi	a0,a0,-898 # ce8 <malloc+0x2b4>
  72:	10f000ef          	jal	980 <printf>
    printf("8. EVICT: [PID X] EVICT va=0xV state=<clean|dirty>\n");
  76:	00001517          	auipc	a0,0x1
  7a:	caa50513          	addi	a0,a0,-854 # d20 <malloc+0x2ec>
  7e:	103000ef          	jal	980 <printf>
    printf("9. DISCARD: [PID X] DISCARD va=0xV\n");
  82:	00001517          	auipc	a0,0x1
  86:	cd650513          	addi	a0,a0,-810 # d58 <malloc+0x324>
  8a:	0f7000ef          	jal	980 <printf>
    printf("10. SWAPOUT: [PID X] SWAPOUT va=0xV slot=N\n");
  8e:	00001517          	auipc	a0,0x1
  92:	cf250513          	addi	a0,a0,-782 # d80 <malloc+0x34c>
  96:	0eb000ef          	jal	980 <printf>
    printf("11. SWAPIN: [PID X] SWAPIN va=0xV slot=N\n");
  9a:	00001517          	auipc	a0,0x1
  9e:	d1650513          	addi	a0,a0,-746 # db0 <malloc+0x37c>
  a2:	0df000ef          	jal	980 <printf>
    printf("12. SWAPFULL: [PID X] SWAPFULL\n");
  a6:	00001517          	auipc	a0,0x1
  aa:	d3a50513          	addi	a0,a0,-710 # de0 <malloc+0x3ac>
  ae:	0d3000ef          	jal	980 <printf>
    printf("13. KILL invalid: [PID X] KILL invalid-access va=0xV access=<read|write|exec>\n");
  b2:	00001517          	auipc	a0,0x1
  b6:	d4e50513          	addi	a0,a0,-690 # e00 <malloc+0x3cc>
  ba:	0c7000ef          	jal	980 <printf>
    printf("14. KILL swap: [PID X] KILL swap-exhausted\n");
  be:	00001517          	auipc	a0,0x1
  c2:	d9250513          	addi	a0,a0,-622 # e50 <malloc+0x41c>
  c6:	0bb000ef          	jal	980 <printf>
    printf("15. SWAPCLEANUP: [PID X] SWAPCLEANUP freed_slots=K\n");
  ca:	00001517          	auipc	a0,0x1
  ce:	db650513          	addi	a0,a0,-586 # e80 <malloc+0x44c>
  d2:	0af000ef          	jal	980 <printf>
    
    printf("\n--- Testing INIT-LAZYMAP (logged at exec) ---\n");
  d6:	00001517          	auipc	a0,0x1
  da:	de250513          	addi	a0,a0,-542 # eb8 <malloc+0x484>
  de:	0a3000ef          	jal	980 <printf>
    printf("Should have been logged when this process started\n");
  e2:	00001517          	auipc	a0,0x1
  e6:	e0650513          	addi	a0,a0,-506 # ee8 <malloc+0x4b4>
  ea:	097000ef          	jal	980 <printf>
    printf("Check above for: [PID %d] INIT-LAZYMAP ...\n", getpid());
  ee:	4e2000ef          	jal	5d0 <getpid>
  f2:	85aa                	mv	a1,a0
  f4:	00001517          	auipc	a0,0x1
  f8:	e2c50513          	addi	a0,a0,-468 # f20 <malloc+0x4ec>
  fc:	085000ef          	jal	980 <printf>
    
    printf("\n--- Testing PAGEFAULT + ALLOC + RESIDENT (heap) ---\n");
 100:	00001517          	auipc	a0,0x1
 104:	e5050513          	addi	a0,a0,-432 # f50 <malloc+0x51c>
 108:	079000ef          	jal	980 <printf>
    char *p1 = sbrk(PGSIZE);
 10c:	6505                	lui	a0,0x1
 10e:	40e000ef          	jal	51c <sbrk>
    if(p1 != (char*)-1) {
 112:	57fd                	li	a5,-1
 114:	02f50f63          	beq	a0,a5,152 <main+0x152>
 118:	84aa                	mv	s1,a0
        printf("Allocating heap page, should log:\n");
 11a:	00001517          	auipc	a0,0x1
 11e:	e6e50513          	addi	a0,a0,-402 # f88 <malloc+0x554>
 122:	05f000ef          	jal	980 <printf>
        printf("  [PID X] PAGEFAULT va=0xVVVV access=write cause=heap\n");
 126:	00001517          	auipc	a0,0x1
 12a:	e8a50513          	addi	a0,a0,-374 # fb0 <malloc+0x57c>
 12e:	053000ef          	jal	980 <printf>
        printf("  [PID X] ALLOC va=0xVVVV\n");
 132:	00001517          	auipc	a0,0x1
 136:	eb650513          	addi	a0,a0,-330 # fe8 <malloc+0x5b4>
 13a:	047000ef          	jal	980 <printf>
        printf("  [PID X] RESIDENT va=0xVVVV seq=N\n");
 13e:	00001517          	auipc	a0,0x1
 142:	eca50513          	addi	a0,a0,-310 # 1008 <malloc+0x5d4>
 146:	03b000ef          	jal	980 <printf>
        p1[0] = 'H';  // Touch to trigger page fault
 14a:	04800793          	li	a5,72
 14e:	00f48023          	sb	a5,0(s1)
    }
    
    printf("\n--- Testing PAGEFAULT + ALLOC + RESIDENT (stack) ---\n");
 152:	00001517          	auipc	a0,0x1
 156:	ede50513          	addi	a0,a0,-290 # 1030 <malloc+0x5fc>
 15a:	027000ef          	jal	980 <printf>
    printf("Should have logged when stack pages were allocated\n");
 15e:	00001517          	auipc	a0,0x1
 162:	f0a50513          	addi	a0,a0,-246 # 1068 <malloc+0x634>
 166:	01b000ef          	jal	980 <printf>
    
    printf("\n--- Testing Invalid Access ---\n");
 16a:	00001517          	auipc	a0,0x1
 16e:	f3650513          	addi	a0,a0,-202 # 10a0 <malloc+0x66c>
 172:	00f000ef          	jal	980 <printf>
    int pid = fork();
 176:	3d2000ef          	jal	548 <fork>
    if(pid == 0) {
 17a:	e915                	bnez	a0,1ae <main+0x1ae>
        printf("Child attempting invalid access...\n");
 17c:	00001517          	auipc	a0,0x1
 180:	f4c50513          	addi	a0,a0,-180 # 10c8 <malloc+0x694>
 184:	7fc000ef          	jal	980 <printf>
        char *invalid = sbrk(0) + (300 * PGSIZE);
 188:	4501                	li	a0,0
 18a:	392000ef          	jal	51c <sbrk>
        *invalid = 'X';  // Should log KILL invalid-access
 18e:	0012c7b7          	lui	a5,0x12c
 192:	953e                	add	a0,a0,a5
 194:	05800793          	li	a5,88
 198:	00f50023          	sb	a5,0(a0)
        printf("ERROR: Should not reach here!\n");
 19c:	00001517          	auipc	a0,0x1
 1a0:	f5450513          	addi	a0,a0,-172 # 10f0 <malloc+0x6bc>
 1a4:	7dc000ef          	jal	980 <printf>
        exit(1);
 1a8:	4505                	li	a0,1
 1aa:	3a6000ef          	jal	550 <exit>
    } else {
        wait(0);
 1ae:	4501                	li	a0,0
 1b0:	3a8000ef          	jal	558 <wait>
        printf("Child was killed (check logs above)\n");
 1b4:	00001517          	auipc	a0,0x1
 1b8:	f5c50513          	addi	a0,a0,-164 # 1110 <malloc+0x6dc>
 1bc:	7c4000ef          	jal	980 <printf>
        printf("Should see: [PID X] KILL invalid-access va=0xVVVV access=write\n");
 1c0:	00001517          	auipc	a0,0x1
 1c4:	f7850513          	addi	a0,a0,-136 # 1138 <malloc+0x704>
 1c8:	7b8000ef          	jal	980 <printf>
    }
    
    printf("\n--- Testing LOADEXEC ---\n");
 1cc:	00001517          	auipc	a0,0x1
 1d0:	fac50513          	addi	a0,a0,-84 # 1178 <malloc+0x744>
 1d4:	7ac000ef          	jal	980 <printf>
    printf("Already triggered when loading this program's text/data\n");
 1d8:	00001517          	auipc	a0,0x1
 1dc:	fc050513          	addi	a0,a0,-64 # 1198 <malloc+0x764>
 1e0:	7a0000ef          	jal	980 <printf>
    printf("Check logs above for:\n");
 1e4:	00001517          	auipc	a0,0x1
 1e8:	ff450513          	addi	a0,a0,-12 # 11d8 <malloc+0x7a4>
 1ec:	794000ef          	jal	980 <printf>
    printf("  [PID X] PAGEFAULT va=0xVVVV access=read cause=exec\n");
 1f0:	00001517          	auipc	a0,0x1
 1f4:	00050513          	mv	a0,a0
 1f8:	788000ef          	jal	980 <printf>
    printf("  [PID X] LOADEXEC va=0xVVVV\n");
 1fc:	00001517          	auipc	a0,0x1
 200:	02c50513          	addi	a0,a0,44 # 1228 <malloc+0x7f4>
 204:	77c000ef          	jal	980 <printf>
    printf("  [PID X] RESIDENT va=0xVVVV seq=N\n");
 208:	00001517          	auipc	a0,0x1
 20c:	e0050513          	addi	a0,a0,-512 # 1008 <malloc+0x5d4>
 210:	770000ef          	jal	980 <printf>
    
    printf("\n--- Testing MEMFULL, VICTIM, EVICT (requires filling memory) ---\n");
 214:	00001517          	auipc	a0,0x1
 218:	03450513          	addi	a0,a0,52 # 1248 <malloc+0x814>
 21c:	764000ef          	jal	980 <printf>
    printf("Run memstress or fulltest to see eviction logs\n");
 220:	00001517          	auipc	a0,0x1
 224:	07050513          	addi	a0,a0,112 # 1290 <malloc+0x85c>
 228:	758000ef          	jal	980 <printf>
    printf("Expected sequence:\n");
 22c:	00001517          	auipc	a0,0x1
 230:	09450513          	addi	a0,a0,148 # 12c0 <malloc+0x88c>
 234:	74c000ef          	jal	980 <printf>
    printf("  [PID X] MEMFULL\n");
 238:	00001517          	auipc	a0,0x1
 23c:	0a050513          	addi	a0,a0,160 # 12d8 <malloc+0x8a4>
 240:	740000ef          	jal	980 <printf>
    printf("  [PID X] VICTIM va=0xVVVV seq=N algo=FIFO\n");
 244:	00001517          	auipc	a0,0x1
 248:	0ac50513          	addi	a0,a0,172 # 12f0 <malloc+0x8bc>
 24c:	734000ef          	jal	980 <printf>
    printf("  [PID X] EVICT va=0xVVVV state=clean OR state=dirty\n");
 250:	00001517          	auipc	a0,0x1
 254:	0d050513          	addi	a0,a0,208 # 1320 <malloc+0x8ec>
 258:	728000ef          	jal	980 <printf>
    printf("  [PID X] DISCARD va=0xVVVV (if clean)\n");
 25c:	00001517          	auipc	a0,0x1
 260:	0fc50513          	addi	a0,a0,252 # 1358 <malloc+0x924>
 264:	71c000ef          	jal	980 <printf>
    printf("  [PID X] SWAPOUT va=0xVVVV slot=N (if dirty)\n");
 268:	00001517          	auipc	a0,0x1
 26c:	11850513          	addi	a0,a0,280 # 1380 <malloc+0x94c>
 270:	710000ef          	jal	980 <printf>
    
    printf("\n--- Testing SWAPCLEANUP (on exit) ---\n");
 274:	00001517          	auipc	a0,0x1
 278:	13c50513          	addi	a0,a0,316 # 13b0 <malloc+0x97c>
 27c:	704000ef          	jal	980 <printf>
    printf("Will be logged when this process exits\n");
 280:	00001517          	auipc	a0,0x1
 284:	15850513          	addi	a0,a0,344 # 13d8 <malloc+0x9a4>
 288:	6f8000ef          	jal	980 <printf>
    printf("Expected: [PID %d] SWAPCLEANUP freed_slots=N\n", getpid());
 28c:	344000ef          	jal	5d0 <getpid>
 290:	85aa                	mv	a1,a0
 292:	00001517          	auipc	a0,0x1
 296:	16e50513          	addi	a0,a0,366 # 1400 <malloc+0x9cc>
 29a:	6e6000ef          	jal	980 <printf>
    
    printf("\n=== ALL LOGGING FORMATS DESCRIBED ===\n");
 29e:	00001517          	auipc	a0,0x1
 2a2:	19250513          	addi	a0,a0,402 # 1430 <malloc+0x9fc>
 2a6:	6da000ef          	jal	980 <printf>
    printf("Check console output above to verify actual logs match specification\n\n");
 2aa:	00001517          	auipc	a0,0x1
 2ae:	1ae50513          	addi	a0,a0,430 # 1458 <malloc+0xa24>
 2b2:	6ce000ef          	jal	980 <printf>
    
    exit(0);
 2b6:	4501                	li	a0,0
 2b8:	298000ef          	jal	550 <exit>

00000000000002bc <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 2bc:	1141                	addi	sp,sp,-16
 2be:	e406                	sd	ra,8(sp)
 2c0:	e022                	sd	s0,0(sp)
 2c2:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 2c4:	d3dff0ef          	jal	0 <main>
  exit(r);
 2c8:	288000ef          	jal	550 <exit>

00000000000002cc <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 2cc:	1141                	addi	sp,sp,-16
 2ce:	e422                	sd	s0,8(sp)
 2d0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 2d2:	87aa                	mv	a5,a0
 2d4:	0585                	addi	a1,a1,1
 2d6:	0785                	addi	a5,a5,1 # 12c001 <base+0x129ff1>
 2d8:	fff5c703          	lbu	a4,-1(a1)
 2dc:	fee78fa3          	sb	a4,-1(a5)
 2e0:	fb75                	bnez	a4,2d4 <strcpy+0x8>
    ;
  return os;
}
 2e2:	6422                	ld	s0,8(sp)
 2e4:	0141                	addi	sp,sp,16
 2e6:	8082                	ret

00000000000002e8 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 2e8:	1141                	addi	sp,sp,-16
 2ea:	e422                	sd	s0,8(sp)
 2ec:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 2ee:	00054783          	lbu	a5,0(a0)
 2f2:	cb91                	beqz	a5,306 <strcmp+0x1e>
 2f4:	0005c703          	lbu	a4,0(a1)
 2f8:	00f71763          	bne	a4,a5,306 <strcmp+0x1e>
    p++, q++;
 2fc:	0505                	addi	a0,a0,1
 2fe:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 300:	00054783          	lbu	a5,0(a0)
 304:	fbe5                	bnez	a5,2f4 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 306:	0005c503          	lbu	a0,0(a1)
}
 30a:	40a7853b          	subw	a0,a5,a0
 30e:	6422                	ld	s0,8(sp)
 310:	0141                	addi	sp,sp,16
 312:	8082                	ret

0000000000000314 <strlen>:

uint
strlen(const char *s)
{
 314:	1141                	addi	sp,sp,-16
 316:	e422                	sd	s0,8(sp)
 318:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 31a:	00054783          	lbu	a5,0(a0)
 31e:	cf91                	beqz	a5,33a <strlen+0x26>
 320:	0505                	addi	a0,a0,1
 322:	87aa                	mv	a5,a0
 324:	86be                	mv	a3,a5
 326:	0785                	addi	a5,a5,1
 328:	fff7c703          	lbu	a4,-1(a5)
 32c:	ff65                	bnez	a4,324 <strlen+0x10>
 32e:	40a6853b          	subw	a0,a3,a0
 332:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 334:	6422                	ld	s0,8(sp)
 336:	0141                	addi	sp,sp,16
 338:	8082                	ret
  for(n = 0; s[n]; n++)
 33a:	4501                	li	a0,0
 33c:	bfe5                	j	334 <strlen+0x20>

000000000000033e <memset>:

void*
memset(void *dst, int c, uint n)
{
 33e:	1141                	addi	sp,sp,-16
 340:	e422                	sd	s0,8(sp)
 342:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 344:	ca19                	beqz	a2,35a <memset+0x1c>
 346:	87aa                	mv	a5,a0
 348:	1602                	slli	a2,a2,0x20
 34a:	9201                	srli	a2,a2,0x20
 34c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 350:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 354:	0785                	addi	a5,a5,1
 356:	fee79de3          	bne	a5,a4,350 <memset+0x12>
  }
  return dst;
}
 35a:	6422                	ld	s0,8(sp)
 35c:	0141                	addi	sp,sp,16
 35e:	8082                	ret

0000000000000360 <strchr>:

char*
strchr(const char *s, char c)
{
 360:	1141                	addi	sp,sp,-16
 362:	e422                	sd	s0,8(sp)
 364:	0800                	addi	s0,sp,16
  for(; *s; s++)
 366:	00054783          	lbu	a5,0(a0)
 36a:	cb99                	beqz	a5,380 <strchr+0x20>
    if(*s == c)
 36c:	00f58763          	beq	a1,a5,37a <strchr+0x1a>
  for(; *s; s++)
 370:	0505                	addi	a0,a0,1
 372:	00054783          	lbu	a5,0(a0)
 376:	fbfd                	bnez	a5,36c <strchr+0xc>
      return (char*)s;
  return 0;
 378:	4501                	li	a0,0
}
 37a:	6422                	ld	s0,8(sp)
 37c:	0141                	addi	sp,sp,16
 37e:	8082                	ret
  return 0;
 380:	4501                	li	a0,0
 382:	bfe5                	j	37a <strchr+0x1a>

0000000000000384 <gets>:

char*
gets(char *buf, int max)
{
 384:	711d                	addi	sp,sp,-96
 386:	ec86                	sd	ra,88(sp)
 388:	e8a2                	sd	s0,80(sp)
 38a:	e4a6                	sd	s1,72(sp)
 38c:	e0ca                	sd	s2,64(sp)
 38e:	fc4e                	sd	s3,56(sp)
 390:	f852                	sd	s4,48(sp)
 392:	f456                	sd	s5,40(sp)
 394:	f05a                	sd	s6,32(sp)
 396:	ec5e                	sd	s7,24(sp)
 398:	1080                	addi	s0,sp,96
 39a:	8baa                	mv	s7,a0
 39c:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 39e:	892a                	mv	s2,a0
 3a0:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 3a2:	4aa9                	li	s5,10
 3a4:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 3a6:	89a6                	mv	s3,s1
 3a8:	2485                	addiw	s1,s1,1
 3aa:	0344d663          	bge	s1,s4,3d6 <gets+0x52>
    cc = read(0, &c, 1);
 3ae:	4605                	li	a2,1
 3b0:	faf40593          	addi	a1,s0,-81
 3b4:	4501                	li	a0,0
 3b6:	1b2000ef          	jal	568 <read>
    if(cc < 1)
 3ba:	00a05e63          	blez	a0,3d6 <gets+0x52>
    buf[i++] = c;
 3be:	faf44783          	lbu	a5,-81(s0)
 3c2:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 3c6:	01578763          	beq	a5,s5,3d4 <gets+0x50>
 3ca:	0905                	addi	s2,s2,1
 3cc:	fd679de3          	bne	a5,s6,3a6 <gets+0x22>
    buf[i++] = c;
 3d0:	89a6                	mv	s3,s1
 3d2:	a011                	j	3d6 <gets+0x52>
 3d4:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 3d6:	99de                	add	s3,s3,s7
 3d8:	00098023          	sb	zero,0(s3)
  return buf;
}
 3dc:	855e                	mv	a0,s7
 3de:	60e6                	ld	ra,88(sp)
 3e0:	6446                	ld	s0,80(sp)
 3e2:	64a6                	ld	s1,72(sp)
 3e4:	6906                	ld	s2,64(sp)
 3e6:	79e2                	ld	s3,56(sp)
 3e8:	7a42                	ld	s4,48(sp)
 3ea:	7aa2                	ld	s5,40(sp)
 3ec:	7b02                	ld	s6,32(sp)
 3ee:	6be2                	ld	s7,24(sp)
 3f0:	6125                	addi	sp,sp,96
 3f2:	8082                	ret

00000000000003f4 <stat>:

int
stat(const char *n, struct stat *st)
{
 3f4:	1101                	addi	sp,sp,-32
 3f6:	ec06                	sd	ra,24(sp)
 3f8:	e822                	sd	s0,16(sp)
 3fa:	e04a                	sd	s2,0(sp)
 3fc:	1000                	addi	s0,sp,32
 3fe:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 400:	4581                	li	a1,0
 402:	18e000ef          	jal	590 <open>
  if(fd < 0)
 406:	02054263          	bltz	a0,42a <stat+0x36>
 40a:	e426                	sd	s1,8(sp)
 40c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 40e:	85ca                	mv	a1,s2
 410:	198000ef          	jal	5a8 <fstat>
 414:	892a                	mv	s2,a0
  close(fd);
 416:	8526                	mv	a0,s1
 418:	160000ef          	jal	578 <close>
  return r;
 41c:	64a2                	ld	s1,8(sp)
}
 41e:	854a                	mv	a0,s2
 420:	60e2                	ld	ra,24(sp)
 422:	6442                	ld	s0,16(sp)
 424:	6902                	ld	s2,0(sp)
 426:	6105                	addi	sp,sp,32
 428:	8082                	ret
    return -1;
 42a:	597d                	li	s2,-1
 42c:	bfcd                	j	41e <stat+0x2a>

000000000000042e <atoi>:

int
atoi(const char *s)
{
 42e:	1141                	addi	sp,sp,-16
 430:	e422                	sd	s0,8(sp)
 432:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 434:	00054683          	lbu	a3,0(a0)
 438:	fd06879b          	addiw	a5,a3,-48
 43c:	0ff7f793          	zext.b	a5,a5
 440:	4625                	li	a2,9
 442:	02f66863          	bltu	a2,a5,472 <atoi+0x44>
 446:	872a                	mv	a4,a0
  n = 0;
 448:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 44a:	0705                	addi	a4,a4,1
 44c:	0025179b          	slliw	a5,a0,0x2
 450:	9fa9                	addw	a5,a5,a0
 452:	0017979b          	slliw	a5,a5,0x1
 456:	9fb5                	addw	a5,a5,a3
 458:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 45c:	00074683          	lbu	a3,0(a4)
 460:	fd06879b          	addiw	a5,a3,-48
 464:	0ff7f793          	zext.b	a5,a5
 468:	fef671e3          	bgeu	a2,a5,44a <atoi+0x1c>
  return n;
}
 46c:	6422                	ld	s0,8(sp)
 46e:	0141                	addi	sp,sp,16
 470:	8082                	ret
  n = 0;
 472:	4501                	li	a0,0
 474:	bfe5                	j	46c <atoi+0x3e>

0000000000000476 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 476:	1141                	addi	sp,sp,-16
 478:	e422                	sd	s0,8(sp)
 47a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 47c:	02b57463          	bgeu	a0,a1,4a4 <memmove+0x2e>
    while(n-- > 0)
 480:	00c05f63          	blez	a2,49e <memmove+0x28>
 484:	1602                	slli	a2,a2,0x20
 486:	9201                	srli	a2,a2,0x20
 488:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 48c:	872a                	mv	a4,a0
      *dst++ = *src++;
 48e:	0585                	addi	a1,a1,1
 490:	0705                	addi	a4,a4,1
 492:	fff5c683          	lbu	a3,-1(a1)
 496:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 49a:	fef71ae3          	bne	a4,a5,48e <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 49e:	6422                	ld	s0,8(sp)
 4a0:	0141                	addi	sp,sp,16
 4a2:	8082                	ret
    dst += n;
 4a4:	00c50733          	add	a4,a0,a2
    src += n;
 4a8:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 4aa:	fec05ae3          	blez	a2,49e <memmove+0x28>
 4ae:	fff6079b          	addiw	a5,a2,-1
 4b2:	1782                	slli	a5,a5,0x20
 4b4:	9381                	srli	a5,a5,0x20
 4b6:	fff7c793          	not	a5,a5
 4ba:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 4bc:	15fd                	addi	a1,a1,-1
 4be:	177d                	addi	a4,a4,-1
 4c0:	0005c683          	lbu	a3,0(a1)
 4c4:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 4c8:	fee79ae3          	bne	a5,a4,4bc <memmove+0x46>
 4cc:	bfc9                	j	49e <memmove+0x28>

00000000000004ce <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 4ce:	1141                	addi	sp,sp,-16
 4d0:	e422                	sd	s0,8(sp)
 4d2:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 4d4:	ca05                	beqz	a2,504 <memcmp+0x36>
 4d6:	fff6069b          	addiw	a3,a2,-1
 4da:	1682                	slli	a3,a3,0x20
 4dc:	9281                	srli	a3,a3,0x20
 4de:	0685                	addi	a3,a3,1
 4e0:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 4e2:	00054783          	lbu	a5,0(a0)
 4e6:	0005c703          	lbu	a4,0(a1)
 4ea:	00e79863          	bne	a5,a4,4fa <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 4ee:	0505                	addi	a0,a0,1
    p2++;
 4f0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 4f2:	fed518e3          	bne	a0,a3,4e2 <memcmp+0x14>
  }
  return 0;
 4f6:	4501                	li	a0,0
 4f8:	a019                	j	4fe <memcmp+0x30>
      return *p1 - *p2;
 4fa:	40e7853b          	subw	a0,a5,a4
}
 4fe:	6422                	ld	s0,8(sp)
 500:	0141                	addi	sp,sp,16
 502:	8082                	ret
  return 0;
 504:	4501                	li	a0,0
 506:	bfe5                	j	4fe <memcmp+0x30>

0000000000000508 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 508:	1141                	addi	sp,sp,-16
 50a:	e406                	sd	ra,8(sp)
 50c:	e022                	sd	s0,0(sp)
 50e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 510:	f67ff0ef          	jal	476 <memmove>
}
 514:	60a2                	ld	ra,8(sp)
 516:	6402                	ld	s0,0(sp)
 518:	0141                	addi	sp,sp,16
 51a:	8082                	ret

000000000000051c <sbrk>:

char *
sbrk(int n) {
 51c:	1141                	addi	sp,sp,-16
 51e:	e406                	sd	ra,8(sp)
 520:	e022                	sd	s0,0(sp)
 522:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 524:	4585                	li	a1,1
 526:	0b2000ef          	jal	5d8 <sys_sbrk>
}
 52a:	60a2                	ld	ra,8(sp)
 52c:	6402                	ld	s0,0(sp)
 52e:	0141                	addi	sp,sp,16
 530:	8082                	ret

0000000000000532 <sbrklazy>:

char *
sbrklazy(int n) {
 532:	1141                	addi	sp,sp,-16
 534:	e406                	sd	ra,8(sp)
 536:	e022                	sd	s0,0(sp)
 538:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 53a:	4589                	li	a1,2
 53c:	09c000ef          	jal	5d8 <sys_sbrk>
}
 540:	60a2                	ld	ra,8(sp)
 542:	6402                	ld	s0,0(sp)
 544:	0141                	addi	sp,sp,16
 546:	8082                	ret

0000000000000548 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 548:	4885                	li	a7,1
 ecall
 54a:	00000073          	ecall
 ret
 54e:	8082                	ret

0000000000000550 <exit>:
.global exit
exit:
 li a7, SYS_exit
 550:	4889                	li	a7,2
 ecall
 552:	00000073          	ecall
 ret
 556:	8082                	ret

0000000000000558 <wait>:
.global wait
wait:
 li a7, SYS_wait
 558:	488d                	li	a7,3
 ecall
 55a:	00000073          	ecall
 ret
 55e:	8082                	ret

0000000000000560 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 560:	4891                	li	a7,4
 ecall
 562:	00000073          	ecall
 ret
 566:	8082                	ret

0000000000000568 <read>:
.global read
read:
 li a7, SYS_read
 568:	4895                	li	a7,5
 ecall
 56a:	00000073          	ecall
 ret
 56e:	8082                	ret

0000000000000570 <write>:
.global write
write:
 li a7, SYS_write
 570:	48c1                	li	a7,16
 ecall
 572:	00000073          	ecall
 ret
 576:	8082                	ret

0000000000000578 <close>:
.global close
close:
 li a7, SYS_close
 578:	48d5                	li	a7,21
 ecall
 57a:	00000073          	ecall
 ret
 57e:	8082                	ret

0000000000000580 <kill>:
.global kill
kill:
 li a7, SYS_kill
 580:	4899                	li	a7,6
 ecall
 582:	00000073          	ecall
 ret
 586:	8082                	ret

0000000000000588 <exec>:
.global exec
exec:
 li a7, SYS_exec
 588:	489d                	li	a7,7
 ecall
 58a:	00000073          	ecall
 ret
 58e:	8082                	ret

0000000000000590 <open>:
.global open
open:
 li a7, SYS_open
 590:	48bd                	li	a7,15
 ecall
 592:	00000073          	ecall
 ret
 596:	8082                	ret

0000000000000598 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 598:	48c5                	li	a7,17
 ecall
 59a:	00000073          	ecall
 ret
 59e:	8082                	ret

00000000000005a0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 5a0:	48c9                	li	a7,18
 ecall
 5a2:	00000073          	ecall
 ret
 5a6:	8082                	ret

00000000000005a8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5a8:	48a1                	li	a7,8
 ecall
 5aa:	00000073          	ecall
 ret
 5ae:	8082                	ret

00000000000005b0 <link>:
.global link
link:
 li a7, SYS_link
 5b0:	48cd                	li	a7,19
 ecall
 5b2:	00000073          	ecall
 ret
 5b6:	8082                	ret

00000000000005b8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5b8:	48d1                	li	a7,20
 ecall
 5ba:	00000073          	ecall
 ret
 5be:	8082                	ret

00000000000005c0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5c0:	48a5                	li	a7,9
 ecall
 5c2:	00000073          	ecall
 ret
 5c6:	8082                	ret

00000000000005c8 <dup>:
.global dup
dup:
 li a7, SYS_dup
 5c8:	48a9                	li	a7,10
 ecall
 5ca:	00000073          	ecall
 ret
 5ce:	8082                	ret

00000000000005d0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5d0:	48ad                	li	a7,11
 ecall
 5d2:	00000073          	ecall
 ret
 5d6:	8082                	ret

00000000000005d8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 5d8:	48b1                	li	a7,12
 ecall
 5da:	00000073          	ecall
 ret
 5de:	8082                	ret

00000000000005e0 <pause>:
.global pause
pause:
 li a7, SYS_pause
 5e0:	48b5                	li	a7,13
 ecall
 5e2:	00000073          	ecall
 ret
 5e6:	8082                	ret

00000000000005e8 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 5e8:	48b9                	li	a7,14
 ecall
 5ea:	00000073          	ecall
 ret
 5ee:	8082                	ret

00000000000005f0 <memstat>:
.global memstat
memstat:
 li a7, SYS_memstat
 5f0:	48d9                	li	a7,22
 ecall
 5f2:	00000073          	ecall
 ret
 5f6:	8082                	ret

00000000000005f8 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 5f8:	1101                	addi	sp,sp,-32
 5fa:	ec06                	sd	ra,24(sp)
 5fc:	e822                	sd	s0,16(sp)
 5fe:	1000                	addi	s0,sp,32
 600:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 604:	4605                	li	a2,1
 606:	fef40593          	addi	a1,s0,-17
 60a:	f67ff0ef          	jal	570 <write>
}
 60e:	60e2                	ld	ra,24(sp)
 610:	6442                	ld	s0,16(sp)
 612:	6105                	addi	sp,sp,32
 614:	8082                	ret

0000000000000616 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 616:	715d                	addi	sp,sp,-80
 618:	e486                	sd	ra,72(sp)
 61a:	e0a2                	sd	s0,64(sp)
 61c:	f84a                	sd	s2,48(sp)
 61e:	0880                	addi	s0,sp,80
 620:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 622:	c299                	beqz	a3,628 <printint+0x12>
 624:	0805c363          	bltz	a1,6aa <printint+0x94>
  neg = 0;
 628:	4881                	li	a7,0
 62a:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 62e:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 630:	00001517          	auipc	a0,0x1
 634:	e7850513          	addi	a0,a0,-392 # 14a8 <digits>
 638:	883e                	mv	a6,a5
 63a:	2785                	addiw	a5,a5,1
 63c:	02c5f733          	remu	a4,a1,a2
 640:	972a                	add	a4,a4,a0
 642:	00074703          	lbu	a4,0(a4)
 646:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 64a:	872e                	mv	a4,a1
 64c:	02c5d5b3          	divu	a1,a1,a2
 650:	0685                	addi	a3,a3,1
 652:	fec773e3          	bgeu	a4,a2,638 <printint+0x22>
  if(neg)
 656:	00088b63          	beqz	a7,66c <printint+0x56>
    buf[i++] = '-';
 65a:	fd078793          	addi	a5,a5,-48
 65e:	97a2                	add	a5,a5,s0
 660:	02d00713          	li	a4,45
 664:	fee78423          	sb	a4,-24(a5)
 668:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 66c:	02f05a63          	blez	a5,6a0 <printint+0x8a>
 670:	fc26                	sd	s1,56(sp)
 672:	f44e                	sd	s3,40(sp)
 674:	fb840713          	addi	a4,s0,-72
 678:	00f704b3          	add	s1,a4,a5
 67c:	fff70993          	addi	s3,a4,-1
 680:	99be                	add	s3,s3,a5
 682:	37fd                	addiw	a5,a5,-1
 684:	1782                	slli	a5,a5,0x20
 686:	9381                	srli	a5,a5,0x20
 688:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 68c:	fff4c583          	lbu	a1,-1(s1)
 690:	854a                	mv	a0,s2
 692:	f67ff0ef          	jal	5f8 <putc>
  while(--i >= 0)
 696:	14fd                	addi	s1,s1,-1
 698:	ff349ae3          	bne	s1,s3,68c <printint+0x76>
 69c:	74e2                	ld	s1,56(sp)
 69e:	79a2                	ld	s3,40(sp)
}
 6a0:	60a6                	ld	ra,72(sp)
 6a2:	6406                	ld	s0,64(sp)
 6a4:	7942                	ld	s2,48(sp)
 6a6:	6161                	addi	sp,sp,80
 6a8:	8082                	ret
    x = -xx;
 6aa:	40b005b3          	neg	a1,a1
    neg = 1;
 6ae:	4885                	li	a7,1
    x = -xx;
 6b0:	bfad                	j	62a <printint+0x14>

00000000000006b2 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6b2:	711d                	addi	sp,sp,-96
 6b4:	ec86                	sd	ra,88(sp)
 6b6:	e8a2                	sd	s0,80(sp)
 6b8:	e0ca                	sd	s2,64(sp)
 6ba:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 6bc:	0005c903          	lbu	s2,0(a1)
 6c0:	28090663          	beqz	s2,94c <vprintf+0x29a>
 6c4:	e4a6                	sd	s1,72(sp)
 6c6:	fc4e                	sd	s3,56(sp)
 6c8:	f852                	sd	s4,48(sp)
 6ca:	f456                	sd	s5,40(sp)
 6cc:	f05a                	sd	s6,32(sp)
 6ce:	ec5e                	sd	s7,24(sp)
 6d0:	e862                	sd	s8,16(sp)
 6d2:	e466                	sd	s9,8(sp)
 6d4:	8b2a                	mv	s6,a0
 6d6:	8a2e                	mv	s4,a1
 6d8:	8bb2                	mv	s7,a2
  state = 0;
 6da:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 6dc:	4481                	li	s1,0
 6de:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 6e0:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 6e4:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 6e8:	06c00c93          	li	s9,108
 6ec:	a005                	j	70c <vprintf+0x5a>
        putc(fd, c0);
 6ee:	85ca                	mv	a1,s2
 6f0:	855a                	mv	a0,s6
 6f2:	f07ff0ef          	jal	5f8 <putc>
 6f6:	a019                	j	6fc <vprintf+0x4a>
    } else if(state == '%'){
 6f8:	03598263          	beq	s3,s5,71c <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 6fc:	2485                	addiw	s1,s1,1
 6fe:	8726                	mv	a4,s1
 700:	009a07b3          	add	a5,s4,s1
 704:	0007c903          	lbu	s2,0(a5)
 708:	22090a63          	beqz	s2,93c <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 70c:	0009079b          	sext.w	a5,s2
    if(state == 0){
 710:	fe0994e3          	bnez	s3,6f8 <vprintf+0x46>
      if(c0 == '%'){
 714:	fd579de3          	bne	a5,s5,6ee <vprintf+0x3c>
        state = '%';
 718:	89be                	mv	s3,a5
 71a:	b7cd                	j	6fc <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 71c:	00ea06b3          	add	a3,s4,a4
 720:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 724:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 726:	c681                	beqz	a3,72e <vprintf+0x7c>
 728:	9752                	add	a4,a4,s4
 72a:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 72e:	05878363          	beq	a5,s8,774 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 732:	05978d63          	beq	a5,s9,78c <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 736:	07500713          	li	a4,117
 73a:	0ee78763          	beq	a5,a4,828 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 73e:	07800713          	li	a4,120
 742:	12e78963          	beq	a5,a4,874 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 746:	07000713          	li	a4,112
 74a:	14e78e63          	beq	a5,a4,8a6 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 74e:	06300713          	li	a4,99
 752:	18e78e63          	beq	a5,a4,8ee <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 756:	07300713          	li	a4,115
 75a:	1ae78463          	beq	a5,a4,902 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 75e:	02500713          	li	a4,37
 762:	04e79563          	bne	a5,a4,7ac <vprintf+0xfa>
        putc(fd, '%');
 766:	02500593          	li	a1,37
 76a:	855a                	mv	a0,s6
 76c:	e8dff0ef          	jal	5f8 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 770:	4981                	li	s3,0
 772:	b769                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 774:	008b8913          	addi	s2,s7,8
 778:	4685                	li	a3,1
 77a:	4629                	li	a2,10
 77c:	000ba583          	lw	a1,0(s7)
 780:	855a                	mv	a0,s6
 782:	e95ff0ef          	jal	616 <printint>
 786:	8bca                	mv	s7,s2
      state = 0;
 788:	4981                	li	s3,0
 78a:	bf8d                	j	6fc <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 78c:	06400793          	li	a5,100
 790:	02f68963          	beq	a3,a5,7c2 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 794:	06c00793          	li	a5,108
 798:	04f68263          	beq	a3,a5,7dc <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 79c:	07500793          	li	a5,117
 7a0:	0af68063          	beq	a3,a5,840 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 7a4:	07800793          	li	a5,120
 7a8:	0ef68263          	beq	a3,a5,88c <vprintf+0x1da>
        putc(fd, '%');
 7ac:	02500593          	li	a1,37
 7b0:	855a                	mv	a0,s6
 7b2:	e47ff0ef          	jal	5f8 <putc>
        putc(fd, c0);
 7b6:	85ca                	mv	a1,s2
 7b8:	855a                	mv	a0,s6
 7ba:	e3fff0ef          	jal	5f8 <putc>
      state = 0;
 7be:	4981                	li	s3,0
 7c0:	bf35                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7c2:	008b8913          	addi	s2,s7,8
 7c6:	4685                	li	a3,1
 7c8:	4629                	li	a2,10
 7ca:	000bb583          	ld	a1,0(s7)
 7ce:	855a                	mv	a0,s6
 7d0:	e47ff0ef          	jal	616 <printint>
        i += 1;
 7d4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 7d6:	8bca                	mv	s7,s2
      state = 0;
 7d8:	4981                	li	s3,0
        i += 1;
 7da:	b70d                	j	6fc <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7dc:	06400793          	li	a5,100
 7e0:	02f60763          	beq	a2,a5,80e <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 7e4:	07500793          	li	a5,117
 7e8:	06f60963          	beq	a2,a5,85a <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 7ec:	07800793          	li	a5,120
 7f0:	faf61ee3          	bne	a2,a5,7ac <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7f4:	008b8913          	addi	s2,s7,8
 7f8:	4681                	li	a3,0
 7fa:	4641                	li	a2,16
 7fc:	000bb583          	ld	a1,0(s7)
 800:	855a                	mv	a0,s6
 802:	e15ff0ef          	jal	616 <printint>
        i += 2;
 806:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 808:	8bca                	mv	s7,s2
      state = 0;
 80a:	4981                	li	s3,0
        i += 2;
 80c:	bdc5                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 80e:	008b8913          	addi	s2,s7,8
 812:	4685                	li	a3,1
 814:	4629                	li	a2,10
 816:	000bb583          	ld	a1,0(s7)
 81a:	855a                	mv	a0,s6
 81c:	dfbff0ef          	jal	616 <printint>
        i += 2;
 820:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 822:	8bca                	mv	s7,s2
      state = 0;
 824:	4981                	li	s3,0
        i += 2;
 826:	bdd9                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 828:	008b8913          	addi	s2,s7,8
 82c:	4681                	li	a3,0
 82e:	4629                	li	a2,10
 830:	000be583          	lwu	a1,0(s7)
 834:	855a                	mv	a0,s6
 836:	de1ff0ef          	jal	616 <printint>
 83a:	8bca                	mv	s7,s2
      state = 0;
 83c:	4981                	li	s3,0
 83e:	bd7d                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 840:	008b8913          	addi	s2,s7,8
 844:	4681                	li	a3,0
 846:	4629                	li	a2,10
 848:	000bb583          	ld	a1,0(s7)
 84c:	855a                	mv	a0,s6
 84e:	dc9ff0ef          	jal	616 <printint>
        i += 1;
 852:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 854:	8bca                	mv	s7,s2
      state = 0;
 856:	4981                	li	s3,0
        i += 1;
 858:	b555                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 85a:	008b8913          	addi	s2,s7,8
 85e:	4681                	li	a3,0
 860:	4629                	li	a2,10
 862:	000bb583          	ld	a1,0(s7)
 866:	855a                	mv	a0,s6
 868:	dafff0ef          	jal	616 <printint>
        i += 2;
 86c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 86e:	8bca                	mv	s7,s2
      state = 0;
 870:	4981                	li	s3,0
        i += 2;
 872:	b569                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 874:	008b8913          	addi	s2,s7,8
 878:	4681                	li	a3,0
 87a:	4641                	li	a2,16
 87c:	000be583          	lwu	a1,0(s7)
 880:	855a                	mv	a0,s6
 882:	d95ff0ef          	jal	616 <printint>
 886:	8bca                	mv	s7,s2
      state = 0;
 888:	4981                	li	s3,0
 88a:	bd8d                	j	6fc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 88c:	008b8913          	addi	s2,s7,8
 890:	4681                	li	a3,0
 892:	4641                	li	a2,16
 894:	000bb583          	ld	a1,0(s7)
 898:	855a                	mv	a0,s6
 89a:	d7dff0ef          	jal	616 <printint>
        i += 1;
 89e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 8a0:	8bca                	mv	s7,s2
      state = 0;
 8a2:	4981                	li	s3,0
        i += 1;
 8a4:	bda1                	j	6fc <vprintf+0x4a>
 8a6:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 8a8:	008b8d13          	addi	s10,s7,8
 8ac:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 8b0:	03000593          	li	a1,48
 8b4:	855a                	mv	a0,s6
 8b6:	d43ff0ef          	jal	5f8 <putc>
  putc(fd, 'x');
 8ba:	07800593          	li	a1,120
 8be:	855a                	mv	a0,s6
 8c0:	d39ff0ef          	jal	5f8 <putc>
 8c4:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 8c6:	00001b97          	auipc	s7,0x1
 8ca:	be2b8b93          	addi	s7,s7,-1054 # 14a8 <digits>
 8ce:	03c9d793          	srli	a5,s3,0x3c
 8d2:	97de                	add	a5,a5,s7
 8d4:	0007c583          	lbu	a1,0(a5)
 8d8:	855a                	mv	a0,s6
 8da:	d1fff0ef          	jal	5f8 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 8de:	0992                	slli	s3,s3,0x4
 8e0:	397d                	addiw	s2,s2,-1
 8e2:	fe0916e3          	bnez	s2,8ce <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 8e6:	8bea                	mv	s7,s10
      state = 0;
 8e8:	4981                	li	s3,0
 8ea:	6d02                	ld	s10,0(sp)
 8ec:	bd01                	j	6fc <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 8ee:	008b8913          	addi	s2,s7,8
 8f2:	000bc583          	lbu	a1,0(s7)
 8f6:	855a                	mv	a0,s6
 8f8:	d01ff0ef          	jal	5f8 <putc>
 8fc:	8bca                	mv	s7,s2
      state = 0;
 8fe:	4981                	li	s3,0
 900:	bbf5                	j	6fc <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 902:	008b8993          	addi	s3,s7,8
 906:	000bb903          	ld	s2,0(s7)
 90a:	00090f63          	beqz	s2,928 <vprintf+0x276>
        for(; *s; s++)
 90e:	00094583          	lbu	a1,0(s2)
 912:	c195                	beqz	a1,936 <vprintf+0x284>
          putc(fd, *s);
 914:	855a                	mv	a0,s6
 916:	ce3ff0ef          	jal	5f8 <putc>
        for(; *s; s++)
 91a:	0905                	addi	s2,s2,1
 91c:	00094583          	lbu	a1,0(s2)
 920:	f9f5                	bnez	a1,914 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 922:	8bce                	mv	s7,s3
      state = 0;
 924:	4981                	li	s3,0
 926:	bbd9                	j	6fc <vprintf+0x4a>
          s = "(null)";
 928:	00001917          	auipc	s2,0x1
 92c:	b7890913          	addi	s2,s2,-1160 # 14a0 <malloc+0xa6c>
        for(; *s; s++)
 930:	02800593          	li	a1,40
 934:	b7c5                	j	914 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 936:	8bce                	mv	s7,s3
      state = 0;
 938:	4981                	li	s3,0
 93a:	b3c9                	j	6fc <vprintf+0x4a>
 93c:	64a6                	ld	s1,72(sp)
 93e:	79e2                	ld	s3,56(sp)
 940:	7a42                	ld	s4,48(sp)
 942:	7aa2                	ld	s5,40(sp)
 944:	7b02                	ld	s6,32(sp)
 946:	6be2                	ld	s7,24(sp)
 948:	6c42                	ld	s8,16(sp)
 94a:	6ca2                	ld	s9,8(sp)
    }
  }
}
 94c:	60e6                	ld	ra,88(sp)
 94e:	6446                	ld	s0,80(sp)
 950:	6906                	ld	s2,64(sp)
 952:	6125                	addi	sp,sp,96
 954:	8082                	ret

0000000000000956 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 956:	715d                	addi	sp,sp,-80
 958:	ec06                	sd	ra,24(sp)
 95a:	e822                	sd	s0,16(sp)
 95c:	1000                	addi	s0,sp,32
 95e:	e010                	sd	a2,0(s0)
 960:	e414                	sd	a3,8(s0)
 962:	e818                	sd	a4,16(s0)
 964:	ec1c                	sd	a5,24(s0)
 966:	03043023          	sd	a6,32(s0)
 96a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 96e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 972:	8622                	mv	a2,s0
 974:	d3fff0ef          	jal	6b2 <vprintf>
}
 978:	60e2                	ld	ra,24(sp)
 97a:	6442                	ld	s0,16(sp)
 97c:	6161                	addi	sp,sp,80
 97e:	8082                	ret

0000000000000980 <printf>:

void
printf(const char *fmt, ...)
{
 980:	711d                	addi	sp,sp,-96
 982:	ec06                	sd	ra,24(sp)
 984:	e822                	sd	s0,16(sp)
 986:	1000                	addi	s0,sp,32
 988:	e40c                	sd	a1,8(s0)
 98a:	e810                	sd	a2,16(s0)
 98c:	ec14                	sd	a3,24(s0)
 98e:	f018                	sd	a4,32(s0)
 990:	f41c                	sd	a5,40(s0)
 992:	03043823          	sd	a6,48(s0)
 996:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 99a:	00840613          	addi	a2,s0,8
 99e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9a2:	85aa                	mv	a1,a0
 9a4:	4505                	li	a0,1
 9a6:	d0dff0ef          	jal	6b2 <vprintf>
}
 9aa:	60e2                	ld	ra,24(sp)
 9ac:	6442                	ld	s0,16(sp)
 9ae:	6125                	addi	sp,sp,96
 9b0:	8082                	ret

00000000000009b2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9b2:	1141                	addi	sp,sp,-16
 9b4:	e422                	sd	s0,8(sp)
 9b6:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9b8:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9bc:	00001797          	auipc	a5,0x1
 9c0:	6447b783          	ld	a5,1604(a5) # 2000 <freep>
 9c4:	a02d                	j	9ee <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9c6:	4618                	lw	a4,8(a2)
 9c8:	9f2d                	addw	a4,a4,a1
 9ca:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9ce:	6398                	ld	a4,0(a5)
 9d0:	6310                	ld	a2,0(a4)
 9d2:	a83d                	j	a10 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 9d4:	ff852703          	lw	a4,-8(a0)
 9d8:	9f31                	addw	a4,a4,a2
 9da:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9dc:	ff053683          	ld	a3,-16(a0)
 9e0:	a091                	j	a24 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9e2:	6398                	ld	a4,0(a5)
 9e4:	00e7e463          	bltu	a5,a4,9ec <free+0x3a>
 9e8:	00e6ea63          	bltu	a3,a4,9fc <free+0x4a>
{
 9ec:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9ee:	fed7fae3          	bgeu	a5,a3,9e2 <free+0x30>
 9f2:	6398                	ld	a4,0(a5)
 9f4:	00e6e463          	bltu	a3,a4,9fc <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9f8:	fee7eae3          	bltu	a5,a4,9ec <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 9fc:	ff852583          	lw	a1,-8(a0)
 a00:	6390                	ld	a2,0(a5)
 a02:	02059813          	slli	a6,a1,0x20
 a06:	01c85713          	srli	a4,a6,0x1c
 a0a:	9736                	add	a4,a4,a3
 a0c:	fae60de3          	beq	a2,a4,9c6 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 a10:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 a14:	4790                	lw	a2,8(a5)
 a16:	02061593          	slli	a1,a2,0x20
 a1a:	01c5d713          	srli	a4,a1,0x1c
 a1e:	973e                	add	a4,a4,a5
 a20:	fae68ae3          	beq	a3,a4,9d4 <free+0x22>
    p->s.ptr = bp->s.ptr;
 a24:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a26:	00001717          	auipc	a4,0x1
 a2a:	5cf73d23          	sd	a5,1498(a4) # 2000 <freep>
}
 a2e:	6422                	ld	s0,8(sp)
 a30:	0141                	addi	sp,sp,16
 a32:	8082                	ret

0000000000000a34 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a34:	7139                	addi	sp,sp,-64
 a36:	fc06                	sd	ra,56(sp)
 a38:	f822                	sd	s0,48(sp)
 a3a:	f426                	sd	s1,40(sp)
 a3c:	ec4e                	sd	s3,24(sp)
 a3e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a40:	02051493          	slli	s1,a0,0x20
 a44:	9081                	srli	s1,s1,0x20
 a46:	04bd                	addi	s1,s1,15
 a48:	8091                	srli	s1,s1,0x4
 a4a:	0014899b          	addiw	s3,s1,1
 a4e:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 a50:	00001517          	auipc	a0,0x1
 a54:	5b053503          	ld	a0,1456(a0) # 2000 <freep>
 a58:	c915                	beqz	a0,a8c <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a5a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a5c:	4798                	lw	a4,8(a5)
 a5e:	08977a63          	bgeu	a4,s1,af2 <malloc+0xbe>
 a62:	f04a                	sd	s2,32(sp)
 a64:	e852                	sd	s4,16(sp)
 a66:	e456                	sd	s5,8(sp)
 a68:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 a6a:	8a4e                	mv	s4,s3
 a6c:	0009871b          	sext.w	a4,s3
 a70:	6685                	lui	a3,0x1
 a72:	00d77363          	bgeu	a4,a3,a78 <malloc+0x44>
 a76:	6a05                	lui	s4,0x1
 a78:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a7c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 a80:	00001917          	auipc	s2,0x1
 a84:	58090913          	addi	s2,s2,1408 # 2000 <freep>
  if(p == SBRK_ERROR)
 a88:	5afd                	li	s5,-1
 a8a:	a081                	j	aca <malloc+0x96>
 a8c:	f04a                	sd	s2,32(sp)
 a8e:	e852                	sd	s4,16(sp)
 a90:	e456                	sd	s5,8(sp)
 a92:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a94:	00001797          	auipc	a5,0x1
 a98:	57c78793          	addi	a5,a5,1404 # 2010 <base>
 a9c:	00001717          	auipc	a4,0x1
 aa0:	56f73223          	sd	a5,1380(a4) # 2000 <freep>
 aa4:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 aa6:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 aaa:	b7c1                	j	a6a <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 aac:	6398                	ld	a4,0(a5)
 aae:	e118                	sd	a4,0(a0)
 ab0:	a8a9                	j	b0a <malloc+0xd6>
  hp->s.size = nu;
 ab2:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 ab6:	0541                	addi	a0,a0,16
 ab8:	efbff0ef          	jal	9b2 <free>
  return freep;
 abc:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 ac0:	c12d                	beqz	a0,b22 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 ac2:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 ac4:	4798                	lw	a4,8(a5)
 ac6:	02977263          	bgeu	a4,s1,aea <malloc+0xb6>
    if(p == freep)
 aca:	00093703          	ld	a4,0(s2)
 ace:	853e                	mv	a0,a5
 ad0:	fef719e3          	bne	a4,a5,ac2 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 ad4:	8552                	mv	a0,s4
 ad6:	a47ff0ef          	jal	51c <sbrk>
  if(p == SBRK_ERROR)
 ada:	fd551ce3          	bne	a0,s5,ab2 <malloc+0x7e>
        return 0;
 ade:	4501                	li	a0,0
 ae0:	7902                	ld	s2,32(sp)
 ae2:	6a42                	ld	s4,16(sp)
 ae4:	6aa2                	ld	s5,8(sp)
 ae6:	6b02                	ld	s6,0(sp)
 ae8:	a03d                	j	b16 <malloc+0xe2>
 aea:	7902                	ld	s2,32(sp)
 aec:	6a42                	ld	s4,16(sp)
 aee:	6aa2                	ld	s5,8(sp)
 af0:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 af2:	fae48de3          	beq	s1,a4,aac <malloc+0x78>
        p->s.size -= nunits;
 af6:	4137073b          	subw	a4,a4,s3
 afa:	c798                	sw	a4,8(a5)
        p += p->s.size;
 afc:	02071693          	slli	a3,a4,0x20
 b00:	01c6d713          	srli	a4,a3,0x1c
 b04:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 b06:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 b0a:	00001717          	auipc	a4,0x1
 b0e:	4ea73b23          	sd	a0,1270(a4) # 2000 <freep>
      return (void*)(p + 1);
 b12:	01078513          	addi	a0,a5,16
  }
}
 b16:	70e2                	ld	ra,56(sp)
 b18:	7442                	ld	s0,48(sp)
 b1a:	74a2                	ld	s1,40(sp)
 b1c:	69e2                	ld	s3,24(sp)
 b1e:	6121                	addi	sp,sp,64
 b20:	8082                	ret
 b22:	7902                	ld	s2,32(sp)
 b24:	6a42                	ld	s4,16(sp)
 b26:	6aa2                	ld	s5,8(sp)
 b28:	6b02                	ld	s6,0(sp)
 b2a:	b7f5                	j	b16 <malloc+0xe2>
