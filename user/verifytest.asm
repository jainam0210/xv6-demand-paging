
user/_verifytest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <print_test_header>:

// Test counters
int passed = 0;
int failed = 0;

void print_test_header(char *name) {
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
   8:	85aa                	mv	a1,a0
    printf("\n=== TEST: %s ===\n", name);
   a:	00001517          	auipc	a0,0x1
   e:	f6650513          	addi	a0,a0,-154 # f70 <malloc+0x106>
  12:	5a5000ef          	jal	db6 <printf>
}
  16:	60a2                	ld	ra,8(sp)
  18:	6402                	ld	s0,0(sp)
  1a:	0141                	addi	sp,sp,16
  1c:	8082                	ret

000000000000001e <assert_true>:

void assert_true(int condition, char *msg) {
  1e:	1141                	addi	sp,sp,-16
  20:	e406                	sd	ra,8(sp)
  22:	e022                	sd	s0,0(sp)
  24:	0800                	addi	s0,sp,16
    if(condition) {
  26:	c115                	beqz	a0,4a <assert_true+0x2c>
        printf("  ✓ PASS: %s\n", msg);
  28:	00001517          	auipc	a0,0x1
  2c:	f6050513          	addi	a0,a0,-160 # f88 <malloc+0x11e>
  30:	587000ef          	jal	db6 <printf>
        passed++;
  34:	00002717          	auipc	a4,0x2
  38:	fd070713          	addi	a4,a4,-48 # 2004 <passed>
  3c:	431c                	lw	a5,0(a4)
  3e:	2785                	addiw	a5,a5,1
  40:	c31c                	sw	a5,0(a4)
    } else {
        printf("  ✗ FAIL: %s\n", msg);
        failed++;
    }
}
  42:	60a2                	ld	ra,8(sp)
  44:	6402                	ld	s0,0(sp)
  46:	0141                	addi	sp,sp,16
  48:	8082                	ret
        printf("  ✗ FAIL: %s\n", msg);
  4a:	00001517          	auipc	a0,0x1
  4e:	f4e50513          	addi	a0,a0,-178 # f98 <malloc+0x12e>
  52:	565000ef          	jal	db6 <printf>
        failed++;
  56:	00002717          	auipc	a4,0x2
  5a:	faa70713          	addi	a4,a4,-86 # 2000 <failed>
  5e:	431c                	lw	a5,0(a4)
  60:	2785                	addiw	a5,a5,1
  62:	c31c                	sw	a5,0(a4)
}
  64:	bff9                	j	42 <assert_true+0x24>

0000000000000066 <test_lazy_heap>:

// Test Part A1: Lazy allocation for heap
void test_lazy_heap() {
  66:	1101                	addi	sp,sp,-32
  68:	ec06                	sd	ra,24(sp)
  6a:	e822                	sd	s0,16(sp)
  6c:	1000                	addi	s0,sp,32
    print_test_header("Part A1: Lazy Heap Allocation");
  6e:	00001517          	auipc	a0,0x1
  72:	f3a50513          	addi	a0,a0,-198 # fa8 <malloc+0x13e>
  76:	f8bff0ef          	jal	0 <print_test_header>
    
    char *base = sbrk(PGSIZE);
  7a:	6505                	lui	a0,0x1
  7c:	0d7000ef          	jal	952 <sbrk>
    if(base == (char*)-1) {
  80:	57fd                	li	a5,-1
  82:	02f50f63          	beq	a0,a5,c0 <test_lazy_heap+0x5a>
  86:	e426                	sd	s1,8(sp)
  88:	84aa                	mv	s1,a0
        failed++;
        return;
    }
    
    // First access should trigger page fault
    base[0] = 'A';
  8a:	04100793          	li	a5,65
  8e:	00f50023          	sb	a5,0(a0) # 1000 <malloc+0x196>
    assert_true(base[0] == 'A', "Heap page allocated on first access");
  92:	00001597          	auipc	a1,0x1
  96:	f4658593          	addi	a1,a1,-186 # fd8 <malloc+0x16e>
  9a:	4505                	li	a0,1
  9c:	f83ff0ef          	jal	1e <assert_true>
    
    // Second access should work without fault
    base[100] = 'B';
  a0:	04200793          	li	a5,66
  a4:	06f48223          	sb	a5,100(s1)
    assert_true(base[100] == 'B', "Heap page accessible after allocation");
  a8:	00001597          	auipc	a1,0x1
  ac:	f5858593          	addi	a1,a1,-168 # 1000 <malloc+0x196>
  b0:	4505                	li	a0,1
  b2:	f6dff0ef          	jal	1e <assert_true>
  b6:	64a2                	ld	s1,8(sp)
}
  b8:	60e2                	ld	ra,24(sp)
  ba:	6442                	ld	s0,16(sp)
  bc:	6105                	addi	sp,sp,32
  be:	8082                	ret
        printf("  sbrk failed\n");
  c0:	00001517          	auipc	a0,0x1
  c4:	f0850513          	addi	a0,a0,-248 # fc8 <malloc+0x15e>
  c8:	4ef000ef          	jal	db6 <printf>
        failed++;
  cc:	00002717          	auipc	a4,0x2
  d0:	f3470713          	addi	a4,a4,-204 # 2000 <failed>
  d4:	431c                	lw	a5,0(a4)
  d6:	2785                	addiw	a5,a5,1
  d8:	c31c                	sw	a5,0(a4)
        return;
  da:	bff9                	j	b8 <test_lazy_heap+0x52>

00000000000000dc <test_lazy_stack>:

// Test Part A2: Stack growth
void test_lazy_stack() {
  dc:	1101                	addi	sp,sp,-32
  de:	ec06                	sd	ra,24(sp)
  e0:	e822                	sd	s0,16(sp)
  e2:	1000                	addi	s0,sp,32
  e4:	81010113          	addi	sp,sp,-2032
    print_test_header("Part A2: Lazy Stack Growth");
  e8:	00001517          	auipc	a0,0x1
  ec:	f4050513          	addi	a0,a0,-192 # 1028 <malloc+0x1be>
  f0:	f11ff0ef          	jal	0 <print_test_header>
    
    volatile char stack_array[2048];
    stack_array[0] = 'S';
  f4:	05300793          	li	a5,83
  f8:	76fd                	lui	a3,0xfffff
  fa:	7f068713          	addi	a4,a3,2032 # fffffffffffff7f0 <base+0xffffffffffffd7e0>
  fe:	9722                	add	a4,a4,s0
 100:	00f70023          	sb	a5,0(a4)
    assert_true(stack_array[0] == 'S', "Stack page allocated on access");
 104:	00074503          	lbu	a0,0(a4)
 108:	fad50513          	addi	a0,a0,-83
 10c:	00001597          	auipc	a1,0x1
 110:	f3c58593          	addi	a1,a1,-196 # 1048 <malloc+0x1de>
 114:	00153513          	seqz	a0,a0
 118:	f07ff0ef          	jal	1e <assert_true>
    
    stack_array[2047] = 'T';
 11c:	05400793          	li	a5,84
 120:	fef407a3          	sb	a5,-17(s0)
    assert_true(stack_array[2047] == 'T', "Stack accessible across page");
 124:	fef44503          	lbu	a0,-17(s0)
 128:	fac50513          	addi	a0,a0,-84
 12c:	00001597          	auipc	a1,0x1
 130:	f3c58593          	addi	a1,a1,-196 # 1068 <malloc+0x1fe>
 134:	00153513          	seqz	a0,a0
 138:	ee7ff0ef          	jal	1e <assert_true>
}
 13c:	7f010113          	addi	sp,sp,2032
 140:	60e2                	ld	ra,24(sp)
 142:	6442                	ld	s0,16(sp)
 144:	6105                	addi	sp,sp,32
 146:	8082                	ret

0000000000000148 <test_memory_limit>:

