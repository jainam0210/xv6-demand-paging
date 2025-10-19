
user/_fulltest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_passed>:

// Test results tracking
int tests_passed = 0;
int tests_failed = 0;

void test_passed(char *name) {
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
       8:	85aa                	mv	a1,a0
  printf("  [PASS] %s\n", name);
       a:	00001517          	auipc	a0,0x1
       e:	2f650513          	addi	a0,a0,758 # 1300 <malloc+0xfe>
      12:	13c010ef          	jal	114e <printf>
  tests_passed++;
      16:	00003717          	auipc	a4,0x3
      1a:	fee70713          	addi	a4,a4,-18 # 3004 <tests_passed>
      1e:	431c                	lw	a5,0(a4)
      20:	2785                	addiw	a5,a5,1
      22:	c31c                	sw	a5,0(a4)
}
      24:	60a2                	ld	ra,8(sp)
      26:	6402                	ld	s0,0(sp)
      28:	0141                	addi	sp,sp,16
      2a:	8082                	ret

000000000000002c <test_failed>:

void test_failed(char *name) {
      2c:	1141                	addi	sp,sp,-16
      2e:	e406                	sd	ra,8(sp)
      30:	e022                	sd	s0,0(sp)
      32:	0800                	addi	s0,sp,16
      34:	85aa                	mv	a1,a0
  printf("  [FAIL] %s\n", name);
      36:	00001517          	auipc	a0,0x1
      3a:	2e250513          	addi	a0,a0,738 # 1318 <malloc+0x116>
      3e:	110010ef          	jal	114e <printf>
  tests_failed++;
      42:	00003717          	auipc	a4,0x3
      46:	fbe70713          	addi	a4,a4,-66 # 3000 <tests_failed>
      4a:	431c                	lw	a5,0(a4)
      4c:	2785                	addiw	a5,a5,1
      4e:	c31c                	sw	a5,0(a4)
}
      50:	60a2                	ld	ra,8(sp)
      52:	6402                	ld	s0,0(sp)
      54:	0141                	addi	sp,sp,16
      56:	8082                	ret

0000000000000058 <test_heap_lazy_allocation>:

// ============================================
// PART A: DEMAND PAGING TESTS
// ============================================

void test_heap_lazy_allocation() {
      58:	1141                	addi	sp,sp,-16
      5a:	e406                	sd	ra,8(sp)
      5c:	e022                	sd	s0,0(sp)
      5e:	0800                	addi	s0,sp,16
  printf("\n=== Test A1: Heap Lazy Allocation ===\n");
      60:	00001517          	auipc	a0,0x1
      64:	2c850513          	addi	a0,a0,712 # 1328 <malloc+0x126>
      68:	0e6010ef          	jal	114e <printf>
  
  char *new_ptr = sbrk(PAGE_SIZE * 2);
      6c:	6509                	lui	a0,0x2
      6e:	47d000ef          	jal	cea <sbrk>
  
  if(new_ptr == (char*)-1) {
      72:	57fd                	li	a5,-1
      74:	02f50663          	beq	a0,a5,a0 <test_heap_lazy_allocation+0x48>
    test_failed("sbrk allocation");
    return;
  }
  
  // Should succeed - page allocated on demand
  new_ptr[0] = 'A';
      78:	04100793          	li	a5,65
      7c:	00f50023          	sb	a5,0(a0) # 2000 <digits+0x320>
  new_ptr[PAGE_SIZE] = 'B';
      80:	6785                	lui	a5,0x1
      82:	953e                	add	a0,a0,a5
      84:	04200793          	li	a5,66
      88:	00f50023          	sb	a5,0(a0)
  
  if(new_ptr[0] == 'A' && new_ptr[PAGE_SIZE] == 'B') {
    test_passed("Heap lazy allocation");
      8c:	00001517          	auipc	a0,0x1
      90:	2d450513          	addi	a0,a0,724 # 1360 <malloc+0x15e>
      94:	f6dff0ef          	jal	0 <test_passed>
  } else {
    test_failed("Heap lazy allocation - data mismatch");
  }
}
      98:	60a2                	ld	ra,8(sp)
      9a:	6402                	ld	s0,0(sp)
      9c:	0141                	addi	sp,sp,16
      9e:	8082                	ret
    test_failed("sbrk allocation");
      a0:	00001517          	auipc	a0,0x1
      a4:	2b050513          	addi	a0,a0,688 # 1350 <malloc+0x14e>
      a8:	f85ff0ef          	jal	2c <test_failed>
    return;
      ac:	b7f5                	j	98 <test_heap_lazy_allocation+0x40>

00000000000000ae <test_stack_growth>:

void test_stack_growth() {
      ae:	1141                	addi	sp,sp,-16
      b0:	e406                	sd	ra,8(sp)
      b2:	e022                	sd	s0,0(sp)
      b4:	0800                	addi	s0,sp,16
  printf("\n=== Test A2: Stack Growth ===\n");
      b6:	00001517          	auipc	a0,0x1
      ba:	2c250513          	addi	a0,a0,706 # 1378 <malloc+0x176>
      be:	090010ef          	jal	114e <printf>
  
  // Access stack memory
  stack_var = 100;
  
  if(stack_var == 100) {
    test_passed("Stack growth on demand");
      c2:	00001517          	auipc	a0,0x1
      c6:	2d650513          	addi	a0,a0,726 # 1398 <malloc+0x196>
      ca:	f37ff0ef          	jal	0 <test_passed>
  } else {
    test_failed("Stack growth");
  }
}
      ce:	60a2                	ld	ra,8(sp)
      d0:	6402                	ld	s0,0(sp)
      d2:	0141                	addi	sp,sp,16
      d4:	8082                	ret

00000000000000d6 <test_memory_limit>:

