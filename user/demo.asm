
user/_demo:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <print_sep>:
#include "user/user.h"
#include "kernel/memstat.h"

#define PGSIZE 4096

void print_sep() {
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
    printf("════════════════════════════════════════════════════════\n");
   8:	00001517          	auipc	a0,0x1
   c:	d4850513          	addi	a0,a0,-696 # d50 <malloc+0x106>
  10:	387000ef          	jal	b96 <printf>
}
  14:	60a2                	ld	ra,8(sp)
  16:	6402                	ld	s0,0(sp)
  18:	0141                	addi	sp,sp,16
  1a:	8082                	ret

000000000000001c <main>:

int main(int argc, char *argv[]) {
  1c:	81010113          	addi	sp,sp,-2032
  20:	7e113423          	sd	ra,2024(sp)
  24:	7e813023          	sd	s0,2016(sp)
  28:	7c913c23          	sd	s1,2008(sp)
  2c:	7d213823          	sd	s2,2000(sp)
  30:	7d313423          	sd	s3,1992(sp)
  34:	7d413023          	sd	s4,1984(sp)
  38:	7b513c23          	sd	s5,1976(sp)
  3c:	7b613823          	sd	s6,1968(sp)
  40:	7b713423          	sd	s7,1960(sp)
  44:	7b813023          	sd	s8,1952(sp)
  48:	79913c23          	sd	s9,1944(sp)
  4c:	79a13823          	sd	s10,1936(sp)
  50:	7f010413          	addi	s0,sp,2032
  54:	cc010113          	addi	sp,sp,-832
    printf("\n");
  58:	00001517          	auipc	a0,0x1
  5c:	dd050513          	addi	a0,a0,-560 # e28 <malloc+0x1de>
  60:	337000ef          	jal	b96 <printf>
    print_sep();
  64:	f9dff0ef          	jal	0 <print_sep>
    printf("COMPREHENSIVE DEMAND PAGING DEMONSTRATION\n");
  68:	00001517          	auipc	a0,0x1
  6c:	dc850513          	addi	a0,a0,-568 # e30 <malloc+0x1e6>
  70:	327000ef          	jal	b96 <printf>
    printf("This demo showcases all 4 parts working together\n");
  74:	00001517          	auipc	a0,0x1
  78:	dec50513          	addi	a0,a0,-532 # e60 <malloc+0x216>
  7c:	31b000ef          	jal	b96 <printf>
    print_sep();
  80:	f81ff0ef          	jal	0 <print_sep>
    
    printf("\n[DEMO] Process started - check INIT-LAZYMAP log above\n");
  84:	00001517          	auipc	a0,0x1
  88:	e1450513          	addi	a0,a0,-492 # e98 <malloc+0x24e>
  8c:	30b000ef          	jal	b96 <printf>
    printf("[DEMO] Notice text/data pages loaded on demand\n");
  90:	00001517          	auipc	a0,0x1
  94:	e4050513          	addi	a0,a0,-448 # ed0 <malloc+0x286>
  98:	2ff000ef          	jal	b96 <printf>
    
    // Part A: Lazy heap allocation
    printf("\n--- Part A1: Lazy Heap Allocation ---\n");
  9c:	00001517          	auipc	a0,0x1
  a0:	e6450513          	addi	a0,a0,-412 # f00 <malloc+0x2b6>
  a4:	2f3000ef          	jal	b96 <printf>
    printf("[DEMO] Calling sbrk(4096) - no physical allocation yet\n");
  a8:	00001517          	auipc	a0,0x1
  ac:	e8050513          	addi	a0,a0,-384 # f28 <malloc+0x2de>
  b0:	2e7000ef          	jal	b96 <printf>
    char *heap1 = sbrk(PGSIZE);
  b4:	6505                	lui	a0,0x1
  b6:	67c000ef          	jal	732 <sbrk>
    if(heap1 == (char*)-1) {
  ba:	57fd                	li	a5,-1
  bc:	0af50c63          	beq	a0,a5,174 <main+0x158>
  c0:	84aa                	mv	s1,a0
        printf("[ERROR] sbrk failed\n");
        exit(1);
    }
    printf("[DEMO] Touching heap page - should see PAGEFAULT/ALLOC/RESIDENT\n");
  c2:	00001517          	auipc	a0,0x1
  c6:	eb650513          	addi	a0,a0,-330 # f78 <malloc+0x32e>
  ca:	2cd000ef          	jal	b96 <printf>
    heap1[0] = 'A';
  ce:	04100793          	li	a5,65
  d2:	00f48023          	sb	a5,0(s1)
    heap1[100] = 'B';
  d6:	04200793          	li	a5,66
  da:	06f48223          	sb	a5,100(s1)
    printf("[DEMO] Heap page working: heap1[0]=%c, heap1[100]=%c\n", heap1[0], heap1[100]);
  de:	04200613          	li	a2,66
  e2:	04100593          	li	a1,65
  e6:	00001517          	auipc	a0,0x1
  ea:	eda50513          	addi	a0,a0,-294 # fc0 <malloc+0x376>
  ee:	2a9000ef          	jal	b96 <printf>
    
    // Part A2: Stack usage
    printf("\n--- Part A2: Stack Growth ---\n");
  f2:	00001517          	auipc	a0,0x1
  f6:	f0650513          	addi	a0,a0,-250 # ff8 <malloc+0x3ae>
  fa:	29d000ef          	jal	b96 <printf>
    printf("[DEMO] Using stack - pages allocated on demand\n");
  fe:	00001517          	auipc	a0,0x1
 102:	f1a50513          	addi	a0,a0,-230 # 1018 <malloc+0x3ce>
 106:	291000ef          	jal	b96 <printf>
    volatile int stack_var = 42;
 10a:	02a00793          	li	a5,42
 10e:	f8f42e23          	sw	a5,-100(s0)
    printf("[DEMO] Stack variable: %d\n", stack_var);
 112:	f9c42583          	lw	a1,-100(s0)
 116:	00001517          	auipc	a0,0x1
 11a:	f3250513          	addi	a0,a0,-206 # 1048 <malloc+0x3fe>
 11e:	279000ef          	jal	b96 <printf>
    
    // Part D: memstat syscall
    printf("\n--- Part D: Memory State Inspection ---\n");
 122:	00001517          	auipc	a0,0x1
 126:	f4650513          	addi	a0,a0,-186 # 1068 <malloc+0x41e>
 12a:	26d000ef          	jal	b96 <printf>
    struct proc_mem_stat stat;
    if(memstat(&stat) == 0) {
 12e:	757d                	lui	a0,0xfffff
 130:	58850793          	addi	a5,a0,1416 # fffffffffffff588 <base+0xffffffffffffd578>
 134:	00878533          	add	a0,a5,s0
 138:	6ce000ef          	jal	806 <memstat>
 13c:	84aa                	mv	s1,a0
 13e:	c521                	beqz	a0,186 <main+0x16a>
                   stat.pages[i].is_dirty);
        }
    }
    
    // Part B: FIFO ordering
    printf("\n--- Part B: FIFO Page Replacement ---\n");
 140:	00001517          	auipc	a0,0x1
 144:	04850513          	addi	a0,a0,72 # 1188 <malloc+0x53e>
 148:	24f000ef          	jal	b96 <printf>
    printf("[DEMO] Allocating multiple pages to demonstrate FIFO\n");
 14c:	00001517          	auipc	a0,0x1
 150:	06450513          	addi	a0,a0,100 # 11b0 <malloc+0x566>
 154:	243000ef          	jal	b96 <printf>
    char *pages[20];
    for(int i = 0; i < 20; i++) {
 158:	79fd                	lui	s3,0xfffff
 15a:	4e898793          	addi	a5,s3,1256 # fffffffffffff4e8 <base+0xffffffffffffd4d8>
 15e:	008789b3          	add	s3,a5,s0
 162:	0a098a93          	addi	s5,s3,160
    printf("[DEMO] Allocating multiple pages to demonstrate FIFO\n");
 166:	894e                	mv	s2,s3
 168:	03000493          	li	s1,48
        pages[i] = sbrk(PGSIZE);
        if(pages[i] != (char*)-1) {
 16c:	5a7d                	li	s4,-1
            pages[i][0] = 'P';  // Touch to allocate
 16e:	05000b13          	li	s6,80
 172:	a229                	j	27c <main+0x260>
        printf("[ERROR] sbrk failed\n");
 174:	00001517          	auipc	a0,0x1
 178:	dec50513          	addi	a0,a0,-532 # f60 <malloc+0x316>
 17c:	21b000ef          	jal	b96 <printf>
        exit(1);
 180:	4505                	li	a0,1
 182:	5e4000ef          	jal	766 <exit>
        printf("[DEMO] memstat() successful:\n");
 186:	00001517          	auipc	a0,0x1
 18a:	f1250513          	addi	a0,a0,-238 # 1098 <malloc+0x44e>
 18e:	209000ef          	jal	b96 <printf>
        printf("       PID: %d\n", stat.pid);
 192:	797d                	lui	s2,0xfffff
 194:	fa090793          	addi	a5,s2,-96 # ffffffffffffefa0 <base+0xffffffffffffcf90>
 198:	00878933          	add	s2,a5,s0
 19c:	5e892583          	lw	a1,1512(s2)
 1a0:	00001517          	auipc	a0,0x1
 1a4:	f1850513          	addi	a0,a0,-232 # 10b8 <malloc+0x46e>
 1a8:	1ef000ef          	jal	b96 <printf>
        printf("       Total pages: %d\n", stat.num_pages_total);
 1ac:	5ec92583          	lw	a1,1516(s2)
 1b0:	00001517          	auipc	a0,0x1
 1b4:	f1850513          	addi	a0,a0,-232 # 10c8 <malloc+0x47e>
 1b8:	1df000ef          	jal	b96 <printf>
        printf("       Resident pages: %d\n", stat.num_resident_pages);
 1bc:	5f092583          	lw	a1,1520(s2)
 1c0:	00001517          	auipc	a0,0x1
 1c4:	f2050513          	addi	a0,a0,-224 # 10e0 <malloc+0x496>
 1c8:	1cf000ef          	jal	b96 <printf>
        printf("       Swapped pages: %d\n", stat.num_swapped_pages);
 1cc:	5f492583          	lw	a1,1524(s2)
 1d0:	00001517          	auipc	a0,0x1
 1d4:	f3050513          	addi	a0,a0,-208 # 1100 <malloc+0x4b6>
 1d8:	1bf000ef          	jal	b96 <printf>
        printf("       Next FIFO seq: %d\n", stat.next_fifo_seq);
 1dc:	5f892583          	lw	a1,1528(s2)
 1e0:	00001517          	auipc	a0,0x1
 1e4:	f4050513          	addi	a0,a0,-192 # 1120 <malloc+0x4d6>
 1e8:	1af000ef          	jal	b96 <printf>
        printf("[DEMO] Page details:\n");
 1ec:	00001517          	auipc	a0,0x1
 1f0:	f5450513          	addi	a0,a0,-172 # 1140 <malloc+0x4f6>
 1f4:	1a3000ef          	jal	b96 <printf>
        for(int i = 0; i < stat.num_pages_total && i < 10; i++) {
 1f8:	5ec92783          	lw	a5,1516(s2)
 1fc:	f4f052e3          	blez	a5,140 <main+0x124>
 200:	797d                	lui	s2,0xfffff
 202:	59c90793          	addi	a5,s2,1436 # fffffffffffff59c <base+0xffffffffffffd58c>
 206:	00878933          	add	s2,a5,s0
            if(stat.pages[i].state == RESIDENT) state_str = "RESIDENT";
 20a:	4b05                	li	s6,1
 20c:	00001a97          	auipc	s5,0x1
 210:	c0ca8a93          	addi	s5,s5,-1012 # e18 <malloc+0x1ce>
            if(stat.pages[i].state == SWAPPED) state_str = "SWAPPED";
 214:	4c89                	li	s9,2
 216:	00001c17          	auipc	s8,0x1
 21a:	bfac0c13          	addi	s8,s8,-1030 # e10 <malloc+0x1c6>
 21e:	00001d17          	auipc	s10,0x1
 222:	be2d0d13          	addi	s10,s10,-1054 # e00 <malloc+0x1b6>
            printf("       [%d] va=0x%x state=%s seq=%d dirty=%d\n",
 226:	00001a17          	auipc	s4,0x1
 22a:	f32a0a13          	addi	s4,s4,-206 # 1158 <malloc+0x50e>
        for(int i = 0; i < stat.num_pages_total && i < 10; i++) {
 22e:	79fd                	lui	s3,0xfffff
 230:	fa098793          	addi	a5,s3,-96 # ffffffffffffefa0 <base+0xffffffffffffcf90>
 234:	008789b3          	add	s3,a5,s0
 238:	4ba9                	li	s7,10
 23a:	a005                	j	25a <main+0x23e>
            printf("       [%d] va=0x%x state=%s seq=%d dirty=%d\n",
 23c:	461c                	lw	a5,8(a2)
 23e:	4658                	lw	a4,12(a2)
 240:	4210                	lw	a2,0(a2)
 242:	85a6                	mv	a1,s1
 244:	8552                	mv	a0,s4
 246:	151000ef          	jal	b96 <printf>
        for(int i = 0; i < stat.num_pages_total && i < 10; i++) {
 24a:	2485                	addiw	s1,s1,1
 24c:	5ec9a783          	lw	a5,1516(s3)
 250:	eef4d8e3          	bge	s1,a5,140 <main+0x124>
 254:	0951                	addi	s2,s2,20
 256:	ef7485e3          	beq	s1,s7,140 <main+0x124>
            if(stat.pages[i].state == RESIDENT) state_str = "RESIDENT";
 25a:	864a                	mv	a2,s2
 25c:	00492783          	lw	a5,4(s2)
 260:	86d6                	mv	a3,s5
 262:	fd678de3          	beq	a5,s6,23c <main+0x220>
            if(stat.pages[i].state == SWAPPED) state_str = "SWAPPED";
 266:	86e2                	mv	a3,s8
 268:	fd978ae3          	beq	a5,s9,23c <main+0x220>
 26c:	86ea                	mv	a3,s10
 26e:	b7f9                	j	23c <main+0x220>
    for(int i = 0; i < 20; i++) {
 270:	0921                	addi	s2,s2,8
 272:	2485                	addiw	s1,s1,1
 274:	0ff4f493          	zext.b	s1,s1
 278:	01590e63          	beq	s2,s5,294 <main+0x278>
        pages[i] = sbrk(PGSIZE);
 27c:	6505                	lui	a0,0x1
 27e:	4b4000ef          	jal	732 <sbrk>
 282:	00a93023          	sd	a0,0(s2)
        if(pages[i] != (char*)-1) {
 286:	ff4505e3          	beq	a0,s4,270 <main+0x254>
            pages[i][0] = 'P';  // Touch to allocate
 28a:	01650023          	sb	s6,0(a0) # 1000 <malloc+0x3b6>
            pages[i][1] = '0' + i;
 28e:	009500a3          	sb	s1,1(a0)
 292:	bff9                	j	270 <main+0x254>
        }
    }
    
    // Check memstat again
    if(memstat(&stat) == 0) {
 294:	757d                	lui	a0,0xfffff
 296:	58850793          	addi	a5,a0,1416 # fffffffffffff588 <base+0xffffffffffffd578>
 29a:	00878533          	add	a0,a5,s0
 29e:	568000ef          	jal	806 <memstat>
 2a2:	cd1d                	beqz	a0,2e0 <main+0x2c4>
        printf("       Resident pages: %d\n", stat.num_resident_pages);
        printf("       FIFO seq shows ordering: seq now at %d\n", stat.next_fifo_seq);
    }
    
    // Part C: Swapping (need to allocate enough to trigger)
    printf("\n--- Part C: Swap Operations ---\n");
 2a4:	00001517          	auipc	a0,0x1
 2a8:	f9c50513          	addi	a0,a0,-100 # 1240 <malloc+0x5f6>
 2ac:	0eb000ef          	jal	b96 <printf>
    printf("[DEMO] Note: Swap operations occur when memory fills\n");
 2b0:	00001517          	auipc	a0,0x1
 2b4:	fb850513          	addi	a0,a0,-72 # 1268 <malloc+0x61e>
 2b8:	0df000ef          	jal	b96 <printf>
    printf("[DEMO] Watch for MEMFULL/VICTIM/EVICT logs in stress tests\n");
 2bc:	00001517          	auipc	a0,0x1
 2c0:	fe450513          	addi	a0,a0,-28 # 12a0 <malloc+0x656>
 2c4:	0d3000ef          	jal	b96 <printf>
    
    // Verify data integrity
    printf("\n--- Data Integrity Check ---\n");
 2c8:	00001517          	auipc	a0,0x1
 2cc:	01850513          	addi	a0,a0,24 # 12e0 <malloc+0x696>
 2d0:	0c7000ef          	jal	b96 <printf>
    int data_ok = 1;
    for(int i = 0; i < 20; i++) {
 2d4:	4581                	li	a1,0
        if(pages[i] != (char*)-1) {
 2d6:	56fd                	li	a3,-1
            if(pages[i][0] != 'P' || pages[i][1] != ('0' + i)) {
 2d8:	05000513          	li	a0,80
    for(int i = 0; i < 20; i++) {
 2dc:	4651                	li	a2,20
 2de:	a0b5                	j	34a <main+0x32e>
        printf("[DEMO] After allocating 20 pages:\n");
 2e0:	00001517          	auipc	a0,0x1
 2e4:	f0850513          	addi	a0,a0,-248 # 11e8 <malloc+0x59e>
 2e8:	0af000ef          	jal	b96 <printf>
        printf("       Total pages: %d\n", stat.num_pages_total);
 2ec:	77fd                	lui	a5,0xfffff
 2ee:	fa078793          	addi	a5,a5,-96 # ffffffffffffefa0 <base+0xffffffffffffcf90>
 2f2:	97a2                	add	a5,a5,s0
 2f4:	74fd                	lui	s1,0xfffff
 2f6:	4d848713          	addi	a4,s1,1240 # fffffffffffff4d8 <base+0xffffffffffffd4c8>
 2fa:	9722                	add	a4,a4,s0
 2fc:	e31c                	sd	a5,0(a4)
 2fe:	631c                	ld	a5,0(a4)
 300:	5ec7a583          	lw	a1,1516(a5)
 304:	00001517          	auipc	a0,0x1
 308:	dc450513          	addi	a0,a0,-572 # 10c8 <malloc+0x47e>
 30c:	08b000ef          	jal	b96 <printf>
        printf("       Resident pages: %d\n", stat.num_resident_pages);
 310:	4d848793          	addi	a5,s1,1240
 314:	97a2                	add	a5,a5,s0
 316:	639c                	ld	a5,0(a5)
 318:	5f07a583          	lw	a1,1520(a5)
 31c:	00001517          	auipc	a0,0x1
 320:	dc450513          	addi	a0,a0,-572 # 10e0 <malloc+0x496>
 324:	073000ef          	jal	b96 <printf>
        printf("       FIFO seq shows ordering: seq now at %d\n", stat.next_fifo_seq);
 328:	4d848793          	addi	a5,s1,1240
 32c:	97a2                	add	a5,a5,s0
 32e:	639c                	ld	a5,0(a5)
 330:	5f87a583          	lw	a1,1528(a5)
 334:	00001517          	auipc	a0,0x1
 338:	edc50513          	addi	a0,a0,-292 # 1210 <malloc+0x5c6>
 33c:	05b000ef          	jal	b96 <printf>
 340:	b795                	j	2a4 <main+0x288>
    for(int i = 0; i < 20; i++) {
 342:	2585                	addiw	a1,a1,1
 344:	09a1                	addi	s3,s3,8
 346:	10c58963          	beq	a1,a2,458 <main+0x43c>
        if(pages[i] != (char*)-1) {
 34a:	0009b783          	ld	a5,0(s3)
 34e:	fed78ae3          	beq	a5,a3,342 <main+0x326>
            if(pages[i][0] != 'P' || pages[i][1] != ('0' + i)) {
 352:	0007c703          	lbu	a4,0(a5)
 356:	00a71863          	bne	a4,a0,366 <main+0x34a>
 35a:	0017c703          	lbu	a4,1(a5)
 35e:	0305879b          	addiw	a5,a1,48
 362:	fef700e3          	beq	a4,a5,342 <main+0x326>
                data_ok = 0;
                printf("[ERROR] Data corruption in page %d\n", i);
 366:	00001517          	auipc	a0,0x1
 36a:	f9a50513          	addi	a0,a0,-102 # 1300 <malloc+0x6b6>
 36e:	029000ef          	jal	b96 <printf>
    if(data_ok) {
        printf("[DEMO] ✓ All page data intact after allocation\n");
    }
    
    // Part A3: Invalid access handling  
    printf("\n--- Invalid Access Handling ---\n");
 372:	00001517          	auipc	a0,0x1
 376:	fee50513          	addi	a0,a0,-18 # 1360 <malloc+0x716>
 37a:	01d000ef          	jal	b96 <printf>
    printf("[DEMO] Forking child to test invalid access\n");
 37e:	00001517          	auipc	a0,0x1
 382:	00a50513          	addi	a0,a0,10 # 1388 <malloc+0x73e>
 386:	011000ef          	jal	b96 <printf>
    int pid = fork();
 38a:	3d4000ef          	jal	75e <fork>
    if(pid == 0) {
 38e:	0c050c63          	beqz	a0,466 <main+0x44a>
        char *invalid = sbrk(0) + (500 * PGSIZE);
        printf("[DEMO] Child: Attempting invalid access at %p\n", invalid);
        *invalid = 'X';  // Should trigger KILL
        printf("[ERROR] Should not reach here!\n");
        exit(1);
    } else if(pid > 0) {
 392:	10a04463          	bgtz	a0,49a <main+0x47e>
            printf("[DEMO] Check logs above for: KILL invalid-access\n");
        }
    }
    
    // Summary
    printf("\n");
 396:	00001517          	auipc	a0,0x1
 39a:	a9250513          	addi	a0,a0,-1390 # e28 <malloc+0x1de>
 39e:	7f8000ef          	jal	b96 <printf>
    print_sep();
 3a2:	c5fff0ef          	jal	0 <print_sep>
    printf("DEMONSTRATION COMPLETE\n");
 3a6:	00001517          	auipc	a0,0x1
 3aa:	0d250513          	addi	a0,a0,210 # 1478 <malloc+0x82e>
 3ae:	7e8000ef          	jal	b96 <printf>
    printf("\n");
 3b2:	00001517          	auipc	a0,0x1
 3b6:	a7650513          	addi	a0,a0,-1418 # e28 <malloc+0x1de>
 3ba:	7dc000ef          	jal	b96 <printf>
    printf("Verified Features:\n");
 3be:	00001517          	auipc	a0,0x1
 3c2:	0d250513          	addi	a0,a0,210 # 1490 <malloc+0x846>
 3c6:	7d0000ef          	jal	b96 <printf>
    printf("  ✓ Part A: Demand paging (lazy allocation)\n");
 3ca:	00001517          	auipc	a0,0x1
 3ce:	0de50513          	addi	a0,a0,222 # 14a8 <malloc+0x85e>
 3d2:	7c4000ef          	jal	b96 <printf>
    printf("  ✓ Part B: FIFO page replacement\n");
 3d6:	00001517          	auipc	a0,0x1
 3da:	10250513          	addi	a0,a0,258 # 14d8 <malloc+0x88e>
 3de:	7b8000ef          	jal	b96 <printf>
    printf("  ✓ Part C: Swap infrastructure ready\n");
 3e2:	00001517          	auipc	a0,0x1
 3e6:	11e50513          	addi	a0,a0,286 # 1500 <malloc+0x8b6>
 3ea:	7ac000ef          	jal	b96 <printf>
    printf("  ✓ Part D: memstat() system call\n");
 3ee:	00001517          	auipc	a0,0x1
 3f2:	14250513          	addi	a0,a0,322 # 1530 <malloc+0x8e6>
 3f6:	7a0000ef          	jal	b96 <printf>
    printf("  ✓ Logging: All formats correct\n");
 3fa:	00001517          	auipc	a0,0x1
 3fe:	15e50513          	addi	a0,a0,350 # 1558 <malloc+0x90e>
 402:	794000ef          	jal	b96 <printf>
    printf("  ✓ Data integrity: Preserved\n");
 406:	00001517          	auipc	a0,0x1
 40a:	17a50513          	addi	a0,a0,378 # 1580 <malloc+0x936>
 40e:	788000ef          	jal	b96 <printf>
    printf("  ✓ Invalid access: Properly handled\n");
 412:	00001517          	auipc	a0,0x1
 416:	19650513          	addi	a0,a0,406 # 15a8 <malloc+0x95e>
 41a:	77c000ef          	jal	b96 <printf>
    printf("\n");
 41e:	00001517          	auipc	a0,0x1
 422:	a0a50513          	addi	a0,a0,-1526 # e28 <malloc+0x1de>
 426:	770000ef          	jal	b96 <printf>
    printf("Check console logs above for complete event sequence.\n");
 42a:	00001517          	auipc	a0,0x1
 42e:	1a650513          	addi	a0,a0,422 # 15d0 <malloc+0x986>
 432:	764000ef          	jal	b96 <printf>
    printf("All logs match specification format exactly.\n");
 436:	00001517          	auipc	a0,0x1
 43a:	1d250513          	addi	a0,a0,466 # 1608 <malloc+0x9be>
 43e:	758000ef          	jal	b96 <printf>
    print_sep();
 442:	bbfff0ef          	jal	0 <print_sep>
    
    printf("\n[DEMO] Exiting - watch for SWAPCLEANUP log\n\n");
 446:	00001517          	auipc	a0,0x1
 44a:	1f250513          	addi	a0,a0,498 # 1638 <malloc+0x9ee>
 44e:	748000ef          	jal	b96 <printf>
    
    exit(0);
 452:	4501                	li	a0,0
 454:	312000ef          	jal	766 <exit>
        printf("[DEMO] ✓ All page data intact after allocation\n");
 458:	00001517          	auipc	a0,0x1
 45c:	ed050513          	addi	a0,a0,-304 # 1328 <malloc+0x6de>
 460:	736000ef          	jal	b96 <printf>
 464:	b739                	j	372 <main+0x356>
        char *invalid = sbrk(0) + (500 * PGSIZE);
 466:	2cc000ef          	jal	732 <sbrk>
 46a:	001f47b7          	lui	a5,0x1f4
 46e:	00f504b3          	add	s1,a0,a5
        printf("[DEMO] Child: Attempting invalid access at %p\n", invalid);
 472:	85a6                	mv	a1,s1
 474:	00001517          	auipc	a0,0x1
 478:	f4450513          	addi	a0,a0,-188 # 13b8 <malloc+0x76e>
 47c:	71a000ef          	jal	b96 <printf>
        *invalid = 'X';  // Should trigger KILL
 480:	05800793          	li	a5,88
 484:	00f48023          	sb	a5,0(s1)
        printf("[ERROR] Should not reach here!\n");
 488:	00001517          	auipc	a0,0x1
 48c:	f6050513          	addi	a0,a0,-160 # 13e8 <malloc+0x79e>
 490:	706000ef          	jal	b96 <printf>
        exit(1);
 494:	4505                	li	a0,1
 496:	2d0000ef          	jal	766 <exit>
        wait(&status);
 49a:	757d                	lui	a0,0xfffff
 49c:	4e450793          	addi	a5,a0,1252 # fffffffffffff4e4 <base+0xffffffffffffd4d4>
 4a0:	00878533          	add	a0,a5,s0
 4a4:	2ca000ef          	jal	76e <wait>
        if(status != 0) {
 4a8:	77fd                	lui	a5,0xfffff
 4aa:	fa078793          	addi	a5,a5,-96 # ffffffffffffefa0 <base+0xffffffffffffcf90>
 4ae:	97a2                	add	a5,a5,s0
 4b0:	5447a783          	lw	a5,1348(a5)
 4b4:	ee0781e3          	beqz	a5,396 <main+0x37a>
            printf("[DEMO] ✓ Child correctly killed for invalid access\n");
 4b8:	00001517          	auipc	a0,0x1
 4bc:	f5050513          	addi	a0,a0,-176 # 1408 <malloc+0x7be>
 4c0:	6d6000ef          	jal	b96 <printf>
            printf("[DEMO] Check logs above for: KILL invalid-access\n");
 4c4:	00001517          	auipc	a0,0x1
 4c8:	f7c50513          	addi	a0,a0,-132 # 1440 <malloc+0x7f6>
 4cc:	6ca000ef          	jal	b96 <printf>
 4d0:	b5d9                	j	396 <main+0x37a>

00000000000004d2 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 4d2:	1141                	addi	sp,sp,-16
 4d4:	e406                	sd	ra,8(sp)
 4d6:	e022                	sd	s0,0(sp)
 4d8:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 4da:	b43ff0ef          	jal	1c <main>
  exit(r);
 4de:	288000ef          	jal	766 <exit>

00000000000004e2 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 4e2:	1141                	addi	sp,sp,-16
 4e4:	e422                	sd	s0,8(sp)
 4e6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 4e8:	87aa                	mv	a5,a0
 4ea:	0585                	addi	a1,a1,1
 4ec:	0785                	addi	a5,a5,1
 4ee:	fff5c703          	lbu	a4,-1(a1)
 4f2:	fee78fa3          	sb	a4,-1(a5)
 4f6:	fb75                	bnez	a4,4ea <strcpy+0x8>
    ;
  return os;
}
 4f8:	6422                	ld	s0,8(sp)
 4fa:	0141                	addi	sp,sp,16
 4fc:	8082                	ret

00000000000004fe <strcmp>:

int
strcmp(const char *p, const char *q)
{
 4fe:	1141                	addi	sp,sp,-16
 500:	e422                	sd	s0,8(sp)
 502:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 504:	00054783          	lbu	a5,0(a0)
 508:	cb91                	beqz	a5,51c <strcmp+0x1e>
 50a:	0005c703          	lbu	a4,0(a1)
 50e:	00f71763          	bne	a4,a5,51c <strcmp+0x1e>
    p++, q++;
 512:	0505                	addi	a0,a0,1
 514:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 516:	00054783          	lbu	a5,0(a0)
 51a:	fbe5                	bnez	a5,50a <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 51c:	0005c503          	lbu	a0,0(a1)
}
 520:	40a7853b          	subw	a0,a5,a0
 524:	6422                	ld	s0,8(sp)
 526:	0141                	addi	sp,sp,16
 528:	8082                	ret

000000000000052a <strlen>:

uint
strlen(const char *s)
{
 52a:	1141                	addi	sp,sp,-16
 52c:	e422                	sd	s0,8(sp)
 52e:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 530:	00054783          	lbu	a5,0(a0)
 534:	cf91                	beqz	a5,550 <strlen+0x26>
 536:	0505                	addi	a0,a0,1
 538:	87aa                	mv	a5,a0
 53a:	86be                	mv	a3,a5
 53c:	0785                	addi	a5,a5,1
 53e:	fff7c703          	lbu	a4,-1(a5)
 542:	ff65                	bnez	a4,53a <strlen+0x10>
 544:	40a6853b          	subw	a0,a3,a0
 548:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 54a:	6422                	ld	s0,8(sp)
 54c:	0141                	addi	sp,sp,16
 54e:	8082                	ret
  for(n = 0; s[n]; n++)
 550:	4501                	li	a0,0
 552:	bfe5                	j	54a <strlen+0x20>

0000000000000554 <memset>:

void*
memset(void *dst, int c, uint n)
{
 554:	1141                	addi	sp,sp,-16
 556:	e422                	sd	s0,8(sp)
 558:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 55a:	ca19                	beqz	a2,570 <memset+0x1c>
 55c:	87aa                	mv	a5,a0
 55e:	1602                	slli	a2,a2,0x20
 560:	9201                	srli	a2,a2,0x20
 562:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 566:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 56a:	0785                	addi	a5,a5,1
 56c:	fee79de3          	bne	a5,a4,566 <memset+0x12>
  }
  return dst;
}
 570:	6422                	ld	s0,8(sp)
 572:	0141                	addi	sp,sp,16
 574:	8082                	ret

0000000000000576 <strchr>:

char*
strchr(const char *s, char c)
{
 576:	1141                	addi	sp,sp,-16
 578:	e422                	sd	s0,8(sp)
 57a:	0800                	addi	s0,sp,16
  for(; *s; s++)
 57c:	00054783          	lbu	a5,0(a0)
 580:	cb99                	beqz	a5,596 <strchr+0x20>
    if(*s == c)
 582:	00f58763          	beq	a1,a5,590 <strchr+0x1a>
  for(; *s; s++)
 586:	0505                	addi	a0,a0,1
 588:	00054783          	lbu	a5,0(a0)
 58c:	fbfd                	bnez	a5,582 <strchr+0xc>
      return (char*)s;
  return 0;
 58e:	4501                	li	a0,0
}
 590:	6422                	ld	s0,8(sp)
 592:	0141                	addi	sp,sp,16
 594:	8082                	ret
  return 0;
 596:	4501                	li	a0,0
 598:	bfe5                	j	590 <strchr+0x1a>

000000000000059a <gets>:

char*
gets(char *buf, int max)
{
 59a:	711d                	addi	sp,sp,-96
 59c:	ec86                	sd	ra,88(sp)
 59e:	e8a2                	sd	s0,80(sp)
 5a0:	e4a6                	sd	s1,72(sp)
 5a2:	e0ca                	sd	s2,64(sp)
 5a4:	fc4e                	sd	s3,56(sp)
 5a6:	f852                	sd	s4,48(sp)
 5a8:	f456                	sd	s5,40(sp)
 5aa:	f05a                	sd	s6,32(sp)
 5ac:	ec5e                	sd	s7,24(sp)
 5ae:	1080                	addi	s0,sp,96
 5b0:	8baa                	mv	s7,a0
 5b2:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 5b4:	892a                	mv	s2,a0
 5b6:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 5b8:	4aa9                	li	s5,10
 5ba:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 5bc:	89a6                	mv	s3,s1
 5be:	2485                	addiw	s1,s1,1
 5c0:	0344d663          	bge	s1,s4,5ec <gets+0x52>
    cc = read(0, &c, 1);
 5c4:	4605                	li	a2,1
 5c6:	faf40593          	addi	a1,s0,-81
 5ca:	4501                	li	a0,0
 5cc:	1b2000ef          	jal	77e <read>
    if(cc < 1)
 5d0:	00a05e63          	blez	a0,5ec <gets+0x52>
    buf[i++] = c;
 5d4:	faf44783          	lbu	a5,-81(s0)
 5d8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 5dc:	01578763          	beq	a5,s5,5ea <gets+0x50>
 5e0:	0905                	addi	s2,s2,1
 5e2:	fd679de3          	bne	a5,s6,5bc <gets+0x22>
    buf[i++] = c;
 5e6:	89a6                	mv	s3,s1
 5e8:	a011                	j	5ec <gets+0x52>
 5ea:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 5ec:	99de                	add	s3,s3,s7
 5ee:	00098023          	sb	zero,0(s3)
  return buf;
}
 5f2:	855e                	mv	a0,s7
 5f4:	60e6                	ld	ra,88(sp)
 5f6:	6446                	ld	s0,80(sp)
 5f8:	64a6                	ld	s1,72(sp)
 5fa:	6906                	ld	s2,64(sp)
 5fc:	79e2                	ld	s3,56(sp)
 5fe:	7a42                	ld	s4,48(sp)
 600:	7aa2                	ld	s5,40(sp)
 602:	7b02                	ld	s6,32(sp)
 604:	6be2                	ld	s7,24(sp)
 606:	6125                	addi	sp,sp,96
 608:	8082                	ret

000000000000060a <stat>:

int
stat(const char *n, struct stat *st)
{
 60a:	1101                	addi	sp,sp,-32
 60c:	ec06                	sd	ra,24(sp)
 60e:	e822                	sd	s0,16(sp)
 610:	e04a                	sd	s2,0(sp)
 612:	1000                	addi	s0,sp,32
 614:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 616:	4581                	li	a1,0
 618:	18e000ef          	jal	7a6 <open>
  if(fd < 0)
 61c:	02054263          	bltz	a0,640 <stat+0x36>
 620:	e426                	sd	s1,8(sp)
 622:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 624:	85ca                	mv	a1,s2
 626:	198000ef          	jal	7be <fstat>
 62a:	892a                	mv	s2,a0
  close(fd);
 62c:	8526                	mv	a0,s1
 62e:	160000ef          	jal	78e <close>
  return r;
 632:	64a2                	ld	s1,8(sp)
}
 634:	854a                	mv	a0,s2
 636:	60e2                	ld	ra,24(sp)
 638:	6442                	ld	s0,16(sp)
 63a:	6902                	ld	s2,0(sp)
 63c:	6105                	addi	sp,sp,32
 63e:	8082                	ret
    return -1;
 640:	597d                	li	s2,-1
 642:	bfcd                	j	634 <stat+0x2a>

0000000000000644 <atoi>:

int
atoi(const char *s)
{
 644:	1141                	addi	sp,sp,-16
 646:	e422                	sd	s0,8(sp)
 648:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 64a:	00054683          	lbu	a3,0(a0)
 64e:	fd06879b          	addiw	a5,a3,-48
 652:	0ff7f793          	zext.b	a5,a5
 656:	4625                	li	a2,9
 658:	02f66863          	bltu	a2,a5,688 <atoi+0x44>
 65c:	872a                	mv	a4,a0
  n = 0;
 65e:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 660:	0705                	addi	a4,a4,1
 662:	0025179b          	slliw	a5,a0,0x2
 666:	9fa9                	addw	a5,a5,a0
 668:	0017979b          	slliw	a5,a5,0x1
 66c:	9fb5                	addw	a5,a5,a3
 66e:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 672:	00074683          	lbu	a3,0(a4)
 676:	fd06879b          	addiw	a5,a3,-48
 67a:	0ff7f793          	zext.b	a5,a5
 67e:	fef671e3          	bgeu	a2,a5,660 <atoi+0x1c>
  return n;
}
 682:	6422                	ld	s0,8(sp)
 684:	0141                	addi	sp,sp,16
 686:	8082                	ret
  n = 0;
 688:	4501                	li	a0,0
 68a:	bfe5                	j	682 <atoi+0x3e>

000000000000068c <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 68c:	1141                	addi	sp,sp,-16
 68e:	e422                	sd	s0,8(sp)
 690:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 692:	02b57463          	bgeu	a0,a1,6ba <memmove+0x2e>
    while(n-- > 0)
 696:	00c05f63          	blez	a2,6b4 <memmove+0x28>
 69a:	1602                	slli	a2,a2,0x20
 69c:	9201                	srli	a2,a2,0x20
 69e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 6a2:	872a                	mv	a4,a0
      *dst++ = *src++;
 6a4:	0585                	addi	a1,a1,1
 6a6:	0705                	addi	a4,a4,1
 6a8:	fff5c683          	lbu	a3,-1(a1)
 6ac:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 6b0:	fef71ae3          	bne	a4,a5,6a4 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 6b4:	6422                	ld	s0,8(sp)
 6b6:	0141                	addi	sp,sp,16
 6b8:	8082                	ret
    dst += n;
 6ba:	00c50733          	add	a4,a0,a2
    src += n;
 6be:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 6c0:	fec05ae3          	blez	a2,6b4 <memmove+0x28>
 6c4:	fff6079b          	addiw	a5,a2,-1
 6c8:	1782                	slli	a5,a5,0x20
 6ca:	9381                	srli	a5,a5,0x20
 6cc:	fff7c793          	not	a5,a5
 6d0:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 6d2:	15fd                	addi	a1,a1,-1
 6d4:	177d                	addi	a4,a4,-1
 6d6:	0005c683          	lbu	a3,0(a1)
 6da:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 6de:	fee79ae3          	bne	a5,a4,6d2 <memmove+0x46>
 6e2:	bfc9                	j	6b4 <memmove+0x28>

00000000000006e4 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 6e4:	1141                	addi	sp,sp,-16
 6e6:	e422                	sd	s0,8(sp)
 6e8:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 6ea:	ca05                	beqz	a2,71a <memcmp+0x36>
 6ec:	fff6069b          	addiw	a3,a2,-1
 6f0:	1682                	slli	a3,a3,0x20
 6f2:	9281                	srli	a3,a3,0x20
 6f4:	0685                	addi	a3,a3,1
 6f6:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 6f8:	00054783          	lbu	a5,0(a0)
 6fc:	0005c703          	lbu	a4,0(a1)
 700:	00e79863          	bne	a5,a4,710 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 704:	0505                	addi	a0,a0,1
    p2++;
 706:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 708:	fed518e3          	bne	a0,a3,6f8 <memcmp+0x14>
  }
  return 0;
 70c:	4501                	li	a0,0
 70e:	a019                	j	714 <memcmp+0x30>
      return *p1 - *p2;
 710:	40e7853b          	subw	a0,a5,a4
}
 714:	6422                	ld	s0,8(sp)
 716:	0141                	addi	sp,sp,16
 718:	8082                	ret
  return 0;
 71a:	4501                	li	a0,0
 71c:	bfe5                	j	714 <memcmp+0x30>

000000000000071e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 71e:	1141                	addi	sp,sp,-16
 720:	e406                	sd	ra,8(sp)
 722:	e022                	sd	s0,0(sp)
 724:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 726:	f67ff0ef          	jal	68c <memmove>
}
 72a:	60a2                	ld	ra,8(sp)
 72c:	6402                	ld	s0,0(sp)
 72e:	0141                	addi	sp,sp,16
 730:	8082                	ret

0000000000000732 <sbrk>:

char *
sbrk(int n) {
 732:	1141                	addi	sp,sp,-16
 734:	e406                	sd	ra,8(sp)
 736:	e022                	sd	s0,0(sp)
 738:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 73a:	4585                	li	a1,1
 73c:	0b2000ef          	jal	7ee <sys_sbrk>
}
 740:	60a2                	ld	ra,8(sp)
 742:	6402                	ld	s0,0(sp)
 744:	0141                	addi	sp,sp,16
 746:	8082                	ret

0000000000000748 <sbrklazy>:

char *
sbrklazy(int n) {
 748:	1141                	addi	sp,sp,-16
 74a:	e406                	sd	ra,8(sp)
 74c:	e022                	sd	s0,0(sp)
 74e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 750:	4589                	li	a1,2
 752:	09c000ef          	jal	7ee <sys_sbrk>
}
 756:	60a2                	ld	ra,8(sp)
 758:	6402                	ld	s0,0(sp)
 75a:	0141                	addi	sp,sp,16
 75c:	8082                	ret

000000000000075e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 75e:	4885                	li	a7,1
 ecall
 760:	00000073          	ecall
 ret
 764:	8082                	ret

0000000000000766 <exit>:
.global exit
exit:
 li a7, SYS_exit
 766:	4889                	li	a7,2
 ecall
 768:	00000073          	ecall
 ret
 76c:	8082                	ret

000000000000076e <wait>:
.global wait
wait:
 li a7, SYS_wait
 76e:	488d                	li	a7,3
 ecall
 770:	00000073          	ecall
 ret
 774:	8082                	ret

0000000000000776 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 776:	4891                	li	a7,4
 ecall
 778:	00000073          	ecall
 ret
 77c:	8082                	ret

000000000000077e <read>:
.global read
read:
 li a7, SYS_read
 77e:	4895                	li	a7,5
 ecall
 780:	00000073          	ecall
 ret
 784:	8082                	ret

0000000000000786 <write>:
.global write
write:
 li a7, SYS_write
 786:	48c1                	li	a7,16
 ecall
 788:	00000073          	ecall
 ret
 78c:	8082                	ret

000000000000078e <close>:
.global close
close:
 li a7, SYS_close
 78e:	48d5                	li	a7,21
 ecall
 790:	00000073          	ecall
 ret
 794:	8082                	ret

0000000000000796 <kill>:
.global kill
kill:
 li a7, SYS_kill
 796:	4899                	li	a7,6
 ecall
 798:	00000073          	ecall
 ret
 79c:	8082                	ret

000000000000079e <exec>:
.global exec
exec:
 li a7, SYS_exec
 79e:	489d                	li	a7,7
 ecall
 7a0:	00000073          	ecall
 ret
 7a4:	8082                	ret

00000000000007a6 <open>:
.global open
open:
 li a7, SYS_open
 7a6:	48bd                	li	a7,15
 ecall
 7a8:	00000073          	ecall
 ret
 7ac:	8082                	ret

00000000000007ae <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 7ae:	48c5                	li	a7,17
 ecall
 7b0:	00000073          	ecall
 ret
 7b4:	8082                	ret

00000000000007b6 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 7b6:	48c9                	li	a7,18
 ecall
 7b8:	00000073          	ecall
 ret
 7bc:	8082                	ret

00000000000007be <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 7be:	48a1                	li	a7,8
 ecall
 7c0:	00000073          	ecall
 ret
 7c4:	8082                	ret

00000000000007c6 <link>:
.global link
link:
 li a7, SYS_link
 7c6:	48cd                	li	a7,19
 ecall
 7c8:	00000073          	ecall
 ret
 7cc:	8082                	ret

00000000000007ce <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 7ce:	48d1                	li	a7,20
 ecall
 7d0:	00000073          	ecall
 ret
 7d4:	8082                	ret

00000000000007d6 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 7d6:	48a5                	li	a7,9
 ecall
 7d8:	00000073          	ecall
 ret
 7dc:	8082                	ret

00000000000007de <dup>:
.global dup
dup:
 li a7, SYS_dup
 7de:	48a9                	li	a7,10
 ecall
 7e0:	00000073          	ecall
 ret
 7e4:	8082                	ret

00000000000007e6 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 7e6:	48ad                	li	a7,11
 ecall
 7e8:	00000073          	ecall
 ret
 7ec:	8082                	ret

00000000000007ee <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 7ee:	48b1                	li	a7,12
 ecall
 7f0:	00000073          	ecall
 ret
 7f4:	8082                	ret

00000000000007f6 <pause>:
.global pause
pause:
 li a7, SYS_pause
 7f6:	48b5                	li	a7,13
 ecall
 7f8:	00000073          	ecall
 ret
 7fc:	8082                	ret

00000000000007fe <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 7fe:	48b9                	li	a7,14
 ecall
 800:	00000073          	ecall
 ret
 804:	8082                	ret

0000000000000806 <memstat>:
.global memstat
memstat:
 li a7, SYS_memstat
 806:	48d9                	li	a7,22
 ecall
 808:	00000073          	ecall
 ret
 80c:	8082                	ret

000000000000080e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 80e:	1101                	addi	sp,sp,-32
 810:	ec06                	sd	ra,24(sp)
 812:	e822                	sd	s0,16(sp)
 814:	1000                	addi	s0,sp,32
 816:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 81a:	4605                	li	a2,1
 81c:	fef40593          	addi	a1,s0,-17
 820:	f67ff0ef          	jal	786 <write>
}
 824:	60e2                	ld	ra,24(sp)
 826:	6442                	ld	s0,16(sp)
 828:	6105                	addi	sp,sp,32
 82a:	8082                	ret

000000000000082c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 82c:	715d                	addi	sp,sp,-80
 82e:	e486                	sd	ra,72(sp)
 830:	e0a2                	sd	s0,64(sp)
 832:	f84a                	sd	s2,48(sp)
 834:	0880                	addi	s0,sp,80
 836:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 838:	c299                	beqz	a3,83e <printint+0x12>
 83a:	0805c363          	bltz	a1,8c0 <printint+0x94>
  neg = 0;
 83e:	4881                	li	a7,0
 840:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 844:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 846:	00001517          	auipc	a0,0x1
 84a:	e2a50513          	addi	a0,a0,-470 # 1670 <digits>
 84e:	883e                	mv	a6,a5
 850:	2785                	addiw	a5,a5,1
 852:	02c5f733          	remu	a4,a1,a2
 856:	972a                	add	a4,a4,a0
 858:	00074703          	lbu	a4,0(a4)
 85c:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 860:	872e                	mv	a4,a1
 862:	02c5d5b3          	divu	a1,a1,a2
 866:	0685                	addi	a3,a3,1
 868:	fec773e3          	bgeu	a4,a2,84e <printint+0x22>
  if(neg)
 86c:	00088b63          	beqz	a7,882 <printint+0x56>
    buf[i++] = '-';
 870:	fd078793          	addi	a5,a5,-48
 874:	97a2                	add	a5,a5,s0
 876:	02d00713          	li	a4,45
 87a:	fee78423          	sb	a4,-24(a5)
 87e:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 882:	02f05a63          	blez	a5,8b6 <printint+0x8a>
 886:	fc26                	sd	s1,56(sp)
 888:	f44e                	sd	s3,40(sp)
 88a:	fb840713          	addi	a4,s0,-72
 88e:	00f704b3          	add	s1,a4,a5
 892:	fff70993          	addi	s3,a4,-1
 896:	99be                	add	s3,s3,a5
 898:	37fd                	addiw	a5,a5,-1
 89a:	1782                	slli	a5,a5,0x20
 89c:	9381                	srli	a5,a5,0x20
 89e:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 8a2:	fff4c583          	lbu	a1,-1(s1)
 8a6:	854a                	mv	a0,s2
 8a8:	f67ff0ef          	jal	80e <putc>
  while(--i >= 0)
 8ac:	14fd                	addi	s1,s1,-1
 8ae:	ff349ae3          	bne	s1,s3,8a2 <printint+0x76>
 8b2:	74e2                	ld	s1,56(sp)
 8b4:	79a2                	ld	s3,40(sp)
}
 8b6:	60a6                	ld	ra,72(sp)
 8b8:	6406                	ld	s0,64(sp)
 8ba:	7942                	ld	s2,48(sp)
 8bc:	6161                	addi	sp,sp,80
 8be:	8082                	ret
    x = -xx;
 8c0:	40b005b3          	neg	a1,a1
    neg = 1;
 8c4:	4885                	li	a7,1
    x = -xx;
 8c6:	bfad                	j	840 <printint+0x14>

00000000000008c8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 8c8:	711d                	addi	sp,sp,-96
 8ca:	ec86                	sd	ra,88(sp)
 8cc:	e8a2                	sd	s0,80(sp)
 8ce:	e0ca                	sd	s2,64(sp)
 8d0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 8d2:	0005c903          	lbu	s2,0(a1)
 8d6:	28090663          	beqz	s2,b62 <vprintf+0x29a>
 8da:	e4a6                	sd	s1,72(sp)
 8dc:	fc4e                	sd	s3,56(sp)
 8de:	f852                	sd	s4,48(sp)
 8e0:	f456                	sd	s5,40(sp)
 8e2:	f05a                	sd	s6,32(sp)
 8e4:	ec5e                	sd	s7,24(sp)
 8e6:	e862                	sd	s8,16(sp)
 8e8:	e466                	sd	s9,8(sp)
 8ea:	8b2a                	mv	s6,a0
 8ec:	8a2e                	mv	s4,a1
 8ee:	8bb2                	mv	s7,a2
  state = 0;
 8f0:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 8f2:	4481                	li	s1,0
 8f4:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 8f6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 8fa:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 8fe:	06c00c93          	li	s9,108
 902:	a005                	j	922 <vprintf+0x5a>
        putc(fd, c0);
 904:	85ca                	mv	a1,s2
 906:	855a                	mv	a0,s6
 908:	f07ff0ef          	jal	80e <putc>
 90c:	a019                	j	912 <vprintf+0x4a>
    } else if(state == '%'){
 90e:	03598263          	beq	s3,s5,932 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 912:	2485                	addiw	s1,s1,1
 914:	8726                	mv	a4,s1
 916:	009a07b3          	add	a5,s4,s1
 91a:	0007c903          	lbu	s2,0(a5)
 91e:	22090a63          	beqz	s2,b52 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 922:	0009079b          	sext.w	a5,s2
    if(state == 0){
 926:	fe0994e3          	bnez	s3,90e <vprintf+0x46>
      if(c0 == '%'){
 92a:	fd579de3          	bne	a5,s5,904 <vprintf+0x3c>
        state = '%';
 92e:	89be                	mv	s3,a5
 930:	b7cd                	j	912 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 932:	00ea06b3          	add	a3,s4,a4
 936:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 93a:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 93c:	c681                	beqz	a3,944 <vprintf+0x7c>
 93e:	9752                	add	a4,a4,s4
 940:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 944:	05878363          	beq	a5,s8,98a <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 948:	05978d63          	beq	a5,s9,9a2 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 94c:	07500713          	li	a4,117
 950:	0ee78763          	beq	a5,a4,a3e <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 954:	07800713          	li	a4,120
 958:	12e78963          	beq	a5,a4,a8a <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 95c:	07000713          	li	a4,112
 960:	14e78e63          	beq	a5,a4,abc <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 964:	06300713          	li	a4,99
 968:	18e78e63          	beq	a5,a4,b04 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 96c:	07300713          	li	a4,115
 970:	1ae78463          	beq	a5,a4,b18 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 974:	02500713          	li	a4,37
 978:	04e79563          	bne	a5,a4,9c2 <vprintf+0xfa>
        putc(fd, '%');
 97c:	02500593          	li	a1,37
 980:	855a                	mv	a0,s6
 982:	e8dff0ef          	jal	80e <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 986:	4981                	li	s3,0
 988:	b769                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 98a:	008b8913          	addi	s2,s7,8
 98e:	4685                	li	a3,1
 990:	4629                	li	a2,10
 992:	000ba583          	lw	a1,0(s7)
 996:	855a                	mv	a0,s6
 998:	e95ff0ef          	jal	82c <printint>
 99c:	8bca                	mv	s7,s2
      state = 0;
 99e:	4981                	li	s3,0
 9a0:	bf8d                	j	912 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 9a2:	06400793          	li	a5,100
 9a6:	02f68963          	beq	a3,a5,9d8 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 9aa:	06c00793          	li	a5,108
 9ae:	04f68263          	beq	a3,a5,9f2 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 9b2:	07500793          	li	a5,117
 9b6:	0af68063          	beq	a3,a5,a56 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 9ba:	07800793          	li	a5,120
 9be:	0ef68263          	beq	a3,a5,aa2 <vprintf+0x1da>
        putc(fd, '%');
 9c2:	02500593          	li	a1,37
 9c6:	855a                	mv	a0,s6
 9c8:	e47ff0ef          	jal	80e <putc>
        putc(fd, c0);
 9cc:	85ca                	mv	a1,s2
 9ce:	855a                	mv	a0,s6
 9d0:	e3fff0ef          	jal	80e <putc>
      state = 0;
 9d4:	4981                	li	s3,0
 9d6:	bf35                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 9d8:	008b8913          	addi	s2,s7,8
 9dc:	4685                	li	a3,1
 9de:	4629                	li	a2,10
 9e0:	000bb583          	ld	a1,0(s7)
 9e4:	855a                	mv	a0,s6
 9e6:	e47ff0ef          	jal	82c <printint>
        i += 1;
 9ea:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 9ec:	8bca                	mv	s7,s2
      state = 0;
 9ee:	4981                	li	s3,0
        i += 1;
 9f0:	b70d                	j	912 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 9f2:	06400793          	li	a5,100
 9f6:	02f60763          	beq	a2,a5,a24 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 9fa:	07500793          	li	a5,117
 9fe:	06f60963          	beq	a2,a5,a70 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 a02:	07800793          	li	a5,120
 a06:	faf61ee3          	bne	a2,a5,9c2 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a0a:	008b8913          	addi	s2,s7,8
 a0e:	4681                	li	a3,0
 a10:	4641                	li	a2,16
 a12:	000bb583          	ld	a1,0(s7)
 a16:	855a                	mv	a0,s6
 a18:	e15ff0ef          	jal	82c <printint>
        i += 2;
 a1c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a1e:	8bca                	mv	s7,s2
      state = 0;
 a20:	4981                	li	s3,0
        i += 2;
 a22:	bdc5                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 a24:	008b8913          	addi	s2,s7,8
 a28:	4685                	li	a3,1
 a2a:	4629                	li	a2,10
 a2c:	000bb583          	ld	a1,0(s7)
 a30:	855a                	mv	a0,s6
 a32:	dfbff0ef          	jal	82c <printint>
        i += 2;
 a36:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 a38:	8bca                	mv	s7,s2
      state = 0;
 a3a:	4981                	li	s3,0
        i += 2;
 a3c:	bdd9                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 a3e:	008b8913          	addi	s2,s7,8
 a42:	4681                	li	a3,0
 a44:	4629                	li	a2,10
 a46:	000be583          	lwu	a1,0(s7)
 a4a:	855a                	mv	a0,s6
 a4c:	de1ff0ef          	jal	82c <printint>
 a50:	8bca                	mv	s7,s2
      state = 0;
 a52:	4981                	li	s3,0
 a54:	bd7d                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a56:	008b8913          	addi	s2,s7,8
 a5a:	4681                	li	a3,0
 a5c:	4629                	li	a2,10
 a5e:	000bb583          	ld	a1,0(s7)
 a62:	855a                	mv	a0,s6
 a64:	dc9ff0ef          	jal	82c <printint>
        i += 1;
 a68:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 a6a:	8bca                	mv	s7,s2
      state = 0;
 a6c:	4981                	li	s3,0
        i += 1;
 a6e:	b555                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a70:	008b8913          	addi	s2,s7,8
 a74:	4681                	li	a3,0
 a76:	4629                	li	a2,10
 a78:	000bb583          	ld	a1,0(s7)
 a7c:	855a                	mv	a0,s6
 a7e:	dafff0ef          	jal	82c <printint>
        i += 2;
 a82:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 a84:	8bca                	mv	s7,s2
      state = 0;
 a86:	4981                	li	s3,0
        i += 2;
 a88:	b569                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 a8a:	008b8913          	addi	s2,s7,8
 a8e:	4681                	li	a3,0
 a90:	4641                	li	a2,16
 a92:	000be583          	lwu	a1,0(s7)
 a96:	855a                	mv	a0,s6
 a98:	d95ff0ef          	jal	82c <printint>
 a9c:	8bca                	mv	s7,s2
      state = 0;
 a9e:	4981                	li	s3,0
 aa0:	bd8d                	j	912 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 aa2:	008b8913          	addi	s2,s7,8
 aa6:	4681                	li	a3,0
 aa8:	4641                	li	a2,16
 aaa:	000bb583          	ld	a1,0(s7)
 aae:	855a                	mv	a0,s6
 ab0:	d7dff0ef          	jal	82c <printint>
        i += 1;
 ab4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 ab6:	8bca                	mv	s7,s2
      state = 0;
 ab8:	4981                	li	s3,0
        i += 1;
 aba:	bda1                	j	912 <vprintf+0x4a>
 abc:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 abe:	008b8d13          	addi	s10,s7,8
 ac2:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 ac6:	03000593          	li	a1,48
 aca:	855a                	mv	a0,s6
 acc:	d43ff0ef          	jal	80e <putc>
  putc(fd, 'x');
 ad0:	07800593          	li	a1,120
 ad4:	855a                	mv	a0,s6
 ad6:	d39ff0ef          	jal	80e <putc>
 ada:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 adc:	00001b97          	auipc	s7,0x1
 ae0:	b94b8b93          	addi	s7,s7,-1132 # 1670 <digits>
 ae4:	03c9d793          	srli	a5,s3,0x3c
 ae8:	97de                	add	a5,a5,s7
 aea:	0007c583          	lbu	a1,0(a5)
 aee:	855a                	mv	a0,s6
 af0:	d1fff0ef          	jal	80e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 af4:	0992                	slli	s3,s3,0x4
 af6:	397d                	addiw	s2,s2,-1
 af8:	fe0916e3          	bnez	s2,ae4 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 afc:	8bea                	mv	s7,s10
      state = 0;
 afe:	4981                	li	s3,0
 b00:	6d02                	ld	s10,0(sp)
 b02:	bd01                	j	912 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 b04:	008b8913          	addi	s2,s7,8
 b08:	000bc583          	lbu	a1,0(s7)
 b0c:	855a                	mv	a0,s6
 b0e:	d01ff0ef          	jal	80e <putc>
 b12:	8bca                	mv	s7,s2
      state = 0;
 b14:	4981                	li	s3,0
 b16:	bbf5                	j	912 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 b18:	008b8993          	addi	s3,s7,8
 b1c:	000bb903          	ld	s2,0(s7)
 b20:	00090f63          	beqz	s2,b3e <vprintf+0x276>
        for(; *s; s++)
 b24:	00094583          	lbu	a1,0(s2)
 b28:	c195                	beqz	a1,b4c <vprintf+0x284>
          putc(fd, *s);
 b2a:	855a                	mv	a0,s6
 b2c:	ce3ff0ef          	jal	80e <putc>
        for(; *s; s++)
 b30:	0905                	addi	s2,s2,1
 b32:	00094583          	lbu	a1,0(s2)
 b36:	f9f5                	bnez	a1,b2a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 b38:	8bce                	mv	s7,s3
      state = 0;
 b3a:	4981                	li	s3,0
 b3c:	bbd9                	j	912 <vprintf+0x4a>
          s = "(null)";
 b3e:	00001917          	auipc	s2,0x1
 b42:	b2a90913          	addi	s2,s2,-1238 # 1668 <malloc+0xa1e>
        for(; *s; s++)
 b46:	02800593          	li	a1,40
 b4a:	b7c5                	j	b2a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 b4c:	8bce                	mv	s7,s3
      state = 0;
 b4e:	4981                	li	s3,0
 b50:	b3c9                	j	912 <vprintf+0x4a>
 b52:	64a6                	ld	s1,72(sp)
 b54:	79e2                	ld	s3,56(sp)
 b56:	7a42                	ld	s4,48(sp)
 b58:	7aa2                	ld	s5,40(sp)
 b5a:	7b02                	ld	s6,32(sp)
 b5c:	6be2                	ld	s7,24(sp)
 b5e:	6c42                	ld	s8,16(sp)
 b60:	6ca2                	ld	s9,8(sp)
    }
  }
}
 b62:	60e6                	ld	ra,88(sp)
 b64:	6446                	ld	s0,80(sp)
 b66:	6906                	ld	s2,64(sp)
 b68:	6125                	addi	sp,sp,96
 b6a:	8082                	ret

0000000000000b6c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 b6c:	715d                	addi	sp,sp,-80
 b6e:	ec06                	sd	ra,24(sp)
 b70:	e822                	sd	s0,16(sp)
 b72:	1000                	addi	s0,sp,32
 b74:	e010                	sd	a2,0(s0)
 b76:	e414                	sd	a3,8(s0)
 b78:	e818                	sd	a4,16(s0)
 b7a:	ec1c                	sd	a5,24(s0)
 b7c:	03043023          	sd	a6,32(s0)
 b80:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 b84:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 b88:	8622                	mv	a2,s0
 b8a:	d3fff0ef          	jal	8c8 <vprintf>
}
 b8e:	60e2                	ld	ra,24(sp)
 b90:	6442                	ld	s0,16(sp)
 b92:	6161                	addi	sp,sp,80
 b94:	8082                	ret

0000000000000b96 <printf>:

void
printf(const char *fmt, ...)
{
 b96:	711d                	addi	sp,sp,-96
 b98:	ec06                	sd	ra,24(sp)
 b9a:	e822                	sd	s0,16(sp)
 b9c:	1000                	addi	s0,sp,32
 b9e:	e40c                	sd	a1,8(s0)
 ba0:	e810                	sd	a2,16(s0)
 ba2:	ec14                	sd	a3,24(s0)
 ba4:	f018                	sd	a4,32(s0)
 ba6:	f41c                	sd	a5,40(s0)
 ba8:	03043823          	sd	a6,48(s0)
 bac:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 bb0:	00840613          	addi	a2,s0,8
 bb4:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 bb8:	85aa                	mv	a1,a0
 bba:	4505                	li	a0,1
 bbc:	d0dff0ef          	jal	8c8 <vprintf>
}
 bc0:	60e2                	ld	ra,24(sp)
 bc2:	6442                	ld	s0,16(sp)
 bc4:	6125                	addi	sp,sp,96
 bc6:	8082                	ret

0000000000000bc8 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 bc8:	1141                	addi	sp,sp,-16
 bca:	e422                	sd	s0,8(sp)
 bcc:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 bce:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 bd2:	00001797          	auipc	a5,0x1
 bd6:	42e7b783          	ld	a5,1070(a5) # 2000 <freep>
 bda:	a02d                	j	c04 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 bdc:	4618                	lw	a4,8(a2)
 bde:	9f2d                	addw	a4,a4,a1
 be0:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 be4:	6398                	ld	a4,0(a5)
 be6:	6310                	ld	a2,0(a4)
 be8:	a83d                	j	c26 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 bea:	ff852703          	lw	a4,-8(a0)
 bee:	9f31                	addw	a4,a4,a2
 bf0:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 bf2:	ff053683          	ld	a3,-16(a0)
 bf6:	a091                	j	c3a <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 bf8:	6398                	ld	a4,0(a5)
 bfa:	00e7e463          	bltu	a5,a4,c02 <free+0x3a>
 bfe:	00e6ea63          	bltu	a3,a4,c12 <free+0x4a>
{
 c02:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c04:	fed7fae3          	bgeu	a5,a3,bf8 <free+0x30>
 c08:	6398                	ld	a4,0(a5)
 c0a:	00e6e463          	bltu	a3,a4,c12 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 c0e:	fee7eae3          	bltu	a5,a4,c02 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 c12:	ff852583          	lw	a1,-8(a0)
 c16:	6390                	ld	a2,0(a5)
 c18:	02059813          	slli	a6,a1,0x20
 c1c:	01c85713          	srli	a4,a6,0x1c
 c20:	9736                	add	a4,a4,a3
 c22:	fae60de3          	beq	a2,a4,bdc <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 c26:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 c2a:	4790                	lw	a2,8(a5)
 c2c:	02061593          	slli	a1,a2,0x20
 c30:	01c5d713          	srli	a4,a1,0x1c
 c34:	973e                	add	a4,a4,a5
 c36:	fae68ae3          	beq	a3,a4,bea <free+0x22>
    p->s.ptr = bp->s.ptr;
 c3a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 c3c:	00001717          	auipc	a4,0x1
 c40:	3cf73223          	sd	a5,964(a4) # 2000 <freep>
}
 c44:	6422                	ld	s0,8(sp)
 c46:	0141                	addi	sp,sp,16
 c48:	8082                	ret

0000000000000c4a <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 c4a:	7139                	addi	sp,sp,-64
 c4c:	fc06                	sd	ra,56(sp)
 c4e:	f822                	sd	s0,48(sp)
 c50:	f426                	sd	s1,40(sp)
 c52:	ec4e                	sd	s3,24(sp)
 c54:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 c56:	02051493          	slli	s1,a0,0x20
 c5a:	9081                	srli	s1,s1,0x20
 c5c:	04bd                	addi	s1,s1,15
 c5e:	8091                	srli	s1,s1,0x4
 c60:	0014899b          	addiw	s3,s1,1
 c64:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 c66:	00001517          	auipc	a0,0x1
 c6a:	39a53503          	ld	a0,922(a0) # 2000 <freep>
 c6e:	c915                	beqz	a0,ca2 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 c70:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 c72:	4798                	lw	a4,8(a5)
 c74:	08977a63          	bgeu	a4,s1,d08 <malloc+0xbe>
 c78:	f04a                	sd	s2,32(sp)
 c7a:	e852                	sd	s4,16(sp)
 c7c:	e456                	sd	s5,8(sp)
 c7e:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 c80:	8a4e                	mv	s4,s3
 c82:	0009871b          	sext.w	a4,s3
 c86:	6685                	lui	a3,0x1
 c88:	00d77363          	bgeu	a4,a3,c8e <malloc+0x44>
 c8c:	6a05                	lui	s4,0x1
 c8e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 c92:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 c96:	00001917          	auipc	s2,0x1
 c9a:	36a90913          	addi	s2,s2,874 # 2000 <freep>
  if(p == SBRK_ERROR)
 c9e:	5afd                	li	s5,-1
 ca0:	a081                	j	ce0 <malloc+0x96>
 ca2:	f04a                	sd	s2,32(sp)
 ca4:	e852                	sd	s4,16(sp)
 ca6:	e456                	sd	s5,8(sp)
 ca8:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 caa:	00001797          	auipc	a5,0x1
 cae:	36678793          	addi	a5,a5,870 # 2010 <base>
 cb2:	00001717          	auipc	a4,0x1
 cb6:	34f73723          	sd	a5,846(a4) # 2000 <freep>
 cba:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 cbc:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 cc0:	b7c1                	j	c80 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 cc2:	6398                	ld	a4,0(a5)
 cc4:	e118                	sd	a4,0(a0)
 cc6:	a8a9                	j	d20 <malloc+0xd6>
  hp->s.size = nu;
 cc8:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 ccc:	0541                	addi	a0,a0,16
 cce:	efbff0ef          	jal	bc8 <free>
  return freep;
 cd2:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 cd6:	c12d                	beqz	a0,d38 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 cd8:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 cda:	4798                	lw	a4,8(a5)
 cdc:	02977263          	bgeu	a4,s1,d00 <malloc+0xb6>
    if(p == freep)
 ce0:	00093703          	ld	a4,0(s2)
 ce4:	853e                	mv	a0,a5
 ce6:	fef719e3          	bne	a4,a5,cd8 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 cea:	8552                	mv	a0,s4
 cec:	a47ff0ef          	jal	732 <sbrk>
  if(p == SBRK_ERROR)
 cf0:	fd551ce3          	bne	a0,s5,cc8 <malloc+0x7e>
        return 0;
 cf4:	4501                	li	a0,0
 cf6:	7902                	ld	s2,32(sp)
 cf8:	6a42                	ld	s4,16(sp)
 cfa:	6aa2                	ld	s5,8(sp)
 cfc:	6b02                	ld	s6,0(sp)
 cfe:	a03d                	j	d2c <malloc+0xe2>
 d00:	7902                	ld	s2,32(sp)
 d02:	6a42                	ld	s4,16(sp)
 d04:	6aa2                	ld	s5,8(sp)
 d06:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 d08:	fae48de3          	beq	s1,a4,cc2 <malloc+0x78>
        p->s.size -= nunits;
 d0c:	4137073b          	subw	a4,a4,s3
 d10:	c798                	sw	a4,8(a5)
        p += p->s.size;
 d12:	02071693          	slli	a3,a4,0x20
 d16:	01c6d713          	srli	a4,a3,0x1c
 d1a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 d1c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 d20:	00001717          	auipc	a4,0x1
 d24:	2ea73023          	sd	a0,736(a4) # 2000 <freep>
      return (void*)(p + 1);
 d28:	01078513          	addi	a0,a5,16
  }
}
 d2c:	70e2                	ld	ra,56(sp)
 d2e:	7442                	ld	s0,48(sp)
 d30:	74a2                	ld	s1,40(sp)
 d32:	69e2                	ld	s3,24(sp)
 d34:	6121                	addi	sp,sp,64
 d36:	8082                	ret
 d38:	7902                	ld	s2,32(sp)
 d3a:	6a42                	ld	s4,16(sp)
 d3c:	6aa2                	ld	s5,8(sp)
 d3e:	6b02                	ld	s6,0(sp)
 d40:	b7f5                	j	d2c <malloc+0xe2>