// Test Part A3: Memory limit enforcement
void test_memory_limit() {
 148:	7179                	addi	sp,sp,-48
 14a:	f406                	sd	ra,40(sp)
 14c:	f022                	sd	s0,32(sp)
 14e:	ec26                	sd	s1,24(sp)
 150:	e84a                	sd	s2,16(sp)
 152:	e44e                	sd	s3,8(sp)
 154:	e052                	sd	s4,0(sp)
 156:	1800                	addi	s0,sp,48
    print_test_header("Part A3: Memory Limit Enforcement (MAX_PAGES=128)");
 158:	00001517          	auipc	a0,0x1
 15c:	f3050513          	addi	a0,a0,-208 # 1088 <malloc+0x21e>
 160:	ea1ff0ef          	jal	0 <print_test_header>
    // Account for existing pages (text, data, stack)
    int alloc_pages = 120;  // Leave room for existing pages
    char *ptrs[120];
    int i;
    
    for(i = 0; i < alloc_pages; i++) {
 164:	4481                	li	s1,0
        ptrs[i] = sbrk(PGSIZE);
        if(ptrs[i] == (char*)-1) {
 166:	597d                	li	s2,-1
            break;
        }
        ptrs[i][0] = 'X';  // Touch the page
 168:	05800a13          	li	s4,88
    for(i = 0; i < alloc_pages; i++) {
 16c:	07800993          	li	s3,120
        ptrs[i] = sbrk(PGSIZE);
 170:	6505                	lui	a0,0x1
 172:	7e0000ef          	jal	952 <sbrk>
        if(ptrs[i] == (char*)-1) {
 176:	01250763          	beq	a0,s2,184 <test_memory_limit+0x3c>
        ptrs[i][0] = 'X';  // Touch the page
 17a:	01450023          	sb	s4,0(a0) # 1000 <malloc+0x196>
    for(i = 0; i < alloc_pages; i++) {
 17e:	2485                	addiw	s1,s1,1
 180:	ff3498e3          	bne	s1,s3,170 <test_memory_limit+0x28>
    }
    
    assert_true(i >= 100, "Allocated substantial pages before limit");
 184:	00001597          	auipc	a1,0x1
 188:	f3c58593          	addi	a1,a1,-196 # 10c0 <malloc+0x256>
 18c:	06300513          	li	a0,99
 190:	00952533          	slt	a0,a0,s1
 194:	e8bff0ef          	jal	1e <assert_true>
    
    // Should eventually fail when approaching limit
    char *should_fail = sbrk(PGSIZE * 20);
 198:	6551                	lui	a0,0x14
 19a:	7b8000ef          	jal	952 <sbrk>
    if(should_fail != (char*)-1) {
 19e:	57fd                	li	a5,-1
 1a0:	00f50663          	beq	a0,a5,1ac <test_memory_limit+0x64>
        should_fail[0] = 'Y';  // This should trigger kill
 1a4:	05900793          	li	a5,89
 1a8:	00f50023          	sb	a5,0(a0) # 14000 <base+0x11ff0>
    }
    
    printf("  ℹ Process should be killed if limit exceeded\n");
 1ac:	00001517          	auipc	a0,0x1
 1b0:	f4450513          	addi	a0,a0,-188 # 10f0 <malloc+0x286>
 1b4:	403000ef          	jal	db6 <printf>
}
 1b8:	70a2                	ld	ra,40(sp)
 1ba:	7402                	ld	s0,32(sp)
 1bc:	64e2                	ld	s1,24(sp)
 1be:	6942                	ld	s2,16(sp)
 1c0:	69a2                	ld	s3,8(sp)
 1c2:	6a02                	ld	s4,0(sp)
 1c4:	6145                	addi	sp,sp,48
 1c6:	8082                	ret

00000000000001c8 <test_fifo_ordering>:

// Test Part B: FIFO ordering
void test_fifo_ordering() {
 1c8:	81010113          	addi	sp,sp,-2032
 1cc:	7e113423          	sd	ra,2024(sp)
 1d0:	7e813023          	sd	s0,2016(sp)
 1d4:	7c913c23          	sd	s1,2008(sp)
 1d8:	7d213823          	sd	s2,2000(sp)
 1dc:	7f010413          	addi	s0,sp,2032
 1e0:	da010113          	addi	sp,sp,-608
    print_test_header("Part B: FIFO Page Replacement");
 1e4:	00001517          	auipc	a0,0x1
 1e8:	f4450513          	addi	a0,a0,-188 # 1128 <malloc+0x2be>
 1ec:	e15ff0ef          	jal	0 <print_test_header>
    
    struct proc_mem_stat stat;
    if(memstat(&stat) != 0) {
 1f0:	757d                	lui	a0,0xfffff
 1f2:	5c850793          	addi	a5,a0,1480 # fffffffffffff5c8 <base+0xffffffffffffd5b8>
 1f6:	00878533          	add	a0,a5,s0
 1fa:	02d000ef          	jal	a26 <memstat>
 1fe:	e525                	bnez	a0,266 <test_fifo_ordering+0x9e>
 200:	84aa                	mv	s1,a0
        printf("  memstat failed\n");
        failed++;
        return;
    }
    
    printf("  Current resident pages: %d\n", stat.num_resident_pages);
 202:	77fd                	lui	a5,0xfffff
 204:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffcfd0>
 206:	97a2                	add	a5,a5,s0
 208:	797d                	lui	s2,0xfffff
 20a:	5b890713          	addi	a4,s2,1464 # fffffffffffff5b8 <base+0xffffffffffffd5a8>
 20e:	9722                	add	a4,a4,s0
 210:	e31c                	sd	a5,0(a4)
 212:	631c                	ld	a5,0(a4)
 214:	5f07a583          	lw	a1,1520(a5)
 218:	00001517          	auipc	a0,0x1
 21c:	f4850513          	addi	a0,a0,-184 # 1160 <malloc+0x2f6>
 220:	397000ef          	jal	db6 <printf>
    printf("  FIFO sequence: %d\n", stat.next_fifo_seq);
 224:	5b890793          	addi	a5,s2,1464
 228:	97a2                	add	a5,a5,s0
 22a:	639c                	ld	a5,0(a5)
 22c:	5f87a583          	lw	a1,1528(a5)
 230:	00001517          	auipc	a0,0x1
 234:	f5050513          	addi	a0,a0,-176 # 1180 <malloc+0x316>
 238:	37f000ef          	jal	db6 <printf>
    
    // Check that sequence numbers are monotonic
    int prev_seq = -1;
    int monotonic = 1;
    for(int i = 0; i < stat.num_resident_pages; i++) {
 23c:	5b890793          	addi	a5,s2,1464
 240:	97a2                	add	a5,a5,s0
 242:	639c                	ld	a5,0(a5)
 244:	5f07a883          	lw	a7,1520(a5)
 248:	09105363          	blez	a7,2ce <test_fifo_ordering+0x106>
 24c:	77fd                	lui	a5,0xfffff
 24e:	5c878793          	addi	a5,a5,1480 # fffffffffffff5c8 <base+0xffffffffffffd5b8>
 252:	97a2                	add	a5,a5,s0
 254:	00289693          	slli	a3,a7,0x2
 258:	96c6                	add	a3,a3,a7
 25a:	068a                	slli	a3,a3,0x2
 25c:	96be                	add	a3,a3,a5
    int monotonic = 1;
 25e:	4505                	li	a0,1
    int prev_seq = -1;
 260:	587d                	li	a6,-1
        if(stat.pages[i].state == RESIDENT) {
 262:	4585                	li	a1,1
 264:	a025                	j	28c <test_fifo_ordering+0xc4>
        printf("  memstat failed\n");
 266:	00001517          	auipc	a0,0x1
 26a:	ee250513          	addi	a0,a0,-286 # 1148 <malloc+0x2de>
 26e:	349000ef          	jal	db6 <printf>
        failed++;
 272:	00002717          	auipc	a4,0x2
 276:	d8e70713          	addi	a4,a4,-626 # 2000 <failed>
 27a:	431c                	lw	a5,0(a4)
 27c:	2785                	addiw	a5,a5,1
 27e:	c31c                	sw	a5,0(a4)
        return;
 280:	a815                	j	2b4 <test_fifo_ordering+0xec>
            if(prev_seq >= 0 && stat.pages[i].seq <= prev_seq) {
                monotonic = 0;
            }
            prev_seq = stat.pages[i].seq;
 282:	02062803          	lw	a6,32(a2)
    for(int i = 0; i < stat.num_resident_pages; i++) {
 286:	07d1                	addi	a5,a5,20
 288:	00d78d63          	beq	a5,a3,2a2 <test_fifo_ordering+0xda>
        if(stat.pages[i].state == RESIDENT) {
 28c:	863e                	mv	a2,a5
 28e:	4f98                	lw	a4,24(a5)
 290:	feb71be3          	bne	a4,a1,286 <test_fifo_ordering+0xbe>
            if(prev_seq >= 0 && stat.pages[i].seq <= prev_seq) {
 294:	fe0847e3          	bltz	a6,282 <test_fifo_ordering+0xba>
 298:	5398                	lw	a4,32(a5)
 29a:	fee844e3          	blt	a6,a4,282 <test_fifo_ordering+0xba>
                monotonic = 0;
 29e:	8526                	mv	a0,s1
 2a0:	b7cd                	j	282 <test_fifo_ordering+0xba>
        }
    }
    
    assert_true(monotonic || stat.num_resident_pages <= 1, 
 2a2:	e119                	bnez	a0,2a8 <test_fifo_ordering+0xe0>
 2a4:	0028a513          	slti	a0,a7,2
 2a8:	00001597          	auipc	a1,0x1
 2ac:	ef058593          	addi	a1,a1,-272 # 1198 <malloc+0x32e>
 2b0:	d6fff0ef          	jal	1e <assert_true>
                "FIFO sequence numbers are monotonic");
}
 2b4:	26010113          	addi	sp,sp,608
 2b8:	7e813083          	ld	ra,2024(sp)
 2bc:	7e013403          	ld	s0,2016(sp)
 2c0:	7d813483          	ld	s1,2008(sp)
 2c4:	7d013903          	ld	s2,2000(sp)
 2c8:	7f010113          	addi	sp,sp,2032
 2cc:	8082                	ret
    assert_true(monotonic || stat.num_resident_pages <= 1, 
 2ce:	4505                	li	a0,1
 2d0:	bfe1                	j	2a8 <test_fifo_ordering+0xe0>

00000000000002d2 <test_swap_basic>:

// Test Part C: Swap operations
void test_swap_basic() {
 2d2:	7145                	addi	sp,sp,-464
 2d4:	e786                	sd	ra,456(sp)
 2d6:	e3a2                	sd	s0,448(sp)
 2d8:	ff26                	sd	s1,440(sp)
 2da:	fb4a                	sd	s2,432(sp)
 2dc:	f74e                	sd	s3,424(sp)
 2de:	f352                	sd	s4,416(sp)
 2e0:	ef56                	sd	s5,408(sp)
 2e2:	eb5a                	sd	s6,400(sp)
 2e4:	0b80                	addi	s0,sp,464
    print_test_header("Part C: Basic Swap Operations");
 2e6:	00001517          	auipc	a0,0x1
 2ea:	eda50513          	addi	a0,a0,-294 # 11c0 <malloc+0x356>
 2ee:	d13ff0ef          	jal	0 <print_test_header>
    
    // Allocate many pages to trigger swapping
    int num_pages = 50;
    char *pages[50];
    
    for(int i = 0; i < num_pages; i++) {
 2f2:	e3040993          	addi	s3,s0,-464
    print_test_header("Part C: Basic Swap Operations");
 2f6:	894e                	mv	s2,s3
    for(int i = 0; i < num_pages; i++) {
 2f8:	4481                	li	s1,0
        pages[i] = sbrk(PGSIZE);
        if(pages[i] == (char*)-1) {
 2fa:	5b7d                	li	s6,-1
            printf("  Failed to allocate page %d\n", i);
            break;
        }
        // Write unique data
        for(int j = 0; j < 100; j++) {
            pages[i][j] = 'A' + (i % 26);
 2fc:	4ae9                	li	s5,26
    for(int i = 0; i < num_pages; i++) {
 2fe:	03200a13          	li	s4,50
        pages[i] = sbrk(PGSIZE);
 302:	6505                	lui	a0,0x1
 304:	64e000ef          	jal	952 <sbrk>
 308:	00a93023          	sd	a0,0(s2)
        if(pages[i] == (char*)-1) {
 30c:	03650563          	beq	a0,s6,336 <test_swap_basic+0x64>
            pages[i][j] = 'A' + (i % 26);
 310:	0354e6bb          	remw	a3,s1,s5
 314:	0416869b          	addiw	a3,a3,65
 318:	0ff6f693          	zext.b	a3,a3
 31c:	87aa                	mv	a5,a0
 31e:	06450713          	addi	a4,a0,100 # 1064 <malloc+0x1fa>
 322:	00d78023          	sb	a3,0(a5)
        for(int j = 0; j < 100; j++) {
 326:	0785                	addi	a5,a5,1
 328:	fee79de3          	bne	a5,a4,322 <test_swap_basic+0x50>
    for(int i = 0; i < num_pages; i++) {
 32c:	2485                	addiw	s1,s1,1
 32e:	0921                	addi	s2,s2,8
 330:	fd4499e3          	bne	s1,s4,302 <test_swap_basic+0x30>
 334:	a801                	j	344 <test_swap_basic+0x72>
            printf("  Failed to allocate page %d\n", i);
 336:	85a6                	mv	a1,s1
 338:	00001517          	auipc	a0,0x1
 33c:	ea850513          	addi	a0,a0,-344 # 11e0 <malloc+0x376>
 340:	277000ef          	jal	db6 <printf>
        }
    }
    
    // Access old pages to verify data integrity after potential swap
    int data_ok = 1;
    for(int i = 0; i < 10 && i < num_pages; i++) {
 344:	4701                	li	a4,0
        if(pages[i][0] != 'A' + (i % 26)) {
 346:	4669                	li	a2,26
    for(int i = 0; i < 10 && i < num_pages; i++) {
 348:	45a9                	li	a1,10
        if(pages[i][0] != 'A' + (i % 26)) {
 34a:	0009b683          	ld	a3,0(s3)
 34e:	02c767bb          	remw	a5,a4,a2
 352:	0006c683          	lbu	a3,0(a3)
 356:	0417879b          	addiw	a5,a5,65
 35a:	02f69763          	bne	a3,a5,388 <test_swap_basic+0xb6>
    for(int i = 0; i < 10 && i < num_pages; i++) {
 35e:	2705                	addiw	a4,a4,1
 360:	09a1                	addi	s3,s3,8
 362:	feb714e3          	bne	a4,a1,34a <test_swap_basic+0x78>
    int data_ok = 1;
 366:	4505                	li	a0,1
            data_ok = 0;
            break;
        }
    }
    
    assert_true(data_ok, "Data integrity preserved after allocation");
 368:	00001597          	auipc	a1,0x1
 36c:	e9858593          	addi	a1,a1,-360 # 1200 <malloc+0x396>
 370:	cafff0ef          	jal	1e <assert_true>
}
 374:	60be                	ld	ra,456(sp)
 376:	641e                	ld	s0,448(sp)
 378:	74fa                	ld	s1,440(sp)
 37a:	795a                	ld	s2,432(sp)
 37c:	79ba                	ld	s3,424(sp)
 37e:	7a1a                	ld	s4,416(sp)
 380:	6afa                	ld	s5,408(sp)
 382:	6b5a                	ld	s6,400(sp)
 384:	6179                	addi	sp,sp,464
 386:	8082                	ret
            data_ok = 0;
 388:	4501                	li	a0,0
 38a:	bff9                	j	368 <test_swap_basic+0x96>

000000000000038c <test_memstat_syscall>:

// Test Part D: memstat syscall
void test_memstat_syscall() {
 38c:	81010113          	addi	sp,sp,-2032
 390:	7e113423          	sd	ra,2024(sp)
 394:	7e813023          	sd	s0,2016(sp)
 398:	7c913c23          	sd	s1,2008(sp)
 39c:	7d213823          	sd	s2,2000(sp)
 3a0:	7f010413          	addi	s0,sp,2032
 3a4:	db010113          	addi	sp,sp,-592
    print_test_header("Part D: memstat System Call");
 3a8:	00001517          	auipc	a0,0x1
 3ac:	e8850513          	addi	a0,a0,-376 # 1230 <malloc+0x3c6>
 3b0:	c51ff0ef          	jal	0 <print_test_header>
    
    struct proc_mem_stat stat;
    int ret = memstat(&stat);
 3b4:	757d                	lui	a0,0xfffff
 3b6:	5c850793          	addi	a5,a0,1480 # fffffffffffff5c8 <base+0xffffffffffffd5b8>
 3ba:	00878533          	add	a0,a5,s0
 3be:	668000ef          	jal	a26 <memstat>
 3c2:	84aa                	mv	s1,a0
    
    assert_true(ret == 0, "memstat syscall succeeds");
 3c4:	00001597          	auipc	a1,0x1
 3c8:	e8c58593          	addi	a1,a1,-372 # 1250 <malloc+0x3e6>
 3cc:	00153513          	seqz	a0,a0
 3d0:	c4fff0ef          	jal	1e <assert_true>
    
    if(ret == 0) {
 3d4:	cc91                	beqz	s1,3f0 <test_memstat_syscall+0x64>
                break;
            }
        }
        assert_true(valid_states, "All page states are valid");
    }
}
 3d6:	25010113          	addi	sp,sp,592
 3da:	7e813083          	ld	ra,2024(sp)
 3de:	7e013403          	ld	s0,2016(sp)
 3e2:	7d813483          	ld	s1,2008(sp)
 3e6:	7d013903          	ld	s2,2000(sp)
 3ea:	7f010113          	addi	sp,sp,2032
 3ee:	8082                	ret
        printf("  PID: %d\n", stat.pid);
 3f0:	797d                	lui	s2,0xfffff
 3f2:	fe090793          	addi	a5,s2,-32 # ffffffffffffefe0 <base+0xffffffffffffcfd0>
 3f6:	00878933          	add	s2,a5,s0
 3fa:	5e892583          	lw	a1,1512(s2)
 3fe:	00001517          	auipc	a0,0x1
 402:	e7250513          	addi	a0,a0,-398 # 1270 <malloc+0x406>
 406:	1b1000ef          	jal	db6 <printf>
        printf("  Total pages: %d\n", stat.num_pages_total);
 40a:	5ec92583          	lw	a1,1516(s2)
 40e:	00001517          	auipc	a0,0x1
 412:	e7250513          	addi	a0,a0,-398 # 1280 <malloc+0x416>
 416:	1a1000ef          	jal	db6 <printf>
        printf("  Resident pages: %d\n", stat.num_resident_pages);
 41a:	5f092583          	lw	a1,1520(s2)
 41e:	00001517          	auipc	a0,0x1
 422:	e7a50513          	addi	a0,a0,-390 # 1298 <malloc+0x42e>
 426:	191000ef          	jal	db6 <printf>
        printf("  Swapped pages: %d\n", stat.num_swapped_pages);
 42a:	5f492583          	lw	a1,1524(s2)
 42e:	00001517          	auipc	a0,0x1
 432:	e8250513          	addi	a0,a0,-382 # 12b0 <malloc+0x446>
 436:	181000ef          	jal	db6 <printf>
        printf("  Next FIFO seq: %d\n", stat.next_fifo_seq);
 43a:	5f892583          	lw	a1,1528(s2)
 43e:	00001517          	auipc	a0,0x1
 442:	e8a50513          	addi	a0,a0,-374 # 12c8 <malloc+0x45e>
 446:	171000ef          	jal	db6 <printf>
        assert_true(stat.pid > 0, "Valid PID in memstat");
 44a:	5e892503          	lw	a0,1512(s2)
 44e:	00001597          	auipc	a1,0x1
 452:	e9258593          	addi	a1,a1,-366 # 12e0 <malloc+0x476>
 456:	00a02533          	sgtz	a0,a0
 45a:	bc5ff0ef          	jal	1e <assert_true>
        assert_true(stat.num_resident_pages >= 0, "Valid resident page count");
 45e:	5f092503          	lw	a0,1520(s2)
 462:	fff54513          	not	a0,a0
 466:	00001597          	auipc	a1,0x1
 46a:	e9258593          	addi	a1,a1,-366 # 12f8 <malloc+0x48e>
 46e:	01f5551b          	srliw	a0,a0,0x1f
 472:	badff0ef          	jal	1e <assert_true>
        assert_true(stat.num_swapped_pages >= 0, "Valid swapped page count");
 476:	5f492503          	lw	a0,1524(s2)
 47a:	fff54513          	not	a0,a0
 47e:	00001597          	auipc	a1,0x1
 482:	e9a58593          	addi	a1,a1,-358 # 1318 <malloc+0x4ae>
 486:	01f5551b          	srliw	a0,a0,0x1f
 48a:	b95ff0ef          	jal	1e <assert_true>
        for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
 48e:	5ec92703          	lw	a4,1516(s2)
 492:	02e05b63          	blez	a4,4c8 <test_memstat_syscall+0x13c>
 496:	77fd                	lui	a5,0xfffff
 498:	5e078793          	addi	a5,a5,1504 # fffffffffffff5e0 <base+0xffffffffffffd5d0>
 49c:	97a2                	add	a5,a5,s0
 49e:	fe040593          	addi	a1,s0,-32
 4a2:	377d                	addiw	a4,a4,-1
 4a4:	1702                	slli	a4,a4,0x20
 4a6:	9301                	srli	a4,a4,0x20
 4a8:	00271693          	slli	a3,a4,0x2
 4ac:	96ba                	add	a3,a3,a4
 4ae:	068a                	slli	a3,a3,0x2
 4b0:	96be                	add	a3,a3,a5
            if(stat.pages[i].state != UNMAPPED && 
 4b2:	4609                	li	a2,2
 4b4:	4398                	lw	a4,0(a5)
 4b6:	00e66c63          	bltu	a2,a4,4ce <test_memstat_syscall+0x142>
        for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
 4ba:	00d78963          	beq	a5,a3,4cc <test_memstat_syscall+0x140>
 4be:	07d1                	addi	a5,a5,20
 4c0:	feb79ae3          	bne	a5,a1,4b4 <test_memstat_syscall+0x128>
        int valid_states = 1;
 4c4:	4485                	li	s1,1
 4c6:	a021                	j	4ce <test_memstat_syscall+0x142>
 4c8:	4485                	li	s1,1
 4ca:	a011                	j	4ce <test_memstat_syscall+0x142>
 4cc:	4485                	li	s1,1
        assert_true(valid_states, "All page states are valid");
 4ce:	00001597          	auipc	a1,0x1
 4d2:	e6a58593          	addi	a1,a1,-406 # 1338 <malloc+0x4ce>
 4d6:	8526                	mv	a0,s1
 4d8:	b47ff0ef          	jal	1e <assert_true>
}
 4dc:	bded                	j	3d6 <test_memstat_syscall+0x4a>

00000000000004de <test_logging_format>:

// Test logging format compliance
void test_logging_format() {
 4de:	1141                	addi	sp,sp,-16
 4e0:	e406                	sd	ra,8(sp)
 4e2:	e022                	sd	s0,0(sp)
 4e4:	0800                	addi	s0,sp,16
    print_test_header("Logging Format Verification");
 4e6:	00001517          	auipc	a0,0x1
 4ea:	e7250513          	addi	a0,a0,-398 # 1358 <malloc+0x4ee>
 4ee:	b13ff0ef          	jal	0 <print_test_header>
    
    printf("  ℹ Check console output for proper log format:\n");
 4f2:	00001517          	auipc	a0,0x1
 4f6:	e8650513          	addi	a0,a0,-378 # 1378 <malloc+0x50e>
 4fa:	0bd000ef          	jal	db6 <printf>
    printf("    - [PID X] PAGEFAULT va=0xVVVV READ/WRITE\n");
 4fe:	00001517          	auipc	a0,0x1
 502:	eb250513          	addi	a0,a0,-334 # 13b0 <malloc+0x546>
 506:	0b1000ef          	jal	db6 <printf>
    printf("    - [PID X] ALLOC va=0xVVVV\n");
 50a:	00001517          	auipc	a0,0x1
 50e:	ed650513          	addi	a0,a0,-298 # 13e0 <malloc+0x576>
 512:	0a5000ef          	jal	db6 <printf>
    printf("    - [PID X] RESIDENT va=0xVVVV seq=N\n");
 516:	00001517          	auipc	a0,0x1
 51a:	eea50513          	addi	a0,a0,-278 # 1400 <malloc+0x596>
 51e:	099000ef          	jal	db6 <printf>
    printf("    - [PID X] MEMFULL (if memory exhausted)\n");
 522:	00001517          	auipc	a0,0x1
 526:	f0650513          	addi	a0,a0,-250 # 1428 <malloc+0x5be>
 52a:	08d000ef          	jal	db6 <printf>
    printf("    - [PID X] VICTIM va=0xVVVV seq=N algo=FIFO\n");
 52e:	00001517          	auipc	a0,0x1
 532:	f2a50513          	addi	a0,a0,-214 # 1458 <malloc+0x5ee>
 536:	081000ef          	jal	db6 <printf>
    printf("    - [PID X] EVICT va=0xVVVV state=clean/dirty\n");
 53a:	00001517          	auipc	a0,0x1
 53e:	f4e50513          	addi	a0,a0,-178 # 1488 <malloc+0x61e>
 542:	075000ef          	jal	db6 <printf>
    
    // Trigger a page fault
    char *p = sbrk(PGSIZE);
 546:	6505                	lui	a0,0x1
 548:	40a000ef          	jal	952 <sbrk>
    if(p != (char*)-1) {
 54c:	57fd                	li	a5,-1
 54e:	00f50663          	beq	a0,a5,55a <test_logging_format+0x7c>
        p[0] = 'L';  // Should log PAGEFAULT, ALLOC, RESIDENT
 552:	04c00793          	li	a5,76
 556:	00f50023          	sb	a5,0(a0) # 1000 <malloc+0x196>
    }
    
    printf("  ℹ Check above logs match required format\n");
 55a:	00001517          	auipc	a0,0x1
 55e:	f6650513          	addi	a0,a0,-154 # 14c0 <malloc+0x656>
 562:	055000ef          	jal	db6 <printf>
}
 566:	60a2                	ld	ra,8(sp)
 568:	6402                	ld	s0,0(sp)
 56a:	0141                	addi	sp,sp,16
 56c:	8082                	ret

000000000000056e <test_invalid_access>:

// Test invalid access handling
void test_invalid_access() {
 56e:	1101                	addi	sp,sp,-32
 570:	ec06                	sd	ra,24(sp)
 572:	e822                	sd	s0,16(sp)
 574:	1000                	addi	s0,sp,32
    print_test_header("Invalid Access Handling");
 576:	00001517          	auipc	a0,0x1
 57a:	f7a50513          	addi	a0,a0,-134 # 14f0 <malloc+0x686>
 57e:	a83ff0ef          	jal	0 <print_test_header>
    
    printf("  ℹ This test will fork a child that attempts invalid access\n");
 582:	00001517          	auipc	a0,0x1
 586:	f8650513          	addi	a0,a0,-122 # 1508 <malloc+0x69e>
 58a:	02d000ef          	jal	db6 <printf>
    
    int pid = fork();
 58e:	3f0000ef          	jal	97e <fork>
    if(pid == 0) {
 592:	c519                	beqz	a0,5a0 <test_invalid_access+0x32>
        char *base = sbrk(0);  // Get current heap end
        char *invalid = base + (200 * PGSIZE);  // Jump way beyond sz
        *invalid = 'X';  // Should cause KILL for invalid access
        printf("  ERROR: Should not reach here!\n");
        exit(1);
    } else if(pid > 0) {
 594:	02a04863          	bgtz	a0,5c4 <test_invalid_access+0x56>
        // Parent: wait for child
        int status;
        wait(&status);
        assert_true(status != 0, "Child killed on invalid access");
    }
}
 598:	60e2                	ld	ra,24(sp)
 59a:	6442                	ld	s0,16(sp)
 59c:	6105                	addi	sp,sp,32
 59e:	8082                	ret
        char *base = sbrk(0);  // Get current heap end
 5a0:	3b2000ef          	jal	952 <sbrk>
        *invalid = 'X';  // Should cause KILL for invalid access
 5a4:	000c87b7          	lui	a5,0xc8
 5a8:	97aa                	add	a5,a5,a0
 5aa:	05800713          	li	a4,88
 5ae:	00e78023          	sb	a4,0(a5) # c8000 <base+0xc5ff0>
        printf("  ERROR: Should not reach here!\n");
 5b2:	00001517          	auipc	a0,0x1
 5b6:	f9650513          	addi	a0,a0,-106 # 1548 <malloc+0x6de>
 5ba:	7fc000ef          	jal	db6 <printf>
        exit(1);
 5be:	4505                	li	a0,1
 5c0:	3c6000ef          	jal	986 <exit>
        wait(&status);
 5c4:	fec40513          	addi	a0,s0,-20
 5c8:	3c6000ef          	jal	98e <wait>
        assert_true(status != 0, "Child killed on invalid access");
 5cc:	fec42503          	lw	a0,-20(s0)
 5d0:	00001597          	auipc	a1,0x1
 5d4:	fa058593          	addi	a1,a1,-96 # 1570 <malloc+0x706>
 5d8:	00a03533          	snez	a0,a0
 5dc:	a43ff0ef          	jal	1e <assert_true>
}
 5e0:	bf65                	j	598 <test_invalid_access+0x2a>

00000000000005e2 <main>:

int main(int argc, char *argv[]) {
 5e2:	1101                	addi	sp,sp,-32
 5e4:	ec06                	sd	ra,24(sp)
 5e6:	e822                	sd	s0,16(sp)
 5e8:	e426                	sd	s1,8(sp)
 5ea:	1000                	addi	s0,sp,32
    printf("\n");
 5ec:	00001517          	auipc	a0,0x1
 5f0:	37c50513          	addi	a0,a0,892 # 1968 <malloc+0xafe>
 5f4:	7c2000ef          	jal	db6 <printf>
    printf("╔════════════════════════════════════════════════════════╗\n");
 5f8:	00001517          	auipc	a0,0x1
 5fc:	f9850513          	addi	a0,a0,-104 # 1590 <malloc+0x726>
 600:	7b6000ef          	jal	db6 <printf>
    printf("║  xv6 Demand Paging Verification Suite                 ║\n");
 604:	00001517          	auipc	a0,0x1
 608:	03c50513          	addi	a0,a0,60 # 1640 <malloc+0x7d6>
 60c:	7aa000ef          	jal	db6 <printf>
    printf("║  Testing Parts A, B, C, D                              ║\n");
 610:	00001517          	auipc	a0,0x1
 614:	07050513          	addi	a0,a0,112 # 1680 <malloc+0x816>
 618:	79e000ef          	jal	db6 <printf>
    printf("╚════════════════════════════════════════════════════════╝\n");
 61c:	00001517          	auipc	a0,0x1
 620:	0a450513          	addi	a0,a0,164 # 16c0 <malloc+0x856>
 624:	792000ef          	jal	db6 <printf>
    
    // Run all tests
    test_lazy_heap();
 628:	a3fff0ef          	jal	66 <test_lazy_heap>
    test_lazy_stack();
 62c:	ab1ff0ef          	jal	dc <test_lazy_stack>
    test_fifo_ordering();
 630:	b99ff0ef          	jal	1c8 <test_fifo_ordering>
    test_memstat_syscall();
 634:	d59ff0ef          	jal	38c <test_memstat_syscall>
    test_logging_format();
 638:	ea7ff0ef          	jal	4de <test_logging_format>
    test_swap_basic();
 63c:	c97ff0ef          	jal	2d2 <test_swap_basic>
    test_invalid_access();
 640:	f2fff0ef          	jal	56e <test_invalid_access>
    
    // Skip memory limit test as it may kill the process
    printf("\n");
 644:	00001517          	auipc	a0,0x1
 648:	32450513          	addi	a0,a0,804 # 1968 <malloc+0xafe>
 64c:	76a000ef          	jal	db6 <printf>
    print_test_header("Skipping Memory Limit Test");
 650:	00001517          	auipc	a0,0x1
 654:	12050513          	addi	a0,a0,288 # 1770 <malloc+0x906>
 658:	9a9ff0ef          	jal	0 <print_test_header>
    printf("  ℹ Run limittest separately to verify MAX_PAGES enforcement\n");
 65c:	00001517          	auipc	a0,0x1
 660:	13450513          	addi	a0,a0,308 # 1790 <malloc+0x926>
 664:	752000ef          	jal	db6 <printf>
    
    // Final report
    printf("\n");
 668:	00001517          	auipc	a0,0x1
 66c:	30050513          	addi	a0,a0,768 # 1968 <malloc+0xafe>
 670:	746000ef          	jal	db6 <printf>
    printf("╔════════════════════════════════════════════════════════╗\n");
 674:	00001517          	auipc	a0,0x1
 678:	f1c50513          	addi	a0,a0,-228 # 1590 <malloc+0x726>
 67c:	73a000ef          	jal	db6 <printf>
    printf("║  TEST RESULTS                                          ║\n");
 680:	00001517          	auipc	a0,0x1
 684:	15050513          	addi	a0,a0,336 # 17d0 <malloc+0x966>
 688:	72e000ef          	jal	db6 <printf>
    printf("╠════════════════════════════════════════════════════════╣\n");
 68c:	00001517          	auipc	a0,0x1
 690:	18450513          	addi	a0,a0,388 # 1810 <malloc+0x9a6>
 694:	722000ef          	jal	db6 <printf>
    printf("║  Passed: %2d                                            ║\n", passed);
 698:	00002597          	auipc	a1,0x2
 69c:	96c5a583          	lw	a1,-1684(a1) # 2004 <passed>
 6a0:	00001517          	auipc	a0,0x1
 6a4:	22050513          	addi	a0,a0,544 # 18c0 <malloc+0xa56>
 6a8:	70e000ef          	jal	db6 <printf>
    printf("║  Failed: %2d                                            ║\n", failed);
 6ac:	00002497          	auipc	s1,0x2
 6b0:	95448493          	addi	s1,s1,-1708 # 2000 <failed>
 6b4:	408c                	lw	a1,0(s1)
 6b6:	00001517          	auipc	a0,0x1
 6ba:	25250513          	addi	a0,a0,594 # 1908 <malloc+0xa9e>
 6be:	6f8000ef          	jal	db6 <printf>
    printf("╚════════════════════════════════════════════════════════╝\n");
 6c2:	00001517          	auipc	a0,0x1
 6c6:	ffe50513          	addi	a0,a0,-2 # 16c0 <malloc+0x856>
 6ca:	6ec000ef          	jal	db6 <printf>
    
    if(failed == 0) {
 6ce:	409c                	lw	a5,0(s1)
 6d0:	eb91                	bnez	a5,6e4 <main+0x102>
        printf("\n🎉 All tests passed!\n\n");
 6d2:	00001517          	auipc	a0,0x1
 6d6:	27e50513          	addi	a0,a0,638 # 1950 <malloc+0xae6>
 6da:	6dc000ef          	jal	db6 <printf>
    } else {
        printf("\n⚠️  Some tests failed. Review output above.\n\n");
    }
    
    exit(0);
 6de:	4501                	li	a0,0
 6e0:	2a6000ef          	jal	986 <exit>
        printf("\n⚠️  Some tests failed. Review output above.\n\n");
 6e4:	00001517          	auipc	a0,0x1
 6e8:	28c50513          	addi	a0,a0,652 # 1970 <malloc+0xb06>
 6ec:	6ca000ef          	jal	db6 <printf>
 6f0:	b7fd                	j	6de <main+0xfc>

00000000000006f2 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 6f2:	1141                	addi	sp,sp,-16
 6f4:	e406                	sd	ra,8(sp)
 6f6:	e022                	sd	s0,0(sp)
 6f8:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 6fa:	ee9ff0ef          	jal	5e2 <main>
  exit(r);
 6fe:	288000ef          	jal	986 <exit>

0000000000000702 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 702:	1141                	addi	sp,sp,-16
 704:	e422                	sd	s0,8(sp)
 706:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 708:	87aa                	mv	a5,a0
 70a:	0585                	addi	a1,a1,1
 70c:	0785                	addi	a5,a5,1
 70e:	fff5c703          	lbu	a4,-1(a1)
 712:	fee78fa3          	sb	a4,-1(a5)
 716:	fb75                	bnez	a4,70a <strcpy+0x8>
    ;
  return os;
}
 718:	6422                	ld	s0,8(sp)
 71a:	0141                	addi	sp,sp,16
 71c:	8082                	ret

000000000000071e <strcmp>:

int
strcmp(const char *p, const char *q)
{
 71e:	1141                	addi	sp,sp,-16
 720:	e422                	sd	s0,8(sp)
 722:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 724:	00054783          	lbu	a5,0(a0)
 728:	cb91                	beqz	a5,73c <strcmp+0x1e>
 72a:	0005c703          	lbu	a4,0(a1)
 72e:	00f71763          	bne	a4,a5,73c <strcmp+0x1e>
    p++, q++;
 732:	0505                	addi	a0,a0,1
 734:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 736:	00054783          	lbu	a5,0(a0)
 73a:	fbe5                	bnez	a5,72a <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 73c:	0005c503          	lbu	a0,0(a1)
}
 740:	40a7853b          	subw	a0,a5,a0
 744:	6422                	ld	s0,8(sp)
 746:	0141                	addi	sp,sp,16
 748:	8082                	ret

000000000000074a <strlen>:

uint
strlen(const char *s)
{
 74a:	1141                	addi	sp,sp,-16
 74c:	e422                	sd	s0,8(sp)
 74e:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 750:	00054783          	lbu	a5,0(a0)
 754:	cf91                	beqz	a5,770 <strlen+0x26>
 756:	0505                	addi	a0,a0,1
 758:	87aa                	mv	a5,a0
 75a:	86be                	mv	a3,a5
 75c:	0785                	addi	a5,a5,1
 75e:	fff7c703          	lbu	a4,-1(a5)
 762:	ff65                	bnez	a4,75a <strlen+0x10>
 764:	40a6853b          	subw	a0,a3,a0
 768:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 76a:	6422                	ld	s0,8(sp)
 76c:	0141                	addi	sp,sp,16
 76e:	8082                	ret
  for(n = 0; s[n]; n++)
 770:	4501                	li	a0,0
 772:	bfe5                	j	76a <strlen+0x20>

0000000000000774 <memset>:

void*
memset(void *dst, int c, uint n)
{
 774:	1141                	addi	sp,sp,-16
 776:	e422                	sd	s0,8(sp)
 778:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 77a:	ca19                	beqz	a2,790 <memset+0x1c>
 77c:	87aa                	mv	a5,a0
 77e:	1602                	slli	a2,a2,0x20
 780:	9201                	srli	a2,a2,0x20
 782:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 786:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 78a:	0785                	addi	a5,a5,1
 78c:	fee79de3          	bne	a5,a4,786 <memset+0x12>
  }
  return dst;
}
 790:	6422                	ld	s0,8(sp)
 792:	0141                	addi	sp,sp,16
 794:	8082                	ret

0000000000000796 <strchr>:

char*
strchr(const char *s, char c)
{
 796:	1141                	addi	sp,sp,-16
 798:	e422                	sd	s0,8(sp)
 79a:	0800                	addi	s0,sp,16
  for(; *s; s++)
 79c:	00054783          	lbu	a5,0(a0)
 7a0:	cb99                	beqz	a5,7b6 <strchr+0x20>
    if(*s == c)
 7a2:	00f58763          	beq	a1,a5,7b0 <strchr+0x1a>
  for(; *s; s++)
 7a6:	0505                	addi	a0,a0,1
 7a8:	00054783          	lbu	a5,0(a0)
 7ac:	fbfd                	bnez	a5,7a2 <strchr+0xc>
      return (char*)s;
  return 0;
 7ae:	4501                	li	a0,0
}
 7b0:	6422                	ld	s0,8(sp)
 7b2:	0141                	addi	sp,sp,16
 7b4:	8082                	ret
  return 0;
 7b6:	4501                	li	a0,0
 7b8:	bfe5                	j	7b0 <strchr+0x1a>

00000000000007ba <gets>:

char*
gets(char *buf, int max)
{
 7ba:	711d                	addi	sp,sp,-96
 7bc:	ec86                	sd	ra,88(sp)
 7be:	e8a2                	sd	s0,80(sp)
 7c0:	e4a6                	sd	s1,72(sp)
 7c2:	e0ca                	sd	s2,64(sp)
 7c4:	fc4e                	sd	s3,56(sp)
 7c6:	f852                	sd	s4,48(sp)
 7c8:	f456                	sd	s5,40(sp)
 7ca:	f05a                	sd	s6,32(sp)
 7cc:	ec5e                	sd	s7,24(sp)
 7ce:	1080                	addi	s0,sp,96
 7d0:	8baa                	mv	s7,a0
 7d2:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 7d4:	892a                	mv	s2,a0
 7d6:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 7d8:	4aa9                	li	s5,10
 7da:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 7dc:	89a6                	mv	s3,s1
 7de:	2485                	addiw	s1,s1,1
 7e0:	0344d663          	bge	s1,s4,80c <gets+0x52>
    cc = read(0, &c, 1);
 7e4:	4605                	li	a2,1
 7e6:	faf40593          	addi	a1,s0,-81
 7ea:	4501                	li	a0,0
 7ec:	1b2000ef          	jal	99e <read>
    if(cc < 1)
 7f0:	00a05e63          	blez	a0,80c <gets+0x52>
    buf[i++] = c;
 7f4:	faf44783          	lbu	a5,-81(s0)
 7f8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 7fc:	01578763          	beq	a5,s5,80a <gets+0x50>
 800:	0905                	addi	s2,s2,1
 802:	fd679de3          	bne	a5,s6,7dc <gets+0x22>
    buf[i++] = c;
 806:	89a6                	mv	s3,s1
 808:	a011                	j	80c <gets+0x52>
 80a:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 80c:	99de                	add	s3,s3,s7
 80e:	00098023          	sb	zero,0(s3)
  return buf;
}
 812:	855e                	mv	a0,s7
 814:	60e6                	ld	ra,88(sp)
 816:	6446                	ld	s0,80(sp)
 818:	64a6                	ld	s1,72(sp)
 81a:	6906                	ld	s2,64(sp)
 81c:	79e2                	ld	s3,56(sp)
 81e:	7a42                	ld	s4,48(sp)
 820:	7aa2                	ld	s5,40(sp)
 822:	7b02                	ld	s6,32(sp)
 824:	6be2                	ld	s7,24(sp)
 826:	6125                	addi	sp,sp,96
 828:	8082                	ret

000000000000082a <stat>:

int
stat(const char *n, struct stat *st)
{
 82a:	1101                	addi	sp,sp,-32
 82c:	ec06                	sd	ra,24(sp)
 82e:	e822                	sd	s0,16(sp)
 830:	e04a                	sd	s2,0(sp)
 832:	1000                	addi	s0,sp,32
 834:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 836:	4581                	li	a1,0
 838:	18e000ef          	jal	9c6 <open>
  if(fd < 0)
 83c:	02054263          	bltz	a0,860 <stat+0x36>
 840:	e426                	sd	s1,8(sp)
 842:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 844:	85ca                	mv	a1,s2
 846:	198000ef          	jal	9de <fstat>
 84a:	892a                	mv	s2,a0
  close(fd);
 84c:	8526                	mv	a0,s1
 84e:	160000ef          	jal	9ae <close>
  return r;
 852:	64a2                	ld	s1,8(sp)
}
 854:	854a                	mv	a0,s2
 856:	60e2                	ld	ra,24(sp)
 858:	6442                	ld	s0,16(sp)
 85a:	6902                	ld	s2,0(sp)
 85c:	6105                	addi	sp,sp,32
 85e:	8082                	ret
    return -1;
 860:	597d                	li	s2,-1
 862:	bfcd                	j	854 <stat+0x2a>

0000000000000864 <atoi>:

int
atoi(const char *s)
{
 864:	1141                	addi	sp,sp,-16
 866:	e422                	sd	s0,8(sp)
 868:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 86a:	00054683          	lbu	a3,0(a0)
 86e:	fd06879b          	addiw	a5,a3,-48
 872:	0ff7f793          	zext.b	a5,a5
 876:	4625                	li	a2,9
 878:	02f66863          	bltu	a2,a5,8a8 <atoi+0x44>
 87c:	872a                	mv	a4,a0
  n = 0;
 87e:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 880:	0705                	addi	a4,a4,1
 882:	0025179b          	slliw	a5,a0,0x2
 886:	9fa9                	addw	a5,a5,a0
 888:	0017979b          	slliw	a5,a5,0x1
 88c:	9fb5                	addw	a5,a5,a3
 88e:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 892:	00074683          	lbu	a3,0(a4)
 896:	fd06879b          	addiw	a5,a3,-48
 89a:	0ff7f793          	zext.b	a5,a5
 89e:	fef671e3          	bgeu	a2,a5,880 <atoi+0x1c>
  return n;
}
 8a2:	6422                	ld	s0,8(sp)
 8a4:	0141                	addi	sp,sp,16
 8a6:	8082                	ret
  n = 0;
 8a8:	4501                	li	a0,0
 8aa:	bfe5                	j	8a2 <atoi+0x3e>

00000000000008ac <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 8ac:	1141                	addi	sp,sp,-16
 8ae:	e422                	sd	s0,8(sp)
 8b0:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 8b2:	02b57463          	bgeu	a0,a1,8da <memmove+0x2e>
    while(n-- > 0)
 8b6:	00c05f63          	blez	a2,8d4 <memmove+0x28>
 8ba:	1602                	slli	a2,a2,0x20
 8bc:	9201                	srli	a2,a2,0x20
 8be:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 8c2:	872a                	mv	a4,a0
      *dst++ = *src++;
 8c4:	0585                	addi	a1,a1,1
 8c6:	0705                	addi	a4,a4,1
 8c8:	fff5c683          	lbu	a3,-1(a1)
 8cc:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 8d0:	fef71ae3          	bne	a4,a5,8c4 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 8d4:	6422                	ld	s0,8(sp)
 8d6:	0141                	addi	sp,sp,16
 8d8:	8082                	ret
    dst += n;
 8da:	00c50733          	add	a4,a0,a2
    src += n;
 8de:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 8e0:	fec05ae3          	blez	a2,8d4 <memmove+0x28>
 8e4:	fff6079b          	addiw	a5,a2,-1
 8e8:	1782                	slli	a5,a5,0x20
 8ea:	9381                	srli	a5,a5,0x20
 8ec:	fff7c793          	not	a5,a5
 8f0:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 8f2:	15fd                	addi	a1,a1,-1
 8f4:	177d                	addi	a4,a4,-1
 8f6:	0005c683          	lbu	a3,0(a1)
 8fa:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 8fe:	fee79ae3          	bne	a5,a4,8f2 <memmove+0x46>
 902:	bfc9                	j	8d4 <memmove+0x28>

0000000000000904 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 904:	1141                	addi	sp,sp,-16
 906:	e422                	sd	s0,8(sp)
 908:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 90a:	ca05                	beqz	a2,93a <memcmp+0x36>
 90c:	fff6069b          	addiw	a3,a2,-1
 910:	1682                	slli	a3,a3,0x20
 912:	9281                	srli	a3,a3,0x20
 914:	0685                	addi	a3,a3,1
 916:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 918:	00054783          	lbu	a5,0(a0)
 91c:	0005c703          	lbu	a4,0(a1)
 920:	00e79863          	bne	a5,a4,930 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 924:	0505                	addi	a0,a0,1
    p2++;
 926:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 928:	fed518e3          	bne	a0,a3,918 <memcmp+0x14>
  }
  return 0;
 92c:	4501                	li	a0,0
 92e:	a019                	j	934 <memcmp+0x30>
      return *p1 - *p2;
 930:	40e7853b          	subw	a0,a5,a4
}
 934:	6422                	ld	s0,8(sp)
 936:	0141                	addi	sp,sp,16
 938:	8082                	ret
  return 0;
 93a:	4501                	li	a0,0
 93c:	bfe5                	j	934 <memcmp+0x30>

000000000000093e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 93e:	1141                	addi	sp,sp,-16
 940:	e406                	sd	ra,8(sp)
 942:	e022                	sd	s0,0(sp)
 944:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 946:	f67ff0ef          	jal	8ac <memmove>
}
 94a:	60a2                	ld	ra,8(sp)
 94c:	6402                	ld	s0,0(sp)
 94e:	0141                	addi	sp,sp,16
 950:	8082                	ret

0000000000000952 <sbrk>:

char *
sbrk(int n) {
 952:	1141                	addi	sp,sp,-16
 954:	e406                	sd	ra,8(sp)
 956:	e022                	sd	s0,0(sp)
 958:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 95a:	4585                	li	a1,1
 95c:	0b2000ef          	jal	a0e <sys_sbrk>
}
 960:	60a2                	ld	ra,8(sp)
 962:	6402                	ld	s0,0(sp)
 964:	0141                	addi	sp,sp,16
 966:	8082                	ret

0000000000000968 <sbrklazy>:

char *
sbrklazy(int n) {
 968:	1141                	addi	sp,sp,-16
 96a:	e406                	sd	ra,8(sp)
 96c:	e022                	sd	s0,0(sp)
 96e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 970:	4589                	li	a1,2
 972:	09c000ef          	jal	a0e <sys_sbrk>
}
 976:	60a2                	ld	ra,8(sp)
 978:	6402                	ld	s0,0(sp)
 97a:	0141                	addi	sp,sp,16
 97c:	8082                	ret

000000000000097e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 97e:	4885                	li	a7,1
 ecall
 980:	00000073          	ecall
 ret
 984:	8082                	ret

0000000000000986 <exit>:
.global exit
exit:
 li a7, SYS_exit
 986:	4889                	li	a7,2
 ecall
 988:	00000073          	ecall
 ret
 98c:	8082                	ret

000000000000098e <wait>:
.global wait
wait:
 li a7, SYS_wait
 98e:	488d                	li	a7,3
 ecall
 990:	00000073          	ecall
 ret
 994:	8082                	ret

0000000000000996 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 996:	4891                	li	a7,4
 ecall
 998:	00000073          	ecall
 ret
 99c:	8082                	ret

000000000000099e <read>:
.global read
read:
 li a7, SYS_read
 99e:	4895                	li	a7,5
 ecall
 9a0:	00000073          	ecall
 ret
 9a4:	8082                	ret

00000000000009a6 <write>:
.global write
write:
 li a7, SYS_write
 9a6:	48c1                	li	a7,16
 ecall
 9a8:	00000073          	ecall
 ret
 9ac:	8082                	ret

00000000000009ae <close>:
.global close
close:
 li a7, SYS_close
 9ae:	48d5                	li	a7,21
 ecall
 9b0:	00000073          	ecall
 ret
 9b4:	8082                	ret

00000000000009b6 <kill>:
.global kill
kill:
 li a7, SYS_kill
 9b6:	4899                	li	a7,6
 ecall
 9b8:	00000073          	ecall
 ret
 9bc:	8082                	ret

00000000000009be <exec>:
.global exec
exec:
 li a7, SYS_exec
 9be:	489d                	li	a7,7
 ecall
 9c0:	00000073          	ecall
 ret
 9c4:	8082                	ret

00000000000009c6 <open>:
.global open
open:
 li a7, SYS_open
 9c6:	48bd                	li	a7,15
 ecall
 9c8:	00000073          	ecall
 ret
 9cc:	8082                	ret

00000000000009ce <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 9ce:	48c5                	li	a7,17
 ecall
 9d0:	00000073          	ecall
 ret
 9d4:	8082                	ret

00000000000009d6 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 9d6:	48c9                	li	a7,18
 ecall
 9d8:	00000073          	ecall
 ret
 9dc:	8082                	ret

00000000000009de <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 9de:	48a1                	li	a7,8
 ecall
 9e0:	00000073          	ecall
 ret
 9e4:	8082                	ret

00000000000009e6 <link>:
.global link
link:
 li a7, SYS_link
 9e6:	48cd                	li	a7,19
 ecall
 9e8:	00000073          	ecall
 ret
 9ec:	8082                	ret

00000000000009ee <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 9ee:	48d1                	li	a7,20
 ecall
 9f0:	00000073          	ecall
 ret
 9f4:	8082                	ret

00000000000009f6 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 9f6:	48a5                	li	a7,9
 ecall
 9f8:	00000073          	ecall
 ret
 9fc:	8082                	ret

00000000000009fe <dup>:
.global dup
dup:
 li a7, SYS_dup
 9fe:	48a9                	li	a7,10
 ecall
 a00:	00000073          	ecall
 ret
 a04:	8082                	ret

0000000000000a06 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 a06:	48ad                	li	a7,11
 ecall
 a08:	00000073          	ecall
 ret
 a0c:	8082                	ret

0000000000000a0e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 a0e:	48b1                	li	a7,12
 ecall
 a10:	00000073          	ecall
 ret
 a14:	8082                	ret

0000000000000a16 <pause>:
.global pause
pause:
 li a7, SYS_pause
 a16:	48b5                	li	a7,13
 ecall
 a18:	00000073          	ecall
 ret
 a1c:	8082                	ret

0000000000000a1e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 a1e:	48b9                	li	a7,14
 ecall
 a20:	00000073          	ecall
 ret
 a24:	8082                	ret

0000000000000a26 <memstat>:
.global memstat
memstat:
 li a7, SYS_memstat
 a26:	48d9                	li	a7,22
 ecall
 a28:	00000073          	ecall
 ret
 a2c:	8082                	ret

0000000000000a2e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 a2e:	1101                	addi	sp,sp,-32
 a30:	ec06                	sd	ra,24(sp)
 a32:	e822                	sd	s0,16(sp)
 a34:	1000                	addi	s0,sp,32
 a36:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 a3a:	4605                	li	a2,1
 a3c:	fef40593          	addi	a1,s0,-17
 a40:	f67ff0ef          	jal	9a6 <write>
}
 a44:	60e2                	ld	ra,24(sp)
 a46:	6442                	ld	s0,16(sp)
 a48:	6105                	addi	sp,sp,32
 a4a:	8082                	ret

0000000000000a4c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 a4c:	715d                	addi	sp,sp,-80
 a4e:	e486                	sd	ra,72(sp)
 a50:	e0a2                	sd	s0,64(sp)
 a52:	f84a                	sd	s2,48(sp)
 a54:	0880                	addi	s0,sp,80
 a56:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 a58:	c299                	beqz	a3,a5e <printint+0x12>
 a5a:	0805c363          	bltz	a1,ae0 <printint+0x94>
  neg = 0;
 a5e:	4881                	li	a7,0
 a60:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 a64:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 a66:	00001517          	auipc	a0,0x1
 a6a:	f4a50513          	addi	a0,a0,-182 # 19b0 <digits>
 a6e:	883e                	mv	a6,a5
 a70:	2785                	addiw	a5,a5,1
 a72:	02c5f733          	remu	a4,a1,a2
 a76:	972a                	add	a4,a4,a0
 a78:	00074703          	lbu	a4,0(a4)
 a7c:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 a80:	872e                	mv	a4,a1
 a82:	02c5d5b3          	divu	a1,a1,a2
 a86:	0685                	addi	a3,a3,1
 a88:	fec773e3          	bgeu	a4,a2,a6e <printint+0x22>
  if(neg)
 a8c:	00088b63          	beqz	a7,aa2 <printint+0x56>
    buf[i++] = '-';
 a90:	fd078793          	addi	a5,a5,-48
 a94:	97a2                	add	a5,a5,s0
 a96:	02d00713          	li	a4,45
 a9a:	fee78423          	sb	a4,-24(a5)
 a9e:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 aa2:	02f05a63          	blez	a5,ad6 <printint+0x8a>
 aa6:	fc26                	sd	s1,56(sp)
 aa8:	f44e                	sd	s3,40(sp)
 aaa:	fb840713          	addi	a4,s0,-72
 aae:	00f704b3          	add	s1,a4,a5
 ab2:	fff70993          	addi	s3,a4,-1
 ab6:	99be                	add	s3,s3,a5
 ab8:	37fd                	addiw	a5,a5,-1
 aba:	1782                	slli	a5,a5,0x20
 abc:	9381                	srli	a5,a5,0x20
 abe:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 ac2:	fff4c583          	lbu	a1,-1(s1)
 ac6:	854a                	mv	a0,s2
 ac8:	f67ff0ef          	jal	a2e <putc>
  while(--i >= 0)
 acc:	14fd                	addi	s1,s1,-1
 ace:	ff349ae3          	bne	s1,s3,ac2 <printint+0x76>
 ad2:	74e2                	ld	s1,56(sp)
 ad4:	79a2                	ld	s3,40(sp)
}
 ad6:	60a6                	ld	ra,72(sp)
 ad8:	6406                	ld	s0,64(sp)
 ada:	7942                	ld	s2,48(sp)
 adc:	6161                	addi	sp,sp,80
 ade:	8082                	ret
    x = -xx;
 ae0:	40b005b3          	neg	a1,a1
    neg = 1;
 ae4:	4885                	li	a7,1
    x = -xx;
 ae6:	bfad                	j	a60 <printint+0x14>

0000000000000ae8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 ae8:	711d                	addi	sp,sp,-96
 aea:	ec86                	sd	ra,88(sp)
 aec:	e8a2                	sd	s0,80(sp)
 aee:	e0ca                	sd	s2,64(sp)
 af0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 af2:	0005c903          	lbu	s2,0(a1)
 af6:	28090663          	beqz	s2,d82 <vprintf+0x29a>
 afa:	e4a6                	sd	s1,72(sp)
 afc:	fc4e                	sd	s3,56(sp)
 afe:	f852                	sd	s4,48(sp)
 b00:	f456                	sd	s5,40(sp)
 b02:	f05a                	sd	s6,32(sp)
 b04:	ec5e                	sd	s7,24(sp)
 b06:	e862                	sd	s8,16(sp)
 b08:	e466                	sd	s9,8(sp)
 b0a:	8b2a                	mv	s6,a0
 b0c:	8a2e                	mv	s4,a1
 b0e:	8bb2                	mv	s7,a2
  state = 0;
 b10:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 b12:	4481                	li	s1,0
 b14:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 b16:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 b1a:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 b1e:	06c00c93          	li	s9,108
 b22:	a005                	j	b42 <vprintf+0x5a>
        putc(fd, c0);
 b24:	85ca                	mv	a1,s2
 b26:	855a                	mv	a0,s6
 b28:	f07ff0ef          	jal	a2e <putc>
 b2c:	a019                	j	b32 <vprintf+0x4a>
    } else if(state == '%'){
 b2e:	03598263          	beq	s3,s5,b52 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 b32:	2485                	addiw	s1,s1,1
 b34:	8726                	mv	a4,s1
 b36:	009a07b3          	add	a5,s4,s1
 b3a:	0007c903          	lbu	s2,0(a5)
 b3e:	22090a63          	beqz	s2,d72 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 b42:	0009079b          	sext.w	a5,s2
    if(state == 0){
 b46:	fe0994e3          	bnez	s3,b2e <vprintf+0x46>
      if(c0 == '%'){
 b4a:	fd579de3          	bne	a5,s5,b24 <vprintf+0x3c>
        state = '%';
 b4e:	89be                	mv	s3,a5
 b50:	b7cd                	j	b32 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 b52:	00ea06b3          	add	a3,s4,a4
 b56:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 b5a:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 b5c:	c681                	beqz	a3,b64 <vprintf+0x7c>
 b5e:	9752                	add	a4,a4,s4
 b60:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 b64:	05878363          	beq	a5,s8,baa <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 b68:	05978d63          	beq	a5,s9,bc2 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 b6c:	07500713          	li	a4,117
 b70:	0ee78763          	beq	a5,a4,c5e <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 b74:	07800713          	li	a4,120
 b78:	12e78963          	beq	a5,a4,caa <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 b7c:	07000713          	li	a4,112
 b80:	14e78e63          	beq	a5,a4,cdc <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 b84:	06300713          	li	a4,99
 b88:	18e78e63          	beq	a5,a4,d24 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 b8c:	07300713          	li	a4,115
 b90:	1ae78463          	beq	a5,a4,d38 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 b94:	02500713          	li	a4,37
 b98:	04e79563          	bne	a5,a4,be2 <vprintf+0xfa>
        putc(fd, '%');
 b9c:	02500593          	li	a1,37
 ba0:	855a                	mv	a0,s6
 ba2:	e8dff0ef          	jal	a2e <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 ba6:	4981                	li	s3,0
 ba8:	b769                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 baa:	008b8913          	addi	s2,s7,8
 bae:	4685                	li	a3,1
 bb0:	4629                	li	a2,10
 bb2:	000ba583          	lw	a1,0(s7)
 bb6:	855a                	mv	a0,s6
 bb8:	e95ff0ef          	jal	a4c <printint>
 bbc:	8bca                	mv	s7,s2
      state = 0;
 bbe:	4981                	li	s3,0
 bc0:	bf8d                	j	b32 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 bc2:	06400793          	li	a5,100
 bc6:	02f68963          	beq	a3,a5,bf8 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 bca:	06c00793          	li	a5,108
 bce:	04f68263          	beq	a3,a5,c12 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 bd2:	07500793          	li	a5,117
 bd6:	0af68063          	beq	a3,a5,c76 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 bda:	07800793          	li	a5,120
 bde:	0ef68263          	beq	a3,a5,cc2 <vprintf+0x1da>
        putc(fd, '%');
 be2:	02500593          	li	a1,37
 be6:	855a                	mv	a0,s6
 be8:	e47ff0ef          	jal	a2e <putc>
        putc(fd, c0);
 bec:	85ca                	mv	a1,s2
 bee:	855a                	mv	a0,s6
 bf0:	e3fff0ef          	jal	a2e <putc>
      state = 0;
 bf4:	4981                	li	s3,0
 bf6:	bf35                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 bf8:	008b8913          	addi	s2,s7,8
 bfc:	4685                	li	a3,1
 bfe:	4629                	li	a2,10
 c00:	000bb583          	ld	a1,0(s7)
 c04:	855a                	mv	a0,s6
 c06:	e47ff0ef          	jal	a4c <printint>
        i += 1;
 c0a:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 c0c:	8bca                	mv	s7,s2
      state = 0;
 c0e:	4981                	li	s3,0
        i += 1;
 c10:	b70d                	j	b32 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 c12:	06400793          	li	a5,100
 c16:	02f60763          	beq	a2,a5,c44 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 c1a:	07500793          	li	a5,117
 c1e:	06f60963          	beq	a2,a5,c90 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 c22:	07800793          	li	a5,120
 c26:	faf61ee3          	bne	a2,a5,be2 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 c2a:	008b8913          	addi	s2,s7,8
 c2e:	4681                	li	a3,0
 c30:	4641                	li	a2,16
 c32:	000bb583          	ld	a1,0(s7)
 c36:	855a                	mv	a0,s6
 c38:	e15ff0ef          	jal	a4c <printint>
        i += 2;
 c3c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 c3e:	8bca                	mv	s7,s2
      state = 0;
 c40:	4981                	li	s3,0
        i += 2;
 c42:	bdc5                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 c44:	008b8913          	addi	s2,s7,8
 c48:	4685                	li	a3,1
 c4a:	4629                	li	a2,10
 c4c:	000bb583          	ld	a1,0(s7)
 c50:	855a                	mv	a0,s6
 c52:	dfbff0ef          	jal	a4c <printint>
        i += 2;
 c56:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 c58:	8bca                	mv	s7,s2
      state = 0;
 c5a:	4981                	li	s3,0
        i += 2;
 c5c:	bdd9                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 c5e:	008b8913          	addi	s2,s7,8
 c62:	4681                	li	a3,0
 c64:	4629                	li	a2,10
 c66:	000be583          	lwu	a1,0(s7)
 c6a:	855a                	mv	a0,s6
 c6c:	de1ff0ef          	jal	a4c <printint>
 c70:	8bca                	mv	s7,s2
      state = 0;
 c72:	4981                	li	s3,0
 c74:	bd7d                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 c76:	008b8913          	addi	s2,s7,8
 c7a:	4681                	li	a3,0
 c7c:	4629                	li	a2,10
 c7e:	000bb583          	ld	a1,0(s7)
 c82:	855a                	mv	a0,s6
 c84:	dc9ff0ef          	jal	a4c <printint>
        i += 1;
 c88:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 c8a:	8bca                	mv	s7,s2
      state = 0;
 c8c:	4981                	li	s3,0
        i += 1;
 c8e:	b555                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 c90:	008b8913          	addi	s2,s7,8
 c94:	4681                	li	a3,0
 c96:	4629                	li	a2,10
 c98:	000bb583          	ld	a1,0(s7)
 c9c:	855a                	mv	a0,s6
 c9e:	dafff0ef          	jal	a4c <printint>
        i += 2;
 ca2:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 ca4:	8bca                	mv	s7,s2
      state = 0;
 ca6:	4981                	li	s3,0
        i += 2;
 ca8:	b569                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 caa:	008b8913          	addi	s2,s7,8
 cae:	4681                	li	a3,0
 cb0:	4641                	li	a2,16
 cb2:	000be583          	lwu	a1,0(s7)
 cb6:	855a                	mv	a0,s6
 cb8:	d95ff0ef          	jal	a4c <printint>
 cbc:	8bca                	mv	s7,s2
      state = 0;
 cbe:	4981                	li	s3,0
 cc0:	bd8d                	j	b32 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 cc2:	008b8913          	addi	s2,s7,8
 cc6:	4681                	li	a3,0
 cc8:	4641                	li	a2,16
 cca:	000bb583          	ld	a1,0(s7)
 cce:	855a                	mv	a0,s6
 cd0:	d7dff0ef          	jal	a4c <printint>
        i += 1;
 cd4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 cd6:	8bca                	mv	s7,s2
      state = 0;
 cd8:	4981                	li	s3,0
        i += 1;
 cda:	bda1                	j	b32 <vprintf+0x4a>
 cdc:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 cde:	008b8d13          	addi	s10,s7,8
 ce2:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 ce6:	03000593          	li	a1,48
 cea:	855a                	mv	a0,s6
 cec:	d43ff0ef          	jal	a2e <putc>
  putc(fd, 'x');
 cf0:	07800593          	li	a1,120
 cf4:	855a                	mv	a0,s6
 cf6:	d39ff0ef          	jal	a2e <putc>
 cfa:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 cfc:	00001b97          	auipc	s7,0x1
 d00:	cb4b8b93          	addi	s7,s7,-844 # 19b0 <digits>
 d04:	03c9d793          	srli	a5,s3,0x3c
 d08:	97de                	add	a5,a5,s7
 d0a:	0007c583          	lbu	a1,0(a5)
 d0e:	855a                	mv	a0,s6
 d10:	d1fff0ef          	jal	a2e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 d14:	0992                	slli	s3,s3,0x4
 d16:	397d                	addiw	s2,s2,-1
 d18:	fe0916e3          	bnez	s2,d04 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 d1c:	8bea                	mv	s7,s10
      state = 0;
 d1e:	4981                	li	s3,0
 d20:	6d02                	ld	s10,0(sp)
 d22:	bd01                	j	b32 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 d24:	008b8913          	addi	s2,s7,8
 d28:	000bc583          	lbu	a1,0(s7)
 d2c:	855a                	mv	a0,s6
 d2e:	d01ff0ef          	jal	a2e <putc>
 d32:	8bca                	mv	s7,s2
      state = 0;
 d34:	4981                	li	s3,0
 d36:	bbf5                	j	b32 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 d38:	008b8993          	addi	s3,s7,8
 d3c:	000bb903          	ld	s2,0(s7)
 d40:	00090f63          	beqz	s2,d5e <vprintf+0x276>
        for(; *s; s++)
 d44:	00094583          	lbu	a1,0(s2)
 d48:	c195                	beqz	a1,d6c <vprintf+0x284>
          putc(fd, *s);
 d4a:	855a                	mv	a0,s6
 d4c:	ce3ff0ef          	jal	a2e <putc>
        for(; *s; s++)
 d50:	0905                	addi	s2,s2,1
 d52:	00094583          	lbu	a1,0(s2)
 d56:	f9f5                	bnez	a1,d4a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 d58:	8bce                	mv	s7,s3
      state = 0;
 d5a:	4981                	li	s3,0
 d5c:	bbd9                	j	b32 <vprintf+0x4a>
          s = "(null)";
 d5e:	00001917          	auipc	s2,0x1
 d62:	c4a90913          	addi	s2,s2,-950 # 19a8 <malloc+0xb3e>
        for(; *s; s++)
 d66:	02800593          	li	a1,40
 d6a:	b7c5                	j	d4a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 d6c:	8bce                	mv	s7,s3
      state = 0;
 d6e:	4981                	li	s3,0
 d70:	b3c9                	j	b32 <vprintf+0x4a>
 d72:	64a6                	ld	s1,72(sp)
 d74:	79e2                	ld	s3,56(sp)
 d76:	7a42                	ld	s4,48(sp)
 d78:	7aa2                	ld	s5,40(sp)
 d7a:	7b02                	ld	s6,32(sp)
 d7c:	6be2                	ld	s7,24(sp)
 d7e:	6c42                	ld	s8,16(sp)
 d80:	6ca2                	ld	s9,8(sp)
    }
  }
}
 d82:	60e6                	ld	ra,88(sp)
 d84:	6446                	ld	s0,80(sp)
 d86:	6906                	ld	s2,64(sp)
 d88:	6125                	addi	sp,sp,96
 d8a:	8082                	ret

0000000000000d8c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 d8c:	715d                	addi	sp,sp,-80
 d8e:	ec06                	sd	ra,24(sp)
 d90:	e822                	sd	s0,16(sp)
 d92:	1000                	addi	s0,sp,32
 d94:	e010                	sd	a2,0(s0)
 d96:	e414                	sd	a3,8(s0)
 d98:	e818                	sd	a4,16(s0)
 d9a:	ec1c                	sd	a5,24(s0)
 d9c:	03043023          	sd	a6,32(s0)
 da0:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 da4:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 da8:	8622                	mv	a2,s0
 daa:	d3fff0ef          	jal	ae8 <vprintf>
}
 dae:	60e2                	ld	ra,24(sp)
 db0:	6442                	ld	s0,16(sp)
 db2:	6161                	addi	sp,sp,80
 db4:	8082                	ret

0000000000000db6 <printf>:

void
printf(const char *fmt, ...)
{
 db6:	711d                	addi	sp,sp,-96
 db8:	ec06                	sd	ra,24(sp)
 dba:	e822                	sd	s0,16(sp)
 dbc:	1000                	addi	s0,sp,32
 dbe:	e40c                	sd	a1,8(s0)
 dc0:	e810                	sd	a2,16(s0)
 dc2:	ec14                	sd	a3,24(s0)
 dc4:	f018                	sd	a4,32(s0)
 dc6:	f41c                	sd	a5,40(s0)
 dc8:	03043823          	sd	a6,48(s0)
 dcc:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 dd0:	00840613          	addi	a2,s0,8
 dd4:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 dd8:	85aa                	mv	a1,a0
 dda:	4505                	li	a0,1
 ddc:	d0dff0ef          	jal	ae8 <vprintf>
}
 de0:	60e2                	ld	ra,24(sp)
 de2:	6442                	ld	s0,16(sp)
 de4:	6125                	addi	sp,sp,96
 de6:	8082                	ret

0000000000000de8 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 de8:	1141                	addi	sp,sp,-16
 dea:	e422                	sd	s0,8(sp)
 dec:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 dee:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 df2:	00001797          	auipc	a5,0x1
 df6:	2167b783          	ld	a5,534(a5) # 2008 <freep>
 dfa:	a02d                	j	e24 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 dfc:	4618                	lw	a4,8(a2)
 dfe:	9f2d                	addw	a4,a4,a1
 e00:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 e04:	6398                	ld	a4,0(a5)
 e06:	6310                	ld	a2,0(a4)
 e08:	a83d                	j	e46 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 e0a:	ff852703          	lw	a4,-8(a0)
 e0e:	9f31                	addw	a4,a4,a2
 e10:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 e12:	ff053683          	ld	a3,-16(a0)
 e16:	a091                	j	e5a <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 e18:	6398                	ld	a4,0(a5)
 e1a:	00e7e463          	bltu	a5,a4,e22 <free+0x3a>
 e1e:	00e6ea63          	bltu	a3,a4,e32 <free+0x4a>
{
 e22:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 e24:	fed7fae3          	bgeu	a5,a3,e18 <free+0x30>
 e28:	6398                	ld	a4,0(a5)
 e2a:	00e6e463          	bltu	a3,a4,e32 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 e2e:	fee7eae3          	bltu	a5,a4,e22 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 e32:	ff852583          	lw	a1,-8(a0)
 e36:	6390                	ld	a2,0(a5)
 e38:	02059813          	slli	a6,a1,0x20
 e3c:	01c85713          	srli	a4,a6,0x1c
 e40:	9736                	add	a4,a4,a3
 e42:	fae60de3          	beq	a2,a4,dfc <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 e46:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 e4a:	4790                	lw	a2,8(a5)
 e4c:	02061593          	slli	a1,a2,0x20
 e50:	01c5d713          	srli	a4,a1,0x1c
 e54:	973e                	add	a4,a4,a5
 e56:	fae68ae3          	beq	a3,a4,e0a <free+0x22>
    p->s.ptr = bp->s.ptr;
 e5a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 e5c:	00001717          	auipc	a4,0x1
 e60:	1af73623          	sd	a5,428(a4) # 2008 <freep>
}
 e64:	6422                	ld	s0,8(sp)
 e66:	0141                	addi	sp,sp,16
 e68:	8082                	ret

0000000000000e6a <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 e6a:	7139                	addi	sp,sp,-64
 e6c:	fc06                	sd	ra,56(sp)
 e6e:	f822                	sd	s0,48(sp)
 e70:	f426                	sd	s1,40(sp)
 e72:	ec4e                	sd	s3,24(sp)
 e74:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 e76:	02051493          	slli	s1,a0,0x20
 e7a:	9081                	srli	s1,s1,0x20
 e7c:	04bd                	addi	s1,s1,15
 e7e:	8091                	srli	s1,s1,0x4
 e80:	0014899b          	addiw	s3,s1,1
 e84:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 e86:	00001517          	auipc	a0,0x1
 e8a:	18253503          	ld	a0,386(a0) # 2008 <freep>
 e8e:	c915                	beqz	a0,ec2 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 e90:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 e92:	4798                	lw	a4,8(a5)
 e94:	08977a63          	bgeu	a4,s1,f28 <malloc+0xbe>
 e98:	f04a                	sd	s2,32(sp)
 e9a:	e852                	sd	s4,16(sp)
 e9c:	e456                	sd	s5,8(sp)
 e9e:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 ea0:	8a4e                	mv	s4,s3
 ea2:	0009871b          	sext.w	a4,s3
 ea6:	6685                	lui	a3,0x1
 ea8:	00d77363          	bgeu	a4,a3,eae <malloc+0x44>
 eac:	6a05                	lui	s4,0x1
 eae:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 eb2:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 eb6:	00001917          	auipc	s2,0x1
 eba:	15290913          	addi	s2,s2,338 # 2008 <freep>
  if(p == SBRK_ERROR)
 ebe:	5afd                	li	s5,-1
 ec0:	a081                	j	f00 <malloc+0x96>
 ec2:	f04a                	sd	s2,32(sp)
 ec4:	e852                	sd	s4,16(sp)
 ec6:	e456                	sd	s5,8(sp)
 ec8:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 eca:	00001797          	auipc	a5,0x1
 ece:	14678793          	addi	a5,a5,326 # 2010 <base>
 ed2:	00001717          	auipc	a4,0x1
 ed6:	12f73b23          	sd	a5,310(a4) # 2008 <freep>
 eda:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 edc:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 ee0:	b7c1                	j	ea0 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 ee2:	6398                	ld	a4,0(a5)
 ee4:	e118                	sd	a4,0(a0)
 ee6:	a8a9                	j	f40 <malloc+0xd6>
  hp->s.size = nu;
 ee8:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 eec:	0541                	addi	a0,a0,16
 eee:	efbff0ef          	jal	de8 <free>
  return freep;
 ef2:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 ef6:	c12d                	beqz	a0,f58 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 ef8:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 efa:	4798                	lw	a4,8(a5)
 efc:	02977263          	bgeu	a4,s1,f20 <malloc+0xb6>
    if(p == freep)
 f00:	00093703          	ld	a4,0(s2)
 f04:	853e                	mv	a0,a5
 f06:	fef719e3          	bne	a4,a5,ef8 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 f0a:	8552                	mv	a0,s4
 f0c:	a47ff0ef          	jal	952 <sbrk>
  if(p == SBRK_ERROR)
 f10:	fd551ce3          	bne	a0,s5,ee8 <malloc+0x7e>
        return 0;
 f14:	4501                	li	a0,0
 f16:	7902                	ld	s2,32(sp)
 f18:	6a42                	ld	s4,16(sp)
 f1a:	6aa2                	ld	s5,8(sp)
 f1c:	6b02                	ld	s6,0(sp)
 f1e:	a03d                	j	f4c <malloc+0xe2>
 f20:	7902                	ld	s2,32(sp)
 f22:	6a42                	ld	s4,16(sp)
 f24:	6aa2                	ld	s5,8(sp)
 f26:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 f28:	fae48de3          	beq	s1,a4,ee2 <malloc+0x78>
        p->s.size -= nunits;
 f2c:	4137073b          	subw	a4,a4,s3
 f30:	c798                	sw	a4,8(a5)
        p += p->s.size;
 f32:	02071693          	slli	a3,a4,0x20
 f36:	01c6d713          	srli	a4,a3,0x1c
 f3a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 f3c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 f40:	00001717          	auipc	a4,0x1
 f44:	0ca73423          	sd	a0,200(a4) # 2008 <freep>
      return (void*)(p + 1);
 f48:	01078513          	addi	a0,a5,16
  }
}
 f4c:	70e2                	ld	ra,56(sp)
 f4e:	7442                	ld	s0,48(sp)
 f50:	74a2                	ld	s1,40(sp)
 f52:	69e2                	ld	s3,24(sp)
 f54:	6121                	addi	sp,sp,64
 f56:	8082                	ret
 f58:	7902                	ld	s2,32(sp)
 f5a:	6a42                	ld	s4,16(sp)
 f5c:	6aa2                	ld	s5,8(sp)
 f5e:	6b02                	ld	s6,0(sp)
 f60:	b7f5                	j	f4c <malloc+0xe2>