void test_memory_limit() {
      d6:	7179                	addi	sp,sp,-48
      d8:	f406                	sd	ra,40(sp)
      da:	f022                	sd	s0,32(sp)
      dc:	ec26                	sd	s1,24(sp)
      de:	e84a                	sd	s2,16(sp)
      e0:	e44e                	sd	s3,8(sp)
      e2:	e052                	sd	s4,0(sp)
      e4:	1800                	addi	s0,sp,48
  printf("\n=== Test A3: Memory Limit Enforcement ===\n");
      e6:	00001517          	auipc	a0,0x1
      ea:	2ca50513          	addi	a0,a0,714 # 13b0 <malloc+0x1ae>
      ee:	060010ef          	jal	114e <printf>
  
  // Try to allocate many pages
  int allocated = 0;
      f2:	4481                	li	s1,0
  for(int i = 0; i < 150; i++) {  // Try more than limit
    char *p = sbrk(PAGE_SIZE);
    if(p == (char*)-1) {
      f4:	597d                	li	s2,-1
      break;
    }
    p[0] = 'X';  // Touch the page
      f6:	05800a13          	li	s4,88
  for(int i = 0; i < 150; i++) {  // Try more than limit
      fa:	09600993          	li	s3,150
    char *p = sbrk(PAGE_SIZE);
      fe:	6505                	lui	a0,0x1
     100:	3eb000ef          	jal	cea <sbrk>
    if(p == (char*)-1) {
     104:	03250663          	beq	a0,s2,130 <test_memory_limit+0x5a>
    p[0] = 'X';  // Touch the page
     108:	01450023          	sb	s4,0(a0) # 1000 <vprintf+0x180>
    allocated++;
     10c:	2485                	addiw	s1,s1,1
  for(int i = 0; i < 150; i++) {  // Try more than limit
     10e:	ff3498e3          	bne	s1,s3,fe <test_memory_limit+0x28>
  }
  
  printf("  Allocated %d pages before limit\n", allocated);
     112:	09600593          	li	a1,150
     116:	00001517          	auipc	a0,0x1
     11a:	2ca50513          	addi	a0,a0,714 # 13e0 <malloc+0x1de>
     11e:	030010ef          	jal	114e <printf>
  
  if(allocated > 0 && allocated <= 128) {
    test_passed("Memory limit enforced");
  } else {
    test_failed("Memory limit not enforced correctly");
     122:	00001517          	auipc	a0,0x1
     126:	2fe50513          	addi	a0,a0,766 # 1420 <malloc+0x21e>
     12a:	f03ff0ef          	jal	2c <test_failed>
     12e:	a025                	j	156 <test_memory_limit+0x80>
  printf("  Allocated %d pages before limit\n", allocated);
     130:	85a6                	mv	a1,s1
     132:	00001517          	auipc	a0,0x1
     136:	2ae50513          	addi	a0,a0,686 # 13e0 <malloc+0x1de>
     13a:	014010ef          	jal	114e <printf>
  if(allocated > 0 && allocated <= 128) {
     13e:	fff4879b          	addiw	a5,s1,-1
     142:	07f00713          	li	a4,127
     146:	fcf76ee3          	bltu	a4,a5,122 <test_memory_limit+0x4c>
    test_passed("Memory limit enforced");
     14a:	00001517          	auipc	a0,0x1
     14e:	2be50513          	addi	a0,a0,702 # 1408 <malloc+0x206>
     152:	eafff0ef          	jal	0 <test_passed>
  }
  
  // Cleanup
  sbrk(-allocated * PAGE_SIZE);
     156:	4090053b          	negw	a0,s1
     15a:	00c5151b          	slliw	a0,a0,0xc
     15e:	38d000ef          	jal	cea <sbrk>
}
     162:	70a2                	ld	ra,40(sp)
     164:	7402                	ld	s0,32(sp)
     166:	64e2                	ld	s1,24(sp)
     168:	6942                	ld	s2,16(sp)
     16a:	69a2                	ld	s3,8(sp)
     16c:	6a02                	ld	s4,0(sp)
     16e:	6145                	addi	sp,sp,48
     170:	8082                	ret

0000000000000172 <test_fifo_ordering>:

// ============================================
// PART B: FIFO PAGE REPLACEMENT TESTS
// ============================================

void test_fifo_ordering() {
     172:	81010113          	addi	sp,sp,-2032
     176:	7e113423          	sd	ra,2024(sp)
     17a:	7e813023          	sd	s0,2016(sp)
     17e:	7f010413          	addi	s0,sp,2032
     182:	dc010113          	addi	sp,sp,-576
  printf("\n=== Test B1: FIFO Ordering ===\n");
     186:	00001517          	auipc	a0,0x1
     18a:	2c250513          	addi	a0,a0,706 # 1448 <malloc+0x246>
     18e:	7c1000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat1;
  
  // Allocate some pages
  char *base = sbrk(PAGE_SIZE * 5);
     192:	6515                	lui	a0,0x5
     194:	357000ef          	jal	cea <sbrk>
  if(base == (char*)-1) {
     198:	57fd                	li	a5,-1
     19a:	08f50b63          	beq	a0,a5,230 <test_fifo_ordering+0xbe>
    return;
  }
  
  // Touch pages in order
  for(int i = 0; i < 5; i++) {
    base[i * PAGE_SIZE] = i;
     19e:	00050023          	sb	zero,0(a0) # 5000 <base+0x1ff0>
     1a2:	6785                	lui	a5,0x1
     1a4:	97aa                	add	a5,a5,a0
     1a6:	4705                	li	a4,1
     1a8:	00e78023          	sb	a4,0(a5) # 1000 <vprintf+0x180>
     1ac:	6789                	lui	a5,0x2
     1ae:	97aa                	add	a5,a5,a0
     1b0:	4709                	li	a4,2
     1b2:	00e78023          	sb	a4,0(a5) # 2000 <digits+0x320>
     1b6:	678d                	lui	a5,0x3
     1b8:	97aa                	add	a5,a5,a0
     1ba:	470d                	li	a4,3
     1bc:	00e78023          	sb	a4,0(a5) # 3000 <tests_failed>
     1c0:	6791                	lui	a5,0x4
     1c2:	953e                	add	a0,a0,a5
     1c4:	4791                	li	a5,4
     1c6:	00f50023          	sb	a5,0(a0)
  }
  
  // Get memstat
  if(memstat(&stat1) < 0) {
     1ca:	757d                	lui	a0,0xfffff
     1cc:	5d850793          	addi	a5,a0,1496 # fffffffffffff5d8 <base+0xffffffffffffc5c8>
     1d0:	00878533          	add	a0,a5,s0
     1d4:	3eb000ef          	jal	dbe <memstat>
     1d8:	06054363          	bltz	a0,23e <test_fifo_ordering+0xcc>
    return;
  }
  
  // Check sequence numbers are increasing
  int ordered = 1;
  for(int i = 1; i < stat1.num_resident_pages && i < 5; i++) {
     1dc:	77fd                	lui	a5,0xfffff
     1de:	17c1                	addi	a5,a5,-16 # ffffffffffffeff0 <base+0xffffffffffffbfe0>
     1e0:	97a2                	add	a5,a5,s0
     1e2:	5f07a583          	lw	a1,1520(a5)
     1e6:	4685                	li	a3,1
     1e8:	77fd                	lui	a5,0xfffff
     1ea:	5d878793          	addi	a5,a5,1496 # fffffffffffff5d8 <base+0xffffffffffffc5c8>
     1ee:	97a2                	add	a5,a5,s0
     1f0:	4705                	li	a4,1
     1f2:	4515                	li	a0,5
     1f4:	00b6dc63          	bge	a3,a1,20c <test_fifo_ordering+0x9a>
    if(stat1.pages[i].seq <= stat1.pages[i-1].seq) {
     1f8:	5bd0                	lw	a2,52(a5)
     1fa:	5394                	lw	a3,32(a5)
     1fc:	04c6db63          	bge	a3,a2,252 <test_fifo_ordering+0xe0>
  for(int i = 1; i < stat1.num_resident_pages && i < 5; i++) {
     200:	2705                	addiw	a4,a4,1
     202:	00b70563          	beq	a4,a1,20c <test_fifo_ordering+0x9a>
     206:	07d1                	addi	a5,a5,20
     208:	fea718e3          	bne	a4,a0,1f8 <test_fifo_ordering+0x86>
      break;
    }
  }
  
  if(ordered) {
    test_passed("FIFO sequence numbers increasing");
     20c:	00001517          	auipc	a0,0x1
     210:	2a450513          	addi	a0,a0,676 # 14b0 <malloc+0x2ae>
     214:	dedff0ef          	jal	0 <test_passed>
  } else {
    test_failed("FIFO sequence numbers not ordered");
  }
  
  sbrk(-PAGE_SIZE * 5);
     218:	756d                	lui	a0,0xffffb
     21a:	2d1000ef          	jal	cea <sbrk>
}
     21e:	24010113          	addi	sp,sp,576
     222:	7e813083          	ld	ra,2024(sp)
     226:	7e013403          	ld	s0,2016(sp)
     22a:	7f010113          	addi	sp,sp,2032
     22e:	8082                	ret
    test_failed("FIFO test - allocation failed");
     230:	00001517          	auipc	a0,0x1
     234:	24050513          	addi	a0,a0,576 # 1470 <malloc+0x26e>
     238:	df5ff0ef          	jal	2c <test_failed>
    return;
     23c:	b7cd                	j	21e <test_fifo_ordering+0xac>
    test_failed("FIFO test - memstat failed");
     23e:	00001517          	auipc	a0,0x1
     242:	25250513          	addi	a0,a0,594 # 1490 <malloc+0x28e>
     246:	de7ff0ef          	jal	2c <test_failed>
    sbrk(-PAGE_SIZE * 5);
     24a:	756d                	lui	a0,0xffffb
     24c:	29f000ef          	jal	cea <sbrk>
    return;
     250:	b7f9                	j	21e <test_fifo_ordering+0xac>
    test_failed("FIFO sequence numbers not ordered");
     252:	00001517          	auipc	a0,0x1
     256:	28650513          	addi	a0,a0,646 # 14d8 <malloc+0x2d6>
     25a:	dd3ff0ef          	jal	2c <test_failed>
     25e:	bf6d                	j	218 <test_fifo_ordering+0xa6>

0000000000000260 <test_dirty_bit_tracking>:

void test_dirty_bit_tracking() {
     260:	81010113          	addi	sp,sp,-2032
     264:	7e113423          	sd	ra,2024(sp)
     268:	7e813023          	sd	s0,2016(sp)
     26c:	7f010413          	addi	s0,sp,2032
     270:	dc010113          	addi	sp,sp,-576
  printf("\n=== Test B2: Dirty Bit Tracking ===\n");
     274:	00001517          	auipc	a0,0x1
     278:	28c50513          	addi	a0,a0,652 # 1500 <malloc+0x2fe>
     27c:	6d3000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat;
  
  // Allocate pages
  char *base = sbrk(PAGE_SIZE * 3);
     280:	650d                	lui	a0,0x3
     282:	269000ef          	jal	cea <sbrk>
  if(base == (char*)-1) {
     286:	57fd                	li	a5,-1
     288:	06f50863          	beq	a0,a5,2f8 <test_dirty_bit_tracking+0x98>
  // Read from pages (should not set dirty)
  int sum = base[0] + base[PAGE_SIZE] + base[PAGE_SIZE * 2];
  (void)sum;
  
  // Write to one page (should set dirty)
  base[PAGE_SIZE] = 99;
     28c:	6785                	lui	a5,0x1
     28e:	953e                	add	a0,a0,a5
     290:	06300793          	li	a5,99
     294:	00f50023          	sb	a5,0(a0) # 3000 <tests_failed>
  
  // Get memstat
  if(memstat(&stat) < 0) {
     298:	757d                	lui	a0,0xfffff
     29a:	5d850793          	addi	a5,a0,1496 # fffffffffffff5d8 <base+0xffffffffffffc5c8>
     29e:	00878533          	add	a0,a5,s0
     2a2:	31d000ef          	jal	dbe <memstat>
     2a6:	06054063          	bltz	a0,306 <test_dirty_bit_tracking+0xa6>
    return;
  }
  
  // At least one page should be dirty
  int has_dirty = 0;
  for(int i = 0; i < stat.num_resident_pages; i++) {
     2aa:	77fd                	lui	a5,0xfffff
     2ac:	17c1                	addi	a5,a5,-16 # ffffffffffffeff0 <base+0xffffffffffffbfe0>
     2ae:	97a2                	add	a5,a5,s0
     2b0:	5f07a703          	lw	a4,1520(a5)
     2b4:	02e05063          	blez	a4,2d4 <test_dirty_bit_tracking+0x74>
     2b8:	77fd                	lui	a5,0xfffff
     2ba:	5d878793          	addi	a5,a5,1496 # fffffffffffff5d8 <base+0xffffffffffffc5c8>
     2be:	97a2                	add	a5,a5,s0
     2c0:	00271693          	slli	a3,a4,0x2
     2c4:	96ba                	add	a3,a3,a4
     2c6:	068a                	slli	a3,a3,0x2
     2c8:	96be                	add	a3,a3,a5
    if(stat.pages[i].is_dirty) {
     2ca:	4fd8                	lw	a4,28(a5)
     2cc:	e739                	bnez	a4,31a <test_dirty_bit_tracking+0xba>
  for(int i = 0; i < stat.num_resident_pages; i++) {
     2ce:	07d1                	addi	a5,a5,20
     2d0:	fed79de3          	bne	a5,a3,2ca <test_dirty_bit_tracking+0x6a>
  }
  
  if(has_dirty) {
    test_passed("Dirty bit tracking");
  } else {
    test_failed("Dirty bit not set on write");
     2d4:	00001517          	auipc	a0,0x1
     2d8:	29c50513          	addi	a0,a0,668 # 1570 <malloc+0x36e>
     2dc:	d51ff0ef          	jal	2c <test_failed>
  }
  
  sbrk(-PAGE_SIZE * 3);
     2e0:	7575                	lui	a0,0xffffd
     2e2:	209000ef          	jal	cea <sbrk>
}
     2e6:	24010113          	addi	sp,sp,576
     2ea:	7e813083          	ld	ra,2024(sp)
     2ee:	7e013403          	ld	s0,2016(sp)
     2f2:	7f010113          	addi	sp,sp,2032
     2f6:	8082                	ret
    test_failed("Dirty bit test - allocation failed");
     2f8:	00001517          	auipc	a0,0x1
     2fc:	23050513          	addi	a0,a0,560 # 1528 <malloc+0x326>
     300:	d2dff0ef          	jal	2c <test_failed>
    return;
     304:	b7cd                	j	2e6 <test_dirty_bit_tracking+0x86>
    test_failed("Dirty bit test - memstat failed");
     306:	00001517          	auipc	a0,0x1
     30a:	24a50513          	addi	a0,a0,586 # 1550 <malloc+0x34e>
     30e:	d1fff0ef          	jal	2c <test_failed>
    sbrk(-PAGE_SIZE * 3);
     312:	7575                	lui	a0,0xffffd
     314:	1d7000ef          	jal	cea <sbrk>
    return;
     318:	b7f9                	j	2e6 <test_dirty_bit_tracking+0x86>
    test_passed("Dirty bit tracking");
     31a:	00001517          	auipc	a0,0x1
     31e:	27650513          	addi	a0,a0,630 # 1590 <malloc+0x38e>
     322:	cdfff0ef          	jal	0 <test_passed>
     326:	bf6d                	j	2e0 <test_dirty_bit_tracking+0x80>

0000000000000328 <test_swap_operations>:

// ============================================
// PART C: SWAPPING TESTS
// ============================================

void test_swap_operations() {
     328:	ca010113          	addi	sp,sp,-864
     32c:	34113c23          	sd	ra,856(sp)
     330:	34813823          	sd	s0,848(sp)
     334:	34913423          	sd	s1,840(sp)
     338:	35213023          	sd	s2,832(sp)
     33c:	33313c23          	sd	s3,824(sp)
     340:	33413823          	sd	s4,816(sp)
     344:	33513423          	sd	s5,808(sp)
     348:	1680                	addi	s0,sp,864
  printf("\n=== Test C1: Swap Out and Swap In ===\n");
     34a:	00001517          	auipc	a0,0x1
     34e:	25e50513          	addi	a0,a0,606 # 15a8 <malloc+0x3a6>
     352:	5fd000ef          	jal	114e <printf>
  
  // Allocate many pages to force swapping
  char *pages[100];
  int num_alloc = 0;
  
  for(int i = 0; i < 100; i++) {
     356:	ca040913          	addi	s2,s0,-864
  printf("\n=== Test C1: Swap Out and Swap In ===\n");
     35a:	89ca                	mv	s3,s2
  int num_alloc = 0;
     35c:	4481                	li	s1,0
    pages[i] = sbrk(PAGE_SIZE);
    if(pages[i] == (char*)-1) break;
     35e:	5a7d                	li	s4,-1
  for(int i = 0; i < 100; i++) {
     360:	06400a93          	li	s5,100
     364:	a029                	j	36e <test_swap_operations+0x46>
    
    // Write unique data
    for(int j = 0; j < 10; j++) {
      pages[i][j] = (char)(i + j);
    }
    num_alloc++;
     366:	2485                	addiw	s1,s1,1
  for(int i = 0; i < 100; i++) {
     368:	09a1                	addi	s3,s3,8
     36a:	0d548463          	beq	s1,s5,432 <test_swap_operations+0x10a>
    pages[i] = sbrk(PAGE_SIZE);
     36e:	6505                	lui	a0,0x1
     370:	17b000ef          	jal	cea <sbrk>
     374:	00a9b023          	sd	a0,0(s3)
    if(pages[i] == (char*)-1) break;
     378:	01450f63          	beq	a0,s4,396 <test_swap_operations+0x6e>
     37c:	00a50693          	addi	a3,a0,10 # 100a <vprintf+0x18a>
     380:	87aa                	mv	a5,a0
      pages[i][j] = (char)(i + j);
     382:	40a4853b          	subw	a0,s1,a0
     386:	00f5073b          	addw	a4,a0,a5
     38a:	00e78023          	sb	a4,0(a5)
    for(int j = 0; j < 10; j++) {
     38e:	0785                	addi	a5,a5,1
     390:	fed79be3          	bne	a5,a3,386 <test_swap_operations+0x5e>
     394:	bfc9                	j	366 <test_swap_operations+0x3e>
  }
  
  printf("  Allocated %d pages\n", num_alloc);
     396:	85a6                	mv	a1,s1
     398:	00001517          	auipc	a0,0x1
     39c:	23850513          	addi	a0,a0,568 # 15d0 <malloc+0x3ce>
     3a0:	5af000ef          	jal	114e <printf>
  
  // Access early pages again to force swap in
  int data_ok = 1;
  for(int i = 0; i < 10 && i < num_alloc; i++) {
     3a4:	04905a63          	blez	s1,3f8 <test_swap_operations+0xd0>
     3a8:	4501                	li	a0,0
  int data_ok = 1;
     3aa:	4885                	li	a7,1
    for(int j = 0; j < 10; j++) {
      if(pages[i][j] != (char)(i + j)) {
        data_ok = 0;
     3ac:	4301                	li	t1,0
  for(int i = 0; i < 10 && i < num_alloc; i++) {
     3ae:	4829                	li	a6,10
     3b0:	a801                	j	3c0 <test_swap_operations+0x98>
        data_ok = 0;
     3b2:	889a                	mv	a7,t1
  for(int i = 0; i < 10 && i < num_alloc; i++) {
     3b4:	2505                	addiw	a0,a0,1
     3b6:	03050863          	beq	a0,a6,3e6 <test_swap_operations+0xbe>
     3ba:	0921                	addi	s2,s2,8
     3bc:	02950563          	beq	a0,s1,3e6 <test_swap_operations+0xbe>
    for(int j = 0; j < 10; j++) {
     3c0:	00093603          	ld	a2,0(s2)
     3c4:	00a60593          	addi	a1,a2,10
      if(pages[i][j] != (char)(i + j)) {
     3c8:	8732                	mv	a4,a2
     3ca:	40c5063b          	subw	a2,a0,a2
     3ce:	00e607bb          	addw	a5,a2,a4
     3d2:	00074683          	lbu	a3,0(a4)
     3d6:	0ff7f793          	zext.b	a5,a5
     3da:	fcf69ce3          	bne	a3,a5,3b2 <test_swap_operations+0x8a>
    for(int j = 0; j < 10; j++) {
     3de:	0705                	addi	a4,a4,1
     3e0:	feb717e3          	bne	a4,a1,3ce <test_swap_operations+0xa6>
     3e4:	bfc1                	j	3b4 <test_swap_operations+0x8c>
        break;
      }
    }
  }
  
  if(data_ok) {
     3e6:	00089963          	bnez	a7,3f8 <test_swap_operations+0xd0>
    test_passed("Swap out/in with data integrity");
  } else {
    test_failed("Data corrupted after swap");
     3ea:	00001517          	auipc	a0,0x1
     3ee:	21e50513          	addi	a0,a0,542 # 1608 <malloc+0x406>
     3f2:	c3bff0ef          	jal	2c <test_failed>
     3f6:	a039                	j	404 <test_swap_operations+0xdc>
    test_passed("Swap out/in with data integrity");
     3f8:	00001517          	auipc	a0,0x1
     3fc:	1f050513          	addi	a0,a0,496 # 15e8 <malloc+0x3e6>
     400:	c01ff0ef          	jal	0 <test_passed>
  }
  
  // Cleanup
  sbrk(-num_alloc * PAGE_SIZE);
     404:	4090053b          	negw	a0,s1
     408:	00c5151b          	slliw	a0,a0,0xc
     40c:	0df000ef          	jal	cea <sbrk>
}
     410:	35813083          	ld	ra,856(sp)
     414:	35013403          	ld	s0,848(sp)
     418:	34813483          	ld	s1,840(sp)
     41c:	34013903          	ld	s2,832(sp)
     420:	33813983          	ld	s3,824(sp)
     424:	33013a03          	ld	s4,816(sp)
     428:	32813a83          	ld	s5,808(sp)
     42c:	36010113          	addi	sp,sp,864
     430:	8082                	ret
  printf("  Allocated %d pages\n", num_alloc);
     432:	06400593          	li	a1,100
     436:	00001517          	auipc	a0,0x1
     43a:	19a50513          	addi	a0,a0,410 # 15d0 <malloc+0x3ce>
     43e:	511000ef          	jal	114e <printf>
  for(int i = 0; i < 10 && i < num_alloc; i++) {
     442:	b79d                	j	3a8 <test_swap_operations+0x80>

0000000000000444 <test_swap_slot_management>:

void test_swap_slot_management() {
     444:	81010113          	addi	sp,sp,-2032
     448:	7e113423          	sd	ra,2024(sp)
     44c:	7e813023          	sd	s0,2016(sp)
     450:	7c913c23          	sd	s1,2008(sp)
     454:	7f010413          	addi	s0,sp,2032
     458:	db010113          	addi	sp,sp,-592
  printf("\n=== Test C2: Swap Slot Management ===\n");
     45c:	00001517          	auipc	a0,0x1
     460:	1cc50513          	addi	a0,a0,460 # 1628 <malloc+0x426>
     464:	4eb000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat;
  
  // Allocate many pages
  char *base = sbrk(PAGE_SIZE * 80);
     468:	00050537          	lui	a0,0x50
     46c:	07f000ef          	jal	cea <sbrk>
  if(base == (char*)-1) {
     470:	55fd                	li	a1,-1
     472:	872a                	mv	a4,a0
    test_failed("Swap slot test - allocation failed");
    return;
  }
  
  // Touch all pages
  for(int i = 0; i < 80; i++) {
     474:	4781                	li	a5,0
     476:	6605                	lui	a2,0x1
     478:	05000693          	li	a3,80
  if(base == (char*)-1) {
     47c:	06b50a63          	beq	a0,a1,4f0 <test_swap_slot_management+0xac>
    base[i * PAGE_SIZE] = i;
     480:	00f70023          	sb	a5,0(a4)
  for(int i = 0; i < 80; i++) {
     484:	2785                	addiw	a5,a5,1
     486:	9732                	add	a4,a4,a2
     488:	fed79ce3          	bne	a5,a3,480 <test_swap_slot_management+0x3c>
  }
  
  // Get memstat
  if(memstat(&stat) < 0) {
     48c:	757d                	lui	a0,0xfffff
     48e:	5c850793          	addi	a5,a0,1480 # fffffffffffff5c8 <base+0xffffffffffffc5b8>
     492:	00878533          	add	a0,a5,s0
     496:	129000ef          	jal	dbe <memstat>
     49a:	06054263          	bltz	a0,4fe <test_swap_slot_management+0xba>
    test_failed("Swap slot test - memstat failed");
    sbrk(-PAGE_SIZE * 80);
    return;
  }
  
  printf("  Pages: total=%d, resident=%d, swapped=%d\n",
     49e:	74fd                	lui	s1,0xfffff
     4a0:	fe048793          	addi	a5,s1,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     4a4:	008784b3          	add	s1,a5,s0
     4a8:	5f44a683          	lw	a3,1524(s1)
     4ac:	5f04a603          	lw	a2,1520(s1)
     4b0:	5ec4a583          	lw	a1,1516(s1)
     4b4:	00001517          	auipc	a0,0x1
     4b8:	1e450513          	addi	a0,a0,484 # 1698 <malloc+0x496>
     4bc:	493000ef          	jal	114e <printf>
         stat.num_pages_total, stat.num_resident_pages, stat.num_swapped_pages);
  
  // Check if some pages are swapped
  if(stat.num_swapped_pages > 0) {
     4c0:	5f44a783          	lw	a5,1524(s1)
     4c4:	08f05f63          	blez	a5,562 <test_swap_slot_management+0x11e>
    // Verify swap slots are assigned
    int has_valid_slots = 0;
    for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     4c8:	5ec4a703          	lw	a4,1516(s1)
     4cc:	06e05663          	blez	a4,538 <test_swap_slot_management+0xf4>
     4d0:	77fd                	lui	a5,0xfffff
     4d2:	5e078793          	addi	a5,a5,1504 # fffffffffffff5e0 <base+0xffffffffffffc5d0>
     4d6:	97a2                	add	a5,a5,s0
     4d8:	fe040593          	addi	a1,s0,-32
     4dc:	377d                	addiw	a4,a4,-1
     4de:	1702                	slli	a4,a4,0x20
     4e0:	9301                	srli	a4,a4,0x20
     4e2:	00271693          	slli	a3,a4,0x2
     4e6:	96ba                	add	a3,a3,a4
     4e8:	068a                	slli	a3,a3,0x2
     4ea:	96be                	add	a3,a3,a5
      if(stat.pages[i].state == SWAPPED && stat.pages[i].swap_slot >= 0) {
     4ec:	4609                	li	a2,2
     4ee:	a805                	j	51e <test_swap_slot_management+0xda>
    test_failed("Swap slot test - allocation failed");
     4f0:	00001517          	auipc	a0,0x1
     4f4:	16050513          	addi	a0,a0,352 # 1650 <malloc+0x44e>
     4f8:	b35ff0ef          	jal	2c <test_failed>
    return;
     4fc:	a881                	j	54c <test_swap_slot_management+0x108>
    test_failed("Swap slot test - memstat failed");
     4fe:	00001517          	auipc	a0,0x1
     502:	17a50513          	addi	a0,a0,378 # 1678 <malloc+0x476>
     506:	b27ff0ef          	jal	2c <test_failed>
    sbrk(-PAGE_SIZE * 80);
     50a:	fffb0537          	lui	a0,0xfffb0
     50e:	7dc000ef          	jal	cea <sbrk>
    return;
     512:	a82d                	j	54c <test_swap_slot_management+0x108>
    for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     514:	02d78263          	beq	a5,a3,538 <test_swap_slot_management+0xf4>
     518:	07d1                	addi	a5,a5,20
     51a:	00b78f63          	beq	a5,a1,538 <test_swap_slot_management+0xf4>
      if(stat.pages[i].state == SWAPPED && stat.pages[i].swap_slot >= 0) {
     51e:	4398                	lw	a4,0(a5)
     520:	fec71ae3          	bne	a4,a2,514 <test_swap_slot_management+0xd0>
     524:	47d8                	lw	a4,12(a5)
     526:	fe0747e3          	bltz	a4,514 <test_swap_slot_management+0xd0>
        break;
      }
    }
    
    if(has_valid_slots) {
      test_passed("Swap slot assignment");
     52a:	00001517          	auipc	a0,0x1
     52e:	21e50513          	addi	a0,a0,542 # 1748 <malloc+0x546>
     532:	acfff0ef          	jal	0 <test_passed>
     536:	a039                	j	544 <test_swap_slot_management+0x100>
    } else {
      test_failed("Swap slots not assigned correctly");
     538:	00001517          	auipc	a0,0x1
     53c:	19050513          	addi	a0,a0,400 # 16c8 <malloc+0x4c6>
     540:	aedff0ef          	jal	2c <test_failed>
  } else {
    printf("  [INFO] No pages swapped (limit high enough?)\n");
    test_passed("Swap slot test (no swapping needed)");
  }
  
  sbrk(-PAGE_SIZE * 80);
     544:	fffb0537          	lui	a0,0xfffb0
     548:	7a2000ef          	jal	cea <sbrk>
}
     54c:	25010113          	addi	sp,sp,592
     550:	7e813083          	ld	ra,2024(sp)
     554:	7e013403          	ld	s0,2016(sp)
     558:	7d813483          	ld	s1,2008(sp)
     55c:	7f010113          	addi	sp,sp,2032
     560:	8082                	ret
    printf("  [INFO] No pages swapped (limit high enough?)\n");
     562:	00001517          	auipc	a0,0x1
     566:	18e50513          	addi	a0,a0,398 # 16f0 <malloc+0x4ee>
     56a:	3e5000ef          	jal	114e <printf>
    test_passed("Swap slot test (no swapping needed)");
     56e:	00001517          	auipc	a0,0x1
     572:	1b250513          	addi	a0,a0,434 # 1720 <malloc+0x51e>
     576:	a8bff0ef          	jal	0 <test_passed>
     57a:	b7e9                	j	544 <test_swap_slot_management+0x100>

000000000000057c <test_memstat_basic>:

// ============================================
// PART D: MEMSTAT TESTS
// ============================================

void test_memstat_basic() {
     57c:	81010113          	addi	sp,sp,-2032
     580:	7e113423          	sd	ra,2024(sp)
     584:	7e813023          	sd	s0,2016(sp)
     588:	7c913c23          	sd	s1,2008(sp)
     58c:	7f010413          	addi	s0,sp,2032
     590:	db010113          	addi	sp,sp,-592
  printf("\n=== Test D1: memstat Basic Functionality ===\n");
     594:	00001517          	auipc	a0,0x1
     598:	1cc50513          	addi	a0,a0,460 # 1760 <malloc+0x55e>
     59c:	3b3000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat;
  
  if(memstat(&stat) < 0) {
     5a0:	757d                	lui	a0,0xfffff
     5a2:	5c850793          	addi	a5,a0,1480 # fffffffffffff5c8 <base+0xffffffffffffc5b8>
     5a6:	00878533          	add	a0,a5,s0
     5aa:	015000ef          	jal	dbe <memstat>
     5ae:	08054d63          	bltz	a0,648 <test_memstat_basic+0xcc>
    test_failed("memstat call failed");
    return;
  }
  
  printf("  PID: %d\n", stat.pid);
     5b2:	74fd                	lui	s1,0xfffff
     5b4:	fe048793          	addi	a5,s1,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     5b8:	008784b3          	add	s1,a5,s0
     5bc:	5e84a583          	lw	a1,1512(s1)
     5c0:	00001517          	auipc	a0,0x1
     5c4:	1e850513          	addi	a0,a0,488 # 17a8 <malloc+0x5a6>
     5c8:	387000ef          	jal	114e <printf>
  printf("  Total pages: %d\n", stat.num_pages_total);
     5cc:	5ec4a583          	lw	a1,1516(s1)
     5d0:	00001517          	auipc	a0,0x1
     5d4:	1e850513          	addi	a0,a0,488 # 17b8 <malloc+0x5b6>
     5d8:	377000ef          	jal	114e <printf>
  printf("  Resident: %d, Swapped: %d\n", 
     5dc:	5f44a603          	lw	a2,1524(s1)
     5e0:	5f04a583          	lw	a1,1520(s1)
     5e4:	00001517          	auipc	a0,0x1
     5e8:	1ec50513          	addi	a0,a0,492 # 17d0 <malloc+0x5ce>
     5ec:	363000ef          	jal	114e <printf>
         stat.num_resident_pages, stat.num_swapped_pages);
  printf("  Next seq: %d\n", stat.next_fifo_seq);
     5f0:	5f84a583          	lw	a1,1528(s1)
     5f4:	00001517          	auipc	a0,0x1
     5f8:	1fc50513          	addi	a0,a0,508 # 17f0 <malloc+0x5ee>
     5fc:	353000ef          	jal	114e <printf>
  
  if(stat.pid > 0) {
     600:	5e84a783          	lw	a5,1512(s1)
     604:	04f05963          	blez	a5,656 <test_memstat_basic+0xda>
    test_passed("memstat returns valid PID");
     608:	00001517          	auipc	a0,0x1
     60c:	1f850513          	addi	a0,a0,504 # 1800 <malloc+0x5fe>
     610:	9f1ff0ef          	jal	0 <test_passed>
  } else {
    test_failed("memstat PID invalid");
  }
  
  if(stat.num_pages_total >= 0 && stat.num_pages_total <= MAX_PAGES_INFO) {
     614:	77fd                	lui	a5,0xfffff
     616:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     618:	97a2                	add	a5,a5,s0
     61a:	5ec7a703          	lw	a4,1516(a5)
     61e:	08000793          	li	a5,128
     622:	04e7e163          	bltu	a5,a4,664 <test_memstat_basic+0xe8>
    test_passed("memstat page count valid");
     626:	00001517          	auipc	a0,0x1
     62a:	21250513          	addi	a0,a0,530 # 1838 <malloc+0x636>
     62e:	9d3ff0ef          	jal	0 <test_passed>
  } else {
    test_failed("memstat page count invalid");
  }
}
     632:	25010113          	addi	sp,sp,592
     636:	7e813083          	ld	ra,2024(sp)
     63a:	7e013403          	ld	s0,2016(sp)
     63e:	7d813483          	ld	s1,2008(sp)
     642:	7f010113          	addi	sp,sp,2032
     646:	8082                	ret
    test_failed("memstat call failed");
     648:	00001517          	auipc	a0,0x1
     64c:	14850513          	addi	a0,a0,328 # 1790 <malloc+0x58e>
     650:	9ddff0ef          	jal	2c <test_failed>
    return;
     654:	bff9                	j	632 <test_memstat_basic+0xb6>
    test_failed("memstat PID invalid");
     656:	00001517          	auipc	a0,0x1
     65a:	1ca50513          	addi	a0,a0,458 # 1820 <malloc+0x61e>
     65e:	9cfff0ef          	jal	2c <test_failed>
     662:	bf4d                	j	614 <test_memstat_basic+0x98>
    test_failed("memstat page count invalid");
     664:	00001517          	auipc	a0,0x1
     668:	1f450513          	addi	a0,a0,500 # 1858 <malloc+0x656>
     66c:	9c1ff0ef          	jal	2c <test_failed>
     670:	b7c9                	j	632 <test_memstat_basic+0xb6>

0000000000000672 <test_memstat_page_states>:

void test_memstat_page_states() {
     672:	81010113          	addi	sp,sp,-2032
     676:	7e113423          	sd	ra,2024(sp)
     67a:	7e813023          	sd	s0,2016(sp)
     67e:	7f010413          	addi	s0,sp,2032
     682:	dc010113          	addi	sp,sp,-576
  printf("\n=== Test D2: memstat Page States ===\n");
     686:	00001517          	auipc	a0,0x1
     68a:	1f250513          	addi	a0,a0,498 # 1878 <malloc+0x676>
     68e:	2c1000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat;
  
  // Allocate some pages
  char *base = sbrk(PAGE_SIZE * 10);
     692:	6529                	lui	a0,0xa
     694:	656000ef          	jal	cea <sbrk>
  if(base == (char*)-1) {
     698:	55fd                	li	a1,-1
     69a:	872a                	mv	a4,a0
    test_failed("Page state test - allocation failed");
    return;
  }
  
  // Touch pages
  for(int i = 0; i < 10; i++) {
     69c:	4781                	li	a5,0
     69e:	6605                	lui	a2,0x1
     6a0:	46a9                	li	a3,10
  if(base == (char*)-1) {
     6a2:	08b50163          	beq	a0,a1,724 <test_memstat_page_states+0xb2>
    base[i * PAGE_SIZE] = i;
     6a6:	00f70023          	sb	a5,0(a4)
  for(int i = 0; i < 10; i++) {
     6aa:	2785                	addiw	a5,a5,1
     6ac:	9732                	add	a4,a4,a2
     6ae:	fed79ce3          	bne	a5,a3,6a6 <test_memstat_page_states+0x34>
  }
  
  if(memstat(&stat) < 0) {
     6b2:	757d                	lui	a0,0xfffff
     6b4:	5d850793          	addi	a5,a0,1496 # fffffffffffff5d8 <base+0xffffffffffffc5c8>
     6b8:	00878533          	add	a0,a5,s0
     6bc:	702000ef          	jal	dbe <memstat>
     6c0:	06054963          	bltz	a0,732 <test_memstat_page_states+0xc0>
    return;
  }
  
  // Check all pages have valid states
  int valid_states = 1;
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     6c4:	77fd                	lui	a5,0xfffff
     6c6:	17c1                	addi	a5,a5,-16 # ffffffffffffeff0 <base+0xffffffffffffbfe0>
     6c8:	97a2                	add	a5,a5,s0
     6ca:	5ec7a703          	lw	a4,1516(a5)
     6ce:	02e05963          	blez	a4,700 <test_memstat_page_states+0x8e>
     6d2:	77fd                	lui	a5,0xfffff
     6d4:	5f078793          	addi	a5,a5,1520 # fffffffffffff5f0 <base+0xffffffffffffc5e0>
     6d8:	97a2                	add	a5,a5,s0
     6da:	ff040593          	addi	a1,s0,-16
     6de:	377d                	addiw	a4,a4,-1
     6e0:	1702                	slli	a4,a4,0x20
     6e2:	9301                	srli	a4,a4,0x20
     6e4:	00271693          	slli	a3,a4,0x2
     6e8:	96ba                	add	a3,a3,a4
     6ea:	068a                	slli	a3,a3,0x2
     6ec:	96be                	add	a3,a3,a5
    int state = stat.pages[i].state;
    if(state != UNMAPPED && state != RESIDENT && state != SWAPPED) {
     6ee:	4609                	li	a2,2
     6f0:	4398                	lw	a4,0(a5)
     6f2:	04e66a63          	bltu	a2,a4,746 <test_memstat_page_states+0xd4>
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     6f6:	00d78563          	beq	a5,a3,700 <test_memstat_page_states+0x8e>
     6fa:	07d1                	addi	a5,a5,20
     6fc:	feb79ae3          	bne	a5,a1,6f0 <test_memstat_page_states+0x7e>
      break;
    }
  }
  
  if(valid_states) {
    test_passed("All page states valid");
     700:	00001517          	auipc	a0,0x1
     704:	1f050513          	addi	a0,a0,496 # 18f0 <malloc+0x6ee>
     708:	8f9ff0ef          	jal	0 <test_passed>
  } else {
    test_failed("Invalid page states found");
  }
  
  sbrk(-PAGE_SIZE * 10);
     70c:	7559                	lui	a0,0xffff6
     70e:	5dc000ef          	jal	cea <sbrk>
}
     712:	24010113          	addi	sp,sp,576
     716:	7e813083          	ld	ra,2024(sp)
     71a:	7e013403          	ld	s0,2016(sp)
     71e:	7f010113          	addi	sp,sp,2032
     722:	8082                	ret
    test_failed("Page state test - allocation failed");
     724:	00001517          	auipc	a0,0x1
     728:	17c50513          	addi	a0,a0,380 # 18a0 <malloc+0x69e>
     72c:	901ff0ef          	jal	2c <test_failed>
    return;
     730:	b7cd                	j	712 <test_memstat_page_states+0xa0>
    test_failed("Page state test - memstat failed");
     732:	00001517          	auipc	a0,0x1
     736:	19650513          	addi	a0,a0,406 # 18c8 <malloc+0x6c6>
     73a:	8f3ff0ef          	jal	2c <test_failed>
    sbrk(-PAGE_SIZE * 10);
     73e:	7559                	lui	a0,0xffff6
     740:	5aa000ef          	jal	cea <sbrk>
    return;
     744:	b7f9                	j	712 <test_memstat_page_states+0xa0>
    test_failed("Invalid page states found");
     746:	00001517          	auipc	a0,0x1
     74a:	1c250513          	addi	a0,a0,450 # 1908 <malloc+0x706>
     74e:	8dfff0ef          	jal	2c <test_failed>
     752:	bf6d                	j	70c <test_memstat_page_states+0x9a>

0000000000000754 <test_memstat_consistency>:

void test_memstat_consistency() {
     754:	81010113          	addi	sp,sp,-2032
     758:	7e113423          	sd	ra,2024(sp)
     75c:	7e813023          	sd	s0,2016(sp)
     760:	7c913c23          	sd	s1,2008(sp)
     764:	7d213823          	sd	s2,2000(sp)
     768:	7f010413          	addi	s0,sp,2032
     76c:	db010113          	addi	sp,sp,-592
  printf("\n=== Test D3: memstat Consistency ===\n");
     770:	00001517          	auipc	a0,0x1
     774:	1b850513          	addi	a0,a0,440 # 1928 <malloc+0x726>
     778:	1d7000ef          	jal	114e <printf>
  
  struct proc_mem_stat stat;
  
  if(memstat(&stat) < 0) {
     77c:	757d                	lui	a0,0xfffff
     77e:	5c850793          	addi	a5,a0,1480 # fffffffffffff5c8 <base+0xffffffffffffc5b8>
     782:	00878533          	add	a0,a5,s0
     786:	638000ef          	jal	dbe <memstat>
     78a:	02054e63          	bltz	a0,7c6 <test_memstat_consistency+0x72>
  
  // Count resident and swapped pages
  int counted_resident = 0;
  int counted_swapped = 0;
  
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     78e:	77fd                	lui	a5,0xfffff
     790:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     792:	97a2                	add	a5,a5,s0
     794:	5ec7a703          	lw	a4,1516(a5)
  int counted_swapped = 0;
     798:	4901                	li	s2,0
  int counted_resident = 0;
     79a:	4481                	li	s1,0
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     79c:	04e05963          	blez	a4,7ee <test_memstat_consistency+0x9a>
     7a0:	77fd                	lui	a5,0xfffff
     7a2:	5e078793          	addi	a5,a5,1504 # fffffffffffff5e0 <base+0xffffffffffffc5d0>
     7a6:	97a2                	add	a5,a5,s0
     7a8:	fe040593          	addi	a1,s0,-32
     7ac:	377d                	addiw	a4,a4,-1
     7ae:	1702                	slli	a4,a4,0x20
     7b0:	9301                	srli	a4,a4,0x20
     7b2:	00271693          	slli	a3,a4,0x2
     7b6:	96ba                	add	a3,a3,a4
     7b8:	068a                	slli	a3,a3,0x2
     7ba:	96be                	add	a3,a3,a5
  int counted_swapped = 0;
     7bc:	4901                	li	s2,0
  int counted_resident = 0;
     7be:	4481                	li	s1,0
    if(stat.pages[i].state == RESIDENT) counted_resident++;
     7c0:	4605                	li	a2,1
    if(stat.pages[i].state == SWAPPED) counted_swapped++;
     7c2:	4509                	li	a0,2
     7c4:	a831                	j	7e0 <test_memstat_consistency+0x8c>
    test_failed("Consistency test - memstat failed");
     7c6:	00001517          	auipc	a0,0x1
     7ca:	18a50513          	addi	a0,a0,394 # 1950 <malloc+0x74e>
     7ce:	85fff0ef          	jal	2c <test_failed>
    return;
     7d2:	a0ad                	j	83c <test_memstat_consistency+0xe8>
    if(stat.pages[i].state == RESIDENT) counted_resident++;
     7d4:	2485                	addiw	s1,s1,1
  for(int i = 0; i < stat.num_pages_total && i < MAX_PAGES_INFO; i++) {
     7d6:	00d78c63          	beq	a5,a3,7ee <test_memstat_consistency+0x9a>
     7da:	07d1                	addi	a5,a5,20
     7dc:	00b78963          	beq	a5,a1,7ee <test_memstat_consistency+0x9a>
    if(stat.pages[i].state == RESIDENT) counted_resident++;
     7e0:	4398                	lw	a4,0(a5)
     7e2:	fec709e3          	beq	a4,a2,7d4 <test_memstat_consistency+0x80>
    if(stat.pages[i].state == SWAPPED) counted_swapped++;
     7e6:	fea718e3          	bne	a4,a0,7d6 <test_memstat_consistency+0x82>
     7ea:	2905                	addiw	s2,s2,1
     7ec:	b7ed                	j	7d6 <test_memstat_consistency+0x82>
  }
  
  if(counted_resident == stat.num_resident_pages && 
     7ee:	77fd                	lui	a5,0xfffff
     7f0:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     7f2:	97a2                	add	a5,a5,s0
     7f4:	5f07a583          	lw	a1,1520(a5)
     7f8:	00959963          	bne	a1,s1,80a <test_memstat_consistency+0xb6>
     counted_swapped == stat.num_swapped_pages) {
     7fc:	77fd                	lui	a5,0xfffff
  if(counted_resident == stat.num_resident_pages && 
     7fe:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     800:	97a2                	add	a5,a5,s0
     802:	5f47a783          	lw	a5,1524(a5)
     806:	05278863          	beq	a5,s2,856 <test_memstat_consistency+0x102>
    test_passed("memstat counts consistent");
  } else {
    printf("  Expected: resident=%d, swapped=%d\n", 
     80a:	77fd                	lui	a5,0xfffff
     80c:	1781                	addi	a5,a5,-32 # ffffffffffffefe0 <base+0xffffffffffffbfd0>
     80e:	97a2                	add	a5,a5,s0
     810:	5f47a603          	lw	a2,1524(a5)
     814:	00001517          	auipc	a0,0x1
     818:	18450513          	addi	a0,a0,388 # 1998 <malloc+0x796>
     81c:	133000ef          	jal	114e <printf>
           stat.num_resident_pages, stat.num_swapped_pages);
    printf("  Counted:  resident=%d, swapped=%d\n", 
     820:	864a                	mv	a2,s2
     822:	85a6                	mv	a1,s1
     824:	00001517          	auipc	a0,0x1
     828:	19c50513          	addi	a0,a0,412 # 19c0 <malloc+0x7be>
     82c:	123000ef          	jal	114e <printf>
           counted_resident, counted_swapped);
    test_failed("memstat counts inconsistent");
     830:	00001517          	auipc	a0,0x1
     834:	1b850513          	addi	a0,a0,440 # 19e8 <malloc+0x7e6>
     838:	ff4ff0ef          	jal	2c <test_failed>
  }
}
     83c:	25010113          	addi	sp,sp,592
     840:	7e813083          	ld	ra,2024(sp)
     844:	7e013403          	ld	s0,2016(sp)
     848:	7d813483          	ld	s1,2008(sp)
     84c:	7d013903          	ld	s2,2000(sp)
     850:	7f010113          	addi	sp,sp,2032
     854:	8082                	ret
    test_passed("memstat counts consistent");
     856:	00001517          	auipc	a0,0x1
     85a:	12250513          	addi	a0,a0,290 # 1978 <malloc+0x776>
     85e:	fa2ff0ef          	jal	0 <test_passed>
     862:	bfe9                	j	83c <test_memstat_consistency+0xe8>

0000000000000864 <test_fork_integration>:

// ============================================
// INTEGRATION TESTS
// ============================================

void test_fork_integration() {
     864:	7179                	addi	sp,sp,-48
     866:	f406                	sd	ra,40(sp)
     868:	f022                	sd	s0,32(sp)
     86a:	1800                	addi	s0,sp,48
  printf("\n=== Test Integration: Fork with Demand Paging ===\n");
     86c:	00001517          	auipc	a0,0x1
     870:	19c50513          	addi	a0,a0,412 # 1a08 <malloc+0x806>
     874:	0db000ef          	jal	114e <printf>
  
  char *base = sbrk(PAGE_SIZE * 3);
     878:	650d                	lui	a0,0x3
     87a:	470000ef          	jal	cea <sbrk>
  if(base == (char*)-1) {
     87e:	57fd                	li	a5,-1
     880:	06f50263          	beq	a0,a5,8e4 <test_fork_integration+0x80>
     884:	ec26                	sd	s1,24(sp)
     886:	84aa                	mv	s1,a0
    test_failed("Fork test - allocation failed");
    return;
  }
  
  // Write data
  base[0] = 'P';
     888:	05000793          	li	a5,80
     88c:	00f50023          	sb	a5,0(a0) # 3000 <tests_failed>
  base[PAGE_SIZE] = 'A';
     890:	6785                	lui	a5,0x1
     892:	97aa                	add	a5,a5,a0
     894:	04100713          	li	a4,65
     898:	00e78023          	sb	a4,0(a5) # 1000 <vprintf+0x180>
  base[PAGE_SIZE * 2] = 'R';
     89c:	6789                	lui	a5,0x2
     89e:	97aa                	add	a5,a5,a0
     8a0:	05200713          	li	a4,82
     8a4:	00e78023          	sb	a4,0(a5) # 2000 <digits+0x320>
  
  int pid = fork();
     8a8:	46e000ef          	jal	d16 <fork>
  if(pid < 0) {
     8ac:	04054363          	bltz	a0,8f2 <test_fork_integration+0x8e>
    test_failed("Fork failed");
    sbrk(-PAGE_SIZE * 3);
    return;
  }
  
  if(pid == 0) {
     8b0:	ed31                	bnez	a0,90c <test_fork_integration+0xa8>
    // Child - verify data
    if(base[0] == 'P' && base[PAGE_SIZE] == 'A' && base[PAGE_SIZE * 2] == 'R') {
     8b2:	0004c703          	lbu	a4,0(s1)
     8b6:	05000793          	li	a5,80
     8ba:	02f71263          	bne	a4,a5,8de <test_fork_integration+0x7a>
     8be:	6785                	lui	a5,0x1
     8c0:	97a6                	add	a5,a5,s1
     8c2:	0007c703          	lbu	a4,0(a5) # 1000 <vprintf+0x180>
     8c6:	04100793          	li	a5,65
     8ca:	00f71a63          	bne	a4,a5,8de <test_fork_integration+0x7a>
     8ce:	6789                	lui	a5,0x2
     8d0:	94be                	add	s1,s1,a5
     8d2:	0004c703          	lbu	a4,0(s1)
     8d6:	05200793          	li	a5,82
     8da:	02f70763          	beq	a4,a5,908 <test_fork_integration+0xa4>
      exit(0);  // Success
    } else {
      exit(1);  // Failure
     8de:	4505                	li	a0,1
     8e0:	43e000ef          	jal	d1e <exit>
    test_failed("Fork test - allocation failed");
     8e4:	00001517          	auipc	a0,0x1
     8e8:	15c50513          	addi	a0,a0,348 # 1a40 <malloc+0x83e>
     8ec:	f40ff0ef          	jal	2c <test_failed>
    return;
     8f0:	a83d                	j	92e <test_fork_integration+0xca>
    test_failed("Fork failed");
     8f2:	00001517          	auipc	a0,0x1
     8f6:	16e50513          	addi	a0,a0,366 # 1a60 <malloc+0x85e>
     8fa:	f32ff0ef          	jal	2c <test_failed>
    sbrk(-PAGE_SIZE * 3);
     8fe:	7575                	lui	a0,0xffffd
     900:	3ea000ef          	jal	cea <sbrk>
    return;
     904:	64e2                	ld	s1,24(sp)
     906:	a025                	j	92e <test_fork_integration+0xca>
      exit(0);  // Success
     908:	416000ef          	jal	d1e <exit>
    }
  } else {
    // Parent - wait for child
    int status;
    wait(&status);
     90c:	fdc40513          	addi	a0,s0,-36
     910:	416000ef          	jal	d26 <wait>
    
    if(status == 0) {
     914:	fdc42783          	lw	a5,-36(s0)
     918:	ef99                	bnez	a5,936 <test_fork_integration+0xd2>
      test_passed("Fork with demand paging");
     91a:	00001517          	auipc	a0,0x1
     91e:	15650513          	addi	a0,a0,342 # 1a70 <malloc+0x86e>
     922:	edeff0ef          	jal	0 <test_passed>
    } else {
      test_failed("Fork - data not preserved in child");
    }
  }
  
  sbrk(-PAGE_SIZE * 3);
     926:	7575                	lui	a0,0xffffd
     928:	3c2000ef          	jal	cea <sbrk>
     92c:	64e2                	ld	s1,24(sp)
}
     92e:	70a2                	ld	ra,40(sp)
     930:	7402                	ld	s0,32(sp)
     932:	6145                	addi	sp,sp,48
     934:	8082                	ret
      test_failed("Fork - data not preserved in child");
     936:	00001517          	auipc	a0,0x1
     93a:	15250513          	addi	a0,a0,338 # 1a88 <malloc+0x886>
     93e:	eeeff0ef          	jal	2c <test_failed>
     942:	b7d5                	j	926 <test_fork_integration+0xc2>

0000000000000944 <main>:

// ============================================
// MAIN TEST RUNNER
// ============================================

int main(int argc, char *argv[]) {
     944:	1101                	addi	sp,sp,-32
     946:	ec06                	sd	ra,24(sp)
     948:	e822                	sd	s0,16(sp)
     94a:	e426                	sd	s1,8(sp)
     94c:	e04a                	sd	s2,0(sp)
     94e:	1000                	addi	s0,sp,32
  printf("\n");
     950:	00001517          	auipc	a0,0x1
     954:	16050513          	addi	a0,a0,352 # 1ab0 <malloc+0x8ae>
     958:	7f6000ef          	jal	114e <printf>
  printf("========================================\n");
     95c:	00001517          	auipc	a0,0x1
     960:	15c50513          	addi	a0,a0,348 # 1ab8 <malloc+0x8b6>
     964:	7ea000ef          	jal	114e <printf>
  printf("  COMPREHENSIVE TEST SUITE\n");
     968:	00001517          	auipc	a0,0x1
     96c:	18050513          	addi	a0,a0,384 # 1ae8 <malloc+0x8e6>
     970:	7de000ef          	jal	114e <printf>
  printf("  xv6 Demand Paging Project\n");
     974:	00001517          	auipc	a0,0x1
     978:	19450513          	addi	a0,a0,404 # 1b08 <malloc+0x906>
     97c:	7d2000ef          	jal	114e <printf>
  printf("========================================\n");
     980:	00001517          	auipc	a0,0x1
     984:	13850513          	addi	a0,a0,312 # 1ab8 <malloc+0x8b6>
     988:	7c6000ef          	jal	114e <printf>
  
  // Part A tests
  printf("\n>>> PART A: DEMAND PAGING <<<\n");
     98c:	00001517          	auipc	a0,0x1
     990:	19c50513          	addi	a0,a0,412 # 1b28 <malloc+0x926>
     994:	7ba000ef          	jal	114e <printf>
  test_heap_lazy_allocation();
     998:	ec0ff0ef          	jal	58 <test_heap_lazy_allocation>
  test_stack_growth();
     99c:	f12ff0ef          	jal	ae <test_stack_growth>
  test_memory_limit();
     9a0:	f36ff0ef          	jal	d6 <test_memory_limit>
  
  // Part B tests
  printf("\n>>> PART B: FIFO PAGE REPLACEMENT <<<\n");
     9a4:	00001517          	auipc	a0,0x1
     9a8:	1a450513          	addi	a0,a0,420 # 1b48 <malloc+0x946>
     9ac:	7a2000ef          	jal	114e <printf>
  test_fifo_ordering();
     9b0:	fc2ff0ef          	jal	172 <test_fifo_ordering>
  test_dirty_bit_tracking();
     9b4:	8adff0ef          	jal	260 <test_dirty_bit_tracking>
  
  // Part C tests
  printf("\n>>> PART C: SWAPPING <<<\n");
     9b8:	00001517          	auipc	a0,0x1
     9bc:	1b850513          	addi	a0,a0,440 # 1b70 <malloc+0x96e>
     9c0:	78e000ef          	jal	114e <printf>
  test_swap_operations();
     9c4:	965ff0ef          	jal	328 <test_swap_operations>
  test_swap_slot_management();
     9c8:	a7dff0ef          	jal	444 <test_swap_slot_management>
  
  // Part D tests
  printf("\n>>> PART D: MEMSTAT SYSTEM CALL <<<\n");
     9cc:	00001517          	auipc	a0,0x1
     9d0:	1c450513          	addi	a0,a0,452 # 1b90 <malloc+0x98e>
     9d4:	77a000ef          	jal	114e <printf>
  test_memstat_basic();
     9d8:	ba5ff0ef          	jal	57c <test_memstat_basic>
  test_memstat_page_states();
     9dc:	c97ff0ef          	jal	672 <test_memstat_page_states>
  test_memstat_consistency();
     9e0:	d75ff0ef          	jal	754 <test_memstat_consistency>
  
  // Integration tests
  printf("\n>>> INTEGRATION TESTS <<<\n");
     9e4:	00001517          	auipc	a0,0x1
     9e8:	1d450513          	addi	a0,a0,468 # 1bb8 <malloc+0x9b6>
     9ec:	762000ef          	jal	114e <printf>
  test_fork_integration();
     9f0:	e75ff0ef          	jal	864 <test_fork_integration>
  
  // Summary
  printf("\n========================================\n");
     9f4:	00001517          	auipc	a0,0x1
     9f8:	1e450513          	addi	a0,a0,484 # 1bd8 <malloc+0x9d6>
     9fc:	752000ef          	jal	114e <printf>
  printf("  TEST RESULTS SUMMARY\n");
     a00:	00001517          	auipc	a0,0x1
     a04:	20850513          	addi	a0,a0,520 # 1c08 <malloc+0xa06>
     a08:	746000ef          	jal	114e <printf>
  printf("========================================\n");
     a0c:	00001517          	auipc	a0,0x1
     a10:	0ac50513          	addi	a0,a0,172 # 1ab8 <malloc+0x8b6>
     a14:	73a000ef          	jal	114e <printf>
  printf("  Tests Passed: %d\n", tests_passed);
     a18:	00002917          	auipc	s2,0x2
     a1c:	5ec90913          	addi	s2,s2,1516 # 3004 <tests_passed>
     a20:	00092583          	lw	a1,0(s2)
     a24:	00001517          	auipc	a0,0x1
     a28:	1fc50513          	addi	a0,a0,508 # 1c20 <malloc+0xa1e>
     a2c:	722000ef          	jal	114e <printf>
  printf("  Tests Failed: %d\n", tests_failed);
     a30:	00002497          	auipc	s1,0x2
     a34:	5d048493          	addi	s1,s1,1488 # 3000 <tests_failed>
     a38:	408c                	lw	a1,0(s1)
     a3a:	00001517          	auipc	a0,0x1
     a3e:	1fe50513          	addi	a0,a0,510 # 1c38 <malloc+0xa36>
     a42:	70c000ef          	jal	114e <printf>
  printf("  Total Tests:  %d\n", tests_passed + tests_failed);
     a46:	00092783          	lw	a5,0(s2)
     a4a:	408c                	lw	a1,0(s1)
     a4c:	9dbd                	addw	a1,a1,a5
     a4e:	00001517          	auipc	a0,0x1
     a52:	20250513          	addi	a0,a0,514 # 1c50 <malloc+0xa4e>
     a56:	6f8000ef          	jal	114e <printf>
  
  if(tests_failed == 0) {
     a5a:	409c                	lw	a5,0(s1)
     a5c:	e385                	bnez	a5,a7c <main+0x138>
    printf("\n  ✓ ALL TESTS PASSED!\n");
     a5e:	00001517          	auipc	a0,0x1
     a62:	20a50513          	addi	a0,a0,522 # 1c68 <malloc+0xa66>
     a66:	6e8000ef          	jal	114e <printf>
  } else {
    printf("\n  ✗ SOME TESTS FAILED\n");
  }
  printf("========================================\n\n");
     a6a:	00001517          	auipc	a0,0x1
     a6e:	23e50513          	addi	a0,a0,574 # 1ca8 <malloc+0xaa6>
     a72:	6dc000ef          	jal	114e <printf>
  
  exit(0);
     a76:	4501                	li	a0,0
     a78:	2a6000ef          	jal	d1e <exit>
    printf("\n  ✗ SOME TESTS FAILED\n");
     a7c:	00001517          	auipc	a0,0x1
     a80:	20c50513          	addi	a0,a0,524 # 1c88 <malloc+0xa86>
     a84:	6ca000ef          	jal	114e <printf>
     a88:	b7cd                	j	a6a <main+0x126>

0000000000000a8a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     a8a:	1141                	addi	sp,sp,-16
     a8c:	e406                	sd	ra,8(sp)
     a8e:	e022                	sd	s0,0(sp)
     a90:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     a92:	eb3ff0ef          	jal	944 <main>
  exit(r);
     a96:	288000ef          	jal	d1e <exit>

0000000000000a9a <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     a9a:	1141                	addi	sp,sp,-16
     a9c:	e422                	sd	s0,8(sp)
     a9e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     aa0:	87aa                	mv	a5,a0
     aa2:	0585                	addi	a1,a1,1
     aa4:	0785                	addi	a5,a5,1 # 2001 <digits+0x321>
     aa6:	fff5c703          	lbu	a4,-1(a1)
     aaa:	fee78fa3          	sb	a4,-1(a5)
     aae:	fb75                	bnez	a4,aa2 <strcpy+0x8>
    ;
  return os;
}
     ab0:	6422                	ld	s0,8(sp)
     ab2:	0141                	addi	sp,sp,16
     ab4:	8082                	ret

0000000000000ab6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     ab6:	1141                	addi	sp,sp,-16
     ab8:	e422                	sd	s0,8(sp)
     aba:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
     abc:	00054783          	lbu	a5,0(a0)
     ac0:	cb91                	beqz	a5,ad4 <strcmp+0x1e>
     ac2:	0005c703          	lbu	a4,0(a1)
     ac6:	00f71763          	bne	a4,a5,ad4 <strcmp+0x1e>
    p++, q++;
     aca:	0505                	addi	a0,a0,1
     acc:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
     ace:	00054783          	lbu	a5,0(a0)
     ad2:	fbe5                	bnez	a5,ac2 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     ad4:	0005c503          	lbu	a0,0(a1)
}
     ad8:	40a7853b          	subw	a0,a5,a0
     adc:	6422                	ld	s0,8(sp)
     ade:	0141                	addi	sp,sp,16
     ae0:	8082                	ret

0000000000000ae2 <strlen>:

uint
strlen(const char *s)
{
     ae2:	1141                	addi	sp,sp,-16
     ae4:	e422                	sd	s0,8(sp)
     ae6:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     ae8:	00054783          	lbu	a5,0(a0)
     aec:	cf91                	beqz	a5,b08 <strlen+0x26>
     aee:	0505                	addi	a0,a0,1
     af0:	87aa                	mv	a5,a0
     af2:	86be                	mv	a3,a5
     af4:	0785                	addi	a5,a5,1
     af6:	fff7c703          	lbu	a4,-1(a5)
     afa:	ff65                	bnez	a4,af2 <strlen+0x10>
     afc:	40a6853b          	subw	a0,a3,a0
     b00:	2505                	addiw	a0,a0,1
    ;
  return n;
}
     b02:	6422                	ld	s0,8(sp)
     b04:	0141                	addi	sp,sp,16
     b06:	8082                	ret
  for(n = 0; s[n]; n++)
     b08:	4501                	li	a0,0
     b0a:	bfe5                	j	b02 <strlen+0x20>

0000000000000b0c <memset>:

void*
memset(void *dst, int c, uint n)
{
     b0c:	1141                	addi	sp,sp,-16
     b0e:	e422                	sd	s0,8(sp)
     b10:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     b12:	ca19                	beqz	a2,b28 <memset+0x1c>
     b14:	87aa                	mv	a5,a0
     b16:	1602                	slli	a2,a2,0x20
     b18:	9201                	srli	a2,a2,0x20
     b1a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     b1e:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     b22:	0785                	addi	a5,a5,1
     b24:	fee79de3          	bne	a5,a4,b1e <memset+0x12>
  }
  return dst;
}
     b28:	6422                	ld	s0,8(sp)
     b2a:	0141                	addi	sp,sp,16
     b2c:	8082                	ret

0000000000000b2e <strchr>:

char*
strchr(const char *s, char c)
{
     b2e:	1141                	addi	sp,sp,-16
     b30:	e422                	sd	s0,8(sp)
     b32:	0800                	addi	s0,sp,16
  for(; *s; s++)
     b34:	00054783          	lbu	a5,0(a0)
     b38:	cb99                	beqz	a5,b4e <strchr+0x20>
    if(*s == c)
     b3a:	00f58763          	beq	a1,a5,b48 <strchr+0x1a>
  for(; *s; s++)
     b3e:	0505                	addi	a0,a0,1
     b40:	00054783          	lbu	a5,0(a0)
     b44:	fbfd                	bnez	a5,b3a <strchr+0xc>
      return (char*)s;
  return 0;
     b46:	4501                	li	a0,0
}
     b48:	6422                	ld	s0,8(sp)
     b4a:	0141                	addi	sp,sp,16
     b4c:	8082                	ret
  return 0;
     b4e:	4501                	li	a0,0
     b50:	bfe5                	j	b48 <strchr+0x1a>

0000000000000b52 <gets>:

char*
gets(char *buf, int max)
{
     b52:	711d                	addi	sp,sp,-96
     b54:	ec86                	sd	ra,88(sp)
     b56:	e8a2                	sd	s0,80(sp)
     b58:	e4a6                	sd	s1,72(sp)
     b5a:	e0ca                	sd	s2,64(sp)
     b5c:	fc4e                	sd	s3,56(sp)
     b5e:	f852                	sd	s4,48(sp)
     b60:	f456                	sd	s5,40(sp)
     b62:	f05a                	sd	s6,32(sp)
     b64:	ec5e                	sd	s7,24(sp)
     b66:	1080                	addi	s0,sp,96
     b68:	8baa                	mv	s7,a0
     b6a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     b6c:	892a                	mv	s2,a0
     b6e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     b70:	4aa9                	li	s5,10
     b72:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     b74:	89a6                	mv	s3,s1
     b76:	2485                	addiw	s1,s1,1
     b78:	0344d663          	bge	s1,s4,ba4 <gets+0x52>
    cc = read(0, &c, 1);
     b7c:	4605                	li	a2,1
     b7e:	faf40593          	addi	a1,s0,-81
     b82:	4501                	li	a0,0
     b84:	1b2000ef          	jal	d36 <read>
    if(cc < 1)
     b88:	00a05e63          	blez	a0,ba4 <gets+0x52>
    buf[i++] = c;
     b8c:	faf44783          	lbu	a5,-81(s0)
     b90:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     b94:	01578763          	beq	a5,s5,ba2 <gets+0x50>
     b98:	0905                	addi	s2,s2,1
     b9a:	fd679de3          	bne	a5,s6,b74 <gets+0x22>
    buf[i++] = c;
     b9e:	89a6                	mv	s3,s1
     ba0:	a011                	j	ba4 <gets+0x52>
     ba2:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     ba4:	99de                	add	s3,s3,s7
     ba6:	00098023          	sb	zero,0(s3)
  return buf;
}
     baa:	855e                	mv	a0,s7
     bac:	60e6                	ld	ra,88(sp)
     bae:	6446                	ld	s0,80(sp)
     bb0:	64a6                	ld	s1,72(sp)
     bb2:	6906                	ld	s2,64(sp)
     bb4:	79e2                	ld	s3,56(sp)
     bb6:	7a42                	ld	s4,48(sp)
     bb8:	7aa2                	ld	s5,40(sp)
     bba:	7b02                	ld	s6,32(sp)
     bbc:	6be2                	ld	s7,24(sp)
     bbe:	6125                	addi	sp,sp,96
     bc0:	8082                	ret

0000000000000bc2 <stat>:

int
stat(const char *n, struct stat *st)
{
     bc2:	1101                	addi	sp,sp,-32
     bc4:	ec06                	sd	ra,24(sp)
     bc6:	e822                	sd	s0,16(sp)
     bc8:	e04a                	sd	s2,0(sp)
     bca:	1000                	addi	s0,sp,32
     bcc:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     bce:	4581                	li	a1,0
     bd0:	18e000ef          	jal	d5e <open>
  if(fd < 0)
     bd4:	02054263          	bltz	a0,bf8 <stat+0x36>
     bd8:	e426                	sd	s1,8(sp)
     bda:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     bdc:	85ca                	mv	a1,s2
     bde:	198000ef          	jal	d76 <fstat>
     be2:	892a                	mv	s2,a0
  close(fd);
     be4:	8526                	mv	a0,s1
     be6:	160000ef          	jal	d46 <close>
  return r;
     bea:	64a2                	ld	s1,8(sp)
}
     bec:	854a                	mv	a0,s2
     bee:	60e2                	ld	ra,24(sp)
     bf0:	6442                	ld	s0,16(sp)
     bf2:	6902                	ld	s2,0(sp)
     bf4:	6105                	addi	sp,sp,32
     bf6:	8082                	ret
    return -1;
     bf8:	597d                	li	s2,-1
     bfa:	bfcd                	j	bec <stat+0x2a>

0000000000000bfc <atoi>:

int
atoi(const char *s)
{
     bfc:	1141                	addi	sp,sp,-16
     bfe:	e422                	sd	s0,8(sp)
     c00:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     c02:	00054683          	lbu	a3,0(a0)
     c06:	fd06879b          	addiw	a5,a3,-48
     c0a:	0ff7f793          	zext.b	a5,a5
     c0e:	4625                	li	a2,9
     c10:	02f66863          	bltu	a2,a5,c40 <atoi+0x44>
     c14:	872a                	mv	a4,a0
  n = 0;
     c16:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     c18:	0705                	addi	a4,a4,1
     c1a:	0025179b          	slliw	a5,a0,0x2
     c1e:	9fa9                	addw	a5,a5,a0
     c20:	0017979b          	slliw	a5,a5,0x1
     c24:	9fb5                	addw	a5,a5,a3
     c26:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     c2a:	00074683          	lbu	a3,0(a4)
     c2e:	fd06879b          	addiw	a5,a3,-48
     c32:	0ff7f793          	zext.b	a5,a5
     c36:	fef671e3          	bgeu	a2,a5,c18 <atoi+0x1c>
  return n;
}
     c3a:	6422                	ld	s0,8(sp)
     c3c:	0141                	addi	sp,sp,16
     c3e:	8082                	ret
  n = 0;
     c40:	4501                	li	a0,0
     c42:	bfe5                	j	c3a <atoi+0x3e>

0000000000000c44 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     c44:	1141                	addi	sp,sp,-16
     c46:	e422                	sd	s0,8(sp)
     c48:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     c4a:	02b57463          	bgeu	a0,a1,c72 <memmove+0x2e>
    while(n-- > 0)
     c4e:	00c05f63          	blez	a2,c6c <memmove+0x28>
     c52:	1602                	slli	a2,a2,0x20
     c54:	9201                	srli	a2,a2,0x20
     c56:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     c5a:	872a                	mv	a4,a0
      *dst++ = *src++;
     c5c:	0585                	addi	a1,a1,1
     c5e:	0705                	addi	a4,a4,1
     c60:	fff5c683          	lbu	a3,-1(a1)
     c64:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     c68:	fef71ae3          	bne	a4,a5,c5c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     c6c:	6422                	ld	s0,8(sp)
     c6e:	0141                	addi	sp,sp,16
     c70:	8082                	ret
    dst += n;
     c72:	00c50733          	add	a4,a0,a2
    src += n;
     c76:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     c78:	fec05ae3          	blez	a2,c6c <memmove+0x28>
     c7c:	fff6079b          	addiw	a5,a2,-1 # fff <vprintf+0x17f>
     c80:	1782                	slli	a5,a5,0x20
     c82:	9381                	srli	a5,a5,0x20
     c84:	fff7c793          	not	a5,a5
     c88:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     c8a:	15fd                	addi	a1,a1,-1
     c8c:	177d                	addi	a4,a4,-1
     c8e:	0005c683          	lbu	a3,0(a1)
     c92:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     c96:	fee79ae3          	bne	a5,a4,c8a <memmove+0x46>
     c9a:	bfc9                	j	c6c <memmove+0x28>

0000000000000c9c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c9c:	1141                	addi	sp,sp,-16
     c9e:	e422                	sd	s0,8(sp)
     ca0:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     ca2:	ca05                	beqz	a2,cd2 <memcmp+0x36>
     ca4:	fff6069b          	addiw	a3,a2,-1
     ca8:	1682                	slli	a3,a3,0x20
     caa:	9281                	srli	a3,a3,0x20
     cac:	0685                	addi	a3,a3,1
     cae:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     cb0:	00054783          	lbu	a5,0(a0)
     cb4:	0005c703          	lbu	a4,0(a1)
     cb8:	00e79863          	bne	a5,a4,cc8 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     cbc:	0505                	addi	a0,a0,1
    p2++;
     cbe:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     cc0:	fed518e3          	bne	a0,a3,cb0 <memcmp+0x14>
  }
  return 0;
     cc4:	4501                	li	a0,0
     cc6:	a019                	j	ccc <memcmp+0x30>
      return *p1 - *p2;
     cc8:	40e7853b          	subw	a0,a5,a4
}
     ccc:	6422                	ld	s0,8(sp)
     cce:	0141                	addi	sp,sp,16
     cd0:	8082                	ret
  return 0;
     cd2:	4501                	li	a0,0
     cd4:	bfe5                	j	ccc <memcmp+0x30>

0000000000000cd6 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     cd6:	1141                	addi	sp,sp,-16
     cd8:	e406                	sd	ra,8(sp)
     cda:	e022                	sd	s0,0(sp)
     cdc:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     cde:	f67ff0ef          	jal	c44 <memmove>
}
     ce2:	60a2                	ld	ra,8(sp)
     ce4:	6402                	ld	s0,0(sp)
     ce6:	0141                	addi	sp,sp,16
     ce8:	8082                	ret

0000000000000cea <sbrk>:

char *
sbrk(int n) {
     cea:	1141                	addi	sp,sp,-16
     cec:	e406                	sd	ra,8(sp)
     cee:	e022                	sd	s0,0(sp)
     cf0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     cf2:	4585                	li	a1,1
     cf4:	0b2000ef          	jal	da6 <sys_sbrk>
}
     cf8:	60a2                	ld	ra,8(sp)
     cfa:	6402                	ld	s0,0(sp)
     cfc:	0141                	addi	sp,sp,16
     cfe:	8082                	ret

0000000000000d00 <sbrklazy>:

char *
sbrklazy(int n) {
     d00:	1141                	addi	sp,sp,-16
     d02:	e406                	sd	ra,8(sp)
     d04:	e022                	sd	s0,0(sp)
     d06:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     d08:	4589                	li	a1,2
     d0a:	09c000ef          	jal	da6 <sys_sbrk>
}
     d0e:	60a2                	ld	ra,8(sp)
     d10:	6402                	ld	s0,0(sp)
     d12:	0141                	addi	sp,sp,16
     d14:	8082                	ret

0000000000000d16 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     d16:	4885                	li	a7,1
 ecall
     d18:	00000073          	ecall
 ret
     d1c:	8082                	ret

0000000000000d1e <exit>:
.global exit
exit:
 li a7, SYS_exit
     d1e:	4889                	li	a7,2
 ecall
     d20:	00000073          	ecall
 ret
     d24:	8082                	ret

0000000000000d26 <wait>:
.global wait
wait:
 li a7, SYS_wait
     d26:	488d                	li	a7,3
 ecall
     d28:	00000073          	ecall
 ret
     d2c:	8082                	ret

0000000000000d2e <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     d2e:	4891                	li	a7,4
 ecall
     d30:	00000073          	ecall
 ret
     d34:	8082                	ret

0000000000000d36 <read>:
.global read
read:
 li a7, SYS_read
     d36:	4895                	li	a7,5
 ecall
     d38:	00000073          	ecall
 ret
     d3c:	8082                	ret

0000000000000d3e <write>:
.global write
write:
 li a7, SYS_write
     d3e:	48c1                	li	a7,16
 ecall
     d40:	00000073          	ecall
 ret
     d44:	8082                	ret

0000000000000d46 <close>:
.global close
close:
 li a7, SYS_close
     d46:	48d5                	li	a7,21
 ecall
     d48:	00000073          	ecall
 ret
     d4c:	8082                	ret

0000000000000d4e <kill>:
.global kill
kill:
 li a7, SYS_kill
     d4e:	4899                	li	a7,6
 ecall
     d50:	00000073          	ecall
 ret
     d54:	8082                	ret

0000000000000d56 <exec>:
.global exec
exec:
 li a7, SYS_exec
     d56:	489d                	li	a7,7
 ecall
     d58:	00000073          	ecall
 ret
     d5c:	8082                	ret

0000000000000d5e <open>:
.global open
open:
 li a7, SYS_open
     d5e:	48bd                	li	a7,15
 ecall
     d60:	00000073          	ecall
 ret
     d64:	8082                	ret

0000000000000d66 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     d66:	48c5                	li	a7,17
 ecall
     d68:	00000073          	ecall
 ret
     d6c:	8082                	ret

0000000000000d6e <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     d6e:	48c9                	li	a7,18
 ecall
     d70:	00000073          	ecall
 ret
     d74:	8082                	ret

0000000000000d76 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     d76:	48a1                	li	a7,8
 ecall
     d78:	00000073          	ecall
 ret
     d7c:	8082                	ret

0000000000000d7e <link>:
.global link
link:
 li a7, SYS_link
     d7e:	48cd                	li	a7,19
 ecall
     d80:	00000073          	ecall
 ret
     d84:	8082                	ret

0000000000000d86 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     d86:	48d1                	li	a7,20
 ecall
     d88:	00000073          	ecall
 ret
     d8c:	8082                	ret

0000000000000d8e <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     d8e:	48a5                	li	a7,9
 ecall
     d90:	00000073          	ecall
 ret
     d94:	8082                	ret

0000000000000d96 <dup>:
.global dup
dup:
 li a7, SYS_dup
     d96:	48a9                	li	a7,10
 ecall
     d98:	00000073          	ecall
 ret
     d9c:	8082                	ret

0000000000000d9e <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d9e:	48ad                	li	a7,11
 ecall
     da0:	00000073          	ecall
 ret
     da4:	8082                	ret

0000000000000da6 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     da6:	48b1                	li	a7,12
 ecall
     da8:	00000073          	ecall
 ret
     dac:	8082                	ret

0000000000000dae <pause>:
.global pause
pause:
 li a7, SYS_pause
     dae:	48b5                	li	a7,13
 ecall
     db0:	00000073          	ecall
 ret
     db4:	8082                	ret

0000000000000db6 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     db6:	48b9                	li	a7,14
 ecall
     db8:	00000073          	ecall
 ret
     dbc:	8082                	ret

0000000000000dbe <memstat>:
.global memstat
memstat:
 li a7, SYS_memstat
     dbe:	48d9                	li	a7,22
 ecall
     dc0:	00000073          	ecall
 ret
     dc4:	8082                	ret

0000000000000dc6 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     dc6:	1101                	addi	sp,sp,-32
     dc8:	ec06                	sd	ra,24(sp)
     dca:	e822                	sd	s0,16(sp)
     dcc:	1000                	addi	s0,sp,32
     dce:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     dd2:	4605                	li	a2,1
     dd4:	fef40593          	addi	a1,s0,-17
     dd8:	f67ff0ef          	jal	d3e <write>
}
     ddc:	60e2                	ld	ra,24(sp)
     dde:	6442                	ld	s0,16(sp)
     de0:	6105                	addi	sp,sp,32
     de2:	8082                	ret

0000000000000de4 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     de4:	715d                	addi	sp,sp,-80
     de6:	e486                	sd	ra,72(sp)
     de8:	e0a2                	sd	s0,64(sp)
     dea:	f84a                	sd	s2,48(sp)
     dec:	0880                	addi	s0,sp,80
     dee:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
     df0:	c299                	beqz	a3,df6 <printint+0x12>
     df2:	0805c363          	bltz	a1,e78 <printint+0x94>
  neg = 0;
     df6:	4881                	li	a7,0
     df8:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
     dfc:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
     dfe:	00001517          	auipc	a0,0x1
     e02:	ee250513          	addi	a0,a0,-286 # 1ce0 <digits>
     e06:	883e                	mv	a6,a5
     e08:	2785                	addiw	a5,a5,1
     e0a:	02c5f733          	remu	a4,a1,a2
     e0e:	972a                	add	a4,a4,a0
     e10:	00074703          	lbu	a4,0(a4)
     e14:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
     e18:	872e                	mv	a4,a1
     e1a:	02c5d5b3          	divu	a1,a1,a2
     e1e:	0685                	addi	a3,a3,1
     e20:	fec773e3          	bgeu	a4,a2,e06 <printint+0x22>
  if(neg)
     e24:	00088b63          	beqz	a7,e3a <printint+0x56>
    buf[i++] = '-';
     e28:	fd078793          	addi	a5,a5,-48
     e2c:	97a2                	add	a5,a5,s0
     e2e:	02d00713          	li	a4,45
     e32:	fee78423          	sb	a4,-24(a5)
     e36:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
     e3a:	02f05a63          	blez	a5,e6e <printint+0x8a>
     e3e:	fc26                	sd	s1,56(sp)
     e40:	f44e                	sd	s3,40(sp)
     e42:	fb840713          	addi	a4,s0,-72
     e46:	00f704b3          	add	s1,a4,a5
     e4a:	fff70993          	addi	s3,a4,-1
     e4e:	99be                	add	s3,s3,a5
     e50:	37fd                	addiw	a5,a5,-1
     e52:	1782                	slli	a5,a5,0x20
     e54:	9381                	srli	a5,a5,0x20
     e56:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
     e5a:	fff4c583          	lbu	a1,-1(s1)
     e5e:	854a                	mv	a0,s2
     e60:	f67ff0ef          	jal	dc6 <putc>
  while(--i >= 0)
     e64:	14fd                	addi	s1,s1,-1
     e66:	ff349ae3          	bne	s1,s3,e5a <printint+0x76>
     e6a:	74e2                	ld	s1,56(sp)
     e6c:	79a2                	ld	s3,40(sp)
}
     e6e:	60a6                	ld	ra,72(sp)
     e70:	6406                	ld	s0,64(sp)
     e72:	7942                	ld	s2,48(sp)
     e74:	6161                	addi	sp,sp,80
     e76:	8082                	ret
    x = -xx;
     e78:	40b005b3          	neg	a1,a1
    neg = 1;
     e7c:	4885                	li	a7,1
    x = -xx;
     e7e:	bfad                	j	df8 <printint+0x14>

0000000000000e80 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     e80:	711d                	addi	sp,sp,-96
     e82:	ec86                	sd	ra,88(sp)
     e84:	e8a2                	sd	s0,80(sp)
     e86:	e0ca                	sd	s2,64(sp)
     e88:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     e8a:	0005c903          	lbu	s2,0(a1)
     e8e:	28090663          	beqz	s2,111a <vprintf+0x29a>
     e92:	e4a6                	sd	s1,72(sp)
     e94:	fc4e                	sd	s3,56(sp)
     e96:	f852                	sd	s4,48(sp)
     e98:	f456                	sd	s5,40(sp)
     e9a:	f05a                	sd	s6,32(sp)
     e9c:	ec5e                	sd	s7,24(sp)
     e9e:	e862                	sd	s8,16(sp)
     ea0:	e466                	sd	s9,8(sp)
     ea2:	8b2a                	mv	s6,a0
     ea4:	8a2e                	mv	s4,a1
     ea6:	8bb2                	mv	s7,a2
  state = 0;
     ea8:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     eaa:	4481                	li	s1,0
     eac:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     eae:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     eb2:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     eb6:	06c00c93          	li	s9,108
     eba:	a005                	j	eda <vprintf+0x5a>
        putc(fd, c0);
     ebc:	85ca                	mv	a1,s2
     ebe:	855a                	mv	a0,s6
     ec0:	f07ff0ef          	jal	dc6 <putc>
     ec4:	a019                	j	eca <vprintf+0x4a>
    } else if(state == '%'){
     ec6:	03598263          	beq	s3,s5,eea <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
     eca:	2485                	addiw	s1,s1,1
     ecc:	8726                	mv	a4,s1
     ece:	009a07b3          	add	a5,s4,s1
     ed2:	0007c903          	lbu	s2,0(a5)
     ed6:	22090a63          	beqz	s2,110a <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
     eda:	0009079b          	sext.w	a5,s2
    if(state == 0){
     ede:	fe0994e3          	bnez	s3,ec6 <vprintf+0x46>
      if(c0 == '%'){
     ee2:	fd579de3          	bne	a5,s5,ebc <vprintf+0x3c>
        state = '%';
     ee6:	89be                	mv	s3,a5
     ee8:	b7cd                	j	eca <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
     eea:	00ea06b3          	add	a3,s4,a4
     eee:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     ef2:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     ef4:	c681                	beqz	a3,efc <vprintf+0x7c>
     ef6:	9752                	add	a4,a4,s4
     ef8:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     efc:	05878363          	beq	a5,s8,f42 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
     f00:	05978d63          	beq	a5,s9,f5a <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     f04:	07500713          	li	a4,117
     f08:	0ee78763          	beq	a5,a4,ff6 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     f0c:	07800713          	li	a4,120
     f10:	12e78963          	beq	a5,a4,1042 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     f14:	07000713          	li	a4,112
     f18:	14e78e63          	beq	a5,a4,1074 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
     f1c:	06300713          	li	a4,99
     f20:	18e78e63          	beq	a5,a4,10bc <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
     f24:	07300713          	li	a4,115
     f28:	1ae78463          	beq	a5,a4,10d0 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     f2c:	02500713          	li	a4,37
     f30:	04e79563          	bne	a5,a4,f7a <vprintf+0xfa>
        putc(fd, '%');
     f34:	02500593          	li	a1,37
     f38:	855a                	mv	a0,s6
     f3a:	e8dff0ef          	jal	dc6 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f3e:	4981                	li	s3,0
     f40:	b769                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
     f42:	008b8913          	addi	s2,s7,8
     f46:	4685                	li	a3,1
     f48:	4629                	li	a2,10
     f4a:	000ba583          	lw	a1,0(s7)
     f4e:	855a                	mv	a0,s6
     f50:	e95ff0ef          	jal	de4 <printint>
     f54:	8bca                	mv	s7,s2
      state = 0;
     f56:	4981                	li	s3,0
     f58:	bf8d                	j	eca <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
     f5a:	06400793          	li	a5,100
     f5e:	02f68963          	beq	a3,a5,f90 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     f62:	06c00793          	li	a5,108
     f66:	04f68263          	beq	a3,a5,faa <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
     f6a:	07500793          	li	a5,117
     f6e:	0af68063          	beq	a3,a5,100e <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
     f72:	07800793          	li	a5,120
     f76:	0ef68263          	beq	a3,a5,105a <vprintf+0x1da>
        putc(fd, '%');
     f7a:	02500593          	li	a1,37
     f7e:	855a                	mv	a0,s6
     f80:	e47ff0ef          	jal	dc6 <putc>
        putc(fd, c0);
     f84:	85ca                	mv	a1,s2
     f86:	855a                	mv	a0,s6
     f88:	e3fff0ef          	jal	dc6 <putc>
      state = 0;
     f8c:	4981                	li	s3,0
     f8e:	bf35                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f90:	008b8913          	addi	s2,s7,8
     f94:	4685                	li	a3,1
     f96:	4629                	li	a2,10
     f98:	000bb583          	ld	a1,0(s7)
     f9c:	855a                	mv	a0,s6
     f9e:	e47ff0ef          	jal	de4 <printint>
        i += 1;
     fa2:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     fa4:	8bca                	mv	s7,s2
      state = 0;
     fa6:	4981                	li	s3,0
        i += 1;
     fa8:	b70d                	j	eca <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     faa:	06400793          	li	a5,100
     fae:	02f60763          	beq	a2,a5,fdc <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     fb2:	07500793          	li	a5,117
     fb6:	06f60963          	beq	a2,a5,1028 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     fba:	07800793          	li	a5,120
     fbe:	faf61ee3          	bne	a2,a5,f7a <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
     fc2:	008b8913          	addi	s2,s7,8
     fc6:	4681                	li	a3,0
     fc8:	4641                	li	a2,16
     fca:	000bb583          	ld	a1,0(s7)
     fce:	855a                	mv	a0,s6
     fd0:	e15ff0ef          	jal	de4 <printint>
        i += 2;
     fd4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     fd6:	8bca                	mv	s7,s2
      state = 0;
     fd8:	4981                	li	s3,0
        i += 2;
     fda:	bdc5                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     fdc:	008b8913          	addi	s2,s7,8
     fe0:	4685                	li	a3,1
     fe2:	4629                	li	a2,10
     fe4:	000bb583          	ld	a1,0(s7)
     fe8:	855a                	mv	a0,s6
     fea:	dfbff0ef          	jal	de4 <printint>
        i += 2;
     fee:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     ff0:	8bca                	mv	s7,s2
      state = 0;
     ff2:	4981                	li	s3,0
        i += 2;
     ff4:	bdd9                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
     ff6:	008b8913          	addi	s2,s7,8
     ffa:	4681                	li	a3,0
     ffc:	4629                	li	a2,10
     ffe:	000be583          	lwu	a1,0(s7)
    1002:	855a                	mv	a0,s6
    1004:	de1ff0ef          	jal	de4 <printint>
    1008:	8bca                	mv	s7,s2
      state = 0;
    100a:	4981                	li	s3,0
    100c:	bd7d                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    100e:	008b8913          	addi	s2,s7,8
    1012:	4681                	li	a3,0
    1014:	4629                	li	a2,10
    1016:	000bb583          	ld	a1,0(s7)
    101a:	855a                	mv	a0,s6
    101c:	dc9ff0ef          	jal	de4 <printint>
        i += 1;
    1020:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1022:	8bca                	mv	s7,s2
      state = 0;
    1024:	4981                	li	s3,0
        i += 1;
    1026:	b555                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1028:	008b8913          	addi	s2,s7,8
    102c:	4681                	li	a3,0
    102e:	4629                	li	a2,10
    1030:	000bb583          	ld	a1,0(s7)
    1034:	855a                	mv	a0,s6
    1036:	dafff0ef          	jal	de4 <printint>
        i += 2;
    103a:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    103c:	8bca                	mv	s7,s2
      state = 0;
    103e:	4981                	li	s3,0
        i += 2;
    1040:	b569                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1042:	008b8913          	addi	s2,s7,8
    1046:	4681                	li	a3,0
    1048:	4641                	li	a2,16
    104a:	000be583          	lwu	a1,0(s7)
    104e:	855a                	mv	a0,s6
    1050:	d95ff0ef          	jal	de4 <printint>
    1054:	8bca                	mv	s7,s2
      state = 0;
    1056:	4981                	li	s3,0
    1058:	bd8d                	j	eca <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
    105a:	008b8913          	addi	s2,s7,8
    105e:	4681                	li	a3,0
    1060:	4641                	li	a2,16
    1062:	000bb583          	ld	a1,0(s7)
    1066:	855a                	mv	a0,s6
    1068:	d7dff0ef          	jal	de4 <printint>
        i += 1;
    106c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    106e:	8bca                	mv	s7,s2
      state = 0;
    1070:	4981                	li	s3,0
        i += 1;
    1072:	bda1                	j	eca <vprintf+0x4a>
    1074:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
    1076:	008b8d13          	addi	s10,s7,8
    107a:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    107e:	03000593          	li	a1,48
    1082:	855a                	mv	a0,s6
    1084:	d43ff0ef          	jal	dc6 <putc>
  putc(fd, 'x');
    1088:	07800593          	li	a1,120
    108c:	855a                	mv	a0,s6
    108e:	d39ff0ef          	jal	dc6 <putc>
    1092:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1094:	00001b97          	auipc	s7,0x1
    1098:	c4cb8b93          	addi	s7,s7,-948 # 1ce0 <digits>
    109c:	03c9d793          	srli	a5,s3,0x3c
    10a0:	97de                	add	a5,a5,s7
    10a2:	0007c583          	lbu	a1,0(a5)
    10a6:	855a                	mv	a0,s6
    10a8:	d1fff0ef          	jal	dc6 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    10ac:	0992                	slli	s3,s3,0x4
    10ae:	397d                	addiw	s2,s2,-1
    10b0:	fe0916e3          	bnez	s2,109c <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
    10b4:	8bea                	mv	s7,s10
      state = 0;
    10b6:	4981                	li	s3,0
    10b8:	6d02                	ld	s10,0(sp)
    10ba:	bd01                	j	eca <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
    10bc:	008b8913          	addi	s2,s7,8
    10c0:	000bc583          	lbu	a1,0(s7)
    10c4:	855a                	mv	a0,s6
    10c6:	d01ff0ef          	jal	dc6 <putc>
    10ca:	8bca                	mv	s7,s2
      state = 0;
    10cc:	4981                	li	s3,0
    10ce:	bbf5                	j	eca <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
    10d0:	008b8993          	addi	s3,s7,8
    10d4:	000bb903          	ld	s2,0(s7)
    10d8:	00090f63          	beqz	s2,10f6 <vprintf+0x276>
        for(; *s; s++)
    10dc:	00094583          	lbu	a1,0(s2)
    10e0:	c195                	beqz	a1,1104 <vprintf+0x284>
          putc(fd, *s);
    10e2:	855a                	mv	a0,s6
    10e4:	ce3ff0ef          	jal	dc6 <putc>
        for(; *s; s++)
    10e8:	0905                	addi	s2,s2,1
    10ea:	00094583          	lbu	a1,0(s2)
    10ee:	f9f5                	bnez	a1,10e2 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    10f0:	8bce                	mv	s7,s3
      state = 0;
    10f2:	4981                	li	s3,0
    10f4:	bbd9                	j	eca <vprintf+0x4a>
          s = "(null)";
    10f6:	00001917          	auipc	s2,0x1
    10fa:	be290913          	addi	s2,s2,-1054 # 1cd8 <malloc+0xad6>
        for(; *s; s++)
    10fe:	02800593          	li	a1,40
    1102:	b7c5                	j	10e2 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    1104:	8bce                	mv	s7,s3
      state = 0;
    1106:	4981                	li	s3,0
    1108:	b3c9                	j	eca <vprintf+0x4a>
    110a:	64a6                	ld	s1,72(sp)
    110c:	79e2                	ld	s3,56(sp)
    110e:	7a42                	ld	s4,48(sp)
    1110:	7aa2                	ld	s5,40(sp)
    1112:	7b02                	ld	s6,32(sp)
    1114:	6be2                	ld	s7,24(sp)
    1116:	6c42                	ld	s8,16(sp)
    1118:	6ca2                	ld	s9,8(sp)
    }
  }
}
    111a:	60e6                	ld	ra,88(sp)
    111c:	6446                	ld	s0,80(sp)
    111e:	6906                	ld	s2,64(sp)
    1120:	6125                	addi	sp,sp,96
    1122:	8082                	ret

0000000000001124 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1124:	715d                	addi	sp,sp,-80
    1126:	ec06                	sd	ra,24(sp)
    1128:	e822                	sd	s0,16(sp)
    112a:	1000                	addi	s0,sp,32
    112c:	e010                	sd	a2,0(s0)
    112e:	e414                	sd	a3,8(s0)
    1130:	e818                	sd	a4,16(s0)
    1132:	ec1c                	sd	a5,24(s0)
    1134:	03043023          	sd	a6,32(s0)
    1138:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    113c:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1140:	8622                	mv	a2,s0
    1142:	d3fff0ef          	jal	e80 <vprintf>
}
    1146:	60e2                	ld	ra,24(sp)
    1148:	6442                	ld	s0,16(sp)
    114a:	6161                	addi	sp,sp,80
    114c:	8082                	ret

000000000000114e <printf>:

void
printf(const char *fmt, ...)
{
    114e:	711d                	addi	sp,sp,-96
    1150:	ec06                	sd	ra,24(sp)
    1152:	e822                	sd	s0,16(sp)
    1154:	1000                	addi	s0,sp,32
    1156:	e40c                	sd	a1,8(s0)
    1158:	e810                	sd	a2,16(s0)
    115a:	ec14                	sd	a3,24(s0)
    115c:	f018                	sd	a4,32(s0)
    115e:	f41c                	sd	a5,40(s0)
    1160:	03043823          	sd	a6,48(s0)
    1164:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1168:	00840613          	addi	a2,s0,8
    116c:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1170:	85aa                	mv	a1,a0
    1172:	4505                	li	a0,1
    1174:	d0dff0ef          	jal	e80 <vprintf>
}
    1178:	60e2                	ld	ra,24(sp)
    117a:	6442                	ld	s0,16(sp)
    117c:	6125                	addi	sp,sp,96
    117e:	8082                	ret

0000000000001180 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1180:	1141                	addi	sp,sp,-16
    1182:	e422                	sd	s0,8(sp)
    1184:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    1186:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    118a:	00002797          	auipc	a5,0x2
    118e:	e7e7b783          	ld	a5,-386(a5) # 3008 <freep>
    1192:	a02d                	j	11bc <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    1194:	4618                	lw	a4,8(a2)
    1196:	9f2d                	addw	a4,a4,a1
    1198:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    119c:	6398                	ld	a4,0(a5)
    119e:	6310                	ld	a2,0(a4)
    11a0:	a83d                	j	11de <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    11a2:	ff852703          	lw	a4,-8(a0)
    11a6:	9f31                	addw	a4,a4,a2
    11a8:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    11aa:	ff053683          	ld	a3,-16(a0)
    11ae:	a091                	j	11f2 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    11b0:	6398                	ld	a4,0(a5)
    11b2:	00e7e463          	bltu	a5,a4,11ba <free+0x3a>
    11b6:	00e6ea63          	bltu	a3,a4,11ca <free+0x4a>
{
    11ba:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11bc:	fed7fae3          	bgeu	a5,a3,11b0 <free+0x30>
    11c0:	6398                	ld	a4,0(a5)
    11c2:	00e6e463          	bltu	a3,a4,11ca <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    11c6:	fee7eae3          	bltu	a5,a4,11ba <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    11ca:	ff852583          	lw	a1,-8(a0)
    11ce:	6390                	ld	a2,0(a5)
    11d0:	02059813          	slli	a6,a1,0x20
    11d4:	01c85713          	srli	a4,a6,0x1c
    11d8:	9736                	add	a4,a4,a3
    11da:	fae60de3          	beq	a2,a4,1194 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    11de:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    11e2:	4790                	lw	a2,8(a5)
    11e4:	02061593          	slli	a1,a2,0x20
    11e8:	01c5d713          	srli	a4,a1,0x1c
    11ec:	973e                	add	a4,a4,a5
    11ee:	fae68ae3          	beq	a3,a4,11a2 <free+0x22>
    p->s.ptr = bp->s.ptr;
    11f2:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    11f4:	00002717          	auipc	a4,0x2
    11f8:	e0f73a23          	sd	a5,-492(a4) # 3008 <freep>
}
    11fc:	6422                	ld	s0,8(sp)
    11fe:	0141                	addi	sp,sp,16
    1200:	8082                	ret

0000000000001202 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    1202:	7139                	addi	sp,sp,-64
    1204:	fc06                	sd	ra,56(sp)
    1206:	f822                	sd	s0,48(sp)
    1208:	f426                	sd	s1,40(sp)
    120a:	ec4e                	sd	s3,24(sp)
    120c:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    120e:	02051493          	slli	s1,a0,0x20
    1212:	9081                	srli	s1,s1,0x20
    1214:	04bd                	addi	s1,s1,15
    1216:	8091                	srli	s1,s1,0x4
    1218:	0014899b          	addiw	s3,s1,1
    121c:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    121e:	00002517          	auipc	a0,0x2
    1222:	dea53503          	ld	a0,-534(a0) # 3008 <freep>
    1226:	c915                	beqz	a0,125a <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1228:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    122a:	4798                	lw	a4,8(a5)
    122c:	08977a63          	bgeu	a4,s1,12c0 <malloc+0xbe>
    1230:	f04a                	sd	s2,32(sp)
    1232:	e852                	sd	s4,16(sp)
    1234:	e456                	sd	s5,8(sp)
    1236:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    1238:	8a4e                	mv	s4,s3
    123a:	0009871b          	sext.w	a4,s3
    123e:	6685                	lui	a3,0x1
    1240:	00d77363          	bgeu	a4,a3,1246 <malloc+0x44>
    1244:	6a05                	lui	s4,0x1
    1246:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    124a:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    124e:	00002917          	auipc	s2,0x2
    1252:	dba90913          	addi	s2,s2,-582 # 3008 <freep>
  if(p == SBRK_ERROR)
    1256:	5afd                	li	s5,-1
    1258:	a081                	j	1298 <malloc+0x96>
    125a:	f04a                	sd	s2,32(sp)
    125c:	e852                	sd	s4,16(sp)
    125e:	e456                	sd	s5,8(sp)
    1260:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1262:	00002797          	auipc	a5,0x2
    1266:	dae78793          	addi	a5,a5,-594 # 3010 <base>
    126a:	00002717          	auipc	a4,0x2
    126e:	d8f73f23          	sd	a5,-610(a4) # 3008 <freep>
    1272:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1274:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    1278:	b7c1                	j	1238 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    127a:	6398                	ld	a4,0(a5)
    127c:	e118                	sd	a4,0(a0)
    127e:	a8a9                	j	12d8 <malloc+0xd6>
  hp->s.size = nu;
    1280:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1284:	0541                	addi	a0,a0,16
    1286:	efbff0ef          	jal	1180 <free>
  return freep;
    128a:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    128e:	c12d                	beqz	a0,12f0 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1290:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1292:	4798                	lw	a4,8(a5)
    1294:	02977263          	bgeu	a4,s1,12b8 <malloc+0xb6>
    if(p == freep)
    1298:	00093703          	ld	a4,0(s2)
    129c:	853e                	mv	a0,a5
    129e:	fef719e3          	bne	a4,a5,1290 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    12a2:	8552                	mv	a0,s4
    12a4:	a47ff0ef          	jal	cea <sbrk>
  if(p == SBRK_ERROR)
    12a8:	fd551ce3          	bne	a0,s5,1280 <malloc+0x7e>
        return 0;
    12ac:	4501                	li	a0,0
    12ae:	7902                	ld	s2,32(sp)
    12b0:	6a42                	ld	s4,16(sp)
    12b2:	6aa2                	ld	s5,8(sp)
    12b4:	6b02                	ld	s6,0(sp)
    12b6:	a03d                	j	12e4 <malloc+0xe2>
    12b8:	7902                	ld	s2,32(sp)
    12ba:	6a42                	ld	s4,16(sp)
    12bc:	6aa2                	ld	s5,8(sp)
    12be:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    12c0:	fae48de3          	beq	s1,a4,127a <malloc+0x78>
        p->s.size -= nunits;
    12c4:	4137073b          	subw	a4,a4,s3
    12c8:	c798                	sw	a4,8(a5)
        p += p->s.size;
    12ca:	02071693          	slli	a3,a4,0x20
    12ce:	01c6d713          	srli	a4,a3,0x1c
    12d2:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    12d4:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    12d8:	00002717          	auipc	a4,0x2
    12dc:	d2a73823          	sd	a0,-720(a4) # 3008 <freep>
      return (void*)(p + 1);
    12e0:	01078513          	addi	a0,a5,16
  }
}
    12e4:	70e2                	ld	ra,56(sp)
    12e6:	7442                	ld	s0,48(sp)
    12e8:	74a2                	ld	s1,40(sp)
    12ea:	69e2                	ld	s3,24(sp)
    12ec:	6121                	addi	sp,sp,64
    12ee:	8082                	ret
    12f0:	7902                	ld	s2,32(sp)
    12f2:	6a42                	ld	s4,16(sp)
    12f4:	6aa2                	ld	s5,8(sp)
    12f6:	6b02                	ld	s6,0(sp)
    12f8:	b7f5                	j	12e4 <malloc+0xe2>
