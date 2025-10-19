
user/_usertests:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <copyinstr1>:
}

// what if you pass ridiculous string pointers to system calls?
void
copyinstr1(char *s)
{
       0:	711d                	addi	sp,sp,-96
       2:	ec86                	sd	ra,88(sp)
       4:	e8a2                	sd	s0,80(sp)
       6:	e4a6                	sd	s1,72(sp)
       8:	e0ca                	sd	s2,64(sp)
       a:	fc4e                	sd	s3,56(sp)
       c:	1080                	addi	s0,sp,96
  uint64 addrs[] = { 0x80000000LL, 0x3fffffe000, 0x3ffffff000, 0x4000000000,
       e:	00008797          	auipc	a5,0x8
      12:	8b278793          	addi	a5,a5,-1870 # 78c0 <malloc+0x266c>
      16:	638c                	ld	a1,0(a5)
      18:	6790                	ld	a2,8(a5)
      1a:	6b94                	ld	a3,16(a5)
      1c:	6f98                	ld	a4,24(a5)
      1e:	739c                	ld	a5,32(a5)
      20:	fab43423          	sd	a1,-88(s0)
      24:	fac43823          	sd	a2,-80(s0)
      28:	fad43c23          	sd	a3,-72(s0)
      2c:	fce43023          	sd	a4,-64(s0)
      30:	fcf43423          	sd	a5,-56(s0)
                     0xffffffffffffffff };

  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
      34:	fa840493          	addi	s1,s0,-88
      38:	fd040993          	addi	s3,s0,-48
    uint64 addr = addrs[ai];

    int fd = open((char *)addr, O_CREATE|O_WRONLY);
      3c:	0004b903          	ld	s2,0(s1)
      40:	20100593          	li	a1,513
      44:	854a                	mv	a0,s2
      46:	56b040ef          	jal	4db0 <open>
    if(fd >= 0){
      4a:	00055c63          	bgez	a0,62 <copyinstr1+0x62>
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
      4e:	04a1                	addi	s1,s1,8
      50:	ff3496e3          	bne	s1,s3,3c <copyinstr1+0x3c>
      printf("open(%p) returned %d, not -1\n", (void*)addr, fd);
      exit(1);
    }
  }
}
      54:	60e6                	ld	ra,88(sp)
      56:	6446                	ld	s0,80(sp)
      58:	64a6                	ld	s1,72(sp)
      5a:	6906                	ld	s2,64(sp)
      5c:	79e2                	ld	s3,56(sp)
      5e:	6125                	addi	sp,sp,96
      60:	8082                	ret
      printf("open(%p) returned %d, not -1\n", (void*)addr, fd);
      62:	862a                	mv	a2,a0
      64:	85ca                	mv	a1,s2
      66:	00005517          	auipc	a0,0x5
      6a:	2ea50513          	addi	a0,a0,746 # 5350 <malloc+0xfc>
      6e:	132050ef          	jal	51a0 <printf>
      exit(1);
      72:	4505                	li	a0,1
      74:	4fd040ef          	jal	4d70 <exit>

0000000000000078 <bsstest>:
void
bsstest(char *s)
{
  int i;

  for(i = 0; i < sizeof(uninit); i++){
      78:	0000a797          	auipc	a5,0xa
      7c:	52078793          	addi	a5,a5,1312 # a598 <uninit>
      80:	0000d697          	auipc	a3,0xd
      84:	c2868693          	addi	a3,a3,-984 # cca8 <buf>
    if(uninit[i] != '\0'){
      88:	0007c703          	lbu	a4,0(a5)
      8c:	e709                	bnez	a4,96 <bsstest+0x1e>
  for(i = 0; i < sizeof(uninit); i++){
      8e:	0785                	addi	a5,a5,1
      90:	fed79ce3          	bne	a5,a3,88 <bsstest+0x10>
      94:	8082                	ret
{
      96:	1141                	addi	sp,sp,-16
      98:	e406                	sd	ra,8(sp)
      9a:	e022                	sd	s0,0(sp)
      9c:	0800                	addi	s0,sp,16
      printf("%s: bss test failed\n", s);
      9e:	85aa                	mv	a1,a0
      a0:	00005517          	auipc	a0,0x5
      a4:	2d050513          	addi	a0,a0,720 # 5370 <malloc+0x11c>
      a8:	0f8050ef          	jal	51a0 <printf>
      exit(1);
      ac:	4505                	li	a0,1
      ae:	4c3040ef          	jal	4d70 <exit>

00000000000000b2 <opentest>:
{
      b2:	1101                	addi	sp,sp,-32
      b4:	ec06                	sd	ra,24(sp)
      b6:	e822                	sd	s0,16(sp)
      b8:	e426                	sd	s1,8(sp)
      ba:	1000                	addi	s0,sp,32
      bc:	84aa                	mv	s1,a0
  fd = open("echo", 0);
      be:	4581                	li	a1,0
      c0:	00005517          	auipc	a0,0x5
      c4:	2c850513          	addi	a0,a0,712 # 5388 <malloc+0x134>
      c8:	4e9040ef          	jal	4db0 <open>
  if(fd < 0){
      cc:	02054263          	bltz	a0,f0 <opentest+0x3e>
  close(fd);
      d0:	4c9040ef          	jal	4d98 <close>
  fd = open("doesnotexist", 0);
      d4:	4581                	li	a1,0
      d6:	00005517          	auipc	a0,0x5
      da:	2d250513          	addi	a0,a0,722 # 53a8 <malloc+0x154>
      de:	4d3040ef          	jal	4db0 <open>
  if(fd >= 0){
      e2:	02055163          	bgez	a0,104 <opentest+0x52>
}
      e6:	60e2                	ld	ra,24(sp)
      e8:	6442                	ld	s0,16(sp)
      ea:	64a2                	ld	s1,8(sp)
      ec:	6105                	addi	sp,sp,32
      ee:	8082                	ret
    printf("%s: open echo failed!\n", s);
      f0:	85a6                	mv	a1,s1
      f2:	00005517          	auipc	a0,0x5
      f6:	29e50513          	addi	a0,a0,670 # 5390 <malloc+0x13c>
      fa:	0a6050ef          	jal	51a0 <printf>
    exit(1);
      fe:	4505                	li	a0,1
     100:	471040ef          	jal	4d70 <exit>
    printf("%s: open doesnotexist succeeded!\n", s);
     104:	85a6                	mv	a1,s1
     106:	00005517          	auipc	a0,0x5
     10a:	2b250513          	addi	a0,a0,690 # 53b8 <malloc+0x164>
     10e:	092050ef          	jal	51a0 <printf>
    exit(1);
     112:	4505                	li	a0,1
     114:	45d040ef          	jal	4d70 <exit>

0000000000000118 <truncate2>:
{
     118:	7179                	addi	sp,sp,-48
     11a:	f406                	sd	ra,40(sp)
     11c:	f022                	sd	s0,32(sp)
     11e:	ec26                	sd	s1,24(sp)
     120:	e84a                	sd	s2,16(sp)
     122:	e44e                	sd	s3,8(sp)
     124:	1800                	addi	s0,sp,48
     126:	89aa                	mv	s3,a0
  unlink("truncfile");
     128:	00005517          	auipc	a0,0x5
     12c:	2b850513          	addi	a0,a0,696 # 53e0 <malloc+0x18c>
     130:	491040ef          	jal	4dc0 <unlink>
  int fd1 = open("truncfile", O_CREATE|O_TRUNC|O_WRONLY);
     134:	60100593          	li	a1,1537
     138:	00005517          	auipc	a0,0x5
     13c:	2a850513          	addi	a0,a0,680 # 53e0 <malloc+0x18c>
     140:	471040ef          	jal	4db0 <open>
     144:	84aa                	mv	s1,a0
  write(fd1, "abcd", 4);
     146:	4611                	li	a2,4
     148:	00005597          	auipc	a1,0x5
     14c:	2a858593          	addi	a1,a1,680 # 53f0 <malloc+0x19c>
     150:	441040ef          	jal	4d90 <write>
  int fd2 = open("truncfile", O_TRUNC|O_WRONLY);
     154:	40100593          	li	a1,1025
     158:	00005517          	auipc	a0,0x5
     15c:	28850513          	addi	a0,a0,648 # 53e0 <malloc+0x18c>
     160:	451040ef          	jal	4db0 <open>
     164:	892a                	mv	s2,a0
  int n = write(fd1, "x", 1);
     166:	4605                	li	a2,1
     168:	00005597          	auipc	a1,0x5
     16c:	29058593          	addi	a1,a1,656 # 53f8 <malloc+0x1a4>
     170:	8526                	mv	a0,s1
     172:	41f040ef          	jal	4d90 <write>
  if(n != -1){
     176:	57fd                	li	a5,-1
     178:	02f51563          	bne	a0,a5,1a2 <truncate2+0x8a>
  unlink("truncfile");
     17c:	00005517          	auipc	a0,0x5
     180:	26450513          	addi	a0,a0,612 # 53e0 <malloc+0x18c>
     184:	43d040ef          	jal	4dc0 <unlink>
  close(fd1);
     188:	8526                	mv	a0,s1
     18a:	40f040ef          	jal	4d98 <close>
  close(fd2);
     18e:	854a                	mv	a0,s2
     190:	409040ef          	jal	4d98 <close>
}
     194:	70a2                	ld	ra,40(sp)
     196:	7402                	ld	s0,32(sp)
     198:	64e2                	ld	s1,24(sp)
     19a:	6942                	ld	s2,16(sp)
     19c:	69a2                	ld	s3,8(sp)
     19e:	6145                	addi	sp,sp,48
     1a0:	8082                	ret
    printf("%s: write returned %d, expected -1\n", s, n);
     1a2:	862a                	mv	a2,a0
     1a4:	85ce                	mv	a1,s3
     1a6:	00005517          	auipc	a0,0x5
     1aa:	25a50513          	addi	a0,a0,602 # 5400 <malloc+0x1ac>
     1ae:	7f3040ef          	jal	51a0 <printf>
    exit(1);
     1b2:	4505                	li	a0,1
     1b4:	3bd040ef          	jal	4d70 <exit>

00000000000001b8 <createtest>:
{
     1b8:	7179                	addi	sp,sp,-48
     1ba:	f406                	sd	ra,40(sp)
     1bc:	f022                	sd	s0,32(sp)
     1be:	ec26                	sd	s1,24(sp)
     1c0:	e84a                	sd	s2,16(sp)
     1c2:	1800                	addi	s0,sp,48
  name[0] = 'a';
     1c4:	06100793          	li	a5,97
     1c8:	fcf40c23          	sb	a5,-40(s0)
  name[2] = '\0';
     1cc:	fc040d23          	sb	zero,-38(s0)
     1d0:	03000493          	li	s1,48
  for(i = 0; i < N; i++){
     1d4:	06400913          	li	s2,100
    name[1] = '0' + i;
     1d8:	fc940ca3          	sb	s1,-39(s0)
    fd = open(name, O_CREATE|O_RDWR);
     1dc:	20200593          	li	a1,514
     1e0:	fd840513          	addi	a0,s0,-40
     1e4:	3cd040ef          	jal	4db0 <open>
    close(fd);
     1e8:	3b1040ef          	jal	4d98 <close>
  for(i = 0; i < N; i++){
     1ec:	2485                	addiw	s1,s1,1
     1ee:	0ff4f493          	zext.b	s1,s1
     1f2:	ff2493e3          	bne	s1,s2,1d8 <createtest+0x20>
  name[0] = 'a';
     1f6:	06100793          	li	a5,97
     1fa:	fcf40c23          	sb	a5,-40(s0)
  name[2] = '\0';
     1fe:	fc040d23          	sb	zero,-38(s0)
     202:	03000493          	li	s1,48
  for(i = 0; i < N; i++){
     206:	06400913          	li	s2,100
    name[1] = '0' + i;
     20a:	fc940ca3          	sb	s1,-39(s0)
    unlink(name);
     20e:	fd840513          	addi	a0,s0,-40
     212:	3af040ef          	jal	4dc0 <unlink>
  for(i = 0; i < N; i++){
     216:	2485                	addiw	s1,s1,1
     218:	0ff4f493          	zext.b	s1,s1
     21c:	ff2497e3          	bne	s1,s2,20a <createtest+0x52>
}
     220:	70a2                	ld	ra,40(sp)
     222:	7402                	ld	s0,32(sp)
     224:	64e2                	ld	s1,24(sp)
     226:	6942                	ld	s2,16(sp)
     228:	6145                	addi	sp,sp,48
     22a:	8082                	ret

000000000000022c <bigwrite>:
{
     22c:	715d                	addi	sp,sp,-80
     22e:	e486                	sd	ra,72(sp)
     230:	e0a2                	sd	s0,64(sp)
     232:	fc26                	sd	s1,56(sp)
     234:	f84a                	sd	s2,48(sp)
     236:	f44e                	sd	s3,40(sp)
     238:	f052                	sd	s4,32(sp)
     23a:	ec56                	sd	s5,24(sp)
     23c:	e85a                	sd	s6,16(sp)
     23e:	e45e                	sd	s7,8(sp)
     240:	0880                	addi	s0,sp,80
     242:	8baa                	mv	s7,a0
  unlink("bigwrite");
     244:	00005517          	auipc	a0,0x5
     248:	1e450513          	addi	a0,a0,484 # 5428 <malloc+0x1d4>
     24c:	375040ef          	jal	4dc0 <unlink>
  for(sz = 499; sz < (MAXOPBLOCKS+2)*BSIZE; sz += 471){
     250:	1f300493          	li	s1,499
    fd = open("bigwrite", O_CREATE | O_RDWR);
     254:	00005a97          	auipc	s5,0x5
     258:	1d4a8a93          	addi	s5,s5,468 # 5428 <malloc+0x1d4>
      int cc = write(fd, buf, sz);
     25c:	0000da17          	auipc	s4,0xd
     260:	a4ca0a13          	addi	s4,s4,-1460 # cca8 <buf>
  for(sz = 499; sz < (MAXOPBLOCKS+2)*BSIZE; sz += 471){
     264:	6b0d                	lui	s6,0x3
     266:	1c9b0b13          	addi	s6,s6,457 # 31c9 <dirfile+0x31>
    fd = open("bigwrite", O_CREATE | O_RDWR);
     26a:	20200593          	li	a1,514
     26e:	8556                	mv	a0,s5
     270:	341040ef          	jal	4db0 <open>
     274:	892a                	mv	s2,a0
    if(fd < 0){
     276:	04054563          	bltz	a0,2c0 <bigwrite+0x94>
      int cc = write(fd, buf, sz);
     27a:	8626                	mv	a2,s1
     27c:	85d2                	mv	a1,s4
     27e:	313040ef          	jal	4d90 <write>
     282:	89aa                	mv	s3,a0
      if(cc != sz){
     284:	04a49863          	bne	s1,a0,2d4 <bigwrite+0xa8>
      int cc = write(fd, buf, sz);
     288:	8626                	mv	a2,s1
     28a:	85d2                	mv	a1,s4
     28c:	854a                	mv	a0,s2
     28e:	303040ef          	jal	4d90 <write>
      if(cc != sz){
     292:	04951263          	bne	a0,s1,2d6 <bigwrite+0xaa>
    close(fd);
     296:	854a                	mv	a0,s2
     298:	301040ef          	jal	4d98 <close>
    unlink("bigwrite");
     29c:	8556                	mv	a0,s5
     29e:	323040ef          	jal	4dc0 <unlink>
  for(sz = 499; sz < (MAXOPBLOCKS+2)*BSIZE; sz += 471){
     2a2:	1d74849b          	addiw	s1,s1,471
     2a6:	fd6492e3          	bne	s1,s6,26a <bigwrite+0x3e>
}
     2aa:	60a6                	ld	ra,72(sp)
     2ac:	6406                	ld	s0,64(sp)
     2ae:	74e2                	ld	s1,56(sp)
     2b0:	7942                	ld	s2,48(sp)
     2b2:	79a2                	ld	s3,40(sp)
     2b4:	7a02                	ld	s4,32(sp)
     2b6:	6ae2                	ld	s5,24(sp)
     2b8:	6b42                	ld	s6,16(sp)
     2ba:	6ba2                	ld	s7,8(sp)
     2bc:	6161                	addi	sp,sp,80
     2be:	8082                	ret
      printf("%s: cannot create bigwrite\n", s);
     2c0:	85de                	mv	a1,s7
     2c2:	00005517          	auipc	a0,0x5
     2c6:	17650513          	addi	a0,a0,374 # 5438 <malloc+0x1e4>
     2ca:	6d7040ef          	jal	51a0 <printf>
      exit(1);
     2ce:	4505                	li	a0,1
     2d0:	2a1040ef          	jal	4d70 <exit>
      if(cc != sz){
     2d4:	89a6                	mv	s3,s1
        printf("%s: write(%d) ret %d\n", s, sz, cc);
     2d6:	86aa                	mv	a3,a0
     2d8:	864e                	mv	a2,s3
     2da:	85de                	mv	a1,s7
     2dc:	00005517          	auipc	a0,0x5
     2e0:	17c50513          	addi	a0,a0,380 # 5458 <malloc+0x204>
     2e4:	6bd040ef          	jal	51a0 <printf>
        exit(1);
     2e8:	4505                	li	a0,1
     2ea:	287040ef          	jal	4d70 <exit>

00000000000002ee <badwrite>:
// file is deleted? if the kernel has this bug, it will panic: balloc:
// out of blocks. assumed_free may need to be raised to be more than
// the number of free blocks. this test takes a long time.
void
badwrite(char *s)
{
     2ee:	7179                	addi	sp,sp,-48
     2f0:	f406                	sd	ra,40(sp)
     2f2:	f022                	sd	s0,32(sp)
     2f4:	ec26                	sd	s1,24(sp)
     2f6:	e84a                	sd	s2,16(sp)
     2f8:	e44e                	sd	s3,8(sp)
     2fa:	e052                	sd	s4,0(sp)
     2fc:	1800                	addi	s0,sp,48
  int assumed_free = 600;
  
  unlink("junk");
     2fe:	00005517          	auipc	a0,0x5
     302:	17250513          	addi	a0,a0,370 # 5470 <malloc+0x21c>
     306:	2bb040ef          	jal	4dc0 <unlink>
     30a:	25800913          	li	s2,600
  for(int i = 0; i < assumed_free; i++){
    int fd = open("junk", O_CREATE|O_WRONLY);
     30e:	00005997          	auipc	s3,0x5
     312:	16298993          	addi	s3,s3,354 # 5470 <malloc+0x21c>
    if(fd < 0){
      printf("open junk failed\n");
      exit(1);
    }
    write(fd, (char*)0xffffffffffL, 1);
     316:	5a7d                	li	s4,-1
     318:	018a5a13          	srli	s4,s4,0x18
    int fd = open("junk", O_CREATE|O_WRONLY);
     31c:	20100593          	li	a1,513
     320:	854e                	mv	a0,s3
     322:	28f040ef          	jal	4db0 <open>
     326:	84aa                	mv	s1,a0
    if(fd < 0){
     328:	04054d63          	bltz	a0,382 <badwrite+0x94>
    write(fd, (char*)0xffffffffffL, 1);
     32c:	4605                	li	a2,1
     32e:	85d2                	mv	a1,s4
     330:	261040ef          	jal	4d90 <write>
    close(fd);
     334:	8526                	mv	a0,s1
     336:	263040ef          	jal	4d98 <close>
    unlink("junk");
     33a:	854e                	mv	a0,s3
     33c:	285040ef          	jal	4dc0 <unlink>
  for(int i = 0; i < assumed_free; i++){
     340:	397d                	addiw	s2,s2,-1
     342:	fc091de3          	bnez	s2,31c <badwrite+0x2e>
  }

  int fd = open("junk", O_CREATE|O_WRONLY);
     346:	20100593          	li	a1,513
     34a:	00005517          	auipc	a0,0x5
     34e:	12650513          	addi	a0,a0,294 # 5470 <malloc+0x21c>
     352:	25f040ef          	jal	4db0 <open>
     356:	84aa                	mv	s1,a0
  if(fd < 0){
     358:	02054e63          	bltz	a0,394 <badwrite+0xa6>
    printf("open junk failed\n");
    exit(1);
  }
  if(write(fd, "x", 1) != 1){
     35c:	4605                	li	a2,1
     35e:	00005597          	auipc	a1,0x5
     362:	09a58593          	addi	a1,a1,154 # 53f8 <malloc+0x1a4>
     366:	22b040ef          	jal	4d90 <write>
     36a:	4785                	li	a5,1
     36c:	02f50d63          	beq	a0,a5,3a6 <badwrite+0xb8>
    printf("write failed\n");
     370:	00005517          	auipc	a0,0x5
     374:	12050513          	addi	a0,a0,288 # 5490 <malloc+0x23c>
     378:	629040ef          	jal	51a0 <printf>
    exit(1);
     37c:	4505                	li	a0,1
     37e:	1f3040ef          	jal	4d70 <exit>
      printf("open junk failed\n");
     382:	00005517          	auipc	a0,0x5
     386:	0f650513          	addi	a0,a0,246 # 5478 <malloc+0x224>
     38a:	617040ef          	jal	51a0 <printf>
      exit(1);
     38e:	4505                	li	a0,1
     390:	1e1040ef          	jal	4d70 <exit>
    printf("open junk failed\n");
     394:	00005517          	auipc	a0,0x5
     398:	0e450513          	addi	a0,a0,228 # 5478 <malloc+0x224>
     39c:	605040ef          	jal	51a0 <printf>
    exit(1);
     3a0:	4505                	li	a0,1
     3a2:	1cf040ef          	jal	4d70 <exit>
  }
  close(fd);
     3a6:	8526                	mv	a0,s1
     3a8:	1f1040ef          	jal	4d98 <close>
  unlink("junk");
     3ac:	00005517          	auipc	a0,0x5
     3b0:	0c450513          	addi	a0,a0,196 # 5470 <malloc+0x21c>
     3b4:	20d040ef          	jal	4dc0 <unlink>

  exit(0);
     3b8:	4501                	li	a0,0
     3ba:	1b7040ef          	jal	4d70 <exit>

00000000000003be <outofinodes>:
  }
}

void
outofinodes(char *s)
{
     3be:	715d                	addi	sp,sp,-80
     3c0:	e486                	sd	ra,72(sp)
     3c2:	e0a2                	sd	s0,64(sp)
     3c4:	fc26                	sd	s1,56(sp)
     3c6:	f84a                	sd	s2,48(sp)
     3c8:	f44e                	sd	s3,40(sp)
     3ca:	0880                	addi	s0,sp,80
  int nzz = 32*32;
  for(int i = 0; i < nzz; i++){
     3cc:	4481                	li	s1,0
    char name[32];
    name[0] = 'z';
     3ce:	07a00913          	li	s2,122
  for(int i = 0; i < nzz; i++){
     3d2:	40000993          	li	s3,1024
    name[0] = 'z';
     3d6:	fb240823          	sb	s2,-80(s0)
    name[1] = 'z';
     3da:	fb2408a3          	sb	s2,-79(s0)
    name[2] = '0' + (i / 32);
     3de:	41f4d71b          	sraiw	a4,s1,0x1f
     3e2:	01b7571b          	srliw	a4,a4,0x1b
     3e6:	009707bb          	addw	a5,a4,s1
     3ea:	4057d69b          	sraiw	a3,a5,0x5
     3ee:	0306869b          	addiw	a3,a3,48
     3f2:	fad40923          	sb	a3,-78(s0)
    name[3] = '0' + (i % 32);
     3f6:	8bfd                	andi	a5,a5,31
     3f8:	9f99                	subw	a5,a5,a4
     3fa:	0307879b          	addiw	a5,a5,48
     3fe:	faf409a3          	sb	a5,-77(s0)
    name[4] = '\0';
     402:	fa040a23          	sb	zero,-76(s0)
    unlink(name);
     406:	fb040513          	addi	a0,s0,-80
     40a:	1b7040ef          	jal	4dc0 <unlink>
    int fd = open(name, O_CREATE|O_RDWR|O_TRUNC);
     40e:	60200593          	li	a1,1538
     412:	fb040513          	addi	a0,s0,-80
     416:	19b040ef          	jal	4db0 <open>
    if(fd < 0){
     41a:	00054763          	bltz	a0,428 <outofinodes+0x6a>
      // failure is eventually expected.
      break;
    }
    close(fd);
     41e:	17b040ef          	jal	4d98 <close>
  for(int i = 0; i < nzz; i++){
     422:	2485                	addiw	s1,s1,1
     424:	fb3499e3          	bne	s1,s3,3d6 <outofinodes+0x18>
     428:	4481                	li	s1,0
  }

  for(int i = 0; i < nzz; i++){
    char name[32];
    name[0] = 'z';
     42a:	07a00913          	li	s2,122
  for(int i = 0; i < nzz; i++){
     42e:	40000993          	li	s3,1024
    name[0] = 'z';
     432:	fb240823          	sb	s2,-80(s0)
    name[1] = 'z';
     436:	fb2408a3          	sb	s2,-79(s0)
    name[2] = '0' + (i / 32);
     43a:	41f4d71b          	sraiw	a4,s1,0x1f
     43e:	01b7571b          	srliw	a4,a4,0x1b
     442:	009707bb          	addw	a5,a4,s1
     446:	4057d69b          	sraiw	a3,a5,0x5
     44a:	0306869b          	addiw	a3,a3,48
     44e:	fad40923          	sb	a3,-78(s0)
    name[3] = '0' + (i % 32);
     452:	8bfd                	andi	a5,a5,31
     454:	9f99                	subw	a5,a5,a4
     456:	0307879b          	addiw	a5,a5,48
     45a:	faf409a3          	sb	a5,-77(s0)
    name[4] = '\0';
     45e:	fa040a23          	sb	zero,-76(s0)
    unlink(name);
     462:	fb040513          	addi	a0,s0,-80
     466:	15b040ef          	jal	4dc0 <unlink>
  for(int i = 0; i < nzz; i++){
     46a:	2485                	addiw	s1,s1,1
     46c:	fd3493e3          	bne	s1,s3,432 <outofinodes+0x74>
  }
}
     470:	60a6                	ld	ra,72(sp)
     472:	6406                	ld	s0,64(sp)
     474:	74e2                	ld	s1,56(sp)
     476:	7942                	ld	s2,48(sp)
     478:	79a2                	ld	s3,40(sp)
     47a:	6161                	addi	sp,sp,80
     47c:	8082                	ret

000000000000047e <copyin>:
{
     47e:	7159                	addi	sp,sp,-112
     480:	f486                	sd	ra,104(sp)
     482:	f0a2                	sd	s0,96(sp)
     484:	eca6                	sd	s1,88(sp)
     486:	e8ca                	sd	s2,80(sp)
     488:	e4ce                	sd	s3,72(sp)
     48a:	e0d2                	sd	s4,64(sp)
     48c:	fc56                	sd	s5,56(sp)
     48e:	1880                	addi	s0,sp,112
  uint64 addrs[] = { 0x80000000LL, 0x3fffffe000, 0x3ffffff000, 0x4000000000,
     490:	00007797          	auipc	a5,0x7
     494:	43078793          	addi	a5,a5,1072 # 78c0 <malloc+0x266c>
     498:	638c                	ld	a1,0(a5)
     49a:	6790                	ld	a2,8(a5)
     49c:	6b94                	ld	a3,16(a5)
     49e:	6f98                	ld	a4,24(a5)
     4a0:	739c                	ld	a5,32(a5)
     4a2:	f8b43c23          	sd	a1,-104(s0)
     4a6:	fac43023          	sd	a2,-96(s0)
     4aa:	fad43423          	sd	a3,-88(s0)
     4ae:	fae43823          	sd	a4,-80(s0)
     4b2:	faf43c23          	sd	a5,-72(s0)
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
     4b6:	f9840913          	addi	s2,s0,-104
     4ba:	fc040a93          	addi	s5,s0,-64
    int fd = open("copyin1", O_CREATE|O_WRONLY);
     4be:	00005a17          	auipc	s4,0x5
     4c2:	fe2a0a13          	addi	s4,s4,-30 # 54a0 <malloc+0x24c>
    uint64 addr = addrs[ai];
     4c6:	00093983          	ld	s3,0(s2)
    int fd = open("copyin1", O_CREATE|O_WRONLY);
     4ca:	20100593          	li	a1,513
     4ce:	8552                	mv	a0,s4
     4d0:	0e1040ef          	jal	4db0 <open>
     4d4:	84aa                	mv	s1,a0
    if(fd < 0){
     4d6:	06054763          	bltz	a0,544 <copyin+0xc6>
    int n = write(fd, (void*)addr, 8192);
     4da:	6609                	lui	a2,0x2
     4dc:	85ce                	mv	a1,s3
     4de:	0b3040ef          	jal	4d90 <write>
    if(n >= 0){
     4e2:	06055a63          	bgez	a0,556 <copyin+0xd8>
    close(fd);
     4e6:	8526                	mv	a0,s1
     4e8:	0b1040ef          	jal	4d98 <close>
    unlink("copyin1");
     4ec:	8552                	mv	a0,s4
     4ee:	0d3040ef          	jal	4dc0 <unlink>
    n = write(1, (char*)addr, 8192);
     4f2:	6609                	lui	a2,0x2
     4f4:	85ce                	mv	a1,s3
     4f6:	4505                	li	a0,1
     4f8:	099040ef          	jal	4d90 <write>
    if(n > 0){
     4fc:	06a04863          	bgtz	a0,56c <copyin+0xee>
    if(pipe(fds) < 0){
     500:	f9040513          	addi	a0,s0,-112
     504:	07d040ef          	jal	4d80 <pipe>
     508:	06054d63          	bltz	a0,582 <copyin+0x104>
    n = write(fds[1], (char*)addr, 8192);
     50c:	6609                	lui	a2,0x2
     50e:	85ce                	mv	a1,s3
     510:	f9442503          	lw	a0,-108(s0)
     514:	07d040ef          	jal	4d90 <write>
    if(n > 0){
     518:	06a04e63          	bgtz	a0,594 <copyin+0x116>
    close(fds[0]);
     51c:	f9042503          	lw	a0,-112(s0)
     520:	079040ef          	jal	4d98 <close>
    close(fds[1]);
     524:	f9442503          	lw	a0,-108(s0)
     528:	071040ef          	jal	4d98 <close>
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
     52c:	0921                	addi	s2,s2,8
     52e:	f9591ce3          	bne	s2,s5,4c6 <copyin+0x48>
}
     532:	70a6                	ld	ra,104(sp)
     534:	7406                	ld	s0,96(sp)
     536:	64e6                	ld	s1,88(sp)
     538:	6946                	ld	s2,80(sp)
     53a:	69a6                	ld	s3,72(sp)
     53c:	6a06                	ld	s4,64(sp)
     53e:	7ae2                	ld	s5,56(sp)
     540:	6165                	addi	sp,sp,112
     542:	8082                	ret
      printf("open(copyin1) failed\n");
     544:	00005517          	auipc	a0,0x5
     548:	f6450513          	addi	a0,a0,-156 # 54a8 <malloc+0x254>
     54c:	455040ef          	jal	51a0 <printf>
      exit(1);
     550:	4505                	li	a0,1
     552:	01f040ef          	jal	4d70 <exit>
      printf("write(fd, %p, 8192) returned %d, not -1\n", (void*)addr, n);
     556:	862a                	mv	a2,a0
     558:	85ce                	mv	a1,s3
     55a:	00005517          	auipc	a0,0x5
     55e:	f6650513          	addi	a0,a0,-154 # 54c0 <malloc+0x26c>
     562:	43f040ef          	jal	51a0 <printf>
      exit(1);
     566:	4505                	li	a0,1
     568:	009040ef          	jal	4d70 <exit>
      printf("write(1, %p, 8192) returned %d, not -1 or 0\n", (void*)addr, n);
     56c:	862a                	mv	a2,a0
     56e:	85ce                	mv	a1,s3
     570:	00005517          	auipc	a0,0x5
     574:	f8050513          	addi	a0,a0,-128 # 54f0 <malloc+0x29c>
     578:	429040ef          	jal	51a0 <printf>
      exit(1);
     57c:	4505                	li	a0,1
     57e:	7f2040ef          	jal	4d70 <exit>
      printf("pipe() failed\n");
     582:	00005517          	auipc	a0,0x5
     586:	f9e50513          	addi	a0,a0,-98 # 5520 <malloc+0x2cc>
     58a:	417040ef          	jal	51a0 <printf>
      exit(1);
     58e:	4505                	li	a0,1
     590:	7e0040ef          	jal	4d70 <exit>
      printf("write(pipe, %p, 8192) returned %d, not -1 or 0\n", (void*)addr, n);
     594:	862a                	mv	a2,a0
     596:	85ce                	mv	a1,s3
     598:	00005517          	auipc	a0,0x5
     59c:	f9850513          	addi	a0,a0,-104 # 5530 <malloc+0x2dc>
     5a0:	401040ef          	jal	51a0 <printf>
      exit(1);
     5a4:	4505                	li	a0,1
     5a6:	7ca040ef          	jal	4d70 <exit>

00000000000005aa <copyout>:
{
     5aa:	7119                	addi	sp,sp,-128
     5ac:	fc86                	sd	ra,120(sp)
     5ae:	f8a2                	sd	s0,112(sp)
     5b0:	f4a6                	sd	s1,104(sp)
     5b2:	f0ca                	sd	s2,96(sp)
     5b4:	ecce                	sd	s3,88(sp)
     5b6:	e8d2                	sd	s4,80(sp)
     5b8:	e4d6                	sd	s5,72(sp)
     5ba:	e0da                	sd	s6,64(sp)
     5bc:	0100                	addi	s0,sp,128
  uint64 addrs[] = { 0LL, 0x80000000LL, 0x3fffffe000, 0x3ffffff000, 0x4000000000,
     5be:	00007797          	auipc	a5,0x7
     5c2:	30278793          	addi	a5,a5,770 # 78c0 <malloc+0x266c>
     5c6:	7788                	ld	a0,40(a5)
     5c8:	7b8c                	ld	a1,48(a5)
     5ca:	7f90                	ld	a2,56(a5)
     5cc:	63b4                	ld	a3,64(a5)
     5ce:	67b8                	ld	a4,72(a5)
     5d0:	6bbc                	ld	a5,80(a5)
     5d2:	f8a43823          	sd	a0,-112(s0)
     5d6:	f8b43c23          	sd	a1,-104(s0)
     5da:	fac43023          	sd	a2,-96(s0)
     5de:	fad43423          	sd	a3,-88(s0)
     5e2:	fae43823          	sd	a4,-80(s0)
     5e6:	faf43c23          	sd	a5,-72(s0)
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
     5ea:	f9040913          	addi	s2,s0,-112
     5ee:	fc040b13          	addi	s6,s0,-64
    int fd = open("README", 0);
     5f2:	00005a17          	auipc	s4,0x5
     5f6:	f6ea0a13          	addi	s4,s4,-146 # 5560 <malloc+0x30c>
    n = write(fds[1], "x", 1);
     5fa:	00005a97          	auipc	s5,0x5
     5fe:	dfea8a93          	addi	s5,s5,-514 # 53f8 <malloc+0x1a4>
    uint64 addr = addrs[ai];
     602:	00093983          	ld	s3,0(s2)
    int fd = open("README", 0);
     606:	4581                	li	a1,0
     608:	8552                	mv	a0,s4
     60a:	7a6040ef          	jal	4db0 <open>
     60e:	84aa                	mv	s1,a0
    if(fd < 0){
     610:	06054763          	bltz	a0,67e <copyout+0xd4>
    int n = read(fd, (void*)addr, 8192);
     614:	6609                	lui	a2,0x2
     616:	85ce                	mv	a1,s3
     618:	770040ef          	jal	4d88 <read>
    if(n > 0){
     61c:	06a04a63          	bgtz	a0,690 <copyout+0xe6>
    close(fd);
     620:	8526                	mv	a0,s1
     622:	776040ef          	jal	4d98 <close>
    if(pipe(fds) < 0){
     626:	f8840513          	addi	a0,s0,-120
     62a:	756040ef          	jal	4d80 <pipe>
     62e:	06054c63          	bltz	a0,6a6 <copyout+0xfc>
    n = write(fds[1], "x", 1);
     632:	4605                	li	a2,1
     634:	85d6                	mv	a1,s5
     636:	f8c42503          	lw	a0,-116(s0)
     63a:	756040ef          	jal	4d90 <write>
    if(n != 1){
     63e:	4785                	li	a5,1
     640:	06f51c63          	bne	a0,a5,6b8 <copyout+0x10e>
    n = read(fds[0], (void*)addr, 8192);
     644:	6609                	lui	a2,0x2
     646:	85ce                	mv	a1,s3
     648:	f8842503          	lw	a0,-120(s0)
     64c:	73c040ef          	jal	4d88 <read>
    if(n > 0){
     650:	06a04d63          	bgtz	a0,6ca <copyout+0x120>
    close(fds[0]);
     654:	f8842503          	lw	a0,-120(s0)
     658:	740040ef          	jal	4d98 <close>
    close(fds[1]);
     65c:	f8c42503          	lw	a0,-116(s0)
     660:	738040ef          	jal	4d98 <close>
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
     664:	0921                	addi	s2,s2,8
     666:	f9691ee3          	bne	s2,s6,602 <copyout+0x58>
}
     66a:	70e6                	ld	ra,120(sp)
     66c:	7446                	ld	s0,112(sp)
     66e:	74a6                	ld	s1,104(sp)
     670:	7906                	ld	s2,96(sp)
     672:	69e6                	ld	s3,88(sp)
     674:	6a46                	ld	s4,80(sp)
     676:	6aa6                	ld	s5,72(sp)
     678:	6b06                	ld	s6,64(sp)
     67a:	6109                	addi	sp,sp,128
     67c:	8082                	ret
      printf("open(README) failed\n");
     67e:	00005517          	auipc	a0,0x5
     682:	eea50513          	addi	a0,a0,-278 # 5568 <malloc+0x314>
     686:	31b040ef          	jal	51a0 <printf>
      exit(1);
     68a:	4505                	li	a0,1
     68c:	6e4040ef          	jal	4d70 <exit>
      printf("read(fd, %p, 8192) returned %d, not -1 or 0\n", (void*)addr, n);
     690:	862a                	mv	a2,a0
     692:	85ce                	mv	a1,s3
     694:	00005517          	auipc	a0,0x5
     698:	eec50513          	addi	a0,a0,-276 # 5580 <malloc+0x32c>
     69c:	305040ef          	jal	51a0 <printf>
      exit(1);
     6a0:	4505                	li	a0,1
     6a2:	6ce040ef          	jal	4d70 <exit>
      printf("pipe() failed\n");
     6a6:	00005517          	auipc	a0,0x5
     6aa:	e7a50513          	addi	a0,a0,-390 # 5520 <malloc+0x2cc>
     6ae:	2f3040ef          	jal	51a0 <printf>
      exit(1);
     6b2:	4505                	li	a0,1
     6b4:	6bc040ef          	jal	4d70 <exit>
      printf("pipe write failed\n");
     6b8:	00005517          	auipc	a0,0x5
     6bc:	ef850513          	addi	a0,a0,-264 # 55b0 <malloc+0x35c>
     6c0:	2e1040ef          	jal	51a0 <printf>
      exit(1);
     6c4:	4505                	li	a0,1
     6c6:	6aa040ef          	jal	4d70 <exit>
      printf("read(pipe, %p, 8192) returned %d, not -1 or 0\n", (void*)addr, n);
     6ca:	862a                	mv	a2,a0
     6cc:	85ce                	mv	a1,s3
     6ce:	00005517          	auipc	a0,0x5
     6d2:	efa50513          	addi	a0,a0,-262 # 55c8 <malloc+0x374>
     6d6:	2cb040ef          	jal	51a0 <printf>
      exit(1);
     6da:	4505                	li	a0,1
     6dc:	694040ef          	jal	4d70 <exit>

00000000000006e0 <truncate1>:
{
     6e0:	711d                	addi	sp,sp,-96
     6e2:	ec86                	sd	ra,88(sp)
     6e4:	e8a2                	sd	s0,80(sp)
     6e6:	e4a6                	sd	s1,72(sp)
     6e8:	e0ca                	sd	s2,64(sp)
     6ea:	fc4e                	sd	s3,56(sp)
     6ec:	f852                	sd	s4,48(sp)
     6ee:	f456                	sd	s5,40(sp)
     6f0:	1080                	addi	s0,sp,96
     6f2:	8aaa                	mv	s5,a0
  unlink("truncfile");
     6f4:	00005517          	auipc	a0,0x5
     6f8:	cec50513          	addi	a0,a0,-788 # 53e0 <malloc+0x18c>
     6fc:	6c4040ef          	jal	4dc0 <unlink>
  int fd1 = open("truncfile", O_CREATE|O_WRONLY|O_TRUNC);
     700:	60100593          	li	a1,1537
     704:	00005517          	auipc	a0,0x5
     708:	cdc50513          	addi	a0,a0,-804 # 53e0 <malloc+0x18c>
     70c:	6a4040ef          	jal	4db0 <open>
     710:	84aa                	mv	s1,a0
  write(fd1, "abcd", 4);
     712:	4611                	li	a2,4
     714:	00005597          	auipc	a1,0x5
     718:	cdc58593          	addi	a1,a1,-804 # 53f0 <malloc+0x19c>
     71c:	674040ef          	jal	4d90 <write>
  close(fd1);
     720:	8526                	mv	a0,s1
     722:	676040ef          	jal	4d98 <close>
  int fd2 = open("truncfile", O_RDONLY);
     726:	4581                	li	a1,0
     728:	00005517          	auipc	a0,0x5
     72c:	cb850513          	addi	a0,a0,-840 # 53e0 <malloc+0x18c>
     730:	680040ef          	jal	4db0 <open>
     734:	84aa                	mv	s1,a0
  int n = read(fd2, buf, sizeof(buf));
     736:	02000613          	li	a2,32
     73a:	fa040593          	addi	a1,s0,-96
     73e:	64a040ef          	jal	4d88 <read>
  if(n != 4){
     742:	4791                	li	a5,4
     744:	0af51863          	bne	a0,a5,7f4 <truncate1+0x114>
  fd1 = open("truncfile", O_WRONLY|O_TRUNC);
     748:	40100593          	li	a1,1025
     74c:	00005517          	auipc	a0,0x5
     750:	c9450513          	addi	a0,a0,-876 # 53e0 <malloc+0x18c>
     754:	65c040ef          	jal	4db0 <open>
     758:	89aa                	mv	s3,a0
  int fd3 = open("truncfile", O_RDONLY);
     75a:	4581                	li	a1,0
     75c:	00005517          	auipc	a0,0x5
     760:	c8450513          	addi	a0,a0,-892 # 53e0 <malloc+0x18c>
     764:	64c040ef          	jal	4db0 <open>
     768:	892a                	mv	s2,a0
  n = read(fd3, buf, sizeof(buf));
     76a:	02000613          	li	a2,32
     76e:	fa040593          	addi	a1,s0,-96
     772:	616040ef          	jal	4d88 <read>
     776:	8a2a                	mv	s4,a0
  if(n != 0){
     778:	e949                	bnez	a0,80a <truncate1+0x12a>
  n = read(fd2, buf, sizeof(buf));
     77a:	02000613          	li	a2,32
     77e:	fa040593          	addi	a1,s0,-96
     782:	8526                	mv	a0,s1
     784:	604040ef          	jal	4d88 <read>
     788:	8a2a                	mv	s4,a0
  if(n != 0){
     78a:	e155                	bnez	a0,82e <truncate1+0x14e>
  write(fd1, "abcdef", 6);
     78c:	4619                	li	a2,6
     78e:	00005597          	auipc	a1,0x5
     792:	eca58593          	addi	a1,a1,-310 # 5658 <malloc+0x404>
     796:	854e                	mv	a0,s3
     798:	5f8040ef          	jal	4d90 <write>
  n = read(fd3, buf, sizeof(buf));
     79c:	02000613          	li	a2,32
     7a0:	fa040593          	addi	a1,s0,-96
     7a4:	854a                	mv	a0,s2
     7a6:	5e2040ef          	jal	4d88 <read>
  if(n != 6){
     7aa:	4799                	li	a5,6
     7ac:	0af51363          	bne	a0,a5,852 <truncate1+0x172>
  n = read(fd2, buf, sizeof(buf));
     7b0:	02000613          	li	a2,32
     7b4:	fa040593          	addi	a1,s0,-96
     7b8:	8526                	mv	a0,s1
     7ba:	5ce040ef          	jal	4d88 <read>
  if(n != 2){
     7be:	4789                	li	a5,2
     7c0:	0af51463          	bne	a0,a5,868 <truncate1+0x188>
  unlink("truncfile");
     7c4:	00005517          	auipc	a0,0x5
     7c8:	c1c50513          	addi	a0,a0,-996 # 53e0 <malloc+0x18c>
     7cc:	5f4040ef          	jal	4dc0 <unlink>
  close(fd1);
     7d0:	854e                	mv	a0,s3
     7d2:	5c6040ef          	jal	4d98 <close>
  close(fd2);
     7d6:	8526                	mv	a0,s1
     7d8:	5c0040ef          	jal	4d98 <close>
  close(fd3);
     7dc:	854a                	mv	a0,s2
     7de:	5ba040ef          	jal	4d98 <close>
}
     7e2:	60e6                	ld	ra,88(sp)
     7e4:	6446                	ld	s0,80(sp)
     7e6:	64a6                	ld	s1,72(sp)
     7e8:	6906                	ld	s2,64(sp)
     7ea:	79e2                	ld	s3,56(sp)
     7ec:	7a42                	ld	s4,48(sp)
     7ee:	7aa2                	ld	s5,40(sp)
     7f0:	6125                	addi	sp,sp,96
     7f2:	8082                	ret
    printf("%s: read %d bytes, wanted 4\n", s, n);
     7f4:	862a                	mv	a2,a0
     7f6:	85d6                	mv	a1,s5
     7f8:	00005517          	auipc	a0,0x5
     7fc:	e0050513          	addi	a0,a0,-512 # 55f8 <malloc+0x3a4>
     800:	1a1040ef          	jal	51a0 <printf>
    exit(1);
     804:	4505                	li	a0,1
     806:	56a040ef          	jal	4d70 <exit>
    printf("aaa fd3=%d\n", fd3);
     80a:	85ca                	mv	a1,s2
     80c:	00005517          	auipc	a0,0x5
     810:	e0c50513          	addi	a0,a0,-500 # 5618 <malloc+0x3c4>
     814:	18d040ef          	jal	51a0 <printf>
    printf("%s: read %d bytes, wanted 0\n", s, n);
     818:	8652                	mv	a2,s4
     81a:	85d6                	mv	a1,s5
     81c:	00005517          	auipc	a0,0x5
     820:	e0c50513          	addi	a0,a0,-500 # 5628 <malloc+0x3d4>
     824:	17d040ef          	jal	51a0 <printf>
    exit(1);
     828:	4505                	li	a0,1
     82a:	546040ef          	jal	4d70 <exit>
    printf("bbb fd2=%d\n", fd2);
     82e:	85a6                	mv	a1,s1
     830:	00005517          	auipc	a0,0x5
     834:	e1850513          	addi	a0,a0,-488 # 5648 <malloc+0x3f4>
     838:	169040ef          	jal	51a0 <printf>
    printf("%s: read %d bytes, wanted 0\n", s, n);
     83c:	8652                	mv	a2,s4
     83e:	85d6                	mv	a1,s5
     840:	00005517          	auipc	a0,0x5
     844:	de850513          	addi	a0,a0,-536 # 5628 <malloc+0x3d4>
     848:	159040ef          	jal	51a0 <printf>
    exit(1);
     84c:	4505                	li	a0,1
     84e:	522040ef          	jal	4d70 <exit>
    printf("%s: read %d bytes, wanted 6\n", s, n);
     852:	862a                	mv	a2,a0
     854:	85d6                	mv	a1,s5
     856:	00005517          	auipc	a0,0x5
     85a:	e0a50513          	addi	a0,a0,-502 # 5660 <malloc+0x40c>
     85e:	143040ef          	jal	51a0 <printf>
    exit(1);
     862:	4505                	li	a0,1
     864:	50c040ef          	jal	4d70 <exit>
    printf("%s: read %d bytes, wanted 2\n", s, n);
     868:	862a                	mv	a2,a0
     86a:	85d6                	mv	a1,s5
     86c:	00005517          	auipc	a0,0x5
     870:	e1450513          	addi	a0,a0,-492 # 5680 <malloc+0x42c>
     874:	12d040ef          	jal	51a0 <printf>
    exit(1);
     878:	4505                	li	a0,1
     87a:	4f6040ef          	jal	4d70 <exit>

000000000000087e <writetest>:
{
     87e:	7139                	addi	sp,sp,-64
     880:	fc06                	sd	ra,56(sp)
     882:	f822                	sd	s0,48(sp)
     884:	f426                	sd	s1,40(sp)
     886:	f04a                	sd	s2,32(sp)
     888:	ec4e                	sd	s3,24(sp)
     88a:	e852                	sd	s4,16(sp)
     88c:	e456                	sd	s5,8(sp)
     88e:	e05a                	sd	s6,0(sp)
     890:	0080                	addi	s0,sp,64
     892:	8b2a                	mv	s6,a0
  fd = open("small", O_CREATE|O_RDWR);
     894:	20200593          	li	a1,514
     898:	00005517          	auipc	a0,0x5
     89c:	e0850513          	addi	a0,a0,-504 # 56a0 <malloc+0x44c>
     8a0:	510040ef          	jal	4db0 <open>
  if(fd < 0){
     8a4:	08054f63          	bltz	a0,942 <writetest+0xc4>
     8a8:	892a                	mv	s2,a0
     8aa:	4481                	li	s1,0
    if(write(fd, "aaaaaaaaaa", SZ) != SZ){
     8ac:	00005997          	auipc	s3,0x5
     8b0:	e1c98993          	addi	s3,s3,-484 # 56c8 <malloc+0x474>
    if(write(fd, "bbbbbbbbbb", SZ) != SZ){
     8b4:	00005a97          	auipc	s5,0x5
     8b8:	e4ca8a93          	addi	s5,s5,-436 # 5700 <malloc+0x4ac>
  for(i = 0; i < N; i++){
     8bc:	06400a13          	li	s4,100
    if(write(fd, "aaaaaaaaaa", SZ) != SZ){
     8c0:	4629                	li	a2,10
     8c2:	85ce                	mv	a1,s3
     8c4:	854a                	mv	a0,s2
     8c6:	4ca040ef          	jal	4d90 <write>
     8ca:	47a9                	li	a5,10
     8cc:	08f51563          	bne	a0,a5,956 <writetest+0xd8>
    if(write(fd, "bbbbbbbbbb", SZ) != SZ){
     8d0:	4629                	li	a2,10
     8d2:	85d6                	mv	a1,s5
     8d4:	854a                	mv	a0,s2
     8d6:	4ba040ef          	jal	4d90 <write>
     8da:	47a9                	li	a5,10
     8dc:	08f51863          	bne	a0,a5,96c <writetest+0xee>
  for(i = 0; i < N; i++){
     8e0:	2485                	addiw	s1,s1,1
     8e2:	fd449fe3          	bne	s1,s4,8c0 <writetest+0x42>
  close(fd);
     8e6:	854a                	mv	a0,s2
     8e8:	4b0040ef          	jal	4d98 <close>
  fd = open("small", O_RDONLY);
     8ec:	4581                	li	a1,0
     8ee:	00005517          	auipc	a0,0x5
     8f2:	db250513          	addi	a0,a0,-590 # 56a0 <malloc+0x44c>
     8f6:	4ba040ef          	jal	4db0 <open>
     8fa:	84aa                	mv	s1,a0
  if(fd < 0){
     8fc:	08054363          	bltz	a0,982 <writetest+0x104>
  i = read(fd, buf, N*SZ*2);
     900:	7d000613          	li	a2,2000
     904:	0000c597          	auipc	a1,0xc
     908:	3a458593          	addi	a1,a1,932 # cca8 <buf>
     90c:	47c040ef          	jal	4d88 <read>
  if(i != N*SZ*2){
     910:	7d000793          	li	a5,2000
     914:	08f51163          	bne	a0,a5,996 <writetest+0x118>
  close(fd);
     918:	8526                	mv	a0,s1
     91a:	47e040ef          	jal	4d98 <close>
  if(unlink("small") < 0){
     91e:	00005517          	auipc	a0,0x5
     922:	d8250513          	addi	a0,a0,-638 # 56a0 <malloc+0x44c>
     926:	49a040ef          	jal	4dc0 <unlink>
     92a:	08054063          	bltz	a0,9aa <writetest+0x12c>
}
     92e:	70e2                	ld	ra,56(sp)
     930:	7442                	ld	s0,48(sp)
     932:	74a2                	ld	s1,40(sp)
     934:	7902                	ld	s2,32(sp)
     936:	69e2                	ld	s3,24(sp)
     938:	6a42                	ld	s4,16(sp)
     93a:	6aa2                	ld	s5,8(sp)
     93c:	6b02                	ld	s6,0(sp)
     93e:	6121                	addi	sp,sp,64
     940:	8082                	ret
    printf("%s: error: creat small failed!\n", s);
     942:	85da                	mv	a1,s6
     944:	00005517          	auipc	a0,0x5
     948:	d6450513          	addi	a0,a0,-668 # 56a8 <malloc+0x454>
     94c:	055040ef          	jal	51a0 <printf>
    exit(1);
     950:	4505                	li	a0,1
     952:	41e040ef          	jal	4d70 <exit>
      printf("%s: error: write aa %d new file failed\n", s, i);
     956:	8626                	mv	a2,s1
     958:	85da                	mv	a1,s6
     95a:	00005517          	auipc	a0,0x5
     95e:	d7e50513          	addi	a0,a0,-642 # 56d8 <malloc+0x484>
     962:	03f040ef          	jal	51a0 <printf>
      exit(1);
     966:	4505                	li	a0,1
     968:	408040ef          	jal	4d70 <exit>
      printf("%s: error: write bb %d new file failed\n", s, i);
     96c:	8626                	mv	a2,s1
     96e:	85da                	mv	a1,s6
     970:	00005517          	auipc	a0,0x5
     974:	da050513          	addi	a0,a0,-608 # 5710 <malloc+0x4bc>
     978:	029040ef          	jal	51a0 <printf>
      exit(1);
     97c:	4505                	li	a0,1
     97e:	3f2040ef          	jal	4d70 <exit>
    printf("%s: error: open small failed!\n", s);
     982:	85da                	mv	a1,s6
     984:	00005517          	auipc	a0,0x5
     988:	db450513          	addi	a0,a0,-588 # 5738 <malloc+0x4e4>
     98c:	015040ef          	jal	51a0 <printf>
    exit(1);
     990:	4505                	li	a0,1
     992:	3de040ef          	jal	4d70 <exit>
    printf("%s: read failed\n", s);
     996:	85da                	mv	a1,s6
     998:	00005517          	auipc	a0,0x5
     99c:	dc050513          	addi	a0,a0,-576 # 5758 <malloc+0x504>
     9a0:	001040ef          	jal	51a0 <printf>
    exit(1);
     9a4:	4505                	li	a0,1
     9a6:	3ca040ef          	jal	4d70 <exit>
    printf("%s: unlink small failed\n", s);
     9aa:	85da                	mv	a1,s6
     9ac:	00005517          	auipc	a0,0x5
     9b0:	dc450513          	addi	a0,a0,-572 # 5770 <malloc+0x51c>
     9b4:	7ec040ef          	jal	51a0 <printf>
    exit(1);
     9b8:	4505                	li	a0,1
     9ba:	3b6040ef          	jal	4d70 <exit>

00000000000009be <writebig>:
{
     9be:	7139                	addi	sp,sp,-64
     9c0:	fc06                	sd	ra,56(sp)
     9c2:	f822                	sd	s0,48(sp)
     9c4:	f426                	sd	s1,40(sp)
     9c6:	f04a                	sd	s2,32(sp)
     9c8:	ec4e                	sd	s3,24(sp)
     9ca:	e852                	sd	s4,16(sp)
     9cc:	e456                	sd	s5,8(sp)
     9ce:	0080                	addi	s0,sp,64
     9d0:	8aaa                	mv	s5,a0
  fd = open("big", O_CREATE|O_RDWR);
     9d2:	20200593          	li	a1,514
     9d6:	00005517          	auipc	a0,0x5
     9da:	dba50513          	addi	a0,a0,-582 # 5790 <malloc+0x53c>
     9de:	3d2040ef          	jal	4db0 <open>
     9e2:	89aa                	mv	s3,a0
  for(i = 0; i < MAXFILE; i++){
     9e4:	4481                	li	s1,0
    ((int*)buf)[0] = i;
     9e6:	0000c917          	auipc	s2,0xc
     9ea:	2c290913          	addi	s2,s2,706 # cca8 <buf>
  for(i = 0; i < MAXFILE; i++){
     9ee:	10c00a13          	li	s4,268
  if(fd < 0){
     9f2:	06054463          	bltz	a0,a5a <writebig+0x9c>
    ((int*)buf)[0] = i;
     9f6:	00992023          	sw	s1,0(s2)
    if(write(fd, buf, BSIZE) != BSIZE){
     9fa:	40000613          	li	a2,1024
     9fe:	85ca                	mv	a1,s2
     a00:	854e                	mv	a0,s3
     a02:	38e040ef          	jal	4d90 <write>
     a06:	40000793          	li	a5,1024
     a0a:	06f51263          	bne	a0,a5,a6e <writebig+0xb0>
  for(i = 0; i < MAXFILE; i++){
     a0e:	2485                	addiw	s1,s1,1
     a10:	ff4493e3          	bne	s1,s4,9f6 <writebig+0x38>
  close(fd);
     a14:	854e                	mv	a0,s3
     a16:	382040ef          	jal	4d98 <close>
  fd = open("big", O_RDONLY);
     a1a:	4581                	li	a1,0
     a1c:	00005517          	auipc	a0,0x5
     a20:	d7450513          	addi	a0,a0,-652 # 5790 <malloc+0x53c>
     a24:	38c040ef          	jal	4db0 <open>
     a28:	89aa                	mv	s3,a0
  n = 0;
     a2a:	4481                	li	s1,0
    i = read(fd, buf, BSIZE);
     a2c:	0000c917          	auipc	s2,0xc
     a30:	27c90913          	addi	s2,s2,636 # cca8 <buf>
  if(fd < 0){
     a34:	04054863          	bltz	a0,a84 <writebig+0xc6>
    i = read(fd, buf, BSIZE);
     a38:	40000613          	li	a2,1024
     a3c:	85ca                	mv	a1,s2
     a3e:	854e                	mv	a0,s3
     a40:	348040ef          	jal	4d88 <read>
    if(i == 0){
     a44:	c931                	beqz	a0,a98 <writebig+0xda>
    } else if(i != BSIZE){
     a46:	40000793          	li	a5,1024
     a4a:	08f51a63          	bne	a0,a5,ade <writebig+0x120>
    if(((int*)buf)[0] != n){
     a4e:	00092683          	lw	a3,0(s2)
     a52:	0a969163          	bne	a3,s1,af4 <writebig+0x136>
    n++;
     a56:	2485                	addiw	s1,s1,1
    i = read(fd, buf, BSIZE);
     a58:	b7c5                	j	a38 <writebig+0x7a>
    printf("%s: error: creat big failed!\n", s);
     a5a:	85d6                	mv	a1,s5
     a5c:	00005517          	auipc	a0,0x5
     a60:	d3c50513          	addi	a0,a0,-708 # 5798 <malloc+0x544>
     a64:	73c040ef          	jal	51a0 <printf>
    exit(1);
     a68:	4505                	li	a0,1
     a6a:	306040ef          	jal	4d70 <exit>
      printf("%s: error: write big file failed i=%d\n", s, i);
     a6e:	8626                	mv	a2,s1
     a70:	85d6                	mv	a1,s5
     a72:	00005517          	auipc	a0,0x5
     a76:	d4650513          	addi	a0,a0,-698 # 57b8 <malloc+0x564>
     a7a:	726040ef          	jal	51a0 <printf>
      exit(1);
     a7e:	4505                	li	a0,1
     a80:	2f0040ef          	jal	4d70 <exit>
    printf("%s: error: open big failed!\n", s);
     a84:	85d6                	mv	a1,s5
     a86:	00005517          	auipc	a0,0x5
     a8a:	d5a50513          	addi	a0,a0,-678 # 57e0 <malloc+0x58c>
     a8e:	712040ef          	jal	51a0 <printf>
    exit(1);
     a92:	4505                	li	a0,1
     a94:	2dc040ef          	jal	4d70 <exit>
      if(n != MAXFILE){
     a98:	10c00793          	li	a5,268
     a9c:	02f49663          	bne	s1,a5,ac8 <writebig+0x10a>
  close(fd);
     aa0:	854e                	mv	a0,s3
     aa2:	2f6040ef          	jal	4d98 <close>
  if(unlink("big") < 0){
     aa6:	00005517          	auipc	a0,0x5
     aaa:	cea50513          	addi	a0,a0,-790 # 5790 <malloc+0x53c>
     aae:	312040ef          	jal	4dc0 <unlink>
     ab2:	04054c63          	bltz	a0,b0a <writebig+0x14c>
}
     ab6:	70e2                	ld	ra,56(sp)
     ab8:	7442                	ld	s0,48(sp)
     aba:	74a2                	ld	s1,40(sp)
     abc:	7902                	ld	s2,32(sp)
     abe:	69e2                	ld	s3,24(sp)
     ac0:	6a42                	ld	s4,16(sp)
     ac2:	6aa2                	ld	s5,8(sp)
     ac4:	6121                	addi	sp,sp,64
     ac6:	8082                	ret
        printf("%s: read only %d blocks from big", s, n);
     ac8:	8626                	mv	a2,s1
     aca:	85d6                	mv	a1,s5
     acc:	00005517          	auipc	a0,0x5
     ad0:	d3450513          	addi	a0,a0,-716 # 5800 <malloc+0x5ac>
     ad4:	6cc040ef          	jal	51a0 <printf>
        exit(1);
     ad8:	4505                	li	a0,1
     ada:	296040ef          	jal	4d70 <exit>
      printf("%s: read failed %d\n", s, i);
     ade:	862a                	mv	a2,a0
     ae0:	85d6                	mv	a1,s5
     ae2:	00005517          	auipc	a0,0x5
     ae6:	d4650513          	addi	a0,a0,-698 # 5828 <malloc+0x5d4>
     aea:	6b6040ef          	jal	51a0 <printf>
      exit(1);
     aee:	4505                	li	a0,1
     af0:	280040ef          	jal	4d70 <exit>
      printf("%s: read content of block %d is %d\n", s,
     af4:	8626                	mv	a2,s1
     af6:	85d6                	mv	a1,s5
     af8:	00005517          	auipc	a0,0x5
     afc:	d4850513          	addi	a0,a0,-696 # 5840 <malloc+0x5ec>
     b00:	6a0040ef          	jal	51a0 <printf>
      exit(1);
     b04:	4505                	li	a0,1
     b06:	26a040ef          	jal	4d70 <exit>
    printf("%s: unlink big failed\n", s);
     b0a:	85d6                	mv	a1,s5
     b0c:	00005517          	auipc	a0,0x5
     b10:	d5c50513          	addi	a0,a0,-676 # 5868 <malloc+0x614>
     b14:	68c040ef          	jal	51a0 <printf>
    exit(1);
     b18:	4505                	li	a0,1
     b1a:	256040ef          	jal	4d70 <exit>

0000000000000b1e <unlinkread>:
{
     b1e:	7179                	addi	sp,sp,-48
     b20:	f406                	sd	ra,40(sp)
     b22:	f022                	sd	s0,32(sp)
     b24:	ec26                	sd	s1,24(sp)
     b26:	e84a                	sd	s2,16(sp)
     b28:	e44e                	sd	s3,8(sp)
     b2a:	1800                	addi	s0,sp,48
     b2c:	89aa                	mv	s3,a0
  fd = open("unlinkread", O_CREATE | O_RDWR);
     b2e:	20200593          	li	a1,514
     b32:	00005517          	auipc	a0,0x5
     b36:	d4e50513          	addi	a0,a0,-690 # 5880 <malloc+0x62c>
     b3a:	276040ef          	jal	4db0 <open>
  if(fd < 0){
     b3e:	0a054f63          	bltz	a0,bfc <unlinkread+0xde>
     b42:	84aa                	mv	s1,a0
  write(fd, "hello", SZ);
     b44:	4615                	li	a2,5
     b46:	00005597          	auipc	a1,0x5
     b4a:	d6a58593          	addi	a1,a1,-662 # 58b0 <malloc+0x65c>
     b4e:	242040ef          	jal	4d90 <write>
  close(fd);
     b52:	8526                	mv	a0,s1
     b54:	244040ef          	jal	4d98 <close>
  fd = open("unlinkread", O_RDWR);
     b58:	4589                	li	a1,2
     b5a:	00005517          	auipc	a0,0x5
     b5e:	d2650513          	addi	a0,a0,-730 # 5880 <malloc+0x62c>
     b62:	24e040ef          	jal	4db0 <open>
     b66:	84aa                	mv	s1,a0
  if(fd < 0){
     b68:	0a054463          	bltz	a0,c10 <unlinkread+0xf2>
  if(unlink("unlinkread") != 0){
     b6c:	00005517          	auipc	a0,0x5
     b70:	d1450513          	addi	a0,a0,-748 # 5880 <malloc+0x62c>
     b74:	24c040ef          	jal	4dc0 <unlink>
     b78:	e555                	bnez	a0,c24 <unlinkread+0x106>
  fd1 = open("unlinkread", O_CREATE | O_RDWR);
     b7a:	20200593          	li	a1,514
     b7e:	00005517          	auipc	a0,0x5
     b82:	d0250513          	addi	a0,a0,-766 # 5880 <malloc+0x62c>
     b86:	22a040ef          	jal	4db0 <open>
     b8a:	892a                	mv	s2,a0
  write(fd1, "yyy", 3);
     b8c:	460d                	li	a2,3
     b8e:	00005597          	auipc	a1,0x5
     b92:	d6a58593          	addi	a1,a1,-662 # 58f8 <malloc+0x6a4>
     b96:	1fa040ef          	jal	4d90 <write>
  close(fd1);
     b9a:	854a                	mv	a0,s2
     b9c:	1fc040ef          	jal	4d98 <close>
  if(read(fd, buf, sizeof(buf)) != SZ){
     ba0:	660d                	lui	a2,0x3
     ba2:	0000c597          	auipc	a1,0xc
     ba6:	10658593          	addi	a1,a1,262 # cca8 <buf>
     baa:	8526                	mv	a0,s1
     bac:	1dc040ef          	jal	4d88 <read>
     bb0:	4795                	li	a5,5
     bb2:	08f51363          	bne	a0,a5,c38 <unlinkread+0x11a>
  if(buf[0] != 'h'){
     bb6:	0000c717          	auipc	a4,0xc
     bba:	0f274703          	lbu	a4,242(a4) # cca8 <buf>
     bbe:	06800793          	li	a5,104
     bc2:	08f71563          	bne	a4,a5,c4c <unlinkread+0x12e>
  if(write(fd, buf, 10) != 10){
     bc6:	4629                	li	a2,10
     bc8:	0000c597          	auipc	a1,0xc
     bcc:	0e058593          	addi	a1,a1,224 # cca8 <buf>
     bd0:	8526                	mv	a0,s1
     bd2:	1be040ef          	jal	4d90 <write>
     bd6:	47a9                	li	a5,10
     bd8:	08f51463          	bne	a0,a5,c60 <unlinkread+0x142>
  close(fd);
     bdc:	8526                	mv	a0,s1
     bde:	1ba040ef          	jal	4d98 <close>
  unlink("unlinkread");
     be2:	00005517          	auipc	a0,0x5
     be6:	c9e50513          	addi	a0,a0,-866 # 5880 <malloc+0x62c>
     bea:	1d6040ef          	jal	4dc0 <unlink>
}
     bee:	70a2                	ld	ra,40(sp)
     bf0:	7402                	ld	s0,32(sp)
     bf2:	64e2                	ld	s1,24(sp)
     bf4:	6942                	ld	s2,16(sp)
     bf6:	69a2                	ld	s3,8(sp)
     bf8:	6145                	addi	sp,sp,48
     bfa:	8082                	ret
    printf("%s: create unlinkread failed\n", s);
     bfc:	85ce                	mv	a1,s3
     bfe:	00005517          	auipc	a0,0x5
     c02:	c9250513          	addi	a0,a0,-878 # 5890 <malloc+0x63c>
     c06:	59a040ef          	jal	51a0 <printf>
    exit(1);
     c0a:	4505                	li	a0,1
     c0c:	164040ef          	jal	4d70 <exit>
    printf("%s: open unlinkread failed\n", s);
     c10:	85ce                	mv	a1,s3
     c12:	00005517          	auipc	a0,0x5
     c16:	ca650513          	addi	a0,a0,-858 # 58b8 <malloc+0x664>
     c1a:	586040ef          	jal	51a0 <printf>
    exit(1);
     c1e:	4505                	li	a0,1
     c20:	150040ef          	jal	4d70 <exit>
    printf("%s: unlink unlinkread failed\n", s);
     c24:	85ce                	mv	a1,s3
     c26:	00005517          	auipc	a0,0x5
     c2a:	cb250513          	addi	a0,a0,-846 # 58d8 <malloc+0x684>
     c2e:	572040ef          	jal	51a0 <printf>
    exit(1);
     c32:	4505                	li	a0,1
     c34:	13c040ef          	jal	4d70 <exit>
    printf("%s: unlinkread read failed", s);
     c38:	85ce                	mv	a1,s3
     c3a:	00005517          	auipc	a0,0x5
     c3e:	cc650513          	addi	a0,a0,-826 # 5900 <malloc+0x6ac>
     c42:	55e040ef          	jal	51a0 <printf>
    exit(1);
     c46:	4505                	li	a0,1
     c48:	128040ef          	jal	4d70 <exit>
    printf("%s: unlinkread wrong data\n", s);
     c4c:	85ce                	mv	a1,s3
     c4e:	00005517          	auipc	a0,0x5
     c52:	cd250513          	addi	a0,a0,-814 # 5920 <malloc+0x6cc>
     c56:	54a040ef          	jal	51a0 <printf>
    exit(1);
     c5a:	4505                	li	a0,1
     c5c:	114040ef          	jal	4d70 <exit>
    printf("%s: unlinkread write failed\n", s);
     c60:	85ce                	mv	a1,s3
     c62:	00005517          	auipc	a0,0x5
     c66:	cde50513          	addi	a0,a0,-802 # 5940 <malloc+0x6ec>
     c6a:	536040ef          	jal	51a0 <printf>
    exit(1);
     c6e:	4505                	li	a0,1
     c70:	100040ef          	jal	4d70 <exit>

0000000000000c74 <linktest>:
{
     c74:	1101                	addi	sp,sp,-32
     c76:	ec06                	sd	ra,24(sp)
     c78:	e822                	sd	s0,16(sp)
     c7a:	e426                	sd	s1,8(sp)
     c7c:	e04a                	sd	s2,0(sp)
     c7e:	1000                	addi	s0,sp,32
     c80:	892a                	mv	s2,a0
  unlink("lf1");
     c82:	00005517          	auipc	a0,0x5
     c86:	cde50513          	addi	a0,a0,-802 # 5960 <malloc+0x70c>
     c8a:	136040ef          	jal	4dc0 <unlink>
  unlink("lf2");
     c8e:	00005517          	auipc	a0,0x5
     c92:	cda50513          	addi	a0,a0,-806 # 5968 <malloc+0x714>
     c96:	12a040ef          	jal	4dc0 <unlink>
  fd = open("lf1", O_CREATE|O_RDWR);
     c9a:	20200593          	li	a1,514
     c9e:	00005517          	auipc	a0,0x5
     ca2:	cc250513          	addi	a0,a0,-830 # 5960 <malloc+0x70c>
     ca6:	10a040ef          	jal	4db0 <open>
  if(fd < 0){
     caa:	0c054f63          	bltz	a0,d88 <linktest+0x114>
     cae:	84aa                	mv	s1,a0
  if(write(fd, "hello", SZ) != SZ){
     cb0:	4615                	li	a2,5
     cb2:	00005597          	auipc	a1,0x5
     cb6:	bfe58593          	addi	a1,a1,-1026 # 58b0 <malloc+0x65c>
     cba:	0d6040ef          	jal	4d90 <write>
     cbe:	4795                	li	a5,5
     cc0:	0cf51e63          	bne	a0,a5,d9c <linktest+0x128>
  close(fd);
     cc4:	8526                	mv	a0,s1
     cc6:	0d2040ef          	jal	4d98 <close>
  if(link("lf1", "lf2") < 0){
     cca:	00005597          	auipc	a1,0x5
     cce:	c9e58593          	addi	a1,a1,-866 # 5968 <malloc+0x714>
     cd2:	00005517          	auipc	a0,0x5
     cd6:	c8e50513          	addi	a0,a0,-882 # 5960 <malloc+0x70c>
     cda:	0f6040ef          	jal	4dd0 <link>
     cde:	0c054963          	bltz	a0,db0 <linktest+0x13c>
  unlink("lf1");
     ce2:	00005517          	auipc	a0,0x5
     ce6:	c7e50513          	addi	a0,a0,-898 # 5960 <malloc+0x70c>
     cea:	0d6040ef          	jal	4dc0 <unlink>
  if(open("lf1", 0) >= 0){
     cee:	4581                	li	a1,0
     cf0:	00005517          	auipc	a0,0x5
     cf4:	c7050513          	addi	a0,a0,-912 # 5960 <malloc+0x70c>
     cf8:	0b8040ef          	jal	4db0 <open>
     cfc:	0c055463          	bgez	a0,dc4 <linktest+0x150>
  fd = open("lf2", 0);
     d00:	4581                	li	a1,0
     d02:	00005517          	auipc	a0,0x5
     d06:	c6650513          	addi	a0,a0,-922 # 5968 <malloc+0x714>
     d0a:	0a6040ef          	jal	4db0 <open>
     d0e:	84aa                	mv	s1,a0
  if(fd < 0){
     d10:	0c054463          	bltz	a0,dd8 <linktest+0x164>
  if(read(fd, buf, sizeof(buf)) != SZ){
     d14:	660d                	lui	a2,0x3
     d16:	0000c597          	auipc	a1,0xc
     d1a:	f9258593          	addi	a1,a1,-110 # cca8 <buf>
     d1e:	06a040ef          	jal	4d88 <read>
     d22:	4795                	li	a5,5
     d24:	0cf51463          	bne	a0,a5,dec <linktest+0x178>
  close(fd);
     d28:	8526                	mv	a0,s1
     d2a:	06e040ef          	jal	4d98 <close>
  if(link("lf2", "lf2") >= 0){
     d2e:	00005597          	auipc	a1,0x5
     d32:	c3a58593          	addi	a1,a1,-966 # 5968 <malloc+0x714>
     d36:	852e                	mv	a0,a1
     d38:	098040ef          	jal	4dd0 <link>
     d3c:	0c055263          	bgez	a0,e00 <linktest+0x18c>
  unlink("lf2");
     d40:	00005517          	auipc	a0,0x5
     d44:	c2850513          	addi	a0,a0,-984 # 5968 <malloc+0x714>
     d48:	078040ef          	jal	4dc0 <unlink>
  if(link("lf2", "lf1") >= 0){
     d4c:	00005597          	auipc	a1,0x5
     d50:	c1458593          	addi	a1,a1,-1004 # 5960 <malloc+0x70c>
     d54:	00005517          	auipc	a0,0x5
     d58:	c1450513          	addi	a0,a0,-1004 # 5968 <malloc+0x714>
     d5c:	074040ef          	jal	4dd0 <link>
     d60:	0a055a63          	bgez	a0,e14 <linktest+0x1a0>
  if(link(".", "lf1") >= 0){
     d64:	00005597          	auipc	a1,0x5
     d68:	bfc58593          	addi	a1,a1,-1028 # 5960 <malloc+0x70c>
     d6c:	00005517          	auipc	a0,0x5
     d70:	d0450513          	addi	a0,a0,-764 # 5a70 <malloc+0x81c>
     d74:	05c040ef          	jal	4dd0 <link>
     d78:	0a055863          	bgez	a0,e28 <linktest+0x1b4>
}
     d7c:	60e2                	ld	ra,24(sp)
     d7e:	6442                	ld	s0,16(sp)
     d80:	64a2                	ld	s1,8(sp)
     d82:	6902                	ld	s2,0(sp)
     d84:	6105                	addi	sp,sp,32
     d86:	8082                	ret
    printf("%s: create lf1 failed\n", s);
     d88:	85ca                	mv	a1,s2
     d8a:	00005517          	auipc	a0,0x5
     d8e:	be650513          	addi	a0,a0,-1050 # 5970 <malloc+0x71c>
     d92:	40e040ef          	jal	51a0 <printf>
    exit(1);
     d96:	4505                	li	a0,1
     d98:	7d9030ef          	jal	4d70 <exit>
    printf("%s: write lf1 failed\n", s);
     d9c:	85ca                	mv	a1,s2
     d9e:	00005517          	auipc	a0,0x5
     da2:	bea50513          	addi	a0,a0,-1046 # 5988 <malloc+0x734>
     da6:	3fa040ef          	jal	51a0 <printf>
    exit(1);
     daa:	4505                	li	a0,1
     dac:	7c5030ef          	jal	4d70 <exit>
    printf("%s: link lf1 lf2 failed\n", s);
     db0:	85ca                	mv	a1,s2
     db2:	00005517          	auipc	a0,0x5
     db6:	bee50513          	addi	a0,a0,-1042 # 59a0 <malloc+0x74c>
     dba:	3e6040ef          	jal	51a0 <printf>
    exit(1);
     dbe:	4505                	li	a0,1
     dc0:	7b1030ef          	jal	4d70 <exit>
    printf("%s: unlinked lf1 but it is still there!\n", s);
     dc4:	85ca                	mv	a1,s2
     dc6:	00005517          	auipc	a0,0x5
     dca:	bfa50513          	addi	a0,a0,-1030 # 59c0 <malloc+0x76c>
     dce:	3d2040ef          	jal	51a0 <printf>
    exit(1);
     dd2:	4505                	li	a0,1
     dd4:	79d030ef          	jal	4d70 <exit>
    printf("%s: open lf2 failed\n", s);
     dd8:	85ca                	mv	a1,s2
     dda:	00005517          	auipc	a0,0x5
     dde:	c1650513          	addi	a0,a0,-1002 # 59f0 <malloc+0x79c>
     de2:	3be040ef          	jal	51a0 <printf>
    exit(1);
     de6:	4505                	li	a0,1
     de8:	789030ef          	jal	4d70 <exit>
    printf("%s: read lf2 failed\n", s);
     dec:	85ca                	mv	a1,s2
     dee:	00005517          	auipc	a0,0x5
     df2:	c1a50513          	addi	a0,a0,-998 # 5a08 <malloc+0x7b4>
     df6:	3aa040ef          	jal	51a0 <printf>
    exit(1);
     dfa:	4505                	li	a0,1
     dfc:	775030ef          	jal	4d70 <exit>
    printf("%s: link lf2 lf2 succeeded! oops\n", s);
     e00:	85ca                	mv	a1,s2
     e02:	00005517          	auipc	a0,0x5
     e06:	c1e50513          	addi	a0,a0,-994 # 5a20 <malloc+0x7cc>
     e0a:	396040ef          	jal	51a0 <printf>
    exit(1);
     e0e:	4505                	li	a0,1
     e10:	761030ef          	jal	4d70 <exit>
    printf("%s: link non-existent succeeded! oops\n", s);
     e14:	85ca                	mv	a1,s2
     e16:	00005517          	auipc	a0,0x5
     e1a:	c3250513          	addi	a0,a0,-974 # 5a48 <malloc+0x7f4>
     e1e:	382040ef          	jal	51a0 <printf>
    exit(1);
     e22:	4505                	li	a0,1
     e24:	74d030ef          	jal	4d70 <exit>
    printf("%s: link . lf1 succeeded! oops\n", s);
     e28:	85ca                	mv	a1,s2
     e2a:	00005517          	auipc	a0,0x5
     e2e:	c4e50513          	addi	a0,a0,-946 # 5a78 <malloc+0x824>
     e32:	36e040ef          	jal	51a0 <printf>
    exit(1);
     e36:	4505                	li	a0,1
     e38:	739030ef          	jal	4d70 <exit>

0000000000000e3c <validatetest>:
{
     e3c:	7139                	addi	sp,sp,-64
     e3e:	fc06                	sd	ra,56(sp)
     e40:	f822                	sd	s0,48(sp)
     e42:	f426                	sd	s1,40(sp)
     e44:	f04a                	sd	s2,32(sp)
     e46:	ec4e                	sd	s3,24(sp)
     e48:	e852                	sd	s4,16(sp)
     e4a:	e456                	sd	s5,8(sp)
     e4c:	e05a                	sd	s6,0(sp)
     e4e:	0080                	addi	s0,sp,64
     e50:	8b2a                	mv	s6,a0
  for(p = 0; p <= (uint)hi; p += PGSIZE){
     e52:	4481                	li	s1,0
    if(link("nosuchfile", (char*)p) != -1){
     e54:	00005997          	auipc	s3,0x5
     e58:	c4498993          	addi	s3,s3,-956 # 5a98 <malloc+0x844>
     e5c:	597d                	li	s2,-1
  for(p = 0; p <= (uint)hi; p += PGSIZE){
     e5e:	6a85                	lui	s5,0x1
     e60:	00114a37          	lui	s4,0x114
    if(link("nosuchfile", (char*)p) != -1){
     e64:	85a6                	mv	a1,s1
     e66:	854e                	mv	a0,s3
     e68:	769030ef          	jal	4dd0 <link>
     e6c:	01251f63          	bne	a0,s2,e8a <validatetest+0x4e>
  for(p = 0; p <= (uint)hi; p += PGSIZE){
     e70:	94d6                	add	s1,s1,s5
     e72:	ff4499e3          	bne	s1,s4,e64 <validatetest+0x28>
}
     e76:	70e2                	ld	ra,56(sp)
     e78:	7442                	ld	s0,48(sp)
     e7a:	74a2                	ld	s1,40(sp)
     e7c:	7902                	ld	s2,32(sp)
     e7e:	69e2                	ld	s3,24(sp)
     e80:	6a42                	ld	s4,16(sp)
     e82:	6aa2                	ld	s5,8(sp)
     e84:	6b02                	ld	s6,0(sp)
     e86:	6121                	addi	sp,sp,64
     e88:	8082                	ret
      printf("%s: link should not succeed\n", s);
     e8a:	85da                	mv	a1,s6
     e8c:	00005517          	auipc	a0,0x5
     e90:	c1c50513          	addi	a0,a0,-996 # 5aa8 <malloc+0x854>
     e94:	30c040ef          	jal	51a0 <printf>
      exit(1);
     e98:	4505                	li	a0,1
     e9a:	6d7030ef          	jal	4d70 <exit>

0000000000000e9e <bigdir>:
{
     e9e:	715d                	addi	sp,sp,-80
     ea0:	e486                	sd	ra,72(sp)
     ea2:	e0a2                	sd	s0,64(sp)
     ea4:	fc26                	sd	s1,56(sp)
     ea6:	f84a                	sd	s2,48(sp)
     ea8:	f44e                	sd	s3,40(sp)
     eaa:	f052                	sd	s4,32(sp)
     eac:	ec56                	sd	s5,24(sp)
     eae:	e85a                	sd	s6,16(sp)
     eb0:	0880                	addi	s0,sp,80
     eb2:	89aa                	mv	s3,a0
  unlink("bd");
     eb4:	00005517          	auipc	a0,0x5
     eb8:	c1450513          	addi	a0,a0,-1004 # 5ac8 <malloc+0x874>
     ebc:	705030ef          	jal	4dc0 <unlink>
  fd = open("bd", O_CREATE);
     ec0:	20000593          	li	a1,512
     ec4:	00005517          	auipc	a0,0x5
     ec8:	c0450513          	addi	a0,a0,-1020 # 5ac8 <malloc+0x874>
     ecc:	6e5030ef          	jal	4db0 <open>
  if(fd < 0){
     ed0:	0c054163          	bltz	a0,f92 <bigdir+0xf4>
  close(fd);
     ed4:	6c5030ef          	jal	4d98 <close>
  for(i = 0; i < N; i++){
     ed8:	4901                	li	s2,0
    name[0] = 'x';
     eda:	07800a93          	li	s5,120
    if(link("bd", name) != 0){
     ede:	00005a17          	auipc	s4,0x5
     ee2:	beaa0a13          	addi	s4,s4,-1046 # 5ac8 <malloc+0x874>
  for(i = 0; i < N; i++){
     ee6:	1f400b13          	li	s6,500
    name[0] = 'x';
     eea:	fb540823          	sb	s5,-80(s0)
    name[1] = '0' + (i / 64);
     eee:	41f9571b          	sraiw	a4,s2,0x1f
     ef2:	01a7571b          	srliw	a4,a4,0x1a
     ef6:	012707bb          	addw	a5,a4,s2
     efa:	4067d69b          	sraiw	a3,a5,0x6
     efe:	0306869b          	addiw	a3,a3,48
     f02:	fad408a3          	sb	a3,-79(s0)
    name[2] = '0' + (i % 64);
     f06:	03f7f793          	andi	a5,a5,63
     f0a:	9f99                	subw	a5,a5,a4
     f0c:	0307879b          	addiw	a5,a5,48
     f10:	faf40923          	sb	a5,-78(s0)
    name[3] = '\0';
     f14:	fa0409a3          	sb	zero,-77(s0)
    if(link("bd", name) != 0){
     f18:	fb040593          	addi	a1,s0,-80
     f1c:	8552                	mv	a0,s4
     f1e:	6b3030ef          	jal	4dd0 <link>
     f22:	84aa                	mv	s1,a0
     f24:	e149                	bnez	a0,fa6 <bigdir+0x108>
  for(i = 0; i < N; i++){
     f26:	2905                	addiw	s2,s2,1
     f28:	fd6911e3          	bne	s2,s6,eea <bigdir+0x4c>
  unlink("bd");
     f2c:	00005517          	auipc	a0,0x5
     f30:	b9c50513          	addi	a0,a0,-1124 # 5ac8 <malloc+0x874>
     f34:	68d030ef          	jal	4dc0 <unlink>
    name[0] = 'x';
     f38:	07800913          	li	s2,120
  for(i = 0; i < N; i++){
     f3c:	1f400a13          	li	s4,500
    name[0] = 'x';
     f40:	fb240823          	sb	s2,-80(s0)
    name[1] = '0' + (i / 64);
     f44:	41f4d71b          	sraiw	a4,s1,0x1f
     f48:	01a7571b          	srliw	a4,a4,0x1a
     f4c:	009707bb          	addw	a5,a4,s1
     f50:	4067d69b          	sraiw	a3,a5,0x6
     f54:	0306869b          	addiw	a3,a3,48
     f58:	fad408a3          	sb	a3,-79(s0)
    name[2] = '0' + (i % 64);
     f5c:	03f7f793          	andi	a5,a5,63
     f60:	9f99                	subw	a5,a5,a4
     f62:	0307879b          	addiw	a5,a5,48
     f66:	faf40923          	sb	a5,-78(s0)
    name[3] = '\0';
     f6a:	fa0409a3          	sb	zero,-77(s0)
    if(unlink(name) != 0){
     f6e:	fb040513          	addi	a0,s0,-80
     f72:	64f030ef          	jal	4dc0 <unlink>
     f76:	e529                	bnez	a0,fc0 <bigdir+0x122>
  for(i = 0; i < N; i++){
     f78:	2485                	addiw	s1,s1,1
     f7a:	fd4493e3          	bne	s1,s4,f40 <bigdir+0xa2>
}
     f7e:	60a6                	ld	ra,72(sp)
     f80:	6406                	ld	s0,64(sp)
     f82:	74e2                	ld	s1,56(sp)
     f84:	7942                	ld	s2,48(sp)
     f86:	79a2                	ld	s3,40(sp)
     f88:	7a02                	ld	s4,32(sp)
     f8a:	6ae2                	ld	s5,24(sp)
     f8c:	6b42                	ld	s6,16(sp)
     f8e:	6161                	addi	sp,sp,80
     f90:	8082                	ret
    printf("%s: bigdir create failed\n", s);
     f92:	85ce                	mv	a1,s3
     f94:	00005517          	auipc	a0,0x5
     f98:	b3c50513          	addi	a0,a0,-1220 # 5ad0 <malloc+0x87c>
     f9c:	204040ef          	jal	51a0 <printf>
    exit(1);
     fa0:	4505                	li	a0,1
     fa2:	5cf030ef          	jal	4d70 <exit>
      printf("%s: bigdir i=%d link(bd, %s) failed\n", s, i, name);
     fa6:	fb040693          	addi	a3,s0,-80
     faa:	864a                	mv	a2,s2
     fac:	85ce                	mv	a1,s3
     fae:	00005517          	auipc	a0,0x5
     fb2:	b4250513          	addi	a0,a0,-1214 # 5af0 <malloc+0x89c>
     fb6:	1ea040ef          	jal	51a0 <printf>
      exit(1);
     fba:	4505                	li	a0,1
     fbc:	5b5030ef          	jal	4d70 <exit>
      printf("%s: bigdir unlink failed", s);
     fc0:	85ce                	mv	a1,s3
     fc2:	00005517          	auipc	a0,0x5
     fc6:	b5650513          	addi	a0,a0,-1194 # 5b18 <malloc+0x8c4>
     fca:	1d6040ef          	jal	51a0 <printf>
      exit(1);
     fce:	4505                	li	a0,1
     fd0:	5a1030ef          	jal	4d70 <exit>

0000000000000fd4 <pgbug>:
{
     fd4:	7179                	addi	sp,sp,-48
     fd6:	f406                	sd	ra,40(sp)
     fd8:	f022                	sd	s0,32(sp)
     fda:	ec26                	sd	s1,24(sp)
     fdc:	1800                	addi	s0,sp,48
  argv[0] = 0;
     fde:	fc043c23          	sd	zero,-40(s0)
  exec(big, argv);
     fe2:	00008497          	auipc	s1,0x8
     fe6:	01e48493          	addi	s1,s1,30 # 9000 <big>
     fea:	fd840593          	addi	a1,s0,-40
     fee:	6088                	ld	a0,0(s1)
     ff0:	5b9030ef          	jal	4da8 <exec>
  pipe(big);
     ff4:	6088                	ld	a0,0(s1)
     ff6:	58b030ef          	jal	4d80 <pipe>
  exit(0);
     ffa:	4501                	li	a0,0
     ffc:	575030ef          	jal	4d70 <exit>

0000000000001000 <badarg>:
{
    1000:	7139                	addi	sp,sp,-64
    1002:	fc06                	sd	ra,56(sp)
    1004:	f822                	sd	s0,48(sp)
    1006:	f426                	sd	s1,40(sp)
    1008:	f04a                	sd	s2,32(sp)
    100a:	ec4e                	sd	s3,24(sp)
    100c:	0080                	addi	s0,sp,64
    100e:	64b1                	lui	s1,0xc
    1010:	35048493          	addi	s1,s1,848 # c350 <uninit+0x1db8>
    argv[0] = (char*)0xffffffff;
    1014:	597d                	li	s2,-1
    1016:	02095913          	srli	s2,s2,0x20
    exec("echo", argv);
    101a:	00004997          	auipc	s3,0x4
    101e:	36e98993          	addi	s3,s3,878 # 5388 <malloc+0x134>
    argv[0] = (char*)0xffffffff;
    1022:	fd243023          	sd	s2,-64(s0)
    argv[1] = 0;
    1026:	fc043423          	sd	zero,-56(s0)
    exec("echo", argv);
    102a:	fc040593          	addi	a1,s0,-64
    102e:	854e                	mv	a0,s3
    1030:	579030ef          	jal	4da8 <exec>
  for(int i = 0; i < 50000; i++){
    1034:	34fd                	addiw	s1,s1,-1
    1036:	f4f5                	bnez	s1,1022 <badarg+0x22>
  exit(0);
    1038:	4501                	li	a0,0
    103a:	537030ef          	jal	4d70 <exit>

000000000000103e <copyinstr2>:
{
    103e:	7155                	addi	sp,sp,-208
    1040:	e586                	sd	ra,200(sp)
    1042:	e1a2                	sd	s0,192(sp)
    1044:	0980                	addi	s0,sp,208
  for(int i = 0; i < MAXPATH; i++)
    1046:	f6840793          	addi	a5,s0,-152
    104a:	fe840693          	addi	a3,s0,-24
    b[i] = 'x';
    104e:	07800713          	li	a4,120
    1052:	00e78023          	sb	a4,0(a5)
  for(int i = 0; i < MAXPATH; i++)
    1056:	0785                	addi	a5,a5,1
    1058:	fed79de3          	bne	a5,a3,1052 <copyinstr2+0x14>
  b[MAXPATH] = '\0';
    105c:	fe040423          	sb	zero,-24(s0)
  int ret = unlink(b);
    1060:	f6840513          	addi	a0,s0,-152
    1064:	55d030ef          	jal	4dc0 <unlink>
  if(ret != -1){
    1068:	57fd                	li	a5,-1
    106a:	0cf51263          	bne	a0,a5,112e <copyinstr2+0xf0>
  int fd = open(b, O_CREATE | O_WRONLY);
    106e:	20100593          	li	a1,513
    1072:	f6840513          	addi	a0,s0,-152
    1076:	53b030ef          	jal	4db0 <open>
  if(fd != -1){
    107a:	57fd                	li	a5,-1
    107c:	0cf51563          	bne	a0,a5,1146 <copyinstr2+0x108>
  ret = link(b, b);
    1080:	f6840593          	addi	a1,s0,-152
    1084:	852e                	mv	a0,a1
    1086:	54b030ef          	jal	4dd0 <link>
  if(ret != -1){
    108a:	57fd                	li	a5,-1
    108c:	0cf51963          	bne	a0,a5,115e <copyinstr2+0x120>
  char *args[] = { "xx", 0 };
    1090:	00006797          	auipc	a5,0x6
    1094:	aa078793          	addi	a5,a5,-1376 # 6b30 <malloc+0x18dc>
    1098:	f4f43c23          	sd	a5,-168(s0)
    109c:	f6043023          	sd	zero,-160(s0)
  ret = exec(b, args);
    10a0:	f5840593          	addi	a1,s0,-168
    10a4:	f6840513          	addi	a0,s0,-152
    10a8:	501030ef          	jal	4da8 <exec>
  if(ret != -1){
    10ac:	57fd                	li	a5,-1
    10ae:	0cf51563          	bne	a0,a5,1178 <copyinstr2+0x13a>
  int pid = fork();
    10b2:	4b7030ef          	jal	4d68 <fork>
  if(pid < 0){
    10b6:	0c054d63          	bltz	a0,1190 <copyinstr2+0x152>
  if(pid == 0){
    10ba:	0e051863          	bnez	a0,11aa <copyinstr2+0x16c>
    10be:	00008797          	auipc	a5,0x8
    10c2:	4d278793          	addi	a5,a5,1234 # 9590 <big.0>
    10c6:	00009697          	auipc	a3,0x9
    10ca:	4ca68693          	addi	a3,a3,1226 # a590 <big.0+0x1000>
      big[i] = 'x';
    10ce:	07800713          	li	a4,120
    10d2:	00e78023          	sb	a4,0(a5)
    for(int i = 0; i < PGSIZE; i++)
    10d6:	0785                	addi	a5,a5,1
    10d8:	fed79de3          	bne	a5,a3,10d2 <copyinstr2+0x94>
    big[PGSIZE] = '\0';
    10dc:	00009797          	auipc	a5,0x9
    10e0:	4a078a23          	sb	zero,1204(a5) # a590 <big.0+0x1000>
    char *args2[] = { big, big, big, 0 };
    10e4:	00006797          	auipc	a5,0x6
    10e8:	7dc78793          	addi	a5,a5,2012 # 78c0 <malloc+0x266c>
    10ec:	6fb0                	ld	a2,88(a5)
    10ee:	73b4                	ld	a3,96(a5)
    10f0:	77b8                	ld	a4,104(a5)
    10f2:	7bbc                	ld	a5,112(a5)
    10f4:	f2c43823          	sd	a2,-208(s0)
    10f8:	f2d43c23          	sd	a3,-200(s0)
    10fc:	f4e43023          	sd	a4,-192(s0)
    1100:	f4f43423          	sd	a5,-184(s0)
    ret = exec("echo", args2);
    1104:	f3040593          	addi	a1,s0,-208
    1108:	00004517          	auipc	a0,0x4
    110c:	28050513          	addi	a0,a0,640 # 5388 <malloc+0x134>
    1110:	499030ef          	jal	4da8 <exec>
    if(ret != -1){
    1114:	57fd                	li	a5,-1
    1116:	08f50663          	beq	a0,a5,11a2 <copyinstr2+0x164>
      printf("exec(echo, BIG) returned %d, not -1\n", fd);
    111a:	55fd                	li	a1,-1
    111c:	00005517          	auipc	a0,0x5
    1120:	aa450513          	addi	a0,a0,-1372 # 5bc0 <malloc+0x96c>
    1124:	07c040ef          	jal	51a0 <printf>
      exit(1);
    1128:	4505                	li	a0,1
    112a:	447030ef          	jal	4d70 <exit>
    printf("unlink(%s) returned %d, not -1\n", b, ret);
    112e:	862a                	mv	a2,a0
    1130:	f6840593          	addi	a1,s0,-152
    1134:	00005517          	auipc	a0,0x5
    1138:	a0450513          	addi	a0,a0,-1532 # 5b38 <malloc+0x8e4>
    113c:	064040ef          	jal	51a0 <printf>
    exit(1);
    1140:	4505                	li	a0,1
    1142:	42f030ef          	jal	4d70 <exit>
    printf("open(%s) returned %d, not -1\n", b, fd);
    1146:	862a                	mv	a2,a0
    1148:	f6840593          	addi	a1,s0,-152
    114c:	00005517          	auipc	a0,0x5
    1150:	a0c50513          	addi	a0,a0,-1524 # 5b58 <malloc+0x904>
    1154:	04c040ef          	jal	51a0 <printf>
    exit(1);
    1158:	4505                	li	a0,1
    115a:	417030ef          	jal	4d70 <exit>
    printf("link(%s, %s) returned %d, not -1\n", b, b, ret);
    115e:	86aa                	mv	a3,a0
    1160:	f6840613          	addi	a2,s0,-152
    1164:	85b2                	mv	a1,a2
    1166:	00005517          	auipc	a0,0x5
    116a:	a1250513          	addi	a0,a0,-1518 # 5b78 <malloc+0x924>
    116e:	032040ef          	jal	51a0 <printf>
    exit(1);
    1172:	4505                	li	a0,1
    1174:	3fd030ef          	jal	4d70 <exit>
    printf("exec(%s) returned %d, not -1\n", b, fd);
    1178:	567d                	li	a2,-1
    117a:	f6840593          	addi	a1,s0,-152
    117e:	00005517          	auipc	a0,0x5
    1182:	a2250513          	addi	a0,a0,-1502 # 5ba0 <malloc+0x94c>
    1186:	01a040ef          	jal	51a0 <printf>
    exit(1);
    118a:	4505                	li	a0,1
    118c:	3e5030ef          	jal	4d70 <exit>
    printf("fork failed\n");
    1190:	00006517          	auipc	a0,0x6
    1194:	ef850513          	addi	a0,a0,-264 # 7088 <malloc+0x1e34>
    1198:	008040ef          	jal	51a0 <printf>
    exit(1);
    119c:	4505                	li	a0,1
    119e:	3d3030ef          	jal	4d70 <exit>
    exit(747); // OK
    11a2:	2eb00513          	li	a0,747
    11a6:	3cb030ef          	jal	4d70 <exit>
  int st = 0;
    11aa:	f4042a23          	sw	zero,-172(s0)
  wait(&st);
    11ae:	f5440513          	addi	a0,s0,-172
    11b2:	3c7030ef          	jal	4d78 <wait>
  if(st != 747){
    11b6:	f5442703          	lw	a4,-172(s0)
    11ba:	2eb00793          	li	a5,747
    11be:	00f71663          	bne	a4,a5,11ca <copyinstr2+0x18c>
}
    11c2:	60ae                	ld	ra,200(sp)
    11c4:	640e                	ld	s0,192(sp)
    11c6:	6169                	addi	sp,sp,208
    11c8:	8082                	ret
    printf("exec(echo, BIG) succeeded, should have failed\n");
    11ca:	00005517          	auipc	a0,0x5
    11ce:	a1e50513          	addi	a0,a0,-1506 # 5be8 <malloc+0x994>
    11d2:	7cf030ef          	jal	51a0 <printf>
    exit(1);
    11d6:	4505                	li	a0,1
    11d8:	399030ef          	jal	4d70 <exit>

00000000000011dc <truncate3>:
{
    11dc:	7159                	addi	sp,sp,-112
    11de:	f486                	sd	ra,104(sp)
    11e0:	f0a2                	sd	s0,96(sp)
    11e2:	e8ca                	sd	s2,80(sp)
    11e4:	1880                	addi	s0,sp,112
    11e6:	892a                	mv	s2,a0
  close(open("truncfile", O_CREATE|O_TRUNC|O_WRONLY));
    11e8:	60100593          	li	a1,1537
    11ec:	00004517          	auipc	a0,0x4
    11f0:	1f450513          	addi	a0,a0,500 # 53e0 <malloc+0x18c>
    11f4:	3bd030ef          	jal	4db0 <open>
    11f8:	3a1030ef          	jal	4d98 <close>
  pid = fork();
    11fc:	36d030ef          	jal	4d68 <fork>
  if(pid < 0){
    1200:	06054663          	bltz	a0,126c <truncate3+0x90>
  if(pid == 0){
    1204:	e55d                	bnez	a0,12b2 <truncate3+0xd6>
    1206:	eca6                	sd	s1,88(sp)
    1208:	e4ce                	sd	s3,72(sp)
    120a:	e0d2                	sd	s4,64(sp)
    120c:	fc56                	sd	s5,56(sp)
    120e:	06400993          	li	s3,100
      int fd = open("truncfile", O_WRONLY);
    1212:	00004a17          	auipc	s4,0x4
    1216:	1cea0a13          	addi	s4,s4,462 # 53e0 <malloc+0x18c>
      int n = write(fd, "1234567890", 10);
    121a:	00005a97          	auipc	s5,0x5
    121e:	a2ea8a93          	addi	s5,s5,-1490 # 5c48 <malloc+0x9f4>
      int fd = open("truncfile", O_WRONLY);
    1222:	4585                	li	a1,1
    1224:	8552                	mv	a0,s4
    1226:	38b030ef          	jal	4db0 <open>
    122a:	84aa                	mv	s1,a0
      if(fd < 0){
    122c:	04054e63          	bltz	a0,1288 <truncate3+0xac>
      int n = write(fd, "1234567890", 10);
    1230:	4629                	li	a2,10
    1232:	85d6                	mv	a1,s5
    1234:	35d030ef          	jal	4d90 <write>
      if(n != 10){
    1238:	47a9                	li	a5,10
    123a:	06f51163          	bne	a0,a5,129c <truncate3+0xc0>
      close(fd);
    123e:	8526                	mv	a0,s1
    1240:	359030ef          	jal	4d98 <close>
      fd = open("truncfile", O_RDONLY);
    1244:	4581                	li	a1,0
    1246:	8552                	mv	a0,s4
    1248:	369030ef          	jal	4db0 <open>
    124c:	84aa                	mv	s1,a0
      read(fd, buf, sizeof(buf));
    124e:	02000613          	li	a2,32
    1252:	f9840593          	addi	a1,s0,-104
    1256:	333030ef          	jal	4d88 <read>
      close(fd);
    125a:	8526                	mv	a0,s1
    125c:	33d030ef          	jal	4d98 <close>
    for(int i = 0; i < 100; i++){
    1260:	39fd                	addiw	s3,s3,-1
    1262:	fc0990e3          	bnez	s3,1222 <truncate3+0x46>
    exit(0);
    1266:	4501                	li	a0,0
    1268:	309030ef          	jal	4d70 <exit>
    126c:	eca6                	sd	s1,88(sp)
    126e:	e4ce                	sd	s3,72(sp)
    1270:	e0d2                	sd	s4,64(sp)
    1272:	fc56                	sd	s5,56(sp)
    printf("%s: fork failed\n", s);
    1274:	85ca                	mv	a1,s2
    1276:	00005517          	auipc	a0,0x5
    127a:	9a250513          	addi	a0,a0,-1630 # 5c18 <malloc+0x9c4>
    127e:	723030ef          	jal	51a0 <printf>
    exit(1);
    1282:	4505                	li	a0,1
    1284:	2ed030ef          	jal	4d70 <exit>
        printf("%s: open failed\n", s);
    1288:	85ca                	mv	a1,s2
    128a:	00005517          	auipc	a0,0x5
    128e:	9a650513          	addi	a0,a0,-1626 # 5c30 <malloc+0x9dc>
    1292:	70f030ef          	jal	51a0 <printf>
        exit(1);
    1296:	4505                	li	a0,1
    1298:	2d9030ef          	jal	4d70 <exit>
        printf("%s: write got %d, expected 10\n", s, n);
    129c:	862a                	mv	a2,a0
    129e:	85ca                	mv	a1,s2
    12a0:	00005517          	auipc	a0,0x5
    12a4:	9b850513          	addi	a0,a0,-1608 # 5c58 <malloc+0xa04>
    12a8:	6f9030ef          	jal	51a0 <printf>
        exit(1);
    12ac:	4505                	li	a0,1
    12ae:	2c3030ef          	jal	4d70 <exit>
    12b2:	eca6                	sd	s1,88(sp)
    12b4:	e4ce                	sd	s3,72(sp)
    12b6:	e0d2                	sd	s4,64(sp)
    12b8:	fc56                	sd	s5,56(sp)
    12ba:	09600993          	li	s3,150
    int fd = open("truncfile", O_CREATE|O_WRONLY|O_TRUNC);
    12be:	00004a17          	auipc	s4,0x4
    12c2:	122a0a13          	addi	s4,s4,290 # 53e0 <malloc+0x18c>
    int n = write(fd, "xxx", 3);
    12c6:	00005a97          	auipc	s5,0x5
    12ca:	9b2a8a93          	addi	s5,s5,-1614 # 5c78 <malloc+0xa24>
    int fd = open("truncfile", O_CREATE|O_WRONLY|O_TRUNC);
    12ce:	60100593          	li	a1,1537
    12d2:	8552                	mv	a0,s4
    12d4:	2dd030ef          	jal	4db0 <open>
    12d8:	84aa                	mv	s1,a0
    if(fd < 0){
    12da:	02054d63          	bltz	a0,1314 <truncate3+0x138>
    int n = write(fd, "xxx", 3);
    12de:	460d                	li	a2,3
    12e0:	85d6                	mv	a1,s5
    12e2:	2af030ef          	jal	4d90 <write>
    if(n != 3){
    12e6:	478d                	li	a5,3
    12e8:	04f51063          	bne	a0,a5,1328 <truncate3+0x14c>
    close(fd);
    12ec:	8526                	mv	a0,s1
    12ee:	2ab030ef          	jal	4d98 <close>
  for(int i = 0; i < 150; i++){
    12f2:	39fd                	addiw	s3,s3,-1
    12f4:	fc099de3          	bnez	s3,12ce <truncate3+0xf2>
  wait(&xstatus);
    12f8:	fbc40513          	addi	a0,s0,-68
    12fc:	27d030ef          	jal	4d78 <wait>
  unlink("truncfile");
    1300:	00004517          	auipc	a0,0x4
    1304:	0e050513          	addi	a0,a0,224 # 53e0 <malloc+0x18c>
    1308:	2b9030ef          	jal	4dc0 <unlink>
  exit(xstatus);
    130c:	fbc42503          	lw	a0,-68(s0)
    1310:	261030ef          	jal	4d70 <exit>
      printf("%s: open failed\n", s);
    1314:	85ca                	mv	a1,s2
    1316:	00005517          	auipc	a0,0x5
    131a:	91a50513          	addi	a0,a0,-1766 # 5c30 <malloc+0x9dc>
    131e:	683030ef          	jal	51a0 <printf>
      exit(1);
    1322:	4505                	li	a0,1
    1324:	24d030ef          	jal	4d70 <exit>
      printf("%s: write got %d, expected 3\n", s, n);
    1328:	862a                	mv	a2,a0
    132a:	85ca                	mv	a1,s2
    132c:	00005517          	auipc	a0,0x5
    1330:	95450513          	addi	a0,a0,-1708 # 5c80 <malloc+0xa2c>
    1334:	66d030ef          	jal	51a0 <printf>
      exit(1);
    1338:	4505                	li	a0,1
    133a:	237030ef          	jal	4d70 <exit>

000000000000133e <exectest>:
{
    133e:	715d                	addi	sp,sp,-80
    1340:	e486                	sd	ra,72(sp)
    1342:	e0a2                	sd	s0,64(sp)
    1344:	f84a                	sd	s2,48(sp)
    1346:	0880                	addi	s0,sp,80
    1348:	892a                	mv	s2,a0
  char *echoargv[] = { "echo", "OK", 0 };
    134a:	00004797          	auipc	a5,0x4
    134e:	03e78793          	addi	a5,a5,62 # 5388 <malloc+0x134>
    1352:	fcf43023          	sd	a5,-64(s0)
    1356:	00005797          	auipc	a5,0x5
    135a:	94a78793          	addi	a5,a5,-1718 # 5ca0 <malloc+0xa4c>
    135e:	fcf43423          	sd	a5,-56(s0)
    1362:	fc043823          	sd	zero,-48(s0)
  unlink("echo-ok");
    1366:	00005517          	auipc	a0,0x5
    136a:	94250513          	addi	a0,a0,-1726 # 5ca8 <malloc+0xa54>
    136e:	253030ef          	jal	4dc0 <unlink>
  pid = fork();
    1372:	1f7030ef          	jal	4d68 <fork>
  if(pid < 0) {
    1376:	02054f63          	bltz	a0,13b4 <exectest+0x76>
    137a:	fc26                	sd	s1,56(sp)
    137c:	84aa                	mv	s1,a0
  if(pid == 0) {
    137e:	e935                	bnez	a0,13f2 <exectest+0xb4>
    close(1);
    1380:	4505                	li	a0,1
    1382:	217030ef          	jal	4d98 <close>
    fd = open("echo-ok", O_CREATE|O_WRONLY);
    1386:	20100593          	li	a1,513
    138a:	00005517          	auipc	a0,0x5
    138e:	91e50513          	addi	a0,a0,-1762 # 5ca8 <malloc+0xa54>
    1392:	21f030ef          	jal	4db0 <open>
    if(fd < 0) {
    1396:	02054a63          	bltz	a0,13ca <exectest+0x8c>
    if(fd != 1) {
    139a:	4785                	li	a5,1
    139c:	04f50163          	beq	a0,a5,13de <exectest+0xa0>
      printf("%s: wrong fd\n", s);
    13a0:	85ca                	mv	a1,s2
    13a2:	00005517          	auipc	a0,0x5
    13a6:	92650513          	addi	a0,a0,-1754 # 5cc8 <malloc+0xa74>
    13aa:	5f7030ef          	jal	51a0 <printf>
      exit(1);
    13ae:	4505                	li	a0,1
    13b0:	1c1030ef          	jal	4d70 <exit>
    13b4:	fc26                	sd	s1,56(sp)
     printf("%s: fork failed\n", s);
    13b6:	85ca                	mv	a1,s2
    13b8:	00005517          	auipc	a0,0x5
    13bc:	86050513          	addi	a0,a0,-1952 # 5c18 <malloc+0x9c4>
    13c0:	5e1030ef          	jal	51a0 <printf>
     exit(1);
    13c4:	4505                	li	a0,1
    13c6:	1ab030ef          	jal	4d70 <exit>
      printf("%s: create failed\n", s);
    13ca:	85ca                	mv	a1,s2
    13cc:	00005517          	auipc	a0,0x5
    13d0:	8e450513          	addi	a0,a0,-1820 # 5cb0 <malloc+0xa5c>
    13d4:	5cd030ef          	jal	51a0 <printf>
      exit(1);
    13d8:	4505                	li	a0,1
    13da:	197030ef          	jal	4d70 <exit>
    if(exec("echo", echoargv) < 0){
    13de:	fc040593          	addi	a1,s0,-64
    13e2:	00004517          	auipc	a0,0x4
    13e6:	fa650513          	addi	a0,a0,-90 # 5388 <malloc+0x134>
    13ea:	1bf030ef          	jal	4da8 <exec>
    13ee:	00054d63          	bltz	a0,1408 <exectest+0xca>
  if (wait(&xstatus) != pid) {
    13f2:	fdc40513          	addi	a0,s0,-36
    13f6:	183030ef          	jal	4d78 <wait>
    13fa:	02951163          	bne	a0,s1,141c <exectest+0xde>
  if(xstatus != 0)
    13fe:	fdc42503          	lw	a0,-36(s0)
    1402:	c50d                	beqz	a0,142c <exectest+0xee>
    exit(xstatus);
    1404:	16d030ef          	jal	4d70 <exit>
      printf("%s: exec echo failed\n", s);
    1408:	85ca                	mv	a1,s2
    140a:	00005517          	auipc	a0,0x5
    140e:	8ce50513          	addi	a0,a0,-1842 # 5cd8 <malloc+0xa84>
    1412:	58f030ef          	jal	51a0 <printf>
      exit(1);
    1416:	4505                	li	a0,1
    1418:	159030ef          	jal	4d70 <exit>
    printf("%s: wait failed!\n", s);
    141c:	85ca                	mv	a1,s2
    141e:	00005517          	auipc	a0,0x5
    1422:	8d250513          	addi	a0,a0,-1838 # 5cf0 <malloc+0xa9c>
    1426:	57b030ef          	jal	51a0 <printf>
    142a:	bfd1                	j	13fe <exectest+0xc0>
  fd = open("echo-ok", O_RDONLY);
    142c:	4581                	li	a1,0
    142e:	00005517          	auipc	a0,0x5
    1432:	87a50513          	addi	a0,a0,-1926 # 5ca8 <malloc+0xa54>
    1436:	17b030ef          	jal	4db0 <open>
  if(fd < 0) {
    143a:	02054463          	bltz	a0,1462 <exectest+0x124>
  if (read(fd, buf, 2) != 2) {
    143e:	4609                	li	a2,2
    1440:	fb840593          	addi	a1,s0,-72
    1444:	145030ef          	jal	4d88 <read>
    1448:	4789                	li	a5,2
    144a:	02f50663          	beq	a0,a5,1476 <exectest+0x138>
    printf("%s: read failed\n", s);
    144e:	85ca                	mv	a1,s2
    1450:	00004517          	auipc	a0,0x4
    1454:	30850513          	addi	a0,a0,776 # 5758 <malloc+0x504>
    1458:	549030ef          	jal	51a0 <printf>
    exit(1);
    145c:	4505                	li	a0,1
    145e:	113030ef          	jal	4d70 <exit>
    printf("%s: open failed\n", s);
    1462:	85ca                	mv	a1,s2
    1464:	00004517          	auipc	a0,0x4
    1468:	7cc50513          	addi	a0,a0,1996 # 5c30 <malloc+0x9dc>
    146c:	535030ef          	jal	51a0 <printf>
    exit(1);
    1470:	4505                	li	a0,1
    1472:	0ff030ef          	jal	4d70 <exit>
  unlink("echo-ok");
    1476:	00005517          	auipc	a0,0x5
    147a:	83250513          	addi	a0,a0,-1998 # 5ca8 <malloc+0xa54>
    147e:	143030ef          	jal	4dc0 <unlink>
  if(buf[0] == 'O' && buf[1] == 'K')
    1482:	fb844703          	lbu	a4,-72(s0)
    1486:	04f00793          	li	a5,79
    148a:	00f71863          	bne	a4,a5,149a <exectest+0x15c>
    148e:	fb944703          	lbu	a4,-71(s0)
    1492:	04b00793          	li	a5,75
    1496:	00f70c63          	beq	a4,a5,14ae <exectest+0x170>
    printf("%s: wrong output\n", s);
    149a:	85ca                	mv	a1,s2
    149c:	00005517          	auipc	a0,0x5
    14a0:	86c50513          	addi	a0,a0,-1940 # 5d08 <malloc+0xab4>
    14a4:	4fd030ef          	jal	51a0 <printf>
    exit(1);
    14a8:	4505                	li	a0,1
    14aa:	0c7030ef          	jal	4d70 <exit>
    exit(0);
    14ae:	4501                	li	a0,0
    14b0:	0c1030ef          	jal	4d70 <exit>

00000000000014b4 <pipe1>:
{
    14b4:	711d                	addi	sp,sp,-96
    14b6:	ec86                	sd	ra,88(sp)
    14b8:	e8a2                	sd	s0,80(sp)
    14ba:	fc4e                	sd	s3,56(sp)
    14bc:	1080                	addi	s0,sp,96
    14be:	89aa                	mv	s3,a0
  if(pipe(fds) != 0){
    14c0:	fa840513          	addi	a0,s0,-88
    14c4:	0bd030ef          	jal	4d80 <pipe>
    14c8:	e92d                	bnez	a0,153a <pipe1+0x86>
    14ca:	e4a6                	sd	s1,72(sp)
    14cc:	f852                	sd	s4,48(sp)
    14ce:	84aa                	mv	s1,a0
  pid = fork();
    14d0:	099030ef          	jal	4d68 <fork>
    14d4:	8a2a                	mv	s4,a0
  if(pid == 0){
    14d6:	c151                	beqz	a0,155a <pipe1+0xa6>
  } else if(pid > 0){
    14d8:	14a05e63          	blez	a0,1634 <pipe1+0x180>
    14dc:	e0ca                	sd	s2,64(sp)
    14de:	f456                	sd	s5,40(sp)
    close(fds[1]);
    14e0:	fac42503          	lw	a0,-84(s0)
    14e4:	0b5030ef          	jal	4d98 <close>
    total = 0;
    14e8:	8a26                	mv	s4,s1
    cc = 1;
    14ea:	4905                	li	s2,1
    while((n = read(fds[0], buf, cc)) > 0){
    14ec:	0000ba97          	auipc	s5,0xb
    14f0:	7bca8a93          	addi	s5,s5,1980 # cca8 <buf>
    14f4:	864a                	mv	a2,s2
    14f6:	85d6                	mv	a1,s5
    14f8:	fa842503          	lw	a0,-88(s0)
    14fc:	08d030ef          	jal	4d88 <read>
    1500:	0ea05a63          	blez	a0,15f4 <pipe1+0x140>
      for(i = 0; i < n; i++){
    1504:	0000b717          	auipc	a4,0xb
    1508:	7a470713          	addi	a4,a4,1956 # cca8 <buf>
    150c:	00a4863b          	addw	a2,s1,a0
        if((buf[i] & 0xff) != (seq++ & 0xff)){
    1510:	00074683          	lbu	a3,0(a4)
    1514:	0ff4f793          	zext.b	a5,s1
    1518:	2485                	addiw	s1,s1,1
    151a:	0af69d63          	bne	a3,a5,15d4 <pipe1+0x120>
      for(i = 0; i < n; i++){
    151e:	0705                	addi	a4,a4,1
    1520:	fec498e3          	bne	s1,a2,1510 <pipe1+0x5c>
      total += n;
    1524:	00aa0a3b          	addw	s4,s4,a0
      cc = cc * 2;
    1528:	0019179b          	slliw	a5,s2,0x1
    152c:	0007891b          	sext.w	s2,a5
      if(cc > sizeof(buf))
    1530:	670d                	lui	a4,0x3
    1532:	fd2771e3          	bgeu	a4,s2,14f4 <pipe1+0x40>
        cc = sizeof(buf);
    1536:	690d                	lui	s2,0x3
    1538:	bf75                	j	14f4 <pipe1+0x40>
    153a:	e4a6                	sd	s1,72(sp)
    153c:	e0ca                	sd	s2,64(sp)
    153e:	f852                	sd	s4,48(sp)
    1540:	f456                	sd	s5,40(sp)
    1542:	f05a                	sd	s6,32(sp)
    1544:	ec5e                	sd	s7,24(sp)
    printf("%s: pipe() failed\n", s);
    1546:	85ce                	mv	a1,s3
    1548:	00004517          	auipc	a0,0x4
    154c:	7d850513          	addi	a0,a0,2008 # 5d20 <malloc+0xacc>
    1550:	451030ef          	jal	51a0 <printf>
    exit(1);
    1554:	4505                	li	a0,1
    1556:	01b030ef          	jal	4d70 <exit>
    155a:	e0ca                	sd	s2,64(sp)
    155c:	f456                	sd	s5,40(sp)
    155e:	f05a                	sd	s6,32(sp)
    1560:	ec5e                	sd	s7,24(sp)
    close(fds[0]);
    1562:	fa842503          	lw	a0,-88(s0)
    1566:	033030ef          	jal	4d98 <close>
    for(n = 0; n < N; n++){
    156a:	0000bb17          	auipc	s6,0xb
    156e:	73eb0b13          	addi	s6,s6,1854 # cca8 <buf>
    1572:	416004bb          	negw	s1,s6
    1576:	0ff4f493          	zext.b	s1,s1
    157a:	409b0913          	addi	s2,s6,1033
      if(write(fds[1], buf, SZ) != SZ){
    157e:	8bda                	mv	s7,s6
    for(n = 0; n < N; n++){
    1580:	6a85                	lui	s5,0x1
    1582:	42da8a93          	addi	s5,s5,1069 # 142d <exectest+0xef>
{
    1586:	87da                	mv	a5,s6
        buf[i] = seq++;
    1588:	0097873b          	addw	a4,a5,s1
    158c:	00e78023          	sb	a4,0(a5)
      for(i = 0; i < SZ; i++)
    1590:	0785                	addi	a5,a5,1
    1592:	ff279be3          	bne	a5,s2,1588 <pipe1+0xd4>
    1596:	409a0a1b          	addiw	s4,s4,1033
      if(write(fds[1], buf, SZ) != SZ){
    159a:	40900613          	li	a2,1033
    159e:	85de                	mv	a1,s7
    15a0:	fac42503          	lw	a0,-84(s0)
    15a4:	7ec030ef          	jal	4d90 <write>
    15a8:	40900793          	li	a5,1033
    15ac:	00f51a63          	bne	a0,a5,15c0 <pipe1+0x10c>
    for(n = 0; n < N; n++){
    15b0:	24a5                	addiw	s1,s1,9
    15b2:	0ff4f493          	zext.b	s1,s1
    15b6:	fd5a18e3          	bne	s4,s5,1586 <pipe1+0xd2>
    exit(0);
    15ba:	4501                	li	a0,0
    15bc:	7b4030ef          	jal	4d70 <exit>
        printf("%s: pipe1 oops 1\n", s);
    15c0:	85ce                	mv	a1,s3
    15c2:	00004517          	auipc	a0,0x4
    15c6:	77650513          	addi	a0,a0,1910 # 5d38 <malloc+0xae4>
    15ca:	3d7030ef          	jal	51a0 <printf>
        exit(1);
    15ce:	4505                	li	a0,1
    15d0:	7a0030ef          	jal	4d70 <exit>
          printf("%s: pipe1 oops 2\n", s);
    15d4:	85ce                	mv	a1,s3
    15d6:	00004517          	auipc	a0,0x4
    15da:	77a50513          	addi	a0,a0,1914 # 5d50 <malloc+0xafc>
    15de:	3c3030ef          	jal	51a0 <printf>
          return;
    15e2:	64a6                	ld	s1,72(sp)
    15e4:	6906                	ld	s2,64(sp)
    15e6:	7a42                	ld	s4,48(sp)
    15e8:	7aa2                	ld	s5,40(sp)
}
    15ea:	60e6                	ld	ra,88(sp)
    15ec:	6446                	ld	s0,80(sp)
    15ee:	79e2                	ld	s3,56(sp)
    15f0:	6125                	addi	sp,sp,96
    15f2:	8082                	ret
    if(total != N * SZ){
    15f4:	6785                	lui	a5,0x1
    15f6:	42d78793          	addi	a5,a5,1069 # 142d <exectest+0xef>
    15fa:	00fa0f63          	beq	s4,a5,1618 <pipe1+0x164>
    15fe:	f05a                	sd	s6,32(sp)
    1600:	ec5e                	sd	s7,24(sp)
      printf("%s: pipe1 oops 3 total %d\n", s, total);
    1602:	8652                	mv	a2,s4
    1604:	85ce                	mv	a1,s3
    1606:	00004517          	auipc	a0,0x4
    160a:	76250513          	addi	a0,a0,1890 # 5d68 <malloc+0xb14>
    160e:	393030ef          	jal	51a0 <printf>
      exit(1);
    1612:	4505                	li	a0,1
    1614:	75c030ef          	jal	4d70 <exit>
    1618:	f05a                	sd	s6,32(sp)
    161a:	ec5e                	sd	s7,24(sp)
    close(fds[0]);
    161c:	fa842503          	lw	a0,-88(s0)
    1620:	778030ef          	jal	4d98 <close>
    wait(&xstatus);
    1624:	fa440513          	addi	a0,s0,-92
    1628:	750030ef          	jal	4d78 <wait>
    exit(xstatus);
    162c:	fa442503          	lw	a0,-92(s0)
    1630:	740030ef          	jal	4d70 <exit>
    1634:	e0ca                	sd	s2,64(sp)
    1636:	f456                	sd	s5,40(sp)
    1638:	f05a                	sd	s6,32(sp)
    163a:	ec5e                	sd	s7,24(sp)
    printf("%s: fork() failed\n", s);
    163c:	85ce                	mv	a1,s3
    163e:	00004517          	auipc	a0,0x4
    1642:	74a50513          	addi	a0,a0,1866 # 5d88 <malloc+0xb34>
    1646:	35b030ef          	jal	51a0 <printf>
    exit(1);
    164a:	4505                	li	a0,1
    164c:	724030ef          	jal	4d70 <exit>

0000000000001650 <exitwait>:
{
    1650:	7139                	addi	sp,sp,-64
    1652:	fc06                	sd	ra,56(sp)
    1654:	f822                	sd	s0,48(sp)
    1656:	f426                	sd	s1,40(sp)
    1658:	f04a                	sd	s2,32(sp)
    165a:	ec4e                	sd	s3,24(sp)
    165c:	e852                	sd	s4,16(sp)
    165e:	0080                	addi	s0,sp,64
    1660:	8a2a                	mv	s4,a0
  for(i = 0; i < 100; i++){
    1662:	4901                	li	s2,0
    1664:	06400993          	li	s3,100
    pid = fork();
    1668:	700030ef          	jal	4d68 <fork>
    166c:	84aa                	mv	s1,a0
    if(pid < 0){
    166e:	02054863          	bltz	a0,169e <exitwait+0x4e>
    if(pid){
    1672:	c525                	beqz	a0,16da <exitwait+0x8a>
      if(wait(&xstate) != pid){
    1674:	fcc40513          	addi	a0,s0,-52
    1678:	700030ef          	jal	4d78 <wait>
    167c:	02951b63          	bne	a0,s1,16b2 <exitwait+0x62>
      if(i != xstate) {
    1680:	fcc42783          	lw	a5,-52(s0)
    1684:	05279163          	bne	a5,s2,16c6 <exitwait+0x76>
  for(i = 0; i < 100; i++){
    1688:	2905                	addiw	s2,s2,1 # 3001 <subdir+0x57d>
    168a:	fd391fe3          	bne	s2,s3,1668 <exitwait+0x18>
}
    168e:	70e2                	ld	ra,56(sp)
    1690:	7442                	ld	s0,48(sp)
    1692:	74a2                	ld	s1,40(sp)
    1694:	7902                	ld	s2,32(sp)
    1696:	69e2                	ld	s3,24(sp)
    1698:	6a42                	ld	s4,16(sp)
    169a:	6121                	addi	sp,sp,64
    169c:	8082                	ret
      printf("%s: fork failed\n", s);
    169e:	85d2                	mv	a1,s4
    16a0:	00004517          	auipc	a0,0x4
    16a4:	57850513          	addi	a0,a0,1400 # 5c18 <malloc+0x9c4>
    16a8:	2f9030ef          	jal	51a0 <printf>
      exit(1);
    16ac:	4505                	li	a0,1
    16ae:	6c2030ef          	jal	4d70 <exit>
        printf("%s: wait wrong pid\n", s);
    16b2:	85d2                	mv	a1,s4
    16b4:	00004517          	auipc	a0,0x4
    16b8:	6ec50513          	addi	a0,a0,1772 # 5da0 <malloc+0xb4c>
    16bc:	2e5030ef          	jal	51a0 <printf>
        exit(1);
    16c0:	4505                	li	a0,1
    16c2:	6ae030ef          	jal	4d70 <exit>
        printf("%s: wait wrong exit status\n", s);
    16c6:	85d2                	mv	a1,s4
    16c8:	00004517          	auipc	a0,0x4
    16cc:	6f050513          	addi	a0,a0,1776 # 5db8 <malloc+0xb64>
    16d0:	2d1030ef          	jal	51a0 <printf>
        exit(1);
    16d4:	4505                	li	a0,1
    16d6:	69a030ef          	jal	4d70 <exit>
      exit(i);
    16da:	854a                	mv	a0,s2
    16dc:	694030ef          	jal	4d70 <exit>

00000000000016e0 <twochildren>:
{
    16e0:	1101                	addi	sp,sp,-32
    16e2:	ec06                	sd	ra,24(sp)
    16e4:	e822                	sd	s0,16(sp)
    16e6:	e426                	sd	s1,8(sp)
    16e8:	e04a                	sd	s2,0(sp)
    16ea:	1000                	addi	s0,sp,32
    16ec:	892a                	mv	s2,a0
    16ee:	3e800493          	li	s1,1000
    int pid1 = fork();
    16f2:	676030ef          	jal	4d68 <fork>
    if(pid1 < 0){
    16f6:	02054663          	bltz	a0,1722 <twochildren+0x42>
    if(pid1 == 0){
    16fa:	cd15                	beqz	a0,1736 <twochildren+0x56>
      int pid2 = fork();
    16fc:	66c030ef          	jal	4d68 <fork>
      if(pid2 < 0){
    1700:	02054d63          	bltz	a0,173a <twochildren+0x5a>
      if(pid2 == 0){
    1704:	c529                	beqz	a0,174e <twochildren+0x6e>
        wait(0);
    1706:	4501                	li	a0,0
    1708:	670030ef          	jal	4d78 <wait>
        wait(0);
    170c:	4501                	li	a0,0
    170e:	66a030ef          	jal	4d78 <wait>
  for(int i = 0; i < 1000; i++){
    1712:	34fd                	addiw	s1,s1,-1
    1714:	fcf9                	bnez	s1,16f2 <twochildren+0x12>
}
    1716:	60e2                	ld	ra,24(sp)
    1718:	6442                	ld	s0,16(sp)
    171a:	64a2                	ld	s1,8(sp)
    171c:	6902                	ld	s2,0(sp)
    171e:	6105                	addi	sp,sp,32
    1720:	8082                	ret
      printf("%s: fork failed\n", s);
    1722:	85ca                	mv	a1,s2
    1724:	00004517          	auipc	a0,0x4
    1728:	4f450513          	addi	a0,a0,1268 # 5c18 <malloc+0x9c4>
    172c:	275030ef          	jal	51a0 <printf>
      exit(1);
    1730:	4505                	li	a0,1
    1732:	63e030ef          	jal	4d70 <exit>
      exit(0);
    1736:	63a030ef          	jal	4d70 <exit>
        printf("%s: fork failed\n", s);
    173a:	85ca                	mv	a1,s2
    173c:	00004517          	auipc	a0,0x4
    1740:	4dc50513          	addi	a0,a0,1244 # 5c18 <malloc+0x9c4>
    1744:	25d030ef          	jal	51a0 <printf>
        exit(1);
    1748:	4505                	li	a0,1
    174a:	626030ef          	jal	4d70 <exit>
        exit(0);
    174e:	622030ef          	jal	4d70 <exit>

0000000000001752 <forkfork>:
{
    1752:	7179                	addi	sp,sp,-48
    1754:	f406                	sd	ra,40(sp)
    1756:	f022                	sd	s0,32(sp)
    1758:	ec26                	sd	s1,24(sp)
    175a:	1800                	addi	s0,sp,48
    175c:	84aa                	mv	s1,a0
    int pid = fork();
    175e:	60a030ef          	jal	4d68 <fork>
    if(pid < 0){
    1762:	02054b63          	bltz	a0,1798 <forkfork+0x46>
    if(pid == 0){
    1766:	c139                	beqz	a0,17ac <forkfork+0x5a>
    int pid = fork();
    1768:	600030ef          	jal	4d68 <fork>
    if(pid < 0){
    176c:	02054663          	bltz	a0,1798 <forkfork+0x46>
    if(pid == 0){
    1770:	cd15                	beqz	a0,17ac <forkfork+0x5a>
    wait(&xstatus);
    1772:	fdc40513          	addi	a0,s0,-36
    1776:	602030ef          	jal	4d78 <wait>
    if(xstatus != 0) {
    177a:	fdc42783          	lw	a5,-36(s0)
    177e:	ebb9                	bnez	a5,17d4 <forkfork+0x82>
    wait(&xstatus);
    1780:	fdc40513          	addi	a0,s0,-36
    1784:	5f4030ef          	jal	4d78 <wait>
    if(xstatus != 0) {
    1788:	fdc42783          	lw	a5,-36(s0)
    178c:	e7a1                	bnez	a5,17d4 <forkfork+0x82>
}
    178e:	70a2                	ld	ra,40(sp)
    1790:	7402                	ld	s0,32(sp)
    1792:	64e2                	ld	s1,24(sp)
    1794:	6145                	addi	sp,sp,48
    1796:	8082                	ret
      printf("%s: fork failed", s);
    1798:	85a6                	mv	a1,s1
    179a:	00004517          	auipc	a0,0x4
    179e:	63e50513          	addi	a0,a0,1598 # 5dd8 <malloc+0xb84>
    17a2:	1ff030ef          	jal	51a0 <printf>
      exit(1);
    17a6:	4505                	li	a0,1
    17a8:	5c8030ef          	jal	4d70 <exit>
{
    17ac:	0c800493          	li	s1,200
        int pid1 = fork();
    17b0:	5b8030ef          	jal	4d68 <fork>
        if(pid1 < 0){
    17b4:	00054b63          	bltz	a0,17ca <forkfork+0x78>
        if(pid1 == 0){
    17b8:	cd01                	beqz	a0,17d0 <forkfork+0x7e>
        wait(0);
    17ba:	4501                	li	a0,0
    17bc:	5bc030ef          	jal	4d78 <wait>
      for(int j = 0; j < 200; j++){
    17c0:	34fd                	addiw	s1,s1,-1
    17c2:	f4fd                	bnez	s1,17b0 <forkfork+0x5e>
      exit(0);
    17c4:	4501                	li	a0,0
    17c6:	5aa030ef          	jal	4d70 <exit>
          exit(1);
    17ca:	4505                	li	a0,1
    17cc:	5a4030ef          	jal	4d70 <exit>
          exit(0);
    17d0:	5a0030ef          	jal	4d70 <exit>
      printf("%s: fork in child failed", s);
    17d4:	85a6                	mv	a1,s1
    17d6:	00004517          	auipc	a0,0x4
    17da:	61250513          	addi	a0,a0,1554 # 5de8 <malloc+0xb94>
    17de:	1c3030ef          	jal	51a0 <printf>
      exit(1);
    17e2:	4505                	li	a0,1
    17e4:	58c030ef          	jal	4d70 <exit>

00000000000017e8 <reparent2>:
{
    17e8:	1101                	addi	sp,sp,-32
    17ea:	ec06                	sd	ra,24(sp)
    17ec:	e822                	sd	s0,16(sp)
    17ee:	e426                	sd	s1,8(sp)
    17f0:	1000                	addi	s0,sp,32
    17f2:	32000493          	li	s1,800
    int pid1 = fork();
    17f6:	572030ef          	jal	4d68 <fork>
    if(pid1 < 0){
    17fa:	00054b63          	bltz	a0,1810 <reparent2+0x28>
    if(pid1 == 0){
    17fe:	c115                	beqz	a0,1822 <reparent2+0x3a>
    wait(0);
    1800:	4501                	li	a0,0
    1802:	576030ef          	jal	4d78 <wait>
  for(int i = 0; i < 800; i++){
    1806:	34fd                	addiw	s1,s1,-1
    1808:	f4fd                	bnez	s1,17f6 <reparent2+0xe>
  exit(0);
    180a:	4501                	li	a0,0
    180c:	564030ef          	jal	4d70 <exit>
      printf("fork failed\n");
    1810:	00006517          	auipc	a0,0x6
    1814:	87850513          	addi	a0,a0,-1928 # 7088 <malloc+0x1e34>
    1818:	189030ef          	jal	51a0 <printf>
      exit(1);
    181c:	4505                	li	a0,1
    181e:	552030ef          	jal	4d70 <exit>
      fork();
    1822:	546030ef          	jal	4d68 <fork>
      fork();
    1826:	542030ef          	jal	4d68 <fork>
      exit(0);
    182a:	4501                	li	a0,0
    182c:	544030ef          	jal	4d70 <exit>

0000000000001830 <createdelete>:
{
    1830:	7175                	addi	sp,sp,-144
    1832:	e506                	sd	ra,136(sp)
    1834:	e122                	sd	s0,128(sp)
    1836:	fca6                	sd	s1,120(sp)
    1838:	f8ca                	sd	s2,112(sp)
    183a:	f4ce                	sd	s3,104(sp)
    183c:	f0d2                	sd	s4,96(sp)
    183e:	ecd6                	sd	s5,88(sp)
    1840:	e8da                	sd	s6,80(sp)
    1842:	e4de                	sd	s7,72(sp)
    1844:	e0e2                	sd	s8,64(sp)
    1846:	fc66                	sd	s9,56(sp)
    1848:	0900                	addi	s0,sp,144
    184a:	8caa                	mv	s9,a0
  for(pi = 0; pi < NCHILD; pi++){
    184c:	4901                	li	s2,0
    184e:	4991                	li	s3,4
    pid = fork();
    1850:	518030ef          	jal	4d68 <fork>
    1854:	84aa                	mv	s1,a0
    if(pid < 0){
    1856:	02054d63          	bltz	a0,1890 <createdelete+0x60>
    if(pid == 0){
    185a:	c529                	beqz	a0,18a4 <createdelete+0x74>
  for(pi = 0; pi < NCHILD; pi++){
    185c:	2905                	addiw	s2,s2,1
    185e:	ff3919e3          	bne	s2,s3,1850 <createdelete+0x20>
    1862:	4491                	li	s1,4
    wait(&xstatus);
    1864:	f7c40513          	addi	a0,s0,-132
    1868:	510030ef          	jal	4d78 <wait>
    if(xstatus != 0)
    186c:	f7c42903          	lw	s2,-132(s0)
    1870:	0a091e63          	bnez	s2,192c <createdelete+0xfc>
  for(pi = 0; pi < NCHILD; pi++){
    1874:	34fd                	addiw	s1,s1,-1
    1876:	f4fd                	bnez	s1,1864 <createdelete+0x34>
  name[0] = name[1] = name[2] = 0;
    1878:	f8040123          	sb	zero,-126(s0)
    187c:	03000993          	li	s3,48
    1880:	5a7d                	li	s4,-1
    1882:	07000c13          	li	s8,112
      if((i == 0 || i >= N/2) && fd < 0){
    1886:	4b25                	li	s6,9
      } else if((i >= 1 && i < N/2) && fd >= 0){
    1888:	4ba1                	li	s7,8
    for(pi = 0; pi < NCHILD; pi++){
    188a:	07400a93          	li	s5,116
    188e:	aa39                	j	19ac <createdelete+0x17c>
      printf("%s: fork failed\n", s);
    1890:	85e6                	mv	a1,s9
    1892:	00004517          	auipc	a0,0x4
    1896:	38650513          	addi	a0,a0,902 # 5c18 <malloc+0x9c4>
    189a:	107030ef          	jal	51a0 <printf>
      exit(1);
    189e:	4505                	li	a0,1
    18a0:	4d0030ef          	jal	4d70 <exit>
      name[0] = 'p' + pi;
    18a4:	0709091b          	addiw	s2,s2,112
    18a8:	f9240023          	sb	s2,-128(s0)
      name[2] = '\0';
    18ac:	f8040123          	sb	zero,-126(s0)
      for(i = 0; i < N; i++){
    18b0:	4951                	li	s2,20
    18b2:	a831                	j	18ce <createdelete+0x9e>
          printf("%s: create failed\n", s);
    18b4:	85e6                	mv	a1,s9
    18b6:	00004517          	auipc	a0,0x4
    18ba:	3fa50513          	addi	a0,a0,1018 # 5cb0 <malloc+0xa5c>
    18be:	0e3030ef          	jal	51a0 <printf>
          exit(1);
    18c2:	4505                	li	a0,1
    18c4:	4ac030ef          	jal	4d70 <exit>
      for(i = 0; i < N; i++){
    18c8:	2485                	addiw	s1,s1,1
    18ca:	05248e63          	beq	s1,s2,1926 <createdelete+0xf6>
        name[1] = '0' + i;
    18ce:	0304879b          	addiw	a5,s1,48
    18d2:	f8f400a3          	sb	a5,-127(s0)
        fd = open(name, O_CREATE | O_RDWR);
    18d6:	20200593          	li	a1,514
    18da:	f8040513          	addi	a0,s0,-128
    18de:	4d2030ef          	jal	4db0 <open>
        if(fd < 0){
    18e2:	fc0549e3          	bltz	a0,18b4 <createdelete+0x84>
        close(fd);
    18e6:	4b2030ef          	jal	4d98 <close>
        if(i > 0 && (i % 2 ) == 0){
    18ea:	10905063          	blez	s1,19ea <createdelete+0x1ba>
    18ee:	0014f793          	andi	a5,s1,1
    18f2:	fbf9                	bnez	a5,18c8 <createdelete+0x98>
          name[1] = '0' + (i / 2);
    18f4:	01f4d79b          	srliw	a5,s1,0x1f
    18f8:	9fa5                	addw	a5,a5,s1
    18fa:	4017d79b          	sraiw	a5,a5,0x1
    18fe:	0307879b          	addiw	a5,a5,48
    1902:	f8f400a3          	sb	a5,-127(s0)
          if(unlink(name) < 0){
    1906:	f8040513          	addi	a0,s0,-128
    190a:	4b6030ef          	jal	4dc0 <unlink>
    190e:	fa055de3          	bgez	a0,18c8 <createdelete+0x98>
            printf("%s: unlink failed\n", s);
    1912:	85e6                	mv	a1,s9
    1914:	00004517          	auipc	a0,0x4
    1918:	4f450513          	addi	a0,a0,1268 # 5e08 <malloc+0xbb4>
    191c:	085030ef          	jal	51a0 <printf>
            exit(1);
    1920:	4505                	li	a0,1
    1922:	44e030ef          	jal	4d70 <exit>
      exit(0);
    1926:	4501                	li	a0,0
    1928:	448030ef          	jal	4d70 <exit>
      exit(1);
    192c:	4505                	li	a0,1
    192e:	442030ef          	jal	4d70 <exit>
        printf("%s: oops createdelete %s didn't exist\n", s, name);
    1932:	f8040613          	addi	a2,s0,-128
    1936:	85e6                	mv	a1,s9
    1938:	00004517          	auipc	a0,0x4
    193c:	4e850513          	addi	a0,a0,1256 # 5e20 <malloc+0xbcc>
    1940:	061030ef          	jal	51a0 <printf>
        exit(1);
    1944:	4505                	li	a0,1
    1946:	42a030ef          	jal	4d70 <exit>
      } else if((i >= 1 && i < N/2) && fd >= 0){
    194a:	034bfb63          	bgeu	s7,s4,1980 <createdelete+0x150>
      if(fd >= 0)
    194e:	02055663          	bgez	a0,197a <createdelete+0x14a>
    for(pi = 0; pi < NCHILD; pi++){
    1952:	2485                	addiw	s1,s1,1
    1954:	0ff4f493          	zext.b	s1,s1
    1958:	05548263          	beq	s1,s5,199c <createdelete+0x16c>
      name[0] = 'p' + pi;
    195c:	f8940023          	sb	s1,-128(s0)
      name[1] = '0' + i;
    1960:	f93400a3          	sb	s3,-127(s0)
      fd = open(name, 0);
    1964:	4581                	li	a1,0
    1966:	f8040513          	addi	a0,s0,-128
    196a:	446030ef          	jal	4db0 <open>
      if((i == 0 || i >= N/2) && fd < 0){
    196e:	00090463          	beqz	s2,1976 <createdelete+0x146>
    1972:	fd2b5ce3          	bge	s6,s2,194a <createdelete+0x11a>
    1976:	fa054ee3          	bltz	a0,1932 <createdelete+0x102>
        close(fd);
    197a:	41e030ef          	jal	4d98 <close>
    197e:	bfd1                	j	1952 <createdelete+0x122>
      } else if((i >= 1 && i < N/2) && fd >= 0){
    1980:	fc0549e3          	bltz	a0,1952 <createdelete+0x122>
        printf("%s: oops createdelete %s did exist\n", s, name);
    1984:	f8040613          	addi	a2,s0,-128
    1988:	85e6                	mv	a1,s9
    198a:	00004517          	auipc	a0,0x4
    198e:	4be50513          	addi	a0,a0,1214 # 5e48 <malloc+0xbf4>
    1992:	00f030ef          	jal	51a0 <printf>
        exit(1);
    1996:	4505                	li	a0,1
    1998:	3d8030ef          	jal	4d70 <exit>
  for(i = 0; i < N; i++){
    199c:	2905                	addiw	s2,s2,1
    199e:	2a05                	addiw	s4,s4,1
    19a0:	2985                	addiw	s3,s3,1
    19a2:	0ff9f993          	zext.b	s3,s3
    19a6:	47d1                	li	a5,20
    19a8:	02f90863          	beq	s2,a5,19d8 <createdelete+0x1a8>
    for(pi = 0; pi < NCHILD; pi++){
    19ac:	84e2                	mv	s1,s8
    19ae:	b77d                	j	195c <createdelete+0x12c>
  for(i = 0; i < N; i++){
    19b0:	2905                	addiw	s2,s2,1
    19b2:	0ff97913          	zext.b	s2,s2
    19b6:	03490c63          	beq	s2,s4,19ee <createdelete+0x1be>
  name[0] = name[1] = name[2] = 0;
    19ba:	84d6                	mv	s1,s5
      name[0] = 'p' + pi;
    19bc:	f8940023          	sb	s1,-128(s0)
      name[1] = '0' + i;
    19c0:	f92400a3          	sb	s2,-127(s0)
      unlink(name);
    19c4:	f8040513          	addi	a0,s0,-128
    19c8:	3f8030ef          	jal	4dc0 <unlink>
    for(pi = 0; pi < NCHILD; pi++){
    19cc:	2485                	addiw	s1,s1,1
    19ce:	0ff4f493          	zext.b	s1,s1
    19d2:	ff3495e3          	bne	s1,s3,19bc <createdelete+0x18c>
    19d6:	bfe9                	j	19b0 <createdelete+0x180>
    19d8:	03000913          	li	s2,48
  name[0] = name[1] = name[2] = 0;
    19dc:	07000a93          	li	s5,112
    for(pi = 0; pi < NCHILD; pi++){
    19e0:	07400993          	li	s3,116
  for(i = 0; i < N; i++){
    19e4:	04400a13          	li	s4,68
    19e8:	bfc9                	j	19ba <createdelete+0x18a>
      for(i = 0; i < N; i++){
    19ea:	2485                	addiw	s1,s1,1
    19ec:	b5cd                	j	18ce <createdelete+0x9e>
}
    19ee:	60aa                	ld	ra,136(sp)
    19f0:	640a                	ld	s0,128(sp)
    19f2:	74e6                	ld	s1,120(sp)
    19f4:	7946                	ld	s2,112(sp)
    19f6:	79a6                	ld	s3,104(sp)
    19f8:	7a06                	ld	s4,96(sp)
    19fa:	6ae6                	ld	s5,88(sp)
    19fc:	6b46                	ld	s6,80(sp)
    19fe:	6ba6                	ld	s7,72(sp)
    1a00:	6c06                	ld	s8,64(sp)
    1a02:	7ce2                	ld	s9,56(sp)
    1a04:	6149                	addi	sp,sp,144
    1a06:	8082                	ret

0000000000001a08 <linkunlink>:
{
    1a08:	711d                	addi	sp,sp,-96
    1a0a:	ec86                	sd	ra,88(sp)
    1a0c:	e8a2                	sd	s0,80(sp)
    1a0e:	e4a6                	sd	s1,72(sp)
    1a10:	e0ca                	sd	s2,64(sp)
    1a12:	fc4e                	sd	s3,56(sp)
    1a14:	f852                	sd	s4,48(sp)
    1a16:	f456                	sd	s5,40(sp)
    1a18:	f05a                	sd	s6,32(sp)
    1a1a:	ec5e                	sd	s7,24(sp)
    1a1c:	e862                	sd	s8,16(sp)
    1a1e:	e466                	sd	s9,8(sp)
    1a20:	1080                	addi	s0,sp,96
    1a22:	84aa                	mv	s1,a0
  unlink("x");
    1a24:	00004517          	auipc	a0,0x4
    1a28:	9d450513          	addi	a0,a0,-1580 # 53f8 <malloc+0x1a4>
    1a2c:	394030ef          	jal	4dc0 <unlink>
  pid = fork();
    1a30:	338030ef          	jal	4d68 <fork>
  if(pid < 0){
    1a34:	02054b63          	bltz	a0,1a6a <linkunlink+0x62>
    1a38:	8caa                	mv	s9,a0
  unsigned int x = (pid ? 1 : 97);
    1a3a:	06100913          	li	s2,97
    1a3e:	c111                	beqz	a0,1a42 <linkunlink+0x3a>
    1a40:	4905                	li	s2,1
    1a42:	06400493          	li	s1,100
    x = x * 1103515245 + 12345;
    1a46:	41c65a37          	lui	s4,0x41c65
    1a4a:	e6da0a1b          	addiw	s4,s4,-403 # 41c64e6d <base+0x41c551c5>
    1a4e:	698d                	lui	s3,0x3
    1a50:	0399899b          	addiw	s3,s3,57 # 3039 <subdir+0x5b5>
    if((x % 3) == 0){
    1a54:	4a8d                	li	s5,3
    } else if((x % 3) == 1){
    1a56:	4b85                	li	s7,1
      unlink("x");
    1a58:	00004b17          	auipc	s6,0x4
    1a5c:	9a0b0b13          	addi	s6,s6,-1632 # 53f8 <malloc+0x1a4>
      link("cat", "x");
    1a60:	00004c17          	auipc	s8,0x4
    1a64:	410c0c13          	addi	s8,s8,1040 # 5e70 <malloc+0xc1c>
    1a68:	a025                	j	1a90 <linkunlink+0x88>
    printf("%s: fork failed\n", s);
    1a6a:	85a6                	mv	a1,s1
    1a6c:	00004517          	auipc	a0,0x4
    1a70:	1ac50513          	addi	a0,a0,428 # 5c18 <malloc+0x9c4>
    1a74:	72c030ef          	jal	51a0 <printf>
    exit(1);
    1a78:	4505                	li	a0,1
    1a7a:	2f6030ef          	jal	4d70 <exit>
      close(open("x", O_RDWR | O_CREATE));
    1a7e:	20200593          	li	a1,514
    1a82:	855a                	mv	a0,s6
    1a84:	32c030ef          	jal	4db0 <open>
    1a88:	310030ef          	jal	4d98 <close>
  for(i = 0; i < 100; i++){
    1a8c:	34fd                	addiw	s1,s1,-1
    1a8e:	c495                	beqz	s1,1aba <linkunlink+0xb2>
    x = x * 1103515245 + 12345;
    1a90:	034907bb          	mulw	a5,s2,s4
    1a94:	013787bb          	addw	a5,a5,s3
    1a98:	0007891b          	sext.w	s2,a5
    if((x % 3) == 0){
    1a9c:	0357f7bb          	remuw	a5,a5,s5
    1aa0:	2781                	sext.w	a5,a5
    1aa2:	dff1                	beqz	a5,1a7e <linkunlink+0x76>
    } else if((x % 3) == 1){
    1aa4:	01778663          	beq	a5,s7,1ab0 <linkunlink+0xa8>
      unlink("x");
    1aa8:	855a                	mv	a0,s6
    1aaa:	316030ef          	jal	4dc0 <unlink>
    1aae:	bff9                	j	1a8c <linkunlink+0x84>
      link("cat", "x");
    1ab0:	85da                	mv	a1,s6
    1ab2:	8562                	mv	a0,s8
    1ab4:	31c030ef          	jal	4dd0 <link>
    1ab8:	bfd1                	j	1a8c <linkunlink+0x84>
  if(pid)
    1aba:	020c8263          	beqz	s9,1ade <linkunlink+0xd6>
    wait(0);
    1abe:	4501                	li	a0,0
    1ac0:	2b8030ef          	jal	4d78 <wait>
}
    1ac4:	60e6                	ld	ra,88(sp)
    1ac6:	6446                	ld	s0,80(sp)
    1ac8:	64a6                	ld	s1,72(sp)
    1aca:	6906                	ld	s2,64(sp)
    1acc:	79e2                	ld	s3,56(sp)
    1ace:	7a42                	ld	s4,48(sp)
    1ad0:	7aa2                	ld	s5,40(sp)
    1ad2:	7b02                	ld	s6,32(sp)
    1ad4:	6be2                	ld	s7,24(sp)
    1ad6:	6c42                	ld	s8,16(sp)
    1ad8:	6ca2                	ld	s9,8(sp)
    1ada:	6125                	addi	sp,sp,96
    1adc:	8082                	ret
    exit(0);
    1ade:	4501                	li	a0,0
    1ae0:	290030ef          	jal	4d70 <exit>

0000000000001ae4 <forktest>:
{
    1ae4:	7179                	addi	sp,sp,-48
    1ae6:	f406                	sd	ra,40(sp)
    1ae8:	f022                	sd	s0,32(sp)
    1aea:	ec26                	sd	s1,24(sp)
    1aec:	e84a                	sd	s2,16(sp)
    1aee:	e44e                	sd	s3,8(sp)
    1af0:	1800                	addi	s0,sp,48
    1af2:	89aa                	mv	s3,a0
  for(n=0; n<N; n++){
    1af4:	4481                	li	s1,0
    1af6:	3e800913          	li	s2,1000
    pid = fork();
    1afa:	26e030ef          	jal	4d68 <fork>
    if(pid < 0)
    1afe:	06054063          	bltz	a0,1b5e <forktest+0x7a>
    if(pid == 0)
    1b02:	cd11                	beqz	a0,1b1e <forktest+0x3a>
  for(n=0; n<N; n++){
    1b04:	2485                	addiw	s1,s1,1
    1b06:	ff249ae3          	bne	s1,s2,1afa <forktest+0x16>
    printf("%s: fork claimed to work 1000 times!\n", s);
    1b0a:	85ce                	mv	a1,s3
    1b0c:	00004517          	auipc	a0,0x4
    1b10:	3b450513          	addi	a0,a0,948 # 5ec0 <malloc+0xc6c>
    1b14:	68c030ef          	jal	51a0 <printf>
    exit(1);
    1b18:	4505                	li	a0,1
    1b1a:	256030ef          	jal	4d70 <exit>
      exit(0);
    1b1e:	252030ef          	jal	4d70 <exit>
    printf("%s: no fork at all!\n", s);
    1b22:	85ce                	mv	a1,s3
    1b24:	00004517          	auipc	a0,0x4
    1b28:	35450513          	addi	a0,a0,852 # 5e78 <malloc+0xc24>
    1b2c:	674030ef          	jal	51a0 <printf>
    exit(1);
    1b30:	4505                	li	a0,1
    1b32:	23e030ef          	jal	4d70 <exit>
      printf("%s: wait stopped early\n", s);
    1b36:	85ce                	mv	a1,s3
    1b38:	00004517          	auipc	a0,0x4
    1b3c:	35850513          	addi	a0,a0,856 # 5e90 <malloc+0xc3c>
    1b40:	660030ef          	jal	51a0 <printf>
      exit(1);
    1b44:	4505                	li	a0,1
    1b46:	22a030ef          	jal	4d70 <exit>
    printf("%s: wait got too many\n", s);
    1b4a:	85ce                	mv	a1,s3
    1b4c:	00004517          	auipc	a0,0x4
    1b50:	35c50513          	addi	a0,a0,860 # 5ea8 <malloc+0xc54>
    1b54:	64c030ef          	jal	51a0 <printf>
    exit(1);
    1b58:	4505                	li	a0,1
    1b5a:	216030ef          	jal	4d70 <exit>
  if (n == 0) {
    1b5e:	d0f1                	beqz	s1,1b22 <forktest+0x3e>
  for(; n > 0; n--){
    1b60:	00905963          	blez	s1,1b72 <forktest+0x8e>
    if(wait(0) < 0){
    1b64:	4501                	li	a0,0
    1b66:	212030ef          	jal	4d78 <wait>
    1b6a:	fc0546e3          	bltz	a0,1b36 <forktest+0x52>
  for(; n > 0; n--){
    1b6e:	34fd                	addiw	s1,s1,-1
    1b70:	f8f5                	bnez	s1,1b64 <forktest+0x80>
  if(wait(0) != -1){
    1b72:	4501                	li	a0,0
    1b74:	204030ef          	jal	4d78 <wait>
    1b78:	57fd                	li	a5,-1
    1b7a:	fcf518e3          	bne	a0,a5,1b4a <forktest+0x66>
}
    1b7e:	70a2                	ld	ra,40(sp)
    1b80:	7402                	ld	s0,32(sp)
    1b82:	64e2                	ld	s1,24(sp)
    1b84:	6942                	ld	s2,16(sp)
    1b86:	69a2                	ld	s3,8(sp)
    1b88:	6145                	addi	sp,sp,48
    1b8a:	8082                	ret

0000000000001b8c <kernmem>:
{
    1b8c:	715d                	addi	sp,sp,-80
    1b8e:	e486                	sd	ra,72(sp)
    1b90:	e0a2                	sd	s0,64(sp)
    1b92:	fc26                	sd	s1,56(sp)
    1b94:	f84a                	sd	s2,48(sp)
    1b96:	f44e                	sd	s3,40(sp)
    1b98:	f052                	sd	s4,32(sp)
    1b9a:	ec56                	sd	s5,24(sp)
    1b9c:	0880                	addi	s0,sp,80
    1b9e:	8aaa                	mv	s5,a0
  for(a = (char*)(KERNBASE); a < (char*) (KERNBASE+2000000); a += 50000){
    1ba0:	4485                	li	s1,1
    1ba2:	04fe                	slli	s1,s1,0x1f
    if(xstatus != -1)  // did kernel kill child?
    1ba4:	5a7d                	li	s4,-1
  for(a = (char*)(KERNBASE); a < (char*) (KERNBASE+2000000); a += 50000){
    1ba6:	69b1                	lui	s3,0xc
    1ba8:	35098993          	addi	s3,s3,848 # c350 <uninit+0x1db8>
    1bac:	1003d937          	lui	s2,0x1003d
    1bb0:	090e                	slli	s2,s2,0x3
    1bb2:	48090913          	addi	s2,s2,1152 # 1003d480 <base+0x1002d7d8>
    pid = fork();
    1bb6:	1b2030ef          	jal	4d68 <fork>
    if(pid < 0){
    1bba:	02054763          	bltz	a0,1be8 <kernmem+0x5c>
    if(pid == 0){
    1bbe:	cd1d                	beqz	a0,1bfc <kernmem+0x70>
    wait(&xstatus);
    1bc0:	fbc40513          	addi	a0,s0,-68
    1bc4:	1b4030ef          	jal	4d78 <wait>
    if(xstatus != -1)  // did kernel kill child?
    1bc8:	fbc42783          	lw	a5,-68(s0)
    1bcc:	05479563          	bne	a5,s4,1c16 <kernmem+0x8a>
  for(a = (char*)(KERNBASE); a < (char*) (KERNBASE+2000000); a += 50000){
    1bd0:	94ce                	add	s1,s1,s3
    1bd2:	ff2492e3          	bne	s1,s2,1bb6 <kernmem+0x2a>
}
    1bd6:	60a6                	ld	ra,72(sp)
    1bd8:	6406                	ld	s0,64(sp)
    1bda:	74e2                	ld	s1,56(sp)
    1bdc:	7942                	ld	s2,48(sp)
    1bde:	79a2                	ld	s3,40(sp)
    1be0:	7a02                	ld	s4,32(sp)
    1be2:	6ae2                	ld	s5,24(sp)
    1be4:	6161                	addi	sp,sp,80
    1be6:	8082                	ret
      printf("%s: fork failed\n", s);
    1be8:	85d6                	mv	a1,s5
    1bea:	00004517          	auipc	a0,0x4
    1bee:	02e50513          	addi	a0,a0,46 # 5c18 <malloc+0x9c4>
    1bf2:	5ae030ef          	jal	51a0 <printf>
      exit(1);
    1bf6:	4505                	li	a0,1
    1bf8:	178030ef          	jal	4d70 <exit>
      printf("%s: oops could read %p = %x\n", s, a, *a);
    1bfc:	0004c683          	lbu	a3,0(s1)
    1c00:	8626                	mv	a2,s1
    1c02:	85d6                	mv	a1,s5
    1c04:	00004517          	auipc	a0,0x4
    1c08:	2e450513          	addi	a0,a0,740 # 5ee8 <malloc+0xc94>
    1c0c:	594030ef          	jal	51a0 <printf>
      exit(1);
    1c10:	4505                	li	a0,1
    1c12:	15e030ef          	jal	4d70 <exit>
      exit(1);
    1c16:	4505                	li	a0,1
    1c18:	158030ef          	jal	4d70 <exit>

0000000000001c1c <MAXVAplus>:
{
    1c1c:	7179                	addi	sp,sp,-48
    1c1e:	f406                	sd	ra,40(sp)
    1c20:	f022                	sd	s0,32(sp)
    1c22:	1800                	addi	s0,sp,48
  volatile uint64 a = MAXVA;
    1c24:	4785                	li	a5,1
    1c26:	179a                	slli	a5,a5,0x26
    1c28:	fcf43c23          	sd	a5,-40(s0)
  for( ; a != 0; a <<= 1){
    1c2c:	fd843783          	ld	a5,-40(s0)
    1c30:	cf85                	beqz	a5,1c68 <MAXVAplus+0x4c>
    1c32:	ec26                	sd	s1,24(sp)
    1c34:	e84a                	sd	s2,16(sp)
    1c36:	892a                	mv	s2,a0
    if(xstatus != -1)  // did kernel kill child?
    1c38:	54fd                	li	s1,-1
    pid = fork();
    1c3a:	12e030ef          	jal	4d68 <fork>
    if(pid < 0){
    1c3e:	02054963          	bltz	a0,1c70 <MAXVAplus+0x54>
    if(pid == 0){
    1c42:	c129                	beqz	a0,1c84 <MAXVAplus+0x68>
    wait(&xstatus);
    1c44:	fd440513          	addi	a0,s0,-44
    1c48:	130030ef          	jal	4d78 <wait>
    if(xstatus != -1)  // did kernel kill child?
    1c4c:	fd442783          	lw	a5,-44(s0)
    1c50:	04979c63          	bne	a5,s1,1ca8 <MAXVAplus+0x8c>
  for( ; a != 0; a <<= 1){
    1c54:	fd843783          	ld	a5,-40(s0)
    1c58:	0786                	slli	a5,a5,0x1
    1c5a:	fcf43c23          	sd	a5,-40(s0)
    1c5e:	fd843783          	ld	a5,-40(s0)
    1c62:	ffe1                	bnez	a5,1c3a <MAXVAplus+0x1e>
    1c64:	64e2                	ld	s1,24(sp)
    1c66:	6942                	ld	s2,16(sp)
}
    1c68:	70a2                	ld	ra,40(sp)
    1c6a:	7402                	ld	s0,32(sp)
    1c6c:	6145                	addi	sp,sp,48
    1c6e:	8082                	ret
      printf("%s: fork failed\n", s);
    1c70:	85ca                	mv	a1,s2
    1c72:	00004517          	auipc	a0,0x4
    1c76:	fa650513          	addi	a0,a0,-90 # 5c18 <malloc+0x9c4>
    1c7a:	526030ef          	jal	51a0 <printf>
      exit(1);
    1c7e:	4505                	li	a0,1
    1c80:	0f0030ef          	jal	4d70 <exit>
      *(char*)a = 99;
    1c84:	fd843783          	ld	a5,-40(s0)
    1c88:	06300713          	li	a4,99
    1c8c:	00e78023          	sb	a4,0(a5)
      printf("%s: oops wrote %p\n", s, (void*)a);
    1c90:	fd843603          	ld	a2,-40(s0)
    1c94:	85ca                	mv	a1,s2
    1c96:	00004517          	auipc	a0,0x4
    1c9a:	27250513          	addi	a0,a0,626 # 5f08 <malloc+0xcb4>
    1c9e:	502030ef          	jal	51a0 <printf>
      exit(1);
    1ca2:	4505                	li	a0,1
    1ca4:	0cc030ef          	jal	4d70 <exit>
      exit(1);
    1ca8:	4505                	li	a0,1
    1caa:	0c6030ef          	jal	4d70 <exit>

0000000000001cae <stacktest>:
{
    1cae:	7179                	addi	sp,sp,-48
    1cb0:	f406                	sd	ra,40(sp)
    1cb2:	f022                	sd	s0,32(sp)
    1cb4:	ec26                	sd	s1,24(sp)
    1cb6:	1800                	addi	s0,sp,48
    1cb8:	84aa                	mv	s1,a0
  pid = fork();
    1cba:	0ae030ef          	jal	4d68 <fork>
  if(pid == 0) {
    1cbe:	cd11                	beqz	a0,1cda <stacktest+0x2c>
  } else if(pid < 0){
    1cc0:	02054c63          	bltz	a0,1cf8 <stacktest+0x4a>
  wait(&xstatus);
    1cc4:	fdc40513          	addi	a0,s0,-36
    1cc8:	0b0030ef          	jal	4d78 <wait>
  if(xstatus == -1)  // kernel killed child?
    1ccc:	fdc42503          	lw	a0,-36(s0)
    1cd0:	57fd                	li	a5,-1
    1cd2:	02f50d63          	beq	a0,a5,1d0c <stacktest+0x5e>
    exit(xstatus);
    1cd6:	09a030ef          	jal	4d70 <exit>

static inline uint64
r_sp()
{
  uint64 x;
  asm volatile("mv %0, sp" : "=r" (x) );
    1cda:	870a                	mv	a4,sp
    printf("%s: stacktest: read below stack %d\n", s, *sp);
    1cdc:	77fd                	lui	a5,0xfffff
    1cde:	97ba                	add	a5,a5,a4
    1ce0:	0007c603          	lbu	a2,0(a5) # fffffffffffff000 <base+0xfffffffffffef358>
    1ce4:	85a6                	mv	a1,s1
    1ce6:	00004517          	auipc	a0,0x4
    1cea:	23a50513          	addi	a0,a0,570 # 5f20 <malloc+0xccc>
    1cee:	4b2030ef          	jal	51a0 <printf>
    exit(1);
    1cf2:	4505                	li	a0,1
    1cf4:	07c030ef          	jal	4d70 <exit>
    printf("%s: fork failed\n", s);
    1cf8:	85a6                	mv	a1,s1
    1cfa:	00004517          	auipc	a0,0x4
    1cfe:	f1e50513          	addi	a0,a0,-226 # 5c18 <malloc+0x9c4>
    1d02:	49e030ef          	jal	51a0 <printf>
    exit(1);
    1d06:	4505                	li	a0,1
    1d08:	068030ef          	jal	4d70 <exit>
    exit(0);
    1d0c:	4501                	li	a0,0
    1d0e:	062030ef          	jal	4d70 <exit>

0000000000001d12 <nowrite>:
{
    1d12:	7159                	addi	sp,sp,-112
    1d14:	f486                	sd	ra,104(sp)
    1d16:	f0a2                	sd	s0,96(sp)
    1d18:	eca6                	sd	s1,88(sp)
    1d1a:	e8ca                	sd	s2,80(sp)
    1d1c:	e4ce                	sd	s3,72(sp)
    1d1e:	1880                	addi	s0,sp,112
    1d20:	89aa                	mv	s3,a0
  uint64 addrs[] = { 0, 0x80000000LL, 0x3fffffe000, 0x3ffffff000, 0x4000000000,
    1d22:	00006797          	auipc	a5,0x6
    1d26:	b9e78793          	addi	a5,a5,-1122 # 78c0 <malloc+0x266c>
    1d2a:	7788                	ld	a0,40(a5)
    1d2c:	7b8c                	ld	a1,48(a5)
    1d2e:	7f90                	ld	a2,56(a5)
    1d30:	63b4                	ld	a3,64(a5)
    1d32:	67b8                	ld	a4,72(a5)
    1d34:	6bbc                	ld	a5,80(a5)
    1d36:	f8a43c23          	sd	a0,-104(s0)
    1d3a:	fab43023          	sd	a1,-96(s0)
    1d3e:	fac43423          	sd	a2,-88(s0)
    1d42:	fad43823          	sd	a3,-80(s0)
    1d46:	fae43c23          	sd	a4,-72(s0)
    1d4a:	fcf43023          	sd	a5,-64(s0)
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
    1d4e:	4481                	li	s1,0
    1d50:	4919                	li	s2,6
    pid = fork();
    1d52:	016030ef          	jal	4d68 <fork>
    if(pid == 0) {
    1d56:	c105                	beqz	a0,1d76 <nowrite+0x64>
    } else if(pid < 0){
    1d58:	04054263          	bltz	a0,1d9c <nowrite+0x8a>
    wait(&xstatus);
    1d5c:	fcc40513          	addi	a0,s0,-52
    1d60:	018030ef          	jal	4d78 <wait>
    if(xstatus == 0){
    1d64:	fcc42783          	lw	a5,-52(s0)
    1d68:	c7a1                	beqz	a5,1db0 <nowrite+0x9e>
  for(int ai = 0; ai < sizeof(addrs)/sizeof(addrs[0]); ai++){
    1d6a:	2485                	addiw	s1,s1,1
    1d6c:	ff2493e3          	bne	s1,s2,1d52 <nowrite+0x40>
  exit(0);
    1d70:	4501                	li	a0,0
    1d72:	7ff020ef          	jal	4d70 <exit>
      volatile int *addr = (int *) addrs[ai];
    1d76:	048e                	slli	s1,s1,0x3
    1d78:	fd048793          	addi	a5,s1,-48
    1d7c:	008784b3          	add	s1,a5,s0
    1d80:	fc84b603          	ld	a2,-56(s1)
      *addr = 10;
    1d84:	47a9                	li	a5,10
    1d86:	c21c                	sw	a5,0(a2)
      printf("%s: write to %p did not fail!\n", s, addr);
    1d88:	85ce                	mv	a1,s3
    1d8a:	00004517          	auipc	a0,0x4
    1d8e:	1be50513          	addi	a0,a0,446 # 5f48 <malloc+0xcf4>
    1d92:	40e030ef          	jal	51a0 <printf>
      exit(0);
    1d96:	4501                	li	a0,0
    1d98:	7d9020ef          	jal	4d70 <exit>
      printf("%s: fork failed\n", s);
    1d9c:	85ce                	mv	a1,s3
    1d9e:	00004517          	auipc	a0,0x4
    1da2:	e7a50513          	addi	a0,a0,-390 # 5c18 <malloc+0x9c4>
    1da6:	3fa030ef          	jal	51a0 <printf>
      exit(1);
    1daa:	4505                	li	a0,1
    1dac:	7c5020ef          	jal	4d70 <exit>
      exit(1);
    1db0:	4505                	li	a0,1
    1db2:	7bf020ef          	jal	4d70 <exit>

0000000000001db6 <manywrites>:
{
    1db6:	711d                	addi	sp,sp,-96
    1db8:	ec86                	sd	ra,88(sp)
    1dba:	e8a2                	sd	s0,80(sp)
    1dbc:	e4a6                	sd	s1,72(sp)
    1dbe:	e0ca                	sd	s2,64(sp)
    1dc0:	fc4e                	sd	s3,56(sp)
    1dc2:	f456                	sd	s5,40(sp)
    1dc4:	1080                	addi	s0,sp,96
    1dc6:	8aaa                	mv	s5,a0
  for(int ci = 0; ci < nchildren; ci++){
    1dc8:	4981                	li	s3,0
    1dca:	4911                	li	s2,4
    int pid = fork();
    1dcc:	79d020ef          	jal	4d68 <fork>
    1dd0:	84aa                	mv	s1,a0
    if(pid < 0){
    1dd2:	02054963          	bltz	a0,1e04 <manywrites+0x4e>
    if(pid == 0){
    1dd6:	c139                	beqz	a0,1e1c <manywrites+0x66>
  for(int ci = 0; ci < nchildren; ci++){
    1dd8:	2985                	addiw	s3,s3,1
    1dda:	ff2999e3          	bne	s3,s2,1dcc <manywrites+0x16>
    1dde:	f852                	sd	s4,48(sp)
    1de0:	f05a                	sd	s6,32(sp)
    1de2:	ec5e                	sd	s7,24(sp)
    1de4:	4491                	li	s1,4
    int st = 0;
    1de6:	fa042423          	sw	zero,-88(s0)
    wait(&st);
    1dea:	fa840513          	addi	a0,s0,-88
    1dee:	78b020ef          	jal	4d78 <wait>
    if(st != 0)
    1df2:	fa842503          	lw	a0,-88(s0)
    1df6:	0c051863          	bnez	a0,1ec6 <manywrites+0x110>
  for(int ci = 0; ci < nchildren; ci++){
    1dfa:	34fd                	addiw	s1,s1,-1
    1dfc:	f4ed                	bnez	s1,1de6 <manywrites+0x30>
  exit(0);
    1dfe:	4501                	li	a0,0
    1e00:	771020ef          	jal	4d70 <exit>
    1e04:	f852                	sd	s4,48(sp)
    1e06:	f05a                	sd	s6,32(sp)
    1e08:	ec5e                	sd	s7,24(sp)
      printf("fork failed\n");
    1e0a:	00005517          	auipc	a0,0x5
    1e0e:	27e50513          	addi	a0,a0,638 # 7088 <malloc+0x1e34>
    1e12:	38e030ef          	jal	51a0 <printf>
      exit(1);
    1e16:	4505                	li	a0,1
    1e18:	759020ef          	jal	4d70 <exit>
    1e1c:	f852                	sd	s4,48(sp)
    1e1e:	f05a                	sd	s6,32(sp)
    1e20:	ec5e                	sd	s7,24(sp)
      name[0] = 'b';
    1e22:	06200793          	li	a5,98
    1e26:	faf40423          	sb	a5,-88(s0)
      name[1] = 'a' + ci;
    1e2a:	0619879b          	addiw	a5,s3,97
    1e2e:	faf404a3          	sb	a5,-87(s0)
      name[2] = '\0';
    1e32:	fa040523          	sb	zero,-86(s0)
      unlink(name);
    1e36:	fa840513          	addi	a0,s0,-88
    1e3a:	787020ef          	jal	4dc0 <unlink>
    1e3e:	4bf9                	li	s7,30
          int cc = write(fd, buf, sz);
    1e40:	0000bb17          	auipc	s6,0xb
    1e44:	e68b0b13          	addi	s6,s6,-408 # cca8 <buf>
        for(int i = 0; i < ci+1; i++){
    1e48:	8a26                	mv	s4,s1
    1e4a:	0209c863          	bltz	s3,1e7a <manywrites+0xc4>
          int fd = open(name, O_CREATE | O_RDWR);
    1e4e:	20200593          	li	a1,514
    1e52:	fa840513          	addi	a0,s0,-88
    1e56:	75b020ef          	jal	4db0 <open>
    1e5a:	892a                	mv	s2,a0
          if(fd < 0){
    1e5c:	02054d63          	bltz	a0,1e96 <manywrites+0xe0>
          int cc = write(fd, buf, sz);
    1e60:	660d                	lui	a2,0x3
    1e62:	85da                	mv	a1,s6
    1e64:	72d020ef          	jal	4d90 <write>
          if(cc != sz){
    1e68:	678d                	lui	a5,0x3
    1e6a:	04f51263          	bne	a0,a5,1eae <manywrites+0xf8>
          close(fd);
    1e6e:	854a                	mv	a0,s2
    1e70:	729020ef          	jal	4d98 <close>
        for(int i = 0; i < ci+1; i++){
    1e74:	2a05                	addiw	s4,s4,1
    1e76:	fd49dce3          	bge	s3,s4,1e4e <manywrites+0x98>
        unlink(name);
    1e7a:	fa840513          	addi	a0,s0,-88
    1e7e:	743020ef          	jal	4dc0 <unlink>
      for(int iters = 0; iters < howmany; iters++){
    1e82:	3bfd                	addiw	s7,s7,-1
    1e84:	fc0b92e3          	bnez	s7,1e48 <manywrites+0x92>
      unlink(name);
    1e88:	fa840513          	addi	a0,s0,-88
    1e8c:	735020ef          	jal	4dc0 <unlink>
      exit(0);
    1e90:	4501                	li	a0,0
    1e92:	6df020ef          	jal	4d70 <exit>
            printf("%s: cannot create %s\n", s, name);
    1e96:	fa840613          	addi	a2,s0,-88
    1e9a:	85d6                	mv	a1,s5
    1e9c:	00004517          	auipc	a0,0x4
    1ea0:	0cc50513          	addi	a0,a0,204 # 5f68 <malloc+0xd14>
    1ea4:	2fc030ef          	jal	51a0 <printf>
            exit(1);
    1ea8:	4505                	li	a0,1
    1eaa:	6c7020ef          	jal	4d70 <exit>
            printf("%s: write(%d) ret %d\n", s, sz, cc);
    1eae:	86aa                	mv	a3,a0
    1eb0:	660d                	lui	a2,0x3
    1eb2:	85d6                	mv	a1,s5
    1eb4:	00003517          	auipc	a0,0x3
    1eb8:	5a450513          	addi	a0,a0,1444 # 5458 <malloc+0x204>
    1ebc:	2e4030ef          	jal	51a0 <printf>
            exit(1);
    1ec0:	4505                	li	a0,1
    1ec2:	6af020ef          	jal	4d70 <exit>
      exit(st);
    1ec6:	6ab020ef          	jal	4d70 <exit>

0000000000001eca <copyinstr3>:
{
    1eca:	7179                	addi	sp,sp,-48
    1ecc:	f406                	sd	ra,40(sp)
    1ece:	f022                	sd	s0,32(sp)
    1ed0:	ec26                	sd	s1,24(sp)
    1ed2:	1800                	addi	s0,sp,48
  sbrk(8192);
    1ed4:	6509                	lui	a0,0x2
    1ed6:	667020ef          	jal	4d3c <sbrk>
  uint64 top = (uint64) sbrk(0);
    1eda:	4501                	li	a0,0
    1edc:	661020ef          	jal	4d3c <sbrk>
  if((top % PGSIZE) != 0){
    1ee0:	03451793          	slli	a5,a0,0x34
    1ee4:	e7bd                	bnez	a5,1f52 <copyinstr3+0x88>
  top = (uint64) sbrk(0);
    1ee6:	4501                	li	a0,0
    1ee8:	655020ef          	jal	4d3c <sbrk>
  if(top % PGSIZE){
    1eec:	03451793          	slli	a5,a0,0x34
    1ef0:	ebad                	bnez	a5,1f62 <copyinstr3+0x98>
  char *b = (char *) (top - 1);
    1ef2:	fff50493          	addi	s1,a0,-1 # 1fff <rwsbrk+0x31>
  *b = 'x';
    1ef6:	07800793          	li	a5,120
    1efa:	fef50fa3          	sb	a5,-1(a0)
  int ret = unlink(b);
    1efe:	8526                	mv	a0,s1
    1f00:	6c1020ef          	jal	4dc0 <unlink>
  if(ret != -1){
    1f04:	57fd                	li	a5,-1
    1f06:	06f51763          	bne	a0,a5,1f74 <copyinstr3+0xaa>
  int fd = open(b, O_CREATE | O_WRONLY);
    1f0a:	20100593          	li	a1,513
    1f0e:	8526                	mv	a0,s1
    1f10:	6a1020ef          	jal	4db0 <open>
  if(fd != -1){
    1f14:	57fd                	li	a5,-1
    1f16:	06f51a63          	bne	a0,a5,1f8a <copyinstr3+0xc0>
  ret = link(b, b);
    1f1a:	85a6                	mv	a1,s1
    1f1c:	8526                	mv	a0,s1
    1f1e:	6b3020ef          	jal	4dd0 <link>
  if(ret != -1){
    1f22:	57fd                	li	a5,-1
    1f24:	06f51e63          	bne	a0,a5,1fa0 <copyinstr3+0xd6>
  char *args[] = { "xx", 0 };
    1f28:	00005797          	auipc	a5,0x5
    1f2c:	c0878793          	addi	a5,a5,-1016 # 6b30 <malloc+0x18dc>
    1f30:	fcf43823          	sd	a5,-48(s0)
    1f34:	fc043c23          	sd	zero,-40(s0)
  ret = exec(b, args);
    1f38:	fd040593          	addi	a1,s0,-48
    1f3c:	8526                	mv	a0,s1
    1f3e:	66b020ef          	jal	4da8 <exec>
  if(ret != -1){
    1f42:	57fd                	li	a5,-1
    1f44:	06f51a63          	bne	a0,a5,1fb8 <copyinstr3+0xee>
}
    1f48:	70a2                	ld	ra,40(sp)
    1f4a:	7402                	ld	s0,32(sp)
    1f4c:	64e2                	ld	s1,24(sp)
    1f4e:	6145                	addi	sp,sp,48
    1f50:	8082                	ret
    sbrk(PGSIZE - (top % PGSIZE));
    1f52:	0347d513          	srli	a0,a5,0x34
    1f56:	6785                	lui	a5,0x1
    1f58:	40a7853b          	subw	a0,a5,a0
    1f5c:	5e1020ef          	jal	4d3c <sbrk>
    1f60:	b759                	j	1ee6 <copyinstr3+0x1c>
    printf("oops\n");
    1f62:	00004517          	auipc	a0,0x4
    1f66:	01e50513          	addi	a0,a0,30 # 5f80 <malloc+0xd2c>
    1f6a:	236030ef          	jal	51a0 <printf>
    exit(1);
    1f6e:	4505                	li	a0,1
    1f70:	601020ef          	jal	4d70 <exit>
    printf("unlink(%s) returned %d, not -1\n", b, ret);
    1f74:	862a                	mv	a2,a0
    1f76:	85a6                	mv	a1,s1
    1f78:	00004517          	auipc	a0,0x4
    1f7c:	bc050513          	addi	a0,a0,-1088 # 5b38 <malloc+0x8e4>
    1f80:	220030ef          	jal	51a0 <printf>
    exit(1);
    1f84:	4505                	li	a0,1
    1f86:	5eb020ef          	jal	4d70 <exit>
    printf("open(%s) returned %d, not -1\n", b, fd);
    1f8a:	862a                	mv	a2,a0
    1f8c:	85a6                	mv	a1,s1
    1f8e:	00004517          	auipc	a0,0x4
    1f92:	bca50513          	addi	a0,a0,-1078 # 5b58 <malloc+0x904>
    1f96:	20a030ef          	jal	51a0 <printf>
    exit(1);
    1f9a:	4505                	li	a0,1
    1f9c:	5d5020ef          	jal	4d70 <exit>
    printf("link(%s, %s) returned %d, not -1\n", b, b, ret);
    1fa0:	86aa                	mv	a3,a0
    1fa2:	8626                	mv	a2,s1
    1fa4:	85a6                	mv	a1,s1
    1fa6:	00004517          	auipc	a0,0x4
    1faa:	bd250513          	addi	a0,a0,-1070 # 5b78 <malloc+0x924>
    1fae:	1f2030ef          	jal	51a0 <printf>
    exit(1);
    1fb2:	4505                	li	a0,1
    1fb4:	5bd020ef          	jal	4d70 <exit>
    printf("exec(%s) returned %d, not -1\n", b, fd);
    1fb8:	567d                	li	a2,-1
    1fba:	85a6                	mv	a1,s1
    1fbc:	00004517          	auipc	a0,0x4
    1fc0:	be450513          	addi	a0,a0,-1052 # 5ba0 <malloc+0x94c>
    1fc4:	1dc030ef          	jal	51a0 <printf>
    exit(1);
    1fc8:	4505                	li	a0,1
    1fca:	5a7020ef          	jal	4d70 <exit>

0000000000001fce <rwsbrk>:
{
    1fce:	1101                	addi	sp,sp,-32
    1fd0:	ec06                	sd	ra,24(sp)
    1fd2:	e822                	sd	s0,16(sp)
    1fd4:	1000                	addi	s0,sp,32
  uint64 a = (uint64) sbrk(8192);
    1fd6:	6509                	lui	a0,0x2
    1fd8:	565020ef          	jal	4d3c <sbrk>
  if(a == (uint64) SBRK_ERROR) {
    1fdc:	57fd                	li	a5,-1
    1fde:	04f50a63          	beq	a0,a5,2032 <rwsbrk+0x64>
    1fe2:	e426                	sd	s1,8(sp)
    1fe4:	84aa                	mv	s1,a0
  if (sbrk(-8192) == SBRK_ERROR) {
    1fe6:	7579                	lui	a0,0xffffe
    1fe8:	555020ef          	jal	4d3c <sbrk>
    1fec:	57fd                	li	a5,-1
    1fee:	04f50d63          	beq	a0,a5,2048 <rwsbrk+0x7a>
    1ff2:	e04a                	sd	s2,0(sp)
  fd = open("rwsbrk", O_CREATE|O_WRONLY);
    1ff4:	20100593          	li	a1,513
    1ff8:	00004517          	auipc	a0,0x4
    1ffc:	fc850513          	addi	a0,a0,-56 # 5fc0 <malloc+0xd6c>
    2000:	5b1020ef          	jal	4db0 <open>
    2004:	892a                	mv	s2,a0
  if(fd < 0){
    2006:	04054b63          	bltz	a0,205c <rwsbrk+0x8e>
  n = write(fd, (void*)(a+PGSIZE), 1024);
    200a:	6785                	lui	a5,0x1
    200c:	94be                	add	s1,s1,a5
    200e:	40000613          	li	a2,1024
    2012:	85a6                	mv	a1,s1
    2014:	57d020ef          	jal	4d90 <write>
    2018:	862a                	mv	a2,a0
  if(n >= 0){
    201a:	04054a63          	bltz	a0,206e <rwsbrk+0xa0>
    printf("write(fd, %p, 1024) returned %d, not -1\n", (void*)a+PGSIZE, n);
    201e:	85a6                	mv	a1,s1
    2020:	00004517          	auipc	a0,0x4
    2024:	fc050513          	addi	a0,a0,-64 # 5fe0 <malloc+0xd8c>
    2028:	178030ef          	jal	51a0 <printf>
    exit(1);
    202c:	4505                	li	a0,1
    202e:	543020ef          	jal	4d70 <exit>
    2032:	e426                	sd	s1,8(sp)
    2034:	e04a                	sd	s2,0(sp)
    printf("sbrk(rwsbrk) failed\n");
    2036:	00004517          	auipc	a0,0x4
    203a:	f5250513          	addi	a0,a0,-174 # 5f88 <malloc+0xd34>
    203e:	162030ef          	jal	51a0 <printf>
    exit(1);
    2042:	4505                	li	a0,1
    2044:	52d020ef          	jal	4d70 <exit>
    2048:	e04a                	sd	s2,0(sp)
    printf("sbrk(rwsbrk) shrink failed\n");
    204a:	00004517          	auipc	a0,0x4
    204e:	f5650513          	addi	a0,a0,-170 # 5fa0 <malloc+0xd4c>
    2052:	14e030ef          	jal	51a0 <printf>
    exit(1);
    2056:	4505                	li	a0,1
    2058:	519020ef          	jal	4d70 <exit>
    printf("open(rwsbrk) failed\n");
    205c:	00004517          	auipc	a0,0x4
    2060:	f6c50513          	addi	a0,a0,-148 # 5fc8 <malloc+0xd74>
    2064:	13c030ef          	jal	51a0 <printf>
    exit(1);
    2068:	4505                	li	a0,1
    206a:	507020ef          	jal	4d70 <exit>
  close(fd);
    206e:	854a                	mv	a0,s2
    2070:	529020ef          	jal	4d98 <close>
  unlink("rwsbrk");
    2074:	00004517          	auipc	a0,0x4
    2078:	f4c50513          	addi	a0,a0,-180 # 5fc0 <malloc+0xd6c>
    207c:	545020ef          	jal	4dc0 <unlink>
  fd = open("README", O_RDONLY);
    2080:	4581                	li	a1,0
    2082:	00003517          	auipc	a0,0x3
    2086:	4de50513          	addi	a0,a0,1246 # 5560 <malloc+0x30c>
    208a:	527020ef          	jal	4db0 <open>
    208e:	892a                	mv	s2,a0
  if(fd < 0){
    2090:	02054363          	bltz	a0,20b6 <rwsbrk+0xe8>
  n = read(fd, (void*)(a+PGSIZE), 10);
    2094:	4629                	li	a2,10
    2096:	85a6                	mv	a1,s1
    2098:	4f1020ef          	jal	4d88 <read>
    209c:	862a                	mv	a2,a0
  if(n >= 0){
    209e:	02054563          	bltz	a0,20c8 <rwsbrk+0xfa>
    printf("read(fd, %p, 10) returned %d, not -1\n", (void*)a+PGSIZE, n);
    20a2:	85a6                	mv	a1,s1
    20a4:	00004517          	auipc	a0,0x4
    20a8:	f6c50513          	addi	a0,a0,-148 # 6010 <malloc+0xdbc>
    20ac:	0f4030ef          	jal	51a0 <printf>
    exit(1);
    20b0:	4505                	li	a0,1
    20b2:	4bf020ef          	jal	4d70 <exit>
    printf("open(README) failed\n");
    20b6:	00003517          	auipc	a0,0x3
    20ba:	4b250513          	addi	a0,a0,1202 # 5568 <malloc+0x314>
    20be:	0e2030ef          	jal	51a0 <printf>
    exit(1);
    20c2:	4505                	li	a0,1
    20c4:	4ad020ef          	jal	4d70 <exit>
  close(fd);
    20c8:	854a                	mv	a0,s2
    20ca:	4cf020ef          	jal	4d98 <close>
  exit(0);
    20ce:	4501                	li	a0,0
    20d0:	4a1020ef          	jal	4d70 <exit>

00000000000020d4 <sbrkbasic>:
{
    20d4:	7139                	addi	sp,sp,-64
    20d6:	fc06                	sd	ra,56(sp)
    20d8:	f822                	sd	s0,48(sp)
    20da:	ec4e                	sd	s3,24(sp)
    20dc:	0080                	addi	s0,sp,64
    20de:	89aa                	mv	s3,a0
  pid = fork();
    20e0:	489020ef          	jal	4d68 <fork>
  if(pid < 0){
    20e4:	02054b63          	bltz	a0,211a <sbrkbasic+0x46>
  if(pid == 0){
    20e8:	e939                	bnez	a0,213e <sbrkbasic+0x6a>
    a = sbrk(TOOMUCH);
    20ea:	40000537          	lui	a0,0x40000
    20ee:	44f020ef          	jal	4d3c <sbrk>
    if(a == (char*)SBRK_ERROR){
    20f2:	57fd                	li	a5,-1
    20f4:	02f50f63          	beq	a0,a5,2132 <sbrkbasic+0x5e>
    20f8:	f426                	sd	s1,40(sp)
    20fa:	f04a                	sd	s2,32(sp)
    20fc:	e852                	sd	s4,16(sp)
    for(b = a; b < a+TOOMUCH; b += PGSIZE){
    20fe:	400007b7          	lui	a5,0x40000
    2102:	97aa                	add	a5,a5,a0
      *b = 99;
    2104:	06300693          	li	a3,99
    for(b = a; b < a+TOOMUCH; b += PGSIZE){
    2108:	6705                	lui	a4,0x1
      *b = 99;
    210a:	00d50023          	sb	a3,0(a0) # 40000000 <base+0x3fff0358>
    for(b = a; b < a+TOOMUCH; b += PGSIZE){
    210e:	953a                	add	a0,a0,a4
    2110:	fef51de3          	bne	a0,a5,210a <sbrkbasic+0x36>
    exit(1);
    2114:	4505                	li	a0,1
    2116:	45b020ef          	jal	4d70 <exit>
    211a:	f426                	sd	s1,40(sp)
    211c:	f04a                	sd	s2,32(sp)
    211e:	e852                	sd	s4,16(sp)
    printf("fork failed in sbrkbasic\n");
    2120:	00004517          	auipc	a0,0x4
    2124:	f1850513          	addi	a0,a0,-232 # 6038 <malloc+0xde4>
    2128:	078030ef          	jal	51a0 <printf>
    exit(1);
    212c:	4505                	li	a0,1
    212e:	443020ef          	jal	4d70 <exit>
    2132:	f426                	sd	s1,40(sp)
    2134:	f04a                	sd	s2,32(sp)
    2136:	e852                	sd	s4,16(sp)
      exit(0);
    2138:	4501                	li	a0,0
    213a:	437020ef          	jal	4d70 <exit>
  wait(&xstatus);
    213e:	fcc40513          	addi	a0,s0,-52
    2142:	437020ef          	jal	4d78 <wait>
  if(xstatus == 1){
    2146:	fcc42703          	lw	a4,-52(s0)
    214a:	4785                	li	a5,1
    214c:	00f70e63          	beq	a4,a5,2168 <sbrkbasic+0x94>
    2150:	f426                	sd	s1,40(sp)
    2152:	f04a                	sd	s2,32(sp)
    2154:	e852                	sd	s4,16(sp)
  a = sbrk(0);
    2156:	4501                	li	a0,0
    2158:	3e5020ef          	jal	4d3c <sbrk>
    215c:	84aa                	mv	s1,a0
  for(i = 0; i < 5000; i++){
    215e:	4901                	li	s2,0
    2160:	6a05                	lui	s4,0x1
    2162:	388a0a13          	addi	s4,s4,904 # 1388 <exectest+0x4a>
    2166:	a839                	j	2184 <sbrkbasic+0xb0>
    2168:	f426                	sd	s1,40(sp)
    216a:	f04a                	sd	s2,32(sp)
    216c:	e852                	sd	s4,16(sp)
    printf("%s: too much memory allocated!\n", s);
    216e:	85ce                	mv	a1,s3
    2170:	00004517          	auipc	a0,0x4
    2174:	ee850513          	addi	a0,a0,-280 # 6058 <malloc+0xe04>
    2178:	028030ef          	jal	51a0 <printf>
    exit(1);
    217c:	4505                	li	a0,1
    217e:	3f3020ef          	jal	4d70 <exit>
    2182:	84be                	mv	s1,a5
    b = sbrk(1);
    2184:	4505                	li	a0,1
    2186:	3b7020ef          	jal	4d3c <sbrk>
    if(b != a){
    218a:	04951263          	bne	a0,s1,21ce <sbrkbasic+0xfa>
    *b = 1;
    218e:	4785                	li	a5,1
    2190:	00f48023          	sb	a5,0(s1)
    a = b + 1;
    2194:	00148793          	addi	a5,s1,1
  for(i = 0; i < 5000; i++){
    2198:	2905                	addiw	s2,s2,1
    219a:	ff4914e3          	bne	s2,s4,2182 <sbrkbasic+0xae>
  pid = fork();
    219e:	3cb020ef          	jal	4d68 <fork>
    21a2:	892a                	mv	s2,a0
  if(pid < 0){
    21a4:	04054263          	bltz	a0,21e8 <sbrkbasic+0x114>
  c = sbrk(1);
    21a8:	4505                	li	a0,1
    21aa:	393020ef          	jal	4d3c <sbrk>
  c = sbrk(1);
    21ae:	4505                	li	a0,1
    21b0:	38d020ef          	jal	4d3c <sbrk>
  if(c != a + 1){
    21b4:	0489                	addi	s1,s1,2
    21b6:	04a48363          	beq	s1,a0,21fc <sbrkbasic+0x128>
    printf("%s: sbrk test failed post-fork\n", s);
    21ba:	85ce                	mv	a1,s3
    21bc:	00004517          	auipc	a0,0x4
    21c0:	efc50513          	addi	a0,a0,-260 # 60b8 <malloc+0xe64>
    21c4:	7dd020ef          	jal	51a0 <printf>
    exit(1);
    21c8:	4505                	li	a0,1
    21ca:	3a7020ef          	jal	4d70 <exit>
      printf("%s: sbrk test failed %d %p %p\n", s, i, a, b);
    21ce:	872a                	mv	a4,a0
    21d0:	86a6                	mv	a3,s1
    21d2:	864a                	mv	a2,s2
    21d4:	85ce                	mv	a1,s3
    21d6:	00004517          	auipc	a0,0x4
    21da:	ea250513          	addi	a0,a0,-350 # 6078 <malloc+0xe24>
    21de:	7c3020ef          	jal	51a0 <printf>
      exit(1);
    21e2:	4505                	li	a0,1
    21e4:	38d020ef          	jal	4d70 <exit>
    printf("%s: sbrk test fork failed\n", s);
    21e8:	85ce                	mv	a1,s3
    21ea:	00004517          	auipc	a0,0x4
    21ee:	eae50513          	addi	a0,a0,-338 # 6098 <malloc+0xe44>
    21f2:	7af020ef          	jal	51a0 <printf>
    exit(1);
    21f6:	4505                	li	a0,1
    21f8:	379020ef          	jal	4d70 <exit>
  if(pid == 0)
    21fc:	00091563          	bnez	s2,2206 <sbrkbasic+0x132>
    exit(0);
    2200:	4501                	li	a0,0
    2202:	36f020ef          	jal	4d70 <exit>
  wait(&xstatus);
    2206:	fcc40513          	addi	a0,s0,-52
    220a:	36f020ef          	jal	4d78 <wait>
  exit(xstatus);
    220e:	fcc42503          	lw	a0,-52(s0)
    2212:	35f020ef          	jal	4d70 <exit>

0000000000002216 <sbrkarg>:
{
    2216:	7179                	addi	sp,sp,-48
    2218:	f406                	sd	ra,40(sp)
    221a:	f022                	sd	s0,32(sp)
    221c:	ec26                	sd	s1,24(sp)
    221e:	e84a                	sd	s2,16(sp)
    2220:	e44e                	sd	s3,8(sp)
    2222:	1800                	addi	s0,sp,48
    2224:	89aa                	mv	s3,a0
  a = sbrk(PGSIZE);
    2226:	6505                	lui	a0,0x1
    2228:	315020ef          	jal	4d3c <sbrk>
    222c:	892a                	mv	s2,a0
  fd = open("sbrk", O_CREATE|O_WRONLY);
    222e:	20100593          	li	a1,513
    2232:	00004517          	auipc	a0,0x4
    2236:	ea650513          	addi	a0,a0,-346 # 60d8 <malloc+0xe84>
    223a:	377020ef          	jal	4db0 <open>
    223e:	84aa                	mv	s1,a0
  unlink("sbrk");
    2240:	00004517          	auipc	a0,0x4
    2244:	e9850513          	addi	a0,a0,-360 # 60d8 <malloc+0xe84>
    2248:	379020ef          	jal	4dc0 <unlink>
  if(fd < 0)  {
    224c:	0204c963          	bltz	s1,227e <sbrkarg+0x68>
  if ((n = write(fd, a, PGSIZE)) < 0) {
    2250:	6605                	lui	a2,0x1
    2252:	85ca                	mv	a1,s2
    2254:	8526                	mv	a0,s1
    2256:	33b020ef          	jal	4d90 <write>
    225a:	02054c63          	bltz	a0,2292 <sbrkarg+0x7c>
  close(fd);
    225e:	8526                	mv	a0,s1
    2260:	339020ef          	jal	4d98 <close>
  a = sbrk(PGSIZE);
    2264:	6505                	lui	a0,0x1
    2266:	2d7020ef          	jal	4d3c <sbrk>
  if(pipe((int *) a) != 0){
    226a:	317020ef          	jal	4d80 <pipe>
    226e:	ed05                	bnez	a0,22a6 <sbrkarg+0x90>
}
    2270:	70a2                	ld	ra,40(sp)
    2272:	7402                	ld	s0,32(sp)
    2274:	64e2                	ld	s1,24(sp)
    2276:	6942                	ld	s2,16(sp)
    2278:	69a2                	ld	s3,8(sp)
    227a:	6145                	addi	sp,sp,48
    227c:	8082                	ret
    printf("%s: open sbrk failed\n", s);
    227e:	85ce                	mv	a1,s3
    2280:	00004517          	auipc	a0,0x4
    2284:	e6050513          	addi	a0,a0,-416 # 60e0 <malloc+0xe8c>
    2288:	719020ef          	jal	51a0 <printf>
    exit(1);
    228c:	4505                	li	a0,1
    228e:	2e3020ef          	jal	4d70 <exit>
    printf("%s: write sbrk failed\n", s);
    2292:	85ce                	mv	a1,s3
    2294:	00004517          	auipc	a0,0x4
    2298:	e6450513          	addi	a0,a0,-412 # 60f8 <malloc+0xea4>
    229c:	705020ef          	jal	51a0 <printf>
    exit(1);
    22a0:	4505                	li	a0,1
    22a2:	2cf020ef          	jal	4d70 <exit>
    printf("%s: pipe() failed\n", s);
    22a6:	85ce                	mv	a1,s3
    22a8:	00004517          	auipc	a0,0x4
    22ac:	a7850513          	addi	a0,a0,-1416 # 5d20 <malloc+0xacc>
    22b0:	6f1020ef          	jal	51a0 <printf>
    exit(1);
    22b4:	4505                	li	a0,1
    22b6:	2bb020ef          	jal	4d70 <exit>

00000000000022ba <argptest>:
{
    22ba:	1101                	addi	sp,sp,-32
    22bc:	ec06                	sd	ra,24(sp)
    22be:	e822                	sd	s0,16(sp)
    22c0:	e426                	sd	s1,8(sp)
    22c2:	e04a                	sd	s2,0(sp)
    22c4:	1000                	addi	s0,sp,32
    22c6:	892a                	mv	s2,a0
  fd = open("init", O_RDONLY);
    22c8:	4581                	li	a1,0
    22ca:	00004517          	auipc	a0,0x4
    22ce:	e4650513          	addi	a0,a0,-442 # 6110 <malloc+0xebc>
    22d2:	2df020ef          	jal	4db0 <open>
  if (fd < 0) {
    22d6:	02054563          	bltz	a0,2300 <argptest+0x46>
    22da:	84aa                	mv	s1,a0
  read(fd, sbrk(0) - 1, -1);
    22dc:	4501                	li	a0,0
    22de:	25f020ef          	jal	4d3c <sbrk>
    22e2:	567d                	li	a2,-1
    22e4:	fff50593          	addi	a1,a0,-1
    22e8:	8526                	mv	a0,s1
    22ea:	29f020ef          	jal	4d88 <read>
  close(fd);
    22ee:	8526                	mv	a0,s1
    22f0:	2a9020ef          	jal	4d98 <close>
}
    22f4:	60e2                	ld	ra,24(sp)
    22f6:	6442                	ld	s0,16(sp)
    22f8:	64a2                	ld	s1,8(sp)
    22fa:	6902                	ld	s2,0(sp)
    22fc:	6105                	addi	sp,sp,32
    22fe:	8082                	ret
    printf("%s: open failed\n", s);
    2300:	85ca                	mv	a1,s2
    2302:	00004517          	auipc	a0,0x4
    2306:	92e50513          	addi	a0,a0,-1746 # 5c30 <malloc+0x9dc>
    230a:	697020ef          	jal	51a0 <printf>
    exit(1);
    230e:	4505                	li	a0,1
    2310:	261020ef          	jal	4d70 <exit>

0000000000002314 <sbrkbugs>:
{
    2314:	1141                	addi	sp,sp,-16
    2316:	e406                	sd	ra,8(sp)
    2318:	e022                	sd	s0,0(sp)
    231a:	0800                	addi	s0,sp,16
  int pid = fork();
    231c:	24d020ef          	jal	4d68 <fork>
  if(pid < 0){
    2320:	00054c63          	bltz	a0,2338 <sbrkbugs+0x24>
  if(pid == 0){
    2324:	e11d                	bnez	a0,234a <sbrkbugs+0x36>
    int sz = (uint64) sbrk(0);
    2326:	217020ef          	jal	4d3c <sbrk>
    sbrk(-sz);
    232a:	40a0053b          	negw	a0,a0
    232e:	20f020ef          	jal	4d3c <sbrk>
    exit(0);
    2332:	4501                	li	a0,0
    2334:	23d020ef          	jal	4d70 <exit>
    printf("fork failed\n");
    2338:	00005517          	auipc	a0,0x5
    233c:	d5050513          	addi	a0,a0,-688 # 7088 <malloc+0x1e34>
    2340:	661020ef          	jal	51a0 <printf>
    exit(1);
    2344:	4505                	li	a0,1
    2346:	22b020ef          	jal	4d70 <exit>
  wait(0);
    234a:	4501                	li	a0,0
    234c:	22d020ef          	jal	4d78 <wait>
  pid = fork();
    2350:	219020ef          	jal	4d68 <fork>
  if(pid < 0){
    2354:	00054f63          	bltz	a0,2372 <sbrkbugs+0x5e>
  if(pid == 0){
    2358:	e515                	bnez	a0,2384 <sbrkbugs+0x70>
    int sz = (uint64) sbrk(0);
    235a:	1e3020ef          	jal	4d3c <sbrk>
    sbrk(-(sz - 3500));
    235e:	6785                	lui	a5,0x1
    2360:	dac7879b          	addiw	a5,a5,-596 # dac <linktest+0x138>
    2364:	40a7853b          	subw	a0,a5,a0
    2368:	1d5020ef          	jal	4d3c <sbrk>
    exit(0);
    236c:	4501                	li	a0,0
    236e:	203020ef          	jal	4d70 <exit>
    printf("fork failed\n");
    2372:	00005517          	auipc	a0,0x5
    2376:	d1650513          	addi	a0,a0,-746 # 7088 <malloc+0x1e34>
    237a:	627020ef          	jal	51a0 <printf>
    exit(1);
    237e:	4505                	li	a0,1
    2380:	1f1020ef          	jal	4d70 <exit>
  wait(0);
    2384:	4501                	li	a0,0
    2386:	1f3020ef          	jal	4d78 <wait>
  pid = fork();
    238a:	1df020ef          	jal	4d68 <fork>
  if(pid < 0){
    238e:	02054263          	bltz	a0,23b2 <sbrkbugs+0x9e>
  if(pid == 0){
    2392:	e90d                	bnez	a0,23c4 <sbrkbugs+0xb0>
    sbrk((10*PGSIZE + 2048) - (uint64)sbrk(0));
    2394:	1a9020ef          	jal	4d3c <sbrk>
    2398:	67ad                	lui	a5,0xb
    239a:	8007879b          	addiw	a5,a5,-2048 # a800 <uninit+0x268>
    239e:	40a7853b          	subw	a0,a5,a0
    23a2:	19b020ef          	jal	4d3c <sbrk>
    sbrk(-10);
    23a6:	5559                	li	a0,-10
    23a8:	195020ef          	jal	4d3c <sbrk>
    exit(0);
    23ac:	4501                	li	a0,0
    23ae:	1c3020ef          	jal	4d70 <exit>
    printf("fork failed\n");
    23b2:	00005517          	auipc	a0,0x5
    23b6:	cd650513          	addi	a0,a0,-810 # 7088 <malloc+0x1e34>
    23ba:	5e7020ef          	jal	51a0 <printf>
    exit(1);
    23be:	4505                	li	a0,1
    23c0:	1b1020ef          	jal	4d70 <exit>
  wait(0);
    23c4:	4501                	li	a0,0
    23c6:	1b3020ef          	jal	4d78 <wait>
  exit(0);
    23ca:	4501                	li	a0,0
    23cc:	1a5020ef          	jal	4d70 <exit>

00000000000023d0 <sbrklast>:
{
    23d0:	7179                	addi	sp,sp,-48
    23d2:	f406                	sd	ra,40(sp)
    23d4:	f022                	sd	s0,32(sp)
    23d6:	ec26                	sd	s1,24(sp)
    23d8:	e84a                	sd	s2,16(sp)
    23da:	e44e                	sd	s3,8(sp)
    23dc:	e052                	sd	s4,0(sp)
    23de:	1800                	addi	s0,sp,48
  uint64 top = (uint64) sbrk(0);
    23e0:	4501                	li	a0,0
    23e2:	15b020ef          	jal	4d3c <sbrk>
  if((top % PGSIZE) != 0)
    23e6:	03451793          	slli	a5,a0,0x34
    23ea:	ebad                	bnez	a5,245c <sbrklast+0x8c>
  sbrk(PGSIZE);
    23ec:	6505                	lui	a0,0x1
    23ee:	14f020ef          	jal	4d3c <sbrk>
  sbrk(10);
    23f2:	4529                	li	a0,10
    23f4:	149020ef          	jal	4d3c <sbrk>
  sbrk(-20);
    23f8:	5531                	li	a0,-20
    23fa:	143020ef          	jal	4d3c <sbrk>
  top = (uint64) sbrk(0);
    23fe:	4501                	li	a0,0
    2400:	13d020ef          	jal	4d3c <sbrk>
    2404:	84aa                	mv	s1,a0
  char *p = (char *) (top - 64);
    2406:	fc050913          	addi	s2,a0,-64 # fc0 <bigdir+0x122>
  p[0] = 'x';
    240a:	07800a13          	li	s4,120
    240e:	fd450023          	sb	s4,-64(a0)
  p[1] = '\0';
    2412:	fc0500a3          	sb	zero,-63(a0)
  int fd = open(p, O_RDWR|O_CREATE);
    2416:	20200593          	li	a1,514
    241a:	854a                	mv	a0,s2
    241c:	195020ef          	jal	4db0 <open>
    2420:	89aa                	mv	s3,a0
  write(fd, p, 1);
    2422:	4605                	li	a2,1
    2424:	85ca                	mv	a1,s2
    2426:	16b020ef          	jal	4d90 <write>
  close(fd);
    242a:	854e                	mv	a0,s3
    242c:	16d020ef          	jal	4d98 <close>
  fd = open(p, O_RDWR);
    2430:	4589                	li	a1,2
    2432:	854a                	mv	a0,s2
    2434:	17d020ef          	jal	4db0 <open>
  p[0] = '\0';
    2438:	fc048023          	sb	zero,-64(s1)
  read(fd, p, 1);
    243c:	4605                	li	a2,1
    243e:	85ca                	mv	a1,s2
    2440:	149020ef          	jal	4d88 <read>
  if(p[0] != 'x')
    2444:	fc04c783          	lbu	a5,-64(s1)
    2448:	03479263          	bne	a5,s4,246c <sbrklast+0x9c>
}
    244c:	70a2                	ld	ra,40(sp)
    244e:	7402                	ld	s0,32(sp)
    2450:	64e2                	ld	s1,24(sp)
    2452:	6942                	ld	s2,16(sp)
    2454:	69a2                	ld	s3,8(sp)
    2456:	6a02                	ld	s4,0(sp)
    2458:	6145                	addi	sp,sp,48
    245a:	8082                	ret
    sbrk(PGSIZE - (top % PGSIZE));
    245c:	0347d513          	srli	a0,a5,0x34
    2460:	6785                	lui	a5,0x1
    2462:	40a7853b          	subw	a0,a5,a0
    2466:	0d7020ef          	jal	4d3c <sbrk>
    246a:	b749                	j	23ec <sbrklast+0x1c>
    exit(1);
    246c:	4505                	li	a0,1
    246e:	103020ef          	jal	4d70 <exit>

0000000000002472 <sbrk8000>:
{
    2472:	1141                	addi	sp,sp,-16
    2474:	e406                	sd	ra,8(sp)
    2476:	e022                	sd	s0,0(sp)
    2478:	0800                	addi	s0,sp,16
  sbrk(0x80000004);
    247a:	80000537          	lui	a0,0x80000
    247e:	0511                	addi	a0,a0,4 # ffffffff80000004 <base+0xffffffff7fff035c>
    2480:	0bd020ef          	jal	4d3c <sbrk>
  volatile char *top = sbrk(0);
    2484:	4501                	li	a0,0
    2486:	0b7020ef          	jal	4d3c <sbrk>
  *(top-1) = *(top-1) + 1;
    248a:	fff54783          	lbu	a5,-1(a0)
    248e:	2785                	addiw	a5,a5,1 # 1001 <badarg+0x1>
    2490:	0ff7f793          	zext.b	a5,a5
    2494:	fef50fa3          	sb	a5,-1(a0)
}
    2498:	60a2                	ld	ra,8(sp)
    249a:	6402                	ld	s0,0(sp)
    249c:	0141                	addi	sp,sp,16
    249e:	8082                	ret

00000000000024a0 <execout>:
{
    24a0:	715d                	addi	sp,sp,-80
    24a2:	e486                	sd	ra,72(sp)
    24a4:	e0a2                	sd	s0,64(sp)
    24a6:	fc26                	sd	s1,56(sp)
    24a8:	f84a                	sd	s2,48(sp)
    24aa:	f44e                	sd	s3,40(sp)
    24ac:	f052                	sd	s4,32(sp)
    24ae:	0880                	addi	s0,sp,80
  for(int avail = 0; avail < 15; avail++){
    24b0:	4901                	li	s2,0
    24b2:	49bd                	li	s3,15
    int pid = fork();
    24b4:	0b5020ef          	jal	4d68 <fork>
    24b8:	84aa                	mv	s1,a0
    if(pid < 0){
    24ba:	00054c63          	bltz	a0,24d2 <execout+0x32>
    } else if(pid == 0){
    24be:	c11d                	beqz	a0,24e4 <execout+0x44>
      wait((int*)0);
    24c0:	4501                	li	a0,0
    24c2:	0b7020ef          	jal	4d78 <wait>
  for(int avail = 0; avail < 15; avail++){
    24c6:	2905                	addiw	s2,s2,1
    24c8:	ff3916e3          	bne	s2,s3,24b4 <execout+0x14>
  exit(0);
    24cc:	4501                	li	a0,0
    24ce:	0a3020ef          	jal	4d70 <exit>
      printf("fork failed\n");
    24d2:	00005517          	auipc	a0,0x5
    24d6:	bb650513          	addi	a0,a0,-1098 # 7088 <malloc+0x1e34>
    24da:	4c7020ef          	jal	51a0 <printf>
      exit(1);
    24de:	4505                	li	a0,1
    24e0:	091020ef          	jal	4d70 <exit>
        if(a == SBRK_ERROR)
    24e4:	59fd                	li	s3,-1
        *(a + PGSIZE - 1) = 1;
    24e6:	4a05                	li	s4,1
        char *a = sbrk(PGSIZE);
    24e8:	6505                	lui	a0,0x1
    24ea:	053020ef          	jal	4d3c <sbrk>
        if(a == SBRK_ERROR)
    24ee:	01350763          	beq	a0,s3,24fc <execout+0x5c>
        *(a + PGSIZE - 1) = 1;
    24f2:	6785                	lui	a5,0x1
    24f4:	953e                	add	a0,a0,a5
    24f6:	ff450fa3          	sb	s4,-1(a0) # fff <pgbug+0x2b>
      while(1){
    24fa:	b7fd                	j	24e8 <execout+0x48>
      for(int i = 0; i < avail; i++)
    24fc:	01205863          	blez	s2,250c <execout+0x6c>
        sbrk(-PGSIZE);
    2500:	757d                	lui	a0,0xfffff
    2502:	03b020ef          	jal	4d3c <sbrk>
      for(int i = 0; i < avail; i++)
    2506:	2485                	addiw	s1,s1,1
    2508:	ff249ce3          	bne	s1,s2,2500 <execout+0x60>
      close(1);
    250c:	4505                	li	a0,1
    250e:	08b020ef          	jal	4d98 <close>
      char *args[] = { "echo", "x", 0 };
    2512:	00003517          	auipc	a0,0x3
    2516:	e7650513          	addi	a0,a0,-394 # 5388 <malloc+0x134>
    251a:	faa43c23          	sd	a0,-72(s0)
    251e:	00003797          	auipc	a5,0x3
    2522:	eda78793          	addi	a5,a5,-294 # 53f8 <malloc+0x1a4>
    2526:	fcf43023          	sd	a5,-64(s0)
    252a:	fc043423          	sd	zero,-56(s0)
      exec("echo", args);
    252e:	fb840593          	addi	a1,s0,-72
    2532:	077020ef          	jal	4da8 <exec>
      exit(0);
    2536:	4501                	li	a0,0
    2538:	039020ef          	jal	4d70 <exit>

000000000000253c <fourteen>:
{
    253c:	1101                	addi	sp,sp,-32
    253e:	ec06                	sd	ra,24(sp)
    2540:	e822                	sd	s0,16(sp)
    2542:	e426                	sd	s1,8(sp)
    2544:	1000                	addi	s0,sp,32
    2546:	84aa                	mv	s1,a0
  if(mkdir("12345678901234") != 0){
    2548:	00004517          	auipc	a0,0x4
    254c:	da050513          	addi	a0,a0,-608 # 62e8 <malloc+0x1094>
    2550:	089020ef          	jal	4dd8 <mkdir>
    2554:	e555                	bnez	a0,2600 <fourteen+0xc4>
  if(mkdir("12345678901234/123456789012345") != 0){
    2556:	00004517          	auipc	a0,0x4
    255a:	bea50513          	addi	a0,a0,-1046 # 6140 <malloc+0xeec>
    255e:	07b020ef          	jal	4dd8 <mkdir>
    2562:	e94d                	bnez	a0,2614 <fourteen+0xd8>
  fd = open("123456789012345/123456789012345/123456789012345", O_CREATE);
    2564:	20000593          	li	a1,512
    2568:	00004517          	auipc	a0,0x4
    256c:	c3050513          	addi	a0,a0,-976 # 6198 <malloc+0xf44>
    2570:	041020ef          	jal	4db0 <open>
  if(fd < 0){
    2574:	0a054a63          	bltz	a0,2628 <fourteen+0xec>
  close(fd);
    2578:	021020ef          	jal	4d98 <close>
  fd = open("12345678901234/12345678901234/12345678901234", 0);
    257c:	4581                	li	a1,0
    257e:	00004517          	auipc	a0,0x4
    2582:	c9250513          	addi	a0,a0,-878 # 6210 <malloc+0xfbc>
    2586:	02b020ef          	jal	4db0 <open>
  if(fd < 0){
    258a:	0a054963          	bltz	a0,263c <fourteen+0x100>
  close(fd);
    258e:	00b020ef          	jal	4d98 <close>
  if(mkdir("12345678901234/12345678901234") == 0){
    2592:	00004517          	auipc	a0,0x4
    2596:	cee50513          	addi	a0,a0,-786 # 6280 <malloc+0x102c>
    259a:	03f020ef          	jal	4dd8 <mkdir>
    259e:	c94d                	beqz	a0,2650 <fourteen+0x114>
  if(mkdir("123456789012345/12345678901234") == 0){
    25a0:	00004517          	auipc	a0,0x4
    25a4:	d3850513          	addi	a0,a0,-712 # 62d8 <malloc+0x1084>
    25a8:	031020ef          	jal	4dd8 <mkdir>
    25ac:	cd45                	beqz	a0,2664 <fourteen+0x128>
  unlink("123456789012345/12345678901234");
    25ae:	00004517          	auipc	a0,0x4
    25b2:	d2a50513          	addi	a0,a0,-726 # 62d8 <malloc+0x1084>
    25b6:	00b020ef          	jal	4dc0 <unlink>
  unlink("12345678901234/12345678901234");
    25ba:	00004517          	auipc	a0,0x4
    25be:	cc650513          	addi	a0,a0,-826 # 6280 <malloc+0x102c>
    25c2:	7fe020ef          	jal	4dc0 <unlink>
  unlink("12345678901234/12345678901234/12345678901234");
    25c6:	00004517          	auipc	a0,0x4
    25ca:	c4a50513          	addi	a0,a0,-950 # 6210 <malloc+0xfbc>
    25ce:	7f2020ef          	jal	4dc0 <unlink>
  unlink("123456789012345/123456789012345/123456789012345");
    25d2:	00004517          	auipc	a0,0x4
    25d6:	bc650513          	addi	a0,a0,-1082 # 6198 <malloc+0xf44>
    25da:	7e6020ef          	jal	4dc0 <unlink>
  unlink("12345678901234/123456789012345");
    25de:	00004517          	auipc	a0,0x4
    25e2:	b6250513          	addi	a0,a0,-1182 # 6140 <malloc+0xeec>
    25e6:	7da020ef          	jal	4dc0 <unlink>
  unlink("12345678901234");
    25ea:	00004517          	auipc	a0,0x4
    25ee:	cfe50513          	addi	a0,a0,-770 # 62e8 <malloc+0x1094>
    25f2:	7ce020ef          	jal	4dc0 <unlink>
}
    25f6:	60e2                	ld	ra,24(sp)
    25f8:	6442                	ld	s0,16(sp)
    25fa:	64a2                	ld	s1,8(sp)
    25fc:	6105                	addi	sp,sp,32
    25fe:	8082                	ret
    printf("%s: mkdir 12345678901234 failed\n", s);
    2600:	85a6                	mv	a1,s1
    2602:	00004517          	auipc	a0,0x4
    2606:	b1650513          	addi	a0,a0,-1258 # 6118 <malloc+0xec4>
    260a:	397020ef          	jal	51a0 <printf>
    exit(1);
    260e:	4505                	li	a0,1
    2610:	760020ef          	jal	4d70 <exit>
    printf("%s: mkdir 12345678901234/123456789012345 failed\n", s);
    2614:	85a6                	mv	a1,s1
    2616:	00004517          	auipc	a0,0x4
    261a:	b4a50513          	addi	a0,a0,-1206 # 6160 <malloc+0xf0c>
    261e:	383020ef          	jal	51a0 <printf>
    exit(1);
    2622:	4505                	li	a0,1
    2624:	74c020ef          	jal	4d70 <exit>
    printf("%s: create 123456789012345/123456789012345/123456789012345 failed\n", s);
    2628:	85a6                	mv	a1,s1
    262a:	00004517          	auipc	a0,0x4
    262e:	b9e50513          	addi	a0,a0,-1122 # 61c8 <malloc+0xf74>
    2632:	36f020ef          	jal	51a0 <printf>
    exit(1);
    2636:	4505                	li	a0,1
    2638:	738020ef          	jal	4d70 <exit>
    printf("%s: open 12345678901234/12345678901234/12345678901234 failed\n", s);
    263c:	85a6                	mv	a1,s1
    263e:	00004517          	auipc	a0,0x4
    2642:	c0250513          	addi	a0,a0,-1022 # 6240 <malloc+0xfec>
    2646:	35b020ef          	jal	51a0 <printf>
    exit(1);
    264a:	4505                	li	a0,1
    264c:	724020ef          	jal	4d70 <exit>
    printf("%s: mkdir 12345678901234/12345678901234 succeeded!\n", s);
    2650:	85a6                	mv	a1,s1
    2652:	00004517          	auipc	a0,0x4
    2656:	c4e50513          	addi	a0,a0,-946 # 62a0 <malloc+0x104c>
    265a:	347020ef          	jal	51a0 <printf>
    exit(1);
    265e:	4505                	li	a0,1
    2660:	710020ef          	jal	4d70 <exit>
    printf("%s: mkdir 12345678901234/123456789012345 succeeded!\n", s);
    2664:	85a6                	mv	a1,s1
    2666:	00004517          	auipc	a0,0x4
    266a:	c9250513          	addi	a0,a0,-878 # 62f8 <malloc+0x10a4>
    266e:	333020ef          	jal	51a0 <printf>
    exit(1);
    2672:	4505                	li	a0,1
    2674:	6fc020ef          	jal	4d70 <exit>

0000000000002678 <diskfull>:
{
    2678:	b8010113          	addi	sp,sp,-1152
    267c:	46113c23          	sd	ra,1144(sp)
    2680:	46813823          	sd	s0,1136(sp)
    2684:	46913423          	sd	s1,1128(sp)
    2688:	47213023          	sd	s2,1120(sp)
    268c:	45313c23          	sd	s3,1112(sp)
    2690:	45413823          	sd	s4,1104(sp)
    2694:	45513423          	sd	s5,1096(sp)
    2698:	45613023          	sd	s6,1088(sp)
    269c:	43713c23          	sd	s7,1080(sp)
    26a0:	43813823          	sd	s8,1072(sp)
    26a4:	43913423          	sd	s9,1064(sp)
    26a8:	48010413          	addi	s0,sp,1152
    26ac:	8caa                	mv	s9,a0
  unlink("diskfulldir");
    26ae:	00004517          	auipc	a0,0x4
    26b2:	c8250513          	addi	a0,a0,-894 # 6330 <malloc+0x10dc>
    26b6:	70a020ef          	jal	4dc0 <unlink>
    26ba:	03000993          	li	s3,48
    name[0] = 'b';
    26be:	06200b13          	li	s6,98
    name[1] = 'i';
    26c2:	06900a93          	li	s5,105
    name[2] = 'g';
    26c6:	06700a13          	li	s4,103
    26ca:	10c00b93          	li	s7,268
  for(fi = 0; done == 0 && '0' + fi < 0177; fi++){
    26ce:	07f00c13          	li	s8,127
    26d2:	aab9                	j	2830 <diskfull+0x1b8>
      printf("%s: could not create file %s\n", s, name);
    26d4:	b8040613          	addi	a2,s0,-1152
    26d8:	85e6                	mv	a1,s9
    26da:	00004517          	auipc	a0,0x4
    26de:	c6650513          	addi	a0,a0,-922 # 6340 <malloc+0x10ec>
    26e2:	2bf020ef          	jal	51a0 <printf>
      break;
    26e6:	a039                	j	26f4 <diskfull+0x7c>
        close(fd);
    26e8:	854a                	mv	a0,s2
    26ea:	6ae020ef          	jal	4d98 <close>
    close(fd);
    26ee:	854a                	mv	a0,s2
    26f0:	6a8020ef          	jal	4d98 <close>
  for(int i = 0; i < nzz; i++){
    26f4:	4481                	li	s1,0
    name[0] = 'z';
    26f6:	07a00913          	li	s2,122
  for(int i = 0; i < nzz; i++){
    26fa:	08000993          	li	s3,128
    name[0] = 'z';
    26fe:	bb240023          	sb	s2,-1120(s0)
    name[1] = 'z';
    2702:	bb2400a3          	sb	s2,-1119(s0)
    name[2] = '0' + (i / 32);
    2706:	41f4d71b          	sraiw	a4,s1,0x1f
    270a:	01b7571b          	srliw	a4,a4,0x1b
    270e:	009707bb          	addw	a5,a4,s1
    2712:	4057d69b          	sraiw	a3,a5,0x5
    2716:	0306869b          	addiw	a3,a3,48
    271a:	bad40123          	sb	a3,-1118(s0)
    name[3] = '0' + (i % 32);
    271e:	8bfd                	andi	a5,a5,31
    2720:	9f99                	subw	a5,a5,a4
    2722:	0307879b          	addiw	a5,a5,48
    2726:	baf401a3          	sb	a5,-1117(s0)
    name[4] = '\0';
    272a:	ba040223          	sb	zero,-1116(s0)
    unlink(name);
    272e:	ba040513          	addi	a0,s0,-1120
    2732:	68e020ef          	jal	4dc0 <unlink>
    int fd = open(name, O_CREATE|O_RDWR|O_TRUNC);
    2736:	60200593          	li	a1,1538
    273a:	ba040513          	addi	a0,s0,-1120
    273e:	672020ef          	jal	4db0 <open>
    if(fd < 0)
    2742:	00054763          	bltz	a0,2750 <diskfull+0xd8>
    close(fd);
    2746:	652020ef          	jal	4d98 <close>
  for(int i = 0; i < nzz; i++){
    274a:	2485                	addiw	s1,s1,1
    274c:	fb3499e3          	bne	s1,s3,26fe <diskfull+0x86>
  if(mkdir("diskfulldir") == 0)
    2750:	00004517          	auipc	a0,0x4
    2754:	be050513          	addi	a0,a0,-1056 # 6330 <malloc+0x10dc>
    2758:	680020ef          	jal	4dd8 <mkdir>
    275c:	12050063          	beqz	a0,287c <diskfull+0x204>
  unlink("diskfulldir");
    2760:	00004517          	auipc	a0,0x4
    2764:	bd050513          	addi	a0,a0,-1072 # 6330 <malloc+0x10dc>
    2768:	658020ef          	jal	4dc0 <unlink>
  for(int i = 0; i < nzz; i++){
    276c:	4481                	li	s1,0
    name[0] = 'z';
    276e:	07a00913          	li	s2,122
  for(int i = 0; i < nzz; i++){
    2772:	08000993          	li	s3,128
    name[0] = 'z';
    2776:	bb240023          	sb	s2,-1120(s0)
    name[1] = 'z';
    277a:	bb2400a3          	sb	s2,-1119(s0)
    name[2] = '0' + (i / 32);
    277e:	41f4d71b          	sraiw	a4,s1,0x1f
    2782:	01b7571b          	srliw	a4,a4,0x1b
    2786:	009707bb          	addw	a5,a4,s1
    278a:	4057d69b          	sraiw	a3,a5,0x5
    278e:	0306869b          	addiw	a3,a3,48
    2792:	bad40123          	sb	a3,-1118(s0)
    name[3] = '0' + (i % 32);
    2796:	8bfd                	andi	a5,a5,31
    2798:	9f99                	subw	a5,a5,a4
    279a:	0307879b          	addiw	a5,a5,48
    279e:	baf401a3          	sb	a5,-1117(s0)
    name[4] = '\0';
    27a2:	ba040223          	sb	zero,-1116(s0)
    unlink(name);
    27a6:	ba040513          	addi	a0,s0,-1120
    27aa:	616020ef          	jal	4dc0 <unlink>
  for(int i = 0; i < nzz; i++){
    27ae:	2485                	addiw	s1,s1,1
    27b0:	fd3493e3          	bne	s1,s3,2776 <diskfull+0xfe>
    27b4:	03000493          	li	s1,48
    name[0] = 'b';
    27b8:	06200a93          	li	s5,98
    name[1] = 'i';
    27bc:	06900a13          	li	s4,105
    name[2] = 'g';
    27c0:	06700993          	li	s3,103
  for(int i = 0; '0' + i < 0177; i++){
    27c4:	07f00913          	li	s2,127
    name[0] = 'b';
    27c8:	bb540023          	sb	s5,-1120(s0)
    name[1] = 'i';
    27cc:	bb4400a3          	sb	s4,-1119(s0)
    name[2] = 'g';
    27d0:	bb340123          	sb	s3,-1118(s0)
    name[3] = '0' + i;
    27d4:	ba9401a3          	sb	s1,-1117(s0)
    name[4] = '\0';
    27d8:	ba040223          	sb	zero,-1116(s0)
    unlink(name);
    27dc:	ba040513          	addi	a0,s0,-1120
    27e0:	5e0020ef          	jal	4dc0 <unlink>
  for(int i = 0; '0' + i < 0177; i++){
    27e4:	2485                	addiw	s1,s1,1
    27e6:	0ff4f493          	zext.b	s1,s1
    27ea:	fd249fe3          	bne	s1,s2,27c8 <diskfull+0x150>
}
    27ee:	47813083          	ld	ra,1144(sp)
    27f2:	47013403          	ld	s0,1136(sp)
    27f6:	46813483          	ld	s1,1128(sp)
    27fa:	46013903          	ld	s2,1120(sp)
    27fe:	45813983          	ld	s3,1112(sp)
    2802:	45013a03          	ld	s4,1104(sp)
    2806:	44813a83          	ld	s5,1096(sp)
    280a:	44013b03          	ld	s6,1088(sp)
    280e:	43813b83          	ld	s7,1080(sp)
    2812:	43013c03          	ld	s8,1072(sp)
    2816:	42813c83          	ld	s9,1064(sp)
    281a:	48010113          	addi	sp,sp,1152
    281e:	8082                	ret
    close(fd);
    2820:	854a                	mv	a0,s2
    2822:	576020ef          	jal	4d98 <close>
  for(fi = 0; done == 0 && '0' + fi < 0177; fi++){
    2826:	2985                	addiw	s3,s3,1
    2828:	0ff9f993          	zext.b	s3,s3
    282c:	ed8984e3          	beq	s3,s8,26f4 <diskfull+0x7c>
    name[0] = 'b';
    2830:	b9640023          	sb	s6,-1152(s0)
    name[1] = 'i';
    2834:	b95400a3          	sb	s5,-1151(s0)
    name[2] = 'g';
    2838:	b9440123          	sb	s4,-1150(s0)
    name[3] = '0' + fi;
    283c:	b93401a3          	sb	s3,-1149(s0)
    name[4] = '\0';
    2840:	b8040223          	sb	zero,-1148(s0)
    unlink(name);
    2844:	b8040513          	addi	a0,s0,-1152
    2848:	578020ef          	jal	4dc0 <unlink>
    int fd = open(name, O_CREATE|O_RDWR|O_TRUNC);
    284c:	60200593          	li	a1,1538
    2850:	b8040513          	addi	a0,s0,-1152
    2854:	55c020ef          	jal	4db0 <open>
    2858:	892a                	mv	s2,a0
    if(fd < 0){
    285a:	e6054de3          	bltz	a0,26d4 <diskfull+0x5c>
    285e:	84de                	mv	s1,s7
      if(write(fd, buf, BSIZE) != BSIZE){
    2860:	40000613          	li	a2,1024
    2864:	ba040593          	addi	a1,s0,-1120
    2868:	854a                	mv	a0,s2
    286a:	526020ef          	jal	4d90 <write>
    286e:	40000793          	li	a5,1024
    2872:	e6f51be3          	bne	a0,a5,26e8 <diskfull+0x70>
    for(int i = 0; i < MAXFILE; i++){
    2876:	34fd                	addiw	s1,s1,-1
    2878:	f4e5                	bnez	s1,2860 <diskfull+0x1e8>
    287a:	b75d                	j	2820 <diskfull+0x1a8>
    printf("%s: mkdir(diskfulldir) unexpectedly succeeded!\n", s);
    287c:	85e6                	mv	a1,s9
    287e:	00004517          	auipc	a0,0x4
    2882:	ae250513          	addi	a0,a0,-1310 # 6360 <malloc+0x110c>
    2886:	11b020ef          	jal	51a0 <printf>
    288a:	bdd9                	j	2760 <diskfull+0xe8>

000000000000288c <iputtest>:
{
    288c:	1101                	addi	sp,sp,-32
    288e:	ec06                	sd	ra,24(sp)
    2890:	e822                	sd	s0,16(sp)
    2892:	e426                	sd	s1,8(sp)
    2894:	1000                	addi	s0,sp,32
    2896:	84aa                	mv	s1,a0
  if(mkdir("iputdir") < 0){
    2898:	00004517          	auipc	a0,0x4
    289c:	af850513          	addi	a0,a0,-1288 # 6390 <malloc+0x113c>
    28a0:	538020ef          	jal	4dd8 <mkdir>
    28a4:	02054f63          	bltz	a0,28e2 <iputtest+0x56>
  if(chdir("iputdir") < 0){
    28a8:	00004517          	auipc	a0,0x4
    28ac:	ae850513          	addi	a0,a0,-1304 # 6390 <malloc+0x113c>
    28b0:	530020ef          	jal	4de0 <chdir>
    28b4:	04054163          	bltz	a0,28f6 <iputtest+0x6a>
  if(unlink("../iputdir") < 0){
    28b8:	00004517          	auipc	a0,0x4
    28bc:	b1850513          	addi	a0,a0,-1256 # 63d0 <malloc+0x117c>
    28c0:	500020ef          	jal	4dc0 <unlink>
    28c4:	04054363          	bltz	a0,290a <iputtest+0x7e>
  if(chdir("/") < 0){
    28c8:	00004517          	auipc	a0,0x4
    28cc:	b3850513          	addi	a0,a0,-1224 # 6400 <malloc+0x11ac>
    28d0:	510020ef          	jal	4de0 <chdir>
    28d4:	04054563          	bltz	a0,291e <iputtest+0x92>
}
    28d8:	60e2                	ld	ra,24(sp)
    28da:	6442                	ld	s0,16(sp)
    28dc:	64a2                	ld	s1,8(sp)
    28de:	6105                	addi	sp,sp,32
    28e0:	8082                	ret
    printf("%s: mkdir failed\n", s);
    28e2:	85a6                	mv	a1,s1
    28e4:	00004517          	auipc	a0,0x4
    28e8:	ab450513          	addi	a0,a0,-1356 # 6398 <malloc+0x1144>
    28ec:	0b5020ef          	jal	51a0 <printf>
    exit(1);
    28f0:	4505                	li	a0,1
    28f2:	47e020ef          	jal	4d70 <exit>
    printf("%s: chdir iputdir failed\n", s);
    28f6:	85a6                	mv	a1,s1
    28f8:	00004517          	auipc	a0,0x4
    28fc:	ab850513          	addi	a0,a0,-1352 # 63b0 <malloc+0x115c>
    2900:	0a1020ef          	jal	51a0 <printf>
    exit(1);
    2904:	4505                	li	a0,1
    2906:	46a020ef          	jal	4d70 <exit>
    printf("%s: unlink ../iputdir failed\n", s);
    290a:	85a6                	mv	a1,s1
    290c:	00004517          	auipc	a0,0x4
    2910:	ad450513          	addi	a0,a0,-1324 # 63e0 <malloc+0x118c>
    2914:	08d020ef          	jal	51a0 <printf>
    exit(1);
    2918:	4505                	li	a0,1
    291a:	456020ef          	jal	4d70 <exit>
    printf("%s: chdir / failed\n", s);
    291e:	85a6                	mv	a1,s1
    2920:	00004517          	auipc	a0,0x4
    2924:	ae850513          	addi	a0,a0,-1304 # 6408 <malloc+0x11b4>
    2928:	079020ef          	jal	51a0 <printf>
    exit(1);
    292c:	4505                	li	a0,1
    292e:	442020ef          	jal	4d70 <exit>

0000000000002932 <exitiputtest>:
{
    2932:	7179                	addi	sp,sp,-48
    2934:	f406                	sd	ra,40(sp)
    2936:	f022                	sd	s0,32(sp)
    2938:	ec26                	sd	s1,24(sp)
    293a:	1800                	addi	s0,sp,48
    293c:	84aa                	mv	s1,a0
  pid = fork();
    293e:	42a020ef          	jal	4d68 <fork>
  if(pid < 0){
    2942:	02054e63          	bltz	a0,297e <exitiputtest+0x4c>
  if(pid == 0){
    2946:	e541                	bnez	a0,29ce <exitiputtest+0x9c>
    if(mkdir("iputdir") < 0){
    2948:	00004517          	auipc	a0,0x4
    294c:	a4850513          	addi	a0,a0,-1464 # 6390 <malloc+0x113c>
    2950:	488020ef          	jal	4dd8 <mkdir>
    2954:	02054f63          	bltz	a0,2992 <exitiputtest+0x60>
    if(chdir("iputdir") < 0){
    2958:	00004517          	auipc	a0,0x4
    295c:	a3850513          	addi	a0,a0,-1480 # 6390 <malloc+0x113c>
    2960:	480020ef          	jal	4de0 <chdir>
    2964:	04054163          	bltz	a0,29a6 <exitiputtest+0x74>
    if(unlink("../iputdir") < 0){
    2968:	00004517          	auipc	a0,0x4
    296c:	a6850513          	addi	a0,a0,-1432 # 63d0 <malloc+0x117c>
    2970:	450020ef          	jal	4dc0 <unlink>
    2974:	04054363          	bltz	a0,29ba <exitiputtest+0x88>
    exit(0);
    2978:	4501                	li	a0,0
    297a:	3f6020ef          	jal	4d70 <exit>
    printf("%s: fork failed\n", s);
    297e:	85a6                	mv	a1,s1
    2980:	00003517          	auipc	a0,0x3
    2984:	29850513          	addi	a0,a0,664 # 5c18 <malloc+0x9c4>
    2988:	019020ef          	jal	51a0 <printf>
    exit(1);
    298c:	4505                	li	a0,1
    298e:	3e2020ef          	jal	4d70 <exit>
      printf("%s: mkdir failed\n", s);
    2992:	85a6                	mv	a1,s1
    2994:	00004517          	auipc	a0,0x4
    2998:	a0450513          	addi	a0,a0,-1532 # 6398 <malloc+0x1144>
    299c:	005020ef          	jal	51a0 <printf>
      exit(1);
    29a0:	4505                	li	a0,1
    29a2:	3ce020ef          	jal	4d70 <exit>
      printf("%s: child chdir failed\n", s);
    29a6:	85a6                	mv	a1,s1
    29a8:	00004517          	auipc	a0,0x4
    29ac:	a7850513          	addi	a0,a0,-1416 # 6420 <malloc+0x11cc>
    29b0:	7f0020ef          	jal	51a0 <printf>
      exit(1);
    29b4:	4505                	li	a0,1
    29b6:	3ba020ef          	jal	4d70 <exit>
      printf("%s: unlink ../iputdir failed\n", s);
    29ba:	85a6                	mv	a1,s1
    29bc:	00004517          	auipc	a0,0x4
    29c0:	a2450513          	addi	a0,a0,-1500 # 63e0 <malloc+0x118c>
    29c4:	7dc020ef          	jal	51a0 <printf>
      exit(1);
    29c8:	4505                	li	a0,1
    29ca:	3a6020ef          	jal	4d70 <exit>
  wait(&xstatus);
    29ce:	fdc40513          	addi	a0,s0,-36
    29d2:	3a6020ef          	jal	4d78 <wait>
  exit(xstatus);
    29d6:	fdc42503          	lw	a0,-36(s0)
    29da:	396020ef          	jal	4d70 <exit>

00000000000029de <dirtest>:
{
    29de:	1101                	addi	sp,sp,-32
    29e0:	ec06                	sd	ra,24(sp)
    29e2:	e822                	sd	s0,16(sp)
    29e4:	e426                	sd	s1,8(sp)
    29e6:	1000                	addi	s0,sp,32
    29e8:	84aa                	mv	s1,a0
  if(mkdir("dir0") < 0){
    29ea:	00004517          	auipc	a0,0x4
    29ee:	a4e50513          	addi	a0,a0,-1458 # 6438 <malloc+0x11e4>
    29f2:	3e6020ef          	jal	4dd8 <mkdir>
    29f6:	02054f63          	bltz	a0,2a34 <dirtest+0x56>
  if(chdir("dir0") < 0){
    29fa:	00004517          	auipc	a0,0x4
    29fe:	a3e50513          	addi	a0,a0,-1474 # 6438 <malloc+0x11e4>
    2a02:	3de020ef          	jal	4de0 <chdir>
    2a06:	04054163          	bltz	a0,2a48 <dirtest+0x6a>
  if(chdir("..") < 0){
    2a0a:	00004517          	auipc	a0,0x4
    2a0e:	a4e50513          	addi	a0,a0,-1458 # 6458 <malloc+0x1204>
    2a12:	3ce020ef          	jal	4de0 <chdir>
    2a16:	04054363          	bltz	a0,2a5c <dirtest+0x7e>
  if(unlink("dir0") < 0){
    2a1a:	00004517          	auipc	a0,0x4
    2a1e:	a1e50513          	addi	a0,a0,-1506 # 6438 <malloc+0x11e4>
    2a22:	39e020ef          	jal	4dc0 <unlink>
    2a26:	04054563          	bltz	a0,2a70 <dirtest+0x92>
}
    2a2a:	60e2                	ld	ra,24(sp)
    2a2c:	6442                	ld	s0,16(sp)
    2a2e:	64a2                	ld	s1,8(sp)
    2a30:	6105                	addi	sp,sp,32
    2a32:	8082                	ret
    printf("%s: mkdir failed\n", s);
    2a34:	85a6                	mv	a1,s1
    2a36:	00004517          	auipc	a0,0x4
    2a3a:	96250513          	addi	a0,a0,-1694 # 6398 <malloc+0x1144>
    2a3e:	762020ef          	jal	51a0 <printf>
    exit(1);
    2a42:	4505                	li	a0,1
    2a44:	32c020ef          	jal	4d70 <exit>
    printf("%s: chdir dir0 failed\n", s);
    2a48:	85a6                	mv	a1,s1
    2a4a:	00004517          	auipc	a0,0x4
    2a4e:	9f650513          	addi	a0,a0,-1546 # 6440 <malloc+0x11ec>
    2a52:	74e020ef          	jal	51a0 <printf>
    exit(1);
    2a56:	4505                	li	a0,1
    2a58:	318020ef          	jal	4d70 <exit>
    printf("%s: chdir .. failed\n", s);
    2a5c:	85a6                	mv	a1,s1
    2a5e:	00004517          	auipc	a0,0x4
    2a62:	a0250513          	addi	a0,a0,-1534 # 6460 <malloc+0x120c>
    2a66:	73a020ef          	jal	51a0 <printf>
    exit(1);
    2a6a:	4505                	li	a0,1
    2a6c:	304020ef          	jal	4d70 <exit>
    printf("%s: unlink dir0 failed\n", s);
    2a70:	85a6                	mv	a1,s1
    2a72:	00004517          	auipc	a0,0x4
    2a76:	a0650513          	addi	a0,a0,-1530 # 6478 <malloc+0x1224>
    2a7a:	726020ef          	jal	51a0 <printf>
    exit(1);
    2a7e:	4505                	li	a0,1
    2a80:	2f0020ef          	jal	4d70 <exit>

0000000000002a84 <subdir>:
{
    2a84:	1101                	addi	sp,sp,-32
    2a86:	ec06                	sd	ra,24(sp)
    2a88:	e822                	sd	s0,16(sp)
    2a8a:	e426                	sd	s1,8(sp)
    2a8c:	e04a                	sd	s2,0(sp)
    2a8e:	1000                	addi	s0,sp,32
    2a90:	892a                	mv	s2,a0
  unlink("ff");
    2a92:	00004517          	auipc	a0,0x4
    2a96:	b2e50513          	addi	a0,a0,-1234 # 65c0 <malloc+0x136c>
    2a9a:	326020ef          	jal	4dc0 <unlink>
  if(mkdir("dd") != 0){
    2a9e:	00004517          	auipc	a0,0x4
    2aa2:	9f250513          	addi	a0,a0,-1550 # 6490 <malloc+0x123c>
    2aa6:	332020ef          	jal	4dd8 <mkdir>
    2aaa:	2e051263          	bnez	a0,2d8e <subdir+0x30a>
  fd = open("dd/ff", O_CREATE | O_RDWR);
    2aae:	20200593          	li	a1,514
    2ab2:	00004517          	auipc	a0,0x4
    2ab6:	9fe50513          	addi	a0,a0,-1538 # 64b0 <malloc+0x125c>
    2aba:	2f6020ef          	jal	4db0 <open>
    2abe:	84aa                	mv	s1,a0
  if(fd < 0){
    2ac0:	2e054163          	bltz	a0,2da2 <subdir+0x31e>
  write(fd, "ff", 2);
    2ac4:	4609                	li	a2,2
    2ac6:	00004597          	auipc	a1,0x4
    2aca:	afa58593          	addi	a1,a1,-1286 # 65c0 <malloc+0x136c>
    2ace:	2c2020ef          	jal	4d90 <write>
  close(fd);
    2ad2:	8526                	mv	a0,s1
    2ad4:	2c4020ef          	jal	4d98 <close>
  if(unlink("dd") >= 0){
    2ad8:	00004517          	auipc	a0,0x4
    2adc:	9b850513          	addi	a0,a0,-1608 # 6490 <malloc+0x123c>
    2ae0:	2e0020ef          	jal	4dc0 <unlink>
    2ae4:	2c055963          	bgez	a0,2db6 <subdir+0x332>
  if(mkdir("/dd/dd") != 0){
    2ae8:	00004517          	auipc	a0,0x4
    2aec:	a2050513          	addi	a0,a0,-1504 # 6508 <malloc+0x12b4>
    2af0:	2e8020ef          	jal	4dd8 <mkdir>
    2af4:	2c051b63          	bnez	a0,2dca <subdir+0x346>
  fd = open("dd/dd/ff", O_CREATE | O_RDWR);
    2af8:	20200593          	li	a1,514
    2afc:	00004517          	auipc	a0,0x4
    2b00:	a3450513          	addi	a0,a0,-1484 # 6530 <malloc+0x12dc>
    2b04:	2ac020ef          	jal	4db0 <open>
    2b08:	84aa                	mv	s1,a0
  if(fd < 0){
    2b0a:	2c054a63          	bltz	a0,2dde <subdir+0x35a>
  write(fd, "FF", 2);
    2b0e:	4609                	li	a2,2
    2b10:	00004597          	auipc	a1,0x4
    2b14:	a5058593          	addi	a1,a1,-1456 # 6560 <malloc+0x130c>
    2b18:	278020ef          	jal	4d90 <write>
  close(fd);
    2b1c:	8526                	mv	a0,s1
    2b1e:	27a020ef          	jal	4d98 <close>
  fd = open("dd/dd/../ff", 0);
    2b22:	4581                	li	a1,0
    2b24:	00004517          	auipc	a0,0x4
    2b28:	a4450513          	addi	a0,a0,-1468 # 6568 <malloc+0x1314>
    2b2c:	284020ef          	jal	4db0 <open>
    2b30:	84aa                	mv	s1,a0
  if(fd < 0){
    2b32:	2c054063          	bltz	a0,2df2 <subdir+0x36e>
  cc = read(fd, buf, sizeof(buf));
    2b36:	660d                	lui	a2,0x3
    2b38:	0000a597          	auipc	a1,0xa
    2b3c:	17058593          	addi	a1,a1,368 # cca8 <buf>
    2b40:	248020ef          	jal	4d88 <read>
  if(cc != 2 || buf[0] != 'f'){
    2b44:	4789                	li	a5,2
    2b46:	2cf51063          	bne	a0,a5,2e06 <subdir+0x382>
    2b4a:	0000a717          	auipc	a4,0xa
    2b4e:	15e74703          	lbu	a4,350(a4) # cca8 <buf>
    2b52:	06600793          	li	a5,102
    2b56:	2af71863          	bne	a4,a5,2e06 <subdir+0x382>
  close(fd);
    2b5a:	8526                	mv	a0,s1
    2b5c:	23c020ef          	jal	4d98 <close>
  if(link("dd/dd/ff", "dd/dd/ffff") != 0){
    2b60:	00004597          	auipc	a1,0x4
    2b64:	a5858593          	addi	a1,a1,-1448 # 65b8 <malloc+0x1364>
    2b68:	00004517          	auipc	a0,0x4
    2b6c:	9c850513          	addi	a0,a0,-1592 # 6530 <malloc+0x12dc>
    2b70:	260020ef          	jal	4dd0 <link>
    2b74:	2a051363          	bnez	a0,2e1a <subdir+0x396>
  if(unlink("dd/dd/ff") != 0){
    2b78:	00004517          	auipc	a0,0x4
    2b7c:	9b850513          	addi	a0,a0,-1608 # 6530 <malloc+0x12dc>
    2b80:	240020ef          	jal	4dc0 <unlink>
    2b84:	2a051563          	bnez	a0,2e2e <subdir+0x3aa>
  if(open("dd/dd/ff", O_RDONLY) >= 0){
    2b88:	4581                	li	a1,0
    2b8a:	00004517          	auipc	a0,0x4
    2b8e:	9a650513          	addi	a0,a0,-1626 # 6530 <malloc+0x12dc>
    2b92:	21e020ef          	jal	4db0 <open>
    2b96:	2a055663          	bgez	a0,2e42 <subdir+0x3be>
  if(chdir("dd") != 0){
    2b9a:	00004517          	auipc	a0,0x4
    2b9e:	8f650513          	addi	a0,a0,-1802 # 6490 <malloc+0x123c>
    2ba2:	23e020ef          	jal	4de0 <chdir>
    2ba6:	2a051863          	bnez	a0,2e56 <subdir+0x3d2>
  if(chdir("dd/../../dd") != 0){
    2baa:	00004517          	auipc	a0,0x4
    2bae:	aa650513          	addi	a0,a0,-1370 # 6650 <malloc+0x13fc>
    2bb2:	22e020ef          	jal	4de0 <chdir>
    2bb6:	2a051a63          	bnez	a0,2e6a <subdir+0x3e6>
  if(chdir("dd/../../../dd") != 0){
    2bba:	00004517          	auipc	a0,0x4
    2bbe:	ac650513          	addi	a0,a0,-1338 # 6680 <malloc+0x142c>
    2bc2:	21e020ef          	jal	4de0 <chdir>
    2bc6:	2a051c63          	bnez	a0,2e7e <subdir+0x3fa>
  if(chdir("./..") != 0){
    2bca:	00004517          	auipc	a0,0x4
    2bce:	aee50513          	addi	a0,a0,-1298 # 66b8 <malloc+0x1464>
    2bd2:	20e020ef          	jal	4de0 <chdir>
    2bd6:	2a051e63          	bnez	a0,2e92 <subdir+0x40e>
  fd = open("dd/dd/ffff", 0);
    2bda:	4581                	li	a1,0
    2bdc:	00004517          	auipc	a0,0x4
    2be0:	9dc50513          	addi	a0,a0,-1572 # 65b8 <malloc+0x1364>
    2be4:	1cc020ef          	jal	4db0 <open>
    2be8:	84aa                	mv	s1,a0
  if(fd < 0){
    2bea:	2a054e63          	bltz	a0,2ea6 <subdir+0x422>
  if(read(fd, buf, sizeof(buf)) != 2){
    2bee:	660d                	lui	a2,0x3
    2bf0:	0000a597          	auipc	a1,0xa
    2bf4:	0b858593          	addi	a1,a1,184 # cca8 <buf>
    2bf8:	190020ef          	jal	4d88 <read>
    2bfc:	4789                	li	a5,2
    2bfe:	2af51e63          	bne	a0,a5,2eba <subdir+0x436>
  close(fd);
    2c02:	8526                	mv	a0,s1
    2c04:	194020ef          	jal	4d98 <close>
  if(open("dd/dd/ff", O_RDONLY) >= 0){
    2c08:	4581                	li	a1,0
    2c0a:	00004517          	auipc	a0,0x4
    2c0e:	92650513          	addi	a0,a0,-1754 # 6530 <malloc+0x12dc>
    2c12:	19e020ef          	jal	4db0 <open>
    2c16:	2a055c63          	bgez	a0,2ece <subdir+0x44a>
  if(open("dd/ff/ff", O_CREATE|O_RDWR) >= 0){
    2c1a:	20200593          	li	a1,514
    2c1e:	00004517          	auipc	a0,0x4
    2c22:	b2a50513          	addi	a0,a0,-1238 # 6748 <malloc+0x14f4>
    2c26:	18a020ef          	jal	4db0 <open>
    2c2a:	2a055c63          	bgez	a0,2ee2 <subdir+0x45e>
  if(open("dd/xx/ff", O_CREATE|O_RDWR) >= 0){
    2c2e:	20200593          	li	a1,514
    2c32:	00004517          	auipc	a0,0x4
    2c36:	b4650513          	addi	a0,a0,-1210 # 6778 <malloc+0x1524>
    2c3a:	176020ef          	jal	4db0 <open>
    2c3e:	2a055c63          	bgez	a0,2ef6 <subdir+0x472>
  if(open("dd", O_CREATE) >= 0){
    2c42:	20000593          	li	a1,512
    2c46:	00004517          	auipc	a0,0x4
    2c4a:	84a50513          	addi	a0,a0,-1974 # 6490 <malloc+0x123c>
    2c4e:	162020ef          	jal	4db0 <open>
    2c52:	2a055c63          	bgez	a0,2f0a <subdir+0x486>
  if(open("dd", O_RDWR) >= 0){
    2c56:	4589                	li	a1,2
    2c58:	00004517          	auipc	a0,0x4
    2c5c:	83850513          	addi	a0,a0,-1992 # 6490 <malloc+0x123c>
    2c60:	150020ef          	jal	4db0 <open>
    2c64:	2a055d63          	bgez	a0,2f1e <subdir+0x49a>
  if(open("dd", O_WRONLY) >= 0){
    2c68:	4585                	li	a1,1
    2c6a:	00004517          	auipc	a0,0x4
    2c6e:	82650513          	addi	a0,a0,-2010 # 6490 <malloc+0x123c>
    2c72:	13e020ef          	jal	4db0 <open>
    2c76:	2a055e63          	bgez	a0,2f32 <subdir+0x4ae>
  if(link("dd/ff/ff", "dd/dd/xx") == 0){
    2c7a:	00004597          	auipc	a1,0x4
    2c7e:	b8e58593          	addi	a1,a1,-1138 # 6808 <malloc+0x15b4>
    2c82:	00004517          	auipc	a0,0x4
    2c86:	ac650513          	addi	a0,a0,-1338 # 6748 <malloc+0x14f4>
    2c8a:	146020ef          	jal	4dd0 <link>
    2c8e:	2a050c63          	beqz	a0,2f46 <subdir+0x4c2>
  if(link("dd/xx/ff", "dd/dd/xx") == 0){
    2c92:	00004597          	auipc	a1,0x4
    2c96:	b7658593          	addi	a1,a1,-1162 # 6808 <malloc+0x15b4>
    2c9a:	00004517          	auipc	a0,0x4
    2c9e:	ade50513          	addi	a0,a0,-1314 # 6778 <malloc+0x1524>
    2ca2:	12e020ef          	jal	4dd0 <link>
    2ca6:	2a050a63          	beqz	a0,2f5a <subdir+0x4d6>
  if(link("dd/ff", "dd/dd/ffff") == 0){
    2caa:	00004597          	auipc	a1,0x4
    2cae:	90e58593          	addi	a1,a1,-1778 # 65b8 <malloc+0x1364>
    2cb2:	00003517          	auipc	a0,0x3
    2cb6:	7fe50513          	addi	a0,a0,2046 # 64b0 <malloc+0x125c>
    2cba:	116020ef          	jal	4dd0 <link>
    2cbe:	2a050863          	beqz	a0,2f6e <subdir+0x4ea>
  if(mkdir("dd/ff/ff") == 0){
    2cc2:	00004517          	auipc	a0,0x4
    2cc6:	a8650513          	addi	a0,a0,-1402 # 6748 <malloc+0x14f4>
    2cca:	10e020ef          	jal	4dd8 <mkdir>
    2cce:	2a050a63          	beqz	a0,2f82 <subdir+0x4fe>
  if(mkdir("dd/xx/ff") == 0){
    2cd2:	00004517          	auipc	a0,0x4
    2cd6:	aa650513          	addi	a0,a0,-1370 # 6778 <malloc+0x1524>
    2cda:	0fe020ef          	jal	4dd8 <mkdir>
    2cde:	2a050c63          	beqz	a0,2f96 <subdir+0x512>
  if(mkdir("dd/dd/ffff") == 0){
    2ce2:	00004517          	auipc	a0,0x4
    2ce6:	8d650513          	addi	a0,a0,-1834 # 65b8 <malloc+0x1364>
    2cea:	0ee020ef          	jal	4dd8 <mkdir>
    2cee:	2a050e63          	beqz	a0,2faa <subdir+0x526>
  if(unlink("dd/xx/ff") == 0){
    2cf2:	00004517          	auipc	a0,0x4
    2cf6:	a8650513          	addi	a0,a0,-1402 # 6778 <malloc+0x1524>
    2cfa:	0c6020ef          	jal	4dc0 <unlink>
    2cfe:	2c050063          	beqz	a0,2fbe <subdir+0x53a>
  if(unlink("dd/ff/ff") == 0){
    2d02:	00004517          	auipc	a0,0x4
    2d06:	a4650513          	addi	a0,a0,-1466 # 6748 <malloc+0x14f4>
    2d0a:	0b6020ef          	jal	4dc0 <unlink>
    2d0e:	2c050263          	beqz	a0,2fd2 <subdir+0x54e>
  if(chdir("dd/ff") == 0){
    2d12:	00003517          	auipc	a0,0x3
    2d16:	79e50513          	addi	a0,a0,1950 # 64b0 <malloc+0x125c>
    2d1a:	0c6020ef          	jal	4de0 <chdir>
    2d1e:	2c050463          	beqz	a0,2fe6 <subdir+0x562>
  if(chdir("dd/xx") == 0){
    2d22:	00004517          	auipc	a0,0x4
    2d26:	c3650513          	addi	a0,a0,-970 # 6958 <malloc+0x1704>
    2d2a:	0b6020ef          	jal	4de0 <chdir>
    2d2e:	2c050663          	beqz	a0,2ffa <subdir+0x576>
  if(unlink("dd/dd/ffff") != 0){
    2d32:	00004517          	auipc	a0,0x4
    2d36:	88650513          	addi	a0,a0,-1914 # 65b8 <malloc+0x1364>
    2d3a:	086020ef          	jal	4dc0 <unlink>
    2d3e:	2c051863          	bnez	a0,300e <subdir+0x58a>
  if(unlink("dd/ff") != 0){
    2d42:	00003517          	auipc	a0,0x3
    2d46:	76e50513          	addi	a0,a0,1902 # 64b0 <malloc+0x125c>
    2d4a:	076020ef          	jal	4dc0 <unlink>
    2d4e:	2c051a63          	bnez	a0,3022 <subdir+0x59e>
  if(unlink("dd") == 0){
    2d52:	00003517          	auipc	a0,0x3
    2d56:	73e50513          	addi	a0,a0,1854 # 6490 <malloc+0x123c>
    2d5a:	066020ef          	jal	4dc0 <unlink>
    2d5e:	2c050c63          	beqz	a0,3036 <subdir+0x5b2>
  if(unlink("dd/dd") < 0){
    2d62:	00004517          	auipc	a0,0x4
    2d66:	c6650513          	addi	a0,a0,-922 # 69c8 <malloc+0x1774>
    2d6a:	056020ef          	jal	4dc0 <unlink>
    2d6e:	2c054e63          	bltz	a0,304a <subdir+0x5c6>
  if(unlink("dd") < 0){
    2d72:	00003517          	auipc	a0,0x3
    2d76:	71e50513          	addi	a0,a0,1822 # 6490 <malloc+0x123c>
    2d7a:	046020ef          	jal	4dc0 <unlink>
    2d7e:	2e054063          	bltz	a0,305e <subdir+0x5da>
}
    2d82:	60e2                	ld	ra,24(sp)
    2d84:	6442                	ld	s0,16(sp)
    2d86:	64a2                	ld	s1,8(sp)
    2d88:	6902                	ld	s2,0(sp)
    2d8a:	6105                	addi	sp,sp,32
    2d8c:	8082                	ret
    printf("%s: mkdir dd failed\n", s);
    2d8e:	85ca                	mv	a1,s2
    2d90:	00003517          	auipc	a0,0x3
    2d94:	70850513          	addi	a0,a0,1800 # 6498 <malloc+0x1244>
    2d98:	408020ef          	jal	51a0 <printf>
    exit(1);
    2d9c:	4505                	li	a0,1
    2d9e:	7d3010ef          	jal	4d70 <exit>
    printf("%s: create dd/ff failed\n", s);
    2da2:	85ca                	mv	a1,s2
    2da4:	00003517          	auipc	a0,0x3
    2da8:	71450513          	addi	a0,a0,1812 # 64b8 <malloc+0x1264>
    2dac:	3f4020ef          	jal	51a0 <printf>
    exit(1);
    2db0:	4505                	li	a0,1
    2db2:	7bf010ef          	jal	4d70 <exit>
    printf("%s: unlink dd (non-empty dir) succeeded!\n", s);
    2db6:	85ca                	mv	a1,s2
    2db8:	00003517          	auipc	a0,0x3
    2dbc:	72050513          	addi	a0,a0,1824 # 64d8 <malloc+0x1284>
    2dc0:	3e0020ef          	jal	51a0 <printf>
    exit(1);
    2dc4:	4505                	li	a0,1
    2dc6:	7ab010ef          	jal	4d70 <exit>
    printf("%s: subdir mkdir dd/dd failed\n", s);
    2dca:	85ca                	mv	a1,s2
    2dcc:	00003517          	auipc	a0,0x3
    2dd0:	74450513          	addi	a0,a0,1860 # 6510 <malloc+0x12bc>
    2dd4:	3cc020ef          	jal	51a0 <printf>
    exit(1);
    2dd8:	4505                	li	a0,1
    2dda:	797010ef          	jal	4d70 <exit>
    printf("%s: create dd/dd/ff failed\n", s);
    2dde:	85ca                	mv	a1,s2
    2de0:	00003517          	auipc	a0,0x3
    2de4:	76050513          	addi	a0,a0,1888 # 6540 <malloc+0x12ec>
    2de8:	3b8020ef          	jal	51a0 <printf>
    exit(1);
    2dec:	4505                	li	a0,1
    2dee:	783010ef          	jal	4d70 <exit>
    printf("%s: open dd/dd/../ff failed\n", s);
    2df2:	85ca                	mv	a1,s2
    2df4:	00003517          	auipc	a0,0x3
    2df8:	78450513          	addi	a0,a0,1924 # 6578 <malloc+0x1324>
    2dfc:	3a4020ef          	jal	51a0 <printf>
    exit(1);
    2e00:	4505                	li	a0,1
    2e02:	76f010ef          	jal	4d70 <exit>
    printf("%s: dd/dd/../ff wrong content\n", s);
    2e06:	85ca                	mv	a1,s2
    2e08:	00003517          	auipc	a0,0x3
    2e0c:	79050513          	addi	a0,a0,1936 # 6598 <malloc+0x1344>
    2e10:	390020ef          	jal	51a0 <printf>
    exit(1);
    2e14:	4505                	li	a0,1
    2e16:	75b010ef          	jal	4d70 <exit>
    printf("%s: link dd/dd/ff dd/dd/ffff failed\n", s);
    2e1a:	85ca                	mv	a1,s2
    2e1c:	00003517          	auipc	a0,0x3
    2e20:	7ac50513          	addi	a0,a0,1964 # 65c8 <malloc+0x1374>
    2e24:	37c020ef          	jal	51a0 <printf>
    exit(1);
    2e28:	4505                	li	a0,1
    2e2a:	747010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/dd/ff failed\n", s);
    2e2e:	85ca                	mv	a1,s2
    2e30:	00003517          	auipc	a0,0x3
    2e34:	7c050513          	addi	a0,a0,1984 # 65f0 <malloc+0x139c>
    2e38:	368020ef          	jal	51a0 <printf>
    exit(1);
    2e3c:	4505                	li	a0,1
    2e3e:	733010ef          	jal	4d70 <exit>
    printf("%s: open (unlinked) dd/dd/ff succeeded\n", s);
    2e42:	85ca                	mv	a1,s2
    2e44:	00003517          	auipc	a0,0x3
    2e48:	7cc50513          	addi	a0,a0,1996 # 6610 <malloc+0x13bc>
    2e4c:	354020ef          	jal	51a0 <printf>
    exit(1);
    2e50:	4505                	li	a0,1
    2e52:	71f010ef          	jal	4d70 <exit>
    printf("%s: chdir dd failed\n", s);
    2e56:	85ca                	mv	a1,s2
    2e58:	00003517          	auipc	a0,0x3
    2e5c:	7e050513          	addi	a0,a0,2016 # 6638 <malloc+0x13e4>
    2e60:	340020ef          	jal	51a0 <printf>
    exit(1);
    2e64:	4505                	li	a0,1
    2e66:	70b010ef          	jal	4d70 <exit>
    printf("%s: chdir dd/../../dd failed\n", s);
    2e6a:	85ca                	mv	a1,s2
    2e6c:	00003517          	auipc	a0,0x3
    2e70:	7f450513          	addi	a0,a0,2036 # 6660 <malloc+0x140c>
    2e74:	32c020ef          	jal	51a0 <printf>
    exit(1);
    2e78:	4505                	li	a0,1
    2e7a:	6f7010ef          	jal	4d70 <exit>
    printf("%s: chdir dd/../../../dd failed\n", s);
    2e7e:	85ca                	mv	a1,s2
    2e80:	00004517          	auipc	a0,0x4
    2e84:	81050513          	addi	a0,a0,-2032 # 6690 <malloc+0x143c>
    2e88:	318020ef          	jal	51a0 <printf>
    exit(1);
    2e8c:	4505                	li	a0,1
    2e8e:	6e3010ef          	jal	4d70 <exit>
    printf("%s: chdir ./.. failed\n", s);
    2e92:	85ca                	mv	a1,s2
    2e94:	00004517          	auipc	a0,0x4
    2e98:	82c50513          	addi	a0,a0,-2004 # 66c0 <malloc+0x146c>
    2e9c:	304020ef          	jal	51a0 <printf>
    exit(1);
    2ea0:	4505                	li	a0,1
    2ea2:	6cf010ef          	jal	4d70 <exit>
    printf("%s: open dd/dd/ffff failed\n", s);
    2ea6:	85ca                	mv	a1,s2
    2ea8:	00004517          	auipc	a0,0x4
    2eac:	83050513          	addi	a0,a0,-2000 # 66d8 <malloc+0x1484>
    2eb0:	2f0020ef          	jal	51a0 <printf>
    exit(1);
    2eb4:	4505                	li	a0,1
    2eb6:	6bb010ef          	jal	4d70 <exit>
    printf("%s: read dd/dd/ffff wrong len\n", s);
    2eba:	85ca                	mv	a1,s2
    2ebc:	00004517          	auipc	a0,0x4
    2ec0:	83c50513          	addi	a0,a0,-1988 # 66f8 <malloc+0x14a4>
    2ec4:	2dc020ef          	jal	51a0 <printf>
    exit(1);
    2ec8:	4505                	li	a0,1
    2eca:	6a7010ef          	jal	4d70 <exit>
    printf("%s: open (unlinked) dd/dd/ff succeeded!\n", s);
    2ece:	85ca                	mv	a1,s2
    2ed0:	00004517          	auipc	a0,0x4
    2ed4:	84850513          	addi	a0,a0,-1976 # 6718 <malloc+0x14c4>
    2ed8:	2c8020ef          	jal	51a0 <printf>
    exit(1);
    2edc:	4505                	li	a0,1
    2ede:	693010ef          	jal	4d70 <exit>
    printf("%s: create dd/ff/ff succeeded!\n", s);
    2ee2:	85ca                	mv	a1,s2
    2ee4:	00004517          	auipc	a0,0x4
    2ee8:	87450513          	addi	a0,a0,-1932 # 6758 <malloc+0x1504>
    2eec:	2b4020ef          	jal	51a0 <printf>
    exit(1);
    2ef0:	4505                	li	a0,1
    2ef2:	67f010ef          	jal	4d70 <exit>
    printf("%s: create dd/xx/ff succeeded!\n", s);
    2ef6:	85ca                	mv	a1,s2
    2ef8:	00004517          	auipc	a0,0x4
    2efc:	89050513          	addi	a0,a0,-1904 # 6788 <malloc+0x1534>
    2f00:	2a0020ef          	jal	51a0 <printf>
    exit(1);
    2f04:	4505                	li	a0,1
    2f06:	66b010ef          	jal	4d70 <exit>
    printf("%s: create dd succeeded!\n", s);
    2f0a:	85ca                	mv	a1,s2
    2f0c:	00004517          	auipc	a0,0x4
    2f10:	89c50513          	addi	a0,a0,-1892 # 67a8 <malloc+0x1554>
    2f14:	28c020ef          	jal	51a0 <printf>
    exit(1);
    2f18:	4505                	li	a0,1
    2f1a:	657010ef          	jal	4d70 <exit>
    printf("%s: open dd rdwr succeeded!\n", s);
    2f1e:	85ca                	mv	a1,s2
    2f20:	00004517          	auipc	a0,0x4
    2f24:	8a850513          	addi	a0,a0,-1880 # 67c8 <malloc+0x1574>
    2f28:	278020ef          	jal	51a0 <printf>
    exit(1);
    2f2c:	4505                	li	a0,1
    2f2e:	643010ef          	jal	4d70 <exit>
    printf("%s: open dd wronly succeeded!\n", s);
    2f32:	85ca                	mv	a1,s2
    2f34:	00004517          	auipc	a0,0x4
    2f38:	8b450513          	addi	a0,a0,-1868 # 67e8 <malloc+0x1594>
    2f3c:	264020ef          	jal	51a0 <printf>
    exit(1);
    2f40:	4505                	li	a0,1
    2f42:	62f010ef          	jal	4d70 <exit>
    printf("%s: link dd/ff/ff dd/dd/xx succeeded!\n", s);
    2f46:	85ca                	mv	a1,s2
    2f48:	00004517          	auipc	a0,0x4
    2f4c:	8d050513          	addi	a0,a0,-1840 # 6818 <malloc+0x15c4>
    2f50:	250020ef          	jal	51a0 <printf>
    exit(1);
    2f54:	4505                	li	a0,1
    2f56:	61b010ef          	jal	4d70 <exit>
    printf("%s: link dd/xx/ff dd/dd/xx succeeded!\n", s);
    2f5a:	85ca                	mv	a1,s2
    2f5c:	00004517          	auipc	a0,0x4
    2f60:	8e450513          	addi	a0,a0,-1820 # 6840 <malloc+0x15ec>
    2f64:	23c020ef          	jal	51a0 <printf>
    exit(1);
    2f68:	4505                	li	a0,1
    2f6a:	607010ef          	jal	4d70 <exit>
    printf("%s: link dd/ff dd/dd/ffff succeeded!\n", s);
    2f6e:	85ca                	mv	a1,s2
    2f70:	00004517          	auipc	a0,0x4
    2f74:	8f850513          	addi	a0,a0,-1800 # 6868 <malloc+0x1614>
    2f78:	228020ef          	jal	51a0 <printf>
    exit(1);
    2f7c:	4505                	li	a0,1
    2f7e:	5f3010ef          	jal	4d70 <exit>
    printf("%s: mkdir dd/ff/ff succeeded!\n", s);
    2f82:	85ca                	mv	a1,s2
    2f84:	00004517          	auipc	a0,0x4
    2f88:	90c50513          	addi	a0,a0,-1780 # 6890 <malloc+0x163c>
    2f8c:	214020ef          	jal	51a0 <printf>
    exit(1);
    2f90:	4505                	li	a0,1
    2f92:	5df010ef          	jal	4d70 <exit>
    printf("%s: mkdir dd/xx/ff succeeded!\n", s);
    2f96:	85ca                	mv	a1,s2
    2f98:	00004517          	auipc	a0,0x4
    2f9c:	91850513          	addi	a0,a0,-1768 # 68b0 <malloc+0x165c>
    2fa0:	200020ef          	jal	51a0 <printf>
    exit(1);
    2fa4:	4505                	li	a0,1
    2fa6:	5cb010ef          	jal	4d70 <exit>
    printf("%s: mkdir dd/dd/ffff succeeded!\n", s);
    2faa:	85ca                	mv	a1,s2
    2fac:	00004517          	auipc	a0,0x4
    2fb0:	92450513          	addi	a0,a0,-1756 # 68d0 <malloc+0x167c>
    2fb4:	1ec020ef          	jal	51a0 <printf>
    exit(1);
    2fb8:	4505                	li	a0,1
    2fba:	5b7010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/xx/ff succeeded!\n", s);
    2fbe:	85ca                	mv	a1,s2
    2fc0:	00004517          	auipc	a0,0x4
    2fc4:	93850513          	addi	a0,a0,-1736 # 68f8 <malloc+0x16a4>
    2fc8:	1d8020ef          	jal	51a0 <printf>
    exit(1);
    2fcc:	4505                	li	a0,1
    2fce:	5a3010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/ff/ff succeeded!\n", s);
    2fd2:	85ca                	mv	a1,s2
    2fd4:	00004517          	auipc	a0,0x4
    2fd8:	94450513          	addi	a0,a0,-1724 # 6918 <malloc+0x16c4>
    2fdc:	1c4020ef          	jal	51a0 <printf>
    exit(1);
    2fe0:	4505                	li	a0,1
    2fe2:	58f010ef          	jal	4d70 <exit>
    printf("%s: chdir dd/ff succeeded!\n", s);
    2fe6:	85ca                	mv	a1,s2
    2fe8:	00004517          	auipc	a0,0x4
    2fec:	95050513          	addi	a0,a0,-1712 # 6938 <malloc+0x16e4>
    2ff0:	1b0020ef          	jal	51a0 <printf>
    exit(1);
    2ff4:	4505                	li	a0,1
    2ff6:	57b010ef          	jal	4d70 <exit>
    printf("%s: chdir dd/xx succeeded!\n", s);
    2ffa:	85ca                	mv	a1,s2
    2ffc:	00004517          	auipc	a0,0x4
    3000:	96450513          	addi	a0,a0,-1692 # 6960 <malloc+0x170c>
    3004:	19c020ef          	jal	51a0 <printf>
    exit(1);
    3008:	4505                	li	a0,1
    300a:	567010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/dd/ff failed\n", s);
    300e:	85ca                	mv	a1,s2
    3010:	00003517          	auipc	a0,0x3
    3014:	5e050513          	addi	a0,a0,1504 # 65f0 <malloc+0x139c>
    3018:	188020ef          	jal	51a0 <printf>
    exit(1);
    301c:	4505                	li	a0,1
    301e:	553010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/ff failed\n", s);
    3022:	85ca                	mv	a1,s2
    3024:	00004517          	auipc	a0,0x4
    3028:	95c50513          	addi	a0,a0,-1700 # 6980 <malloc+0x172c>
    302c:	174020ef          	jal	51a0 <printf>
    exit(1);
    3030:	4505                	li	a0,1
    3032:	53f010ef          	jal	4d70 <exit>
    printf("%s: unlink non-empty dd succeeded!\n", s);
    3036:	85ca                	mv	a1,s2
    3038:	00004517          	auipc	a0,0x4
    303c:	96850513          	addi	a0,a0,-1688 # 69a0 <malloc+0x174c>
    3040:	160020ef          	jal	51a0 <printf>
    exit(1);
    3044:	4505                	li	a0,1
    3046:	52b010ef          	jal	4d70 <exit>
    printf("%s: unlink dd/dd failed\n", s);
    304a:	85ca                	mv	a1,s2
    304c:	00004517          	auipc	a0,0x4
    3050:	98450513          	addi	a0,a0,-1660 # 69d0 <malloc+0x177c>
    3054:	14c020ef          	jal	51a0 <printf>
    exit(1);
    3058:	4505                	li	a0,1
    305a:	517010ef          	jal	4d70 <exit>
    printf("%s: unlink dd failed\n", s);
    305e:	85ca                	mv	a1,s2
    3060:	00004517          	auipc	a0,0x4
    3064:	99050513          	addi	a0,a0,-1648 # 69f0 <malloc+0x179c>
    3068:	138020ef          	jal	51a0 <printf>
    exit(1);
    306c:	4505                	li	a0,1
    306e:	503010ef          	jal	4d70 <exit>

0000000000003072 <rmdot>:
{
    3072:	1101                	addi	sp,sp,-32
    3074:	ec06                	sd	ra,24(sp)
    3076:	e822                	sd	s0,16(sp)
    3078:	e426                	sd	s1,8(sp)
    307a:	1000                	addi	s0,sp,32
    307c:	84aa                	mv	s1,a0
  if(mkdir("dots") != 0){
    307e:	00004517          	auipc	a0,0x4
    3082:	98a50513          	addi	a0,a0,-1654 # 6a08 <malloc+0x17b4>
    3086:	553010ef          	jal	4dd8 <mkdir>
    308a:	e53d                	bnez	a0,30f8 <rmdot+0x86>
  if(chdir("dots") != 0){
    308c:	00004517          	auipc	a0,0x4
    3090:	97c50513          	addi	a0,a0,-1668 # 6a08 <malloc+0x17b4>
    3094:	54d010ef          	jal	4de0 <chdir>
    3098:	e935                	bnez	a0,310c <rmdot+0x9a>
  if(unlink(".") == 0){
    309a:	00003517          	auipc	a0,0x3
    309e:	9d650513          	addi	a0,a0,-1578 # 5a70 <malloc+0x81c>
    30a2:	51f010ef          	jal	4dc0 <unlink>
    30a6:	cd2d                	beqz	a0,3120 <rmdot+0xae>
  if(unlink("..") == 0){
    30a8:	00003517          	auipc	a0,0x3
    30ac:	3b050513          	addi	a0,a0,944 # 6458 <malloc+0x1204>
    30b0:	511010ef          	jal	4dc0 <unlink>
    30b4:	c141                	beqz	a0,3134 <rmdot+0xc2>
  if(chdir("/") != 0){
    30b6:	00003517          	auipc	a0,0x3
    30ba:	34a50513          	addi	a0,a0,842 # 6400 <malloc+0x11ac>
    30be:	523010ef          	jal	4de0 <chdir>
    30c2:	e159                	bnez	a0,3148 <rmdot+0xd6>
  if(unlink("dots/.") == 0){
    30c4:	00004517          	auipc	a0,0x4
    30c8:	9ac50513          	addi	a0,a0,-1620 # 6a70 <malloc+0x181c>
    30cc:	4f5010ef          	jal	4dc0 <unlink>
    30d0:	c551                	beqz	a0,315c <rmdot+0xea>
  if(unlink("dots/..") == 0){
    30d2:	00004517          	auipc	a0,0x4
    30d6:	9c650513          	addi	a0,a0,-1594 # 6a98 <malloc+0x1844>
    30da:	4e7010ef          	jal	4dc0 <unlink>
    30de:	c949                	beqz	a0,3170 <rmdot+0xfe>
  if(unlink("dots") != 0){
    30e0:	00004517          	auipc	a0,0x4
    30e4:	92850513          	addi	a0,a0,-1752 # 6a08 <malloc+0x17b4>
    30e8:	4d9010ef          	jal	4dc0 <unlink>
    30ec:	ed41                	bnez	a0,3184 <rmdot+0x112>
}
    30ee:	60e2                	ld	ra,24(sp)
    30f0:	6442                	ld	s0,16(sp)
    30f2:	64a2                	ld	s1,8(sp)
    30f4:	6105                	addi	sp,sp,32
    30f6:	8082                	ret
    printf("%s: mkdir dots failed\n", s);
    30f8:	85a6                	mv	a1,s1
    30fa:	00004517          	auipc	a0,0x4
    30fe:	91650513          	addi	a0,a0,-1770 # 6a10 <malloc+0x17bc>
    3102:	09e020ef          	jal	51a0 <printf>
    exit(1);
    3106:	4505                	li	a0,1
    3108:	469010ef          	jal	4d70 <exit>
    printf("%s: chdir dots failed\n", s);
    310c:	85a6                	mv	a1,s1
    310e:	00004517          	auipc	a0,0x4
    3112:	91a50513          	addi	a0,a0,-1766 # 6a28 <malloc+0x17d4>
    3116:	08a020ef          	jal	51a0 <printf>
    exit(1);
    311a:	4505                	li	a0,1
    311c:	455010ef          	jal	4d70 <exit>
    printf("%s: rm . worked!\n", s);
    3120:	85a6                	mv	a1,s1
    3122:	00004517          	auipc	a0,0x4
    3126:	91e50513          	addi	a0,a0,-1762 # 6a40 <malloc+0x17ec>
    312a:	076020ef          	jal	51a0 <printf>
    exit(1);
    312e:	4505                	li	a0,1
    3130:	441010ef          	jal	4d70 <exit>
    printf("%s: rm .. worked!\n", s);
    3134:	85a6                	mv	a1,s1
    3136:	00004517          	auipc	a0,0x4
    313a:	92250513          	addi	a0,a0,-1758 # 6a58 <malloc+0x1804>
    313e:	062020ef          	jal	51a0 <printf>
    exit(1);
    3142:	4505                	li	a0,1
    3144:	42d010ef          	jal	4d70 <exit>
    printf("%s: chdir / failed\n", s);
    3148:	85a6                	mv	a1,s1
    314a:	00003517          	auipc	a0,0x3
    314e:	2be50513          	addi	a0,a0,702 # 6408 <malloc+0x11b4>
    3152:	04e020ef          	jal	51a0 <printf>
    exit(1);
    3156:	4505                	li	a0,1
    3158:	419010ef          	jal	4d70 <exit>
    printf("%s: unlink dots/. worked!\n", s);
    315c:	85a6                	mv	a1,s1
    315e:	00004517          	auipc	a0,0x4
    3162:	91a50513          	addi	a0,a0,-1766 # 6a78 <malloc+0x1824>
    3166:	03a020ef          	jal	51a0 <printf>
    exit(1);
    316a:	4505                	li	a0,1
    316c:	405010ef          	jal	4d70 <exit>
    printf("%s: unlink dots/.. worked!\n", s);
    3170:	85a6                	mv	a1,s1
    3172:	00004517          	auipc	a0,0x4
    3176:	92e50513          	addi	a0,a0,-1746 # 6aa0 <malloc+0x184c>
    317a:	026020ef          	jal	51a0 <printf>
    exit(1);
    317e:	4505                	li	a0,1
    3180:	3f1010ef          	jal	4d70 <exit>
    printf("%s: unlink dots failed!\n", s);
    3184:	85a6                	mv	a1,s1
    3186:	00004517          	auipc	a0,0x4
    318a:	93a50513          	addi	a0,a0,-1734 # 6ac0 <malloc+0x186c>
    318e:	012020ef          	jal	51a0 <printf>
    exit(1);
    3192:	4505                	li	a0,1
    3194:	3dd010ef          	jal	4d70 <exit>

0000000000003198 <dirfile>:
{
    3198:	1101                	addi	sp,sp,-32
    319a:	ec06                	sd	ra,24(sp)
    319c:	e822                	sd	s0,16(sp)
    319e:	e426                	sd	s1,8(sp)
    31a0:	e04a                	sd	s2,0(sp)
    31a2:	1000                	addi	s0,sp,32
    31a4:	892a                	mv	s2,a0
  fd = open("dirfile", O_CREATE);
    31a6:	20000593          	li	a1,512
    31aa:	00004517          	auipc	a0,0x4
    31ae:	93650513          	addi	a0,a0,-1738 # 6ae0 <malloc+0x188c>
    31b2:	3ff010ef          	jal	4db0 <open>
  if(fd < 0){
    31b6:	0c054563          	bltz	a0,3280 <dirfile+0xe8>
  close(fd);
    31ba:	3df010ef          	jal	4d98 <close>
  if(chdir("dirfile") == 0){
    31be:	00004517          	auipc	a0,0x4
    31c2:	92250513          	addi	a0,a0,-1758 # 6ae0 <malloc+0x188c>
    31c6:	41b010ef          	jal	4de0 <chdir>
    31ca:	c569                	beqz	a0,3294 <dirfile+0xfc>
  fd = open("dirfile/xx", 0);
    31cc:	4581                	li	a1,0
    31ce:	00004517          	auipc	a0,0x4
    31d2:	95a50513          	addi	a0,a0,-1702 # 6b28 <malloc+0x18d4>
    31d6:	3db010ef          	jal	4db0 <open>
  if(fd >= 0){
    31da:	0c055763          	bgez	a0,32a8 <dirfile+0x110>
  fd = open("dirfile/xx", O_CREATE);
    31de:	20000593          	li	a1,512
    31e2:	00004517          	auipc	a0,0x4
    31e6:	94650513          	addi	a0,a0,-1722 # 6b28 <malloc+0x18d4>
    31ea:	3c7010ef          	jal	4db0 <open>
  if(fd >= 0){
    31ee:	0c055763          	bgez	a0,32bc <dirfile+0x124>
  if(mkdir("dirfile/xx") == 0){
    31f2:	00004517          	auipc	a0,0x4
    31f6:	93650513          	addi	a0,a0,-1738 # 6b28 <malloc+0x18d4>
    31fa:	3df010ef          	jal	4dd8 <mkdir>
    31fe:	0c050963          	beqz	a0,32d0 <dirfile+0x138>
  if(unlink("dirfile/xx") == 0){
    3202:	00004517          	auipc	a0,0x4
    3206:	92650513          	addi	a0,a0,-1754 # 6b28 <malloc+0x18d4>
    320a:	3b7010ef          	jal	4dc0 <unlink>
    320e:	0c050b63          	beqz	a0,32e4 <dirfile+0x14c>
  if(link("README", "dirfile/xx") == 0){
    3212:	00004597          	auipc	a1,0x4
    3216:	91658593          	addi	a1,a1,-1770 # 6b28 <malloc+0x18d4>
    321a:	00002517          	auipc	a0,0x2
    321e:	34650513          	addi	a0,a0,838 # 5560 <malloc+0x30c>
    3222:	3af010ef          	jal	4dd0 <link>
    3226:	0c050963          	beqz	a0,32f8 <dirfile+0x160>
  if(unlink("dirfile") != 0){
    322a:	00004517          	auipc	a0,0x4
    322e:	8b650513          	addi	a0,a0,-1866 # 6ae0 <malloc+0x188c>
    3232:	38f010ef          	jal	4dc0 <unlink>
    3236:	0c051b63          	bnez	a0,330c <dirfile+0x174>
  fd = open(".", O_RDWR);
    323a:	4589                	li	a1,2
    323c:	00003517          	auipc	a0,0x3
    3240:	83450513          	addi	a0,a0,-1996 # 5a70 <malloc+0x81c>
    3244:	36d010ef          	jal	4db0 <open>
  if(fd >= 0){
    3248:	0c055c63          	bgez	a0,3320 <dirfile+0x188>
  fd = open(".", 0);
    324c:	4581                	li	a1,0
    324e:	00003517          	auipc	a0,0x3
    3252:	82250513          	addi	a0,a0,-2014 # 5a70 <malloc+0x81c>
    3256:	35b010ef          	jal	4db0 <open>
    325a:	84aa                	mv	s1,a0
  if(write(fd, "x", 1) > 0){
    325c:	4605                	li	a2,1
    325e:	00002597          	auipc	a1,0x2
    3262:	19a58593          	addi	a1,a1,410 # 53f8 <malloc+0x1a4>
    3266:	32b010ef          	jal	4d90 <write>
    326a:	0ca04563          	bgtz	a0,3334 <dirfile+0x19c>
  close(fd);
    326e:	8526                	mv	a0,s1
    3270:	329010ef          	jal	4d98 <close>
}
    3274:	60e2                	ld	ra,24(sp)
    3276:	6442                	ld	s0,16(sp)
    3278:	64a2                	ld	s1,8(sp)
    327a:	6902                	ld	s2,0(sp)
    327c:	6105                	addi	sp,sp,32
    327e:	8082                	ret
    printf("%s: create dirfile failed\n", s);
    3280:	85ca                	mv	a1,s2
    3282:	00004517          	auipc	a0,0x4
    3286:	86650513          	addi	a0,a0,-1946 # 6ae8 <malloc+0x1894>
    328a:	717010ef          	jal	51a0 <printf>
    exit(1);
    328e:	4505                	li	a0,1
    3290:	2e1010ef          	jal	4d70 <exit>
    printf("%s: chdir dirfile succeeded!\n", s);
    3294:	85ca                	mv	a1,s2
    3296:	00004517          	auipc	a0,0x4
    329a:	87250513          	addi	a0,a0,-1934 # 6b08 <malloc+0x18b4>
    329e:	703010ef          	jal	51a0 <printf>
    exit(1);
    32a2:	4505                	li	a0,1
    32a4:	2cd010ef          	jal	4d70 <exit>
    printf("%s: create dirfile/xx succeeded!\n", s);
    32a8:	85ca                	mv	a1,s2
    32aa:	00004517          	auipc	a0,0x4
    32ae:	88e50513          	addi	a0,a0,-1906 # 6b38 <malloc+0x18e4>
    32b2:	6ef010ef          	jal	51a0 <printf>
    exit(1);
    32b6:	4505                	li	a0,1
    32b8:	2b9010ef          	jal	4d70 <exit>
    printf("%s: create dirfile/xx succeeded!\n", s);
    32bc:	85ca                	mv	a1,s2
    32be:	00004517          	auipc	a0,0x4
    32c2:	87a50513          	addi	a0,a0,-1926 # 6b38 <malloc+0x18e4>
    32c6:	6db010ef          	jal	51a0 <printf>
    exit(1);
    32ca:	4505                	li	a0,1
    32cc:	2a5010ef          	jal	4d70 <exit>
    printf("%s: mkdir dirfile/xx succeeded!\n", s);
    32d0:	85ca                	mv	a1,s2
    32d2:	00004517          	auipc	a0,0x4
    32d6:	88e50513          	addi	a0,a0,-1906 # 6b60 <malloc+0x190c>
    32da:	6c7010ef          	jal	51a0 <printf>
    exit(1);
    32de:	4505                	li	a0,1
    32e0:	291010ef          	jal	4d70 <exit>
    printf("%s: unlink dirfile/xx succeeded!\n", s);
    32e4:	85ca                	mv	a1,s2
    32e6:	00004517          	auipc	a0,0x4
    32ea:	8a250513          	addi	a0,a0,-1886 # 6b88 <malloc+0x1934>
    32ee:	6b3010ef          	jal	51a0 <printf>
    exit(1);
    32f2:	4505                	li	a0,1
    32f4:	27d010ef          	jal	4d70 <exit>
    printf("%s: link to dirfile/xx succeeded!\n", s);
    32f8:	85ca                	mv	a1,s2
    32fa:	00004517          	auipc	a0,0x4
    32fe:	8b650513          	addi	a0,a0,-1866 # 6bb0 <malloc+0x195c>
    3302:	69f010ef          	jal	51a0 <printf>
    exit(1);
    3306:	4505                	li	a0,1
    3308:	269010ef          	jal	4d70 <exit>
    printf("%s: unlink dirfile failed!\n", s);
    330c:	85ca                	mv	a1,s2
    330e:	00004517          	auipc	a0,0x4
    3312:	8ca50513          	addi	a0,a0,-1846 # 6bd8 <malloc+0x1984>
    3316:	68b010ef          	jal	51a0 <printf>
    exit(1);
    331a:	4505                	li	a0,1
    331c:	255010ef          	jal	4d70 <exit>
    printf("%s: open . for writing succeeded!\n", s);
    3320:	85ca                	mv	a1,s2
    3322:	00004517          	auipc	a0,0x4
    3326:	8d650513          	addi	a0,a0,-1834 # 6bf8 <malloc+0x19a4>
    332a:	677010ef          	jal	51a0 <printf>
    exit(1);
    332e:	4505                	li	a0,1
    3330:	241010ef          	jal	4d70 <exit>
    printf("%s: write . succeeded!\n", s);
    3334:	85ca                	mv	a1,s2
    3336:	00004517          	auipc	a0,0x4
    333a:	8ea50513          	addi	a0,a0,-1814 # 6c20 <malloc+0x19cc>
    333e:	663010ef          	jal	51a0 <printf>
    exit(1);
    3342:	4505                	li	a0,1
    3344:	22d010ef          	jal	4d70 <exit>

0000000000003348 <iref>:
{
    3348:	7139                	addi	sp,sp,-64
    334a:	fc06                	sd	ra,56(sp)
    334c:	f822                	sd	s0,48(sp)
    334e:	f426                	sd	s1,40(sp)
    3350:	f04a                	sd	s2,32(sp)
    3352:	ec4e                	sd	s3,24(sp)
    3354:	e852                	sd	s4,16(sp)
    3356:	e456                	sd	s5,8(sp)
    3358:	e05a                	sd	s6,0(sp)
    335a:	0080                	addi	s0,sp,64
    335c:	8b2a                	mv	s6,a0
    335e:	03300913          	li	s2,51
    if(mkdir("irefd") != 0){
    3362:	00004a17          	auipc	s4,0x4
    3366:	8d6a0a13          	addi	s4,s4,-1834 # 6c38 <malloc+0x19e4>
    mkdir("");
    336a:	00003497          	auipc	s1,0x3
    336e:	3d648493          	addi	s1,s1,982 # 6740 <malloc+0x14ec>
    link("README", "");
    3372:	00002a97          	auipc	s5,0x2
    3376:	1eea8a93          	addi	s5,s5,494 # 5560 <malloc+0x30c>
    fd = open("xx", O_CREATE);
    337a:	00003997          	auipc	s3,0x3
    337e:	7b698993          	addi	s3,s3,1974 # 6b30 <malloc+0x18dc>
    3382:	a835                	j	33be <iref+0x76>
      printf("%s: mkdir irefd failed\n", s);
    3384:	85da                	mv	a1,s6
    3386:	00004517          	auipc	a0,0x4
    338a:	8ba50513          	addi	a0,a0,-1862 # 6c40 <malloc+0x19ec>
    338e:	613010ef          	jal	51a0 <printf>
      exit(1);
    3392:	4505                	li	a0,1
    3394:	1dd010ef          	jal	4d70 <exit>
      printf("%s: chdir irefd failed\n", s);
    3398:	85da                	mv	a1,s6
    339a:	00004517          	auipc	a0,0x4
    339e:	8be50513          	addi	a0,a0,-1858 # 6c58 <malloc+0x1a04>
    33a2:	5ff010ef          	jal	51a0 <printf>
      exit(1);
    33a6:	4505                	li	a0,1
    33a8:	1c9010ef          	jal	4d70 <exit>
      close(fd);
    33ac:	1ed010ef          	jal	4d98 <close>
    33b0:	a82d                	j	33ea <iref+0xa2>
    unlink("xx");
    33b2:	854e                	mv	a0,s3
    33b4:	20d010ef          	jal	4dc0 <unlink>
  for(i = 0; i < NINODE + 1; i++){
    33b8:	397d                	addiw	s2,s2,-1
    33ba:	04090263          	beqz	s2,33fe <iref+0xb6>
    if(mkdir("irefd") != 0){
    33be:	8552                	mv	a0,s4
    33c0:	219010ef          	jal	4dd8 <mkdir>
    33c4:	f161                	bnez	a0,3384 <iref+0x3c>
    if(chdir("irefd") != 0){
    33c6:	8552                	mv	a0,s4
    33c8:	219010ef          	jal	4de0 <chdir>
    33cc:	f571                	bnez	a0,3398 <iref+0x50>
    mkdir("");
    33ce:	8526                	mv	a0,s1
    33d0:	209010ef          	jal	4dd8 <mkdir>
    link("README", "");
    33d4:	85a6                	mv	a1,s1
    33d6:	8556                	mv	a0,s5
    33d8:	1f9010ef          	jal	4dd0 <link>
    fd = open("", O_CREATE);
    33dc:	20000593          	li	a1,512
    33e0:	8526                	mv	a0,s1
    33e2:	1cf010ef          	jal	4db0 <open>
    if(fd >= 0)
    33e6:	fc0553e3          	bgez	a0,33ac <iref+0x64>
    fd = open("xx", O_CREATE);
    33ea:	20000593          	li	a1,512
    33ee:	854e                	mv	a0,s3
    33f0:	1c1010ef          	jal	4db0 <open>
    if(fd >= 0)
    33f4:	fa054fe3          	bltz	a0,33b2 <iref+0x6a>
      close(fd);
    33f8:	1a1010ef          	jal	4d98 <close>
    33fc:	bf5d                	j	33b2 <iref+0x6a>
    33fe:	03300493          	li	s1,51
    chdir("..");
    3402:	00003997          	auipc	s3,0x3
    3406:	05698993          	addi	s3,s3,86 # 6458 <malloc+0x1204>
    unlink("irefd");
    340a:	00004917          	auipc	s2,0x4
    340e:	82e90913          	addi	s2,s2,-2002 # 6c38 <malloc+0x19e4>
    chdir("..");
    3412:	854e                	mv	a0,s3
    3414:	1cd010ef          	jal	4de0 <chdir>
    unlink("irefd");
    3418:	854a                	mv	a0,s2
    341a:	1a7010ef          	jal	4dc0 <unlink>
  for(i = 0; i < NINODE + 1; i++){
    341e:	34fd                	addiw	s1,s1,-1
    3420:	f8ed                	bnez	s1,3412 <iref+0xca>
  chdir("/");
    3422:	00003517          	auipc	a0,0x3
    3426:	fde50513          	addi	a0,a0,-34 # 6400 <malloc+0x11ac>
    342a:	1b7010ef          	jal	4de0 <chdir>
}
    342e:	70e2                	ld	ra,56(sp)
    3430:	7442                	ld	s0,48(sp)
    3432:	74a2                	ld	s1,40(sp)
    3434:	7902                	ld	s2,32(sp)
    3436:	69e2                	ld	s3,24(sp)
    3438:	6a42                	ld	s4,16(sp)
    343a:	6aa2                	ld	s5,8(sp)
    343c:	6b02                	ld	s6,0(sp)
    343e:	6121                	addi	sp,sp,64
    3440:	8082                	ret

0000000000003442 <openiputtest>:
{
    3442:	7179                	addi	sp,sp,-48
    3444:	f406                	sd	ra,40(sp)
    3446:	f022                	sd	s0,32(sp)
    3448:	ec26                	sd	s1,24(sp)
    344a:	1800                	addi	s0,sp,48
    344c:	84aa                	mv	s1,a0
  if(mkdir("oidir") < 0){
    344e:	00004517          	auipc	a0,0x4
    3452:	82250513          	addi	a0,a0,-2014 # 6c70 <malloc+0x1a1c>
    3456:	183010ef          	jal	4dd8 <mkdir>
    345a:	02054a63          	bltz	a0,348e <openiputtest+0x4c>
  pid = fork();
    345e:	10b010ef          	jal	4d68 <fork>
  if(pid < 0){
    3462:	04054063          	bltz	a0,34a2 <openiputtest+0x60>
  if(pid == 0){
    3466:	e939                	bnez	a0,34bc <openiputtest+0x7a>
    int fd = open("oidir", O_RDWR);
    3468:	4589                	li	a1,2
    346a:	00004517          	auipc	a0,0x4
    346e:	80650513          	addi	a0,a0,-2042 # 6c70 <malloc+0x1a1c>
    3472:	13f010ef          	jal	4db0 <open>
    if(fd >= 0){
    3476:	04054063          	bltz	a0,34b6 <openiputtest+0x74>
      printf("%s: open directory for write succeeded\n", s);
    347a:	85a6                	mv	a1,s1
    347c:	00004517          	auipc	a0,0x4
    3480:	81450513          	addi	a0,a0,-2028 # 6c90 <malloc+0x1a3c>
    3484:	51d010ef          	jal	51a0 <printf>
      exit(1);
    3488:	4505                	li	a0,1
    348a:	0e7010ef          	jal	4d70 <exit>
    printf("%s: mkdir oidir failed\n", s);
    348e:	85a6                	mv	a1,s1
    3490:	00003517          	auipc	a0,0x3
    3494:	7e850513          	addi	a0,a0,2024 # 6c78 <malloc+0x1a24>
    3498:	509010ef          	jal	51a0 <printf>
    exit(1);
    349c:	4505                	li	a0,1
    349e:	0d3010ef          	jal	4d70 <exit>
    printf("%s: fork failed\n", s);
    34a2:	85a6                	mv	a1,s1
    34a4:	00002517          	auipc	a0,0x2
    34a8:	77450513          	addi	a0,a0,1908 # 5c18 <malloc+0x9c4>
    34ac:	4f5010ef          	jal	51a0 <printf>
    exit(1);
    34b0:	4505                	li	a0,1
    34b2:	0bf010ef          	jal	4d70 <exit>
    exit(0);
    34b6:	4501                	li	a0,0
    34b8:	0b9010ef          	jal	4d70 <exit>
  pause(1);
    34bc:	4505                	li	a0,1
    34be:	143010ef          	jal	4e00 <pause>
  if(unlink("oidir") != 0){
    34c2:	00003517          	auipc	a0,0x3
    34c6:	7ae50513          	addi	a0,a0,1966 # 6c70 <malloc+0x1a1c>
    34ca:	0f7010ef          	jal	4dc0 <unlink>
    34ce:	c919                	beqz	a0,34e4 <openiputtest+0xa2>
    printf("%s: unlink failed\n", s);
    34d0:	85a6                	mv	a1,s1
    34d2:	00003517          	auipc	a0,0x3
    34d6:	93650513          	addi	a0,a0,-1738 # 5e08 <malloc+0xbb4>
    34da:	4c7010ef          	jal	51a0 <printf>
    exit(1);
    34de:	4505                	li	a0,1
    34e0:	091010ef          	jal	4d70 <exit>
  wait(&xstatus);
    34e4:	fdc40513          	addi	a0,s0,-36
    34e8:	091010ef          	jal	4d78 <wait>
  exit(xstatus);
    34ec:	fdc42503          	lw	a0,-36(s0)
    34f0:	081010ef          	jal	4d70 <exit>

00000000000034f4 <forkforkfork>:
{
    34f4:	1101                	addi	sp,sp,-32
    34f6:	ec06                	sd	ra,24(sp)
    34f8:	e822                	sd	s0,16(sp)
    34fa:	e426                	sd	s1,8(sp)
    34fc:	1000                	addi	s0,sp,32
    34fe:	84aa                	mv	s1,a0
  unlink("stopforking");
    3500:	00003517          	auipc	a0,0x3
    3504:	7b850513          	addi	a0,a0,1976 # 6cb8 <malloc+0x1a64>
    3508:	0b9010ef          	jal	4dc0 <unlink>
  int pid = fork();
    350c:	05d010ef          	jal	4d68 <fork>
  if(pid < 0){
    3510:	02054b63          	bltz	a0,3546 <forkforkfork+0x52>
  if(pid == 0){
    3514:	c139                	beqz	a0,355a <forkforkfork+0x66>
  pause(20); // two seconds
    3516:	4551                	li	a0,20
    3518:	0e9010ef          	jal	4e00 <pause>
  close(open("stopforking", O_CREATE|O_RDWR));
    351c:	20200593          	li	a1,514
    3520:	00003517          	auipc	a0,0x3
    3524:	79850513          	addi	a0,a0,1944 # 6cb8 <malloc+0x1a64>
    3528:	089010ef          	jal	4db0 <open>
    352c:	06d010ef          	jal	4d98 <close>
  wait(0);
    3530:	4501                	li	a0,0
    3532:	047010ef          	jal	4d78 <wait>
  pause(10); // one second
    3536:	4529                	li	a0,10
    3538:	0c9010ef          	jal	4e00 <pause>
}
    353c:	60e2                	ld	ra,24(sp)
    353e:	6442                	ld	s0,16(sp)
    3540:	64a2                	ld	s1,8(sp)
    3542:	6105                	addi	sp,sp,32
    3544:	8082                	ret
    printf("%s: fork failed", s);
    3546:	85a6                	mv	a1,s1
    3548:	00003517          	auipc	a0,0x3
    354c:	89050513          	addi	a0,a0,-1904 # 5dd8 <malloc+0xb84>
    3550:	451010ef          	jal	51a0 <printf>
    exit(1);
    3554:	4505                	li	a0,1
    3556:	01b010ef          	jal	4d70 <exit>
      int fd = open("stopforking", 0);
    355a:	00003497          	auipc	s1,0x3
    355e:	75e48493          	addi	s1,s1,1886 # 6cb8 <malloc+0x1a64>
    3562:	4581                	li	a1,0
    3564:	8526                	mv	a0,s1
    3566:	04b010ef          	jal	4db0 <open>
      if(fd >= 0){
    356a:	02055163          	bgez	a0,358c <forkforkfork+0x98>
      if(fork() < 0){
    356e:	7fa010ef          	jal	4d68 <fork>
    3572:	fe0558e3          	bgez	a0,3562 <forkforkfork+0x6e>
        close(open("stopforking", O_CREATE|O_RDWR));
    3576:	20200593          	li	a1,514
    357a:	00003517          	auipc	a0,0x3
    357e:	73e50513          	addi	a0,a0,1854 # 6cb8 <malloc+0x1a64>
    3582:	02f010ef          	jal	4db0 <open>
    3586:	013010ef          	jal	4d98 <close>
    358a:	bfe1                	j	3562 <forkforkfork+0x6e>
        exit(0);
    358c:	4501                	li	a0,0
    358e:	7e2010ef          	jal	4d70 <exit>

0000000000003592 <killstatus>:
{
    3592:	7139                	addi	sp,sp,-64
    3594:	fc06                	sd	ra,56(sp)
    3596:	f822                	sd	s0,48(sp)
    3598:	f426                	sd	s1,40(sp)
    359a:	f04a                	sd	s2,32(sp)
    359c:	ec4e                	sd	s3,24(sp)
    359e:	e852                	sd	s4,16(sp)
    35a0:	0080                	addi	s0,sp,64
    35a2:	8a2a                	mv	s4,a0
    35a4:	06400913          	li	s2,100
    if(xst != -1) {
    35a8:	59fd                	li	s3,-1
    int pid1 = fork();
    35aa:	7be010ef          	jal	4d68 <fork>
    35ae:	84aa                	mv	s1,a0
    if(pid1 < 0){
    35b0:	02054763          	bltz	a0,35de <killstatus+0x4c>
    if(pid1 == 0){
    35b4:	cd1d                	beqz	a0,35f2 <killstatus+0x60>
    pause(1);
    35b6:	4505                	li	a0,1
    35b8:	049010ef          	jal	4e00 <pause>
    kill(pid1);
    35bc:	8526                	mv	a0,s1
    35be:	7e2010ef          	jal	4da0 <kill>
    wait(&xst);
    35c2:	fcc40513          	addi	a0,s0,-52
    35c6:	7b2010ef          	jal	4d78 <wait>
    if(xst != -1) {
    35ca:	fcc42783          	lw	a5,-52(s0)
    35ce:	03379563          	bne	a5,s3,35f8 <killstatus+0x66>
  for(int i = 0; i < 100; i++){
    35d2:	397d                	addiw	s2,s2,-1
    35d4:	fc091be3          	bnez	s2,35aa <killstatus+0x18>
  exit(0);
    35d8:	4501                	li	a0,0
    35da:	796010ef          	jal	4d70 <exit>
      printf("%s: fork failed\n", s);
    35de:	85d2                	mv	a1,s4
    35e0:	00002517          	auipc	a0,0x2
    35e4:	63850513          	addi	a0,a0,1592 # 5c18 <malloc+0x9c4>
    35e8:	3b9010ef          	jal	51a0 <printf>
      exit(1);
    35ec:	4505                	li	a0,1
    35ee:	782010ef          	jal	4d70 <exit>
        getpid();
    35f2:	7fe010ef          	jal	4df0 <getpid>
      while(1) {
    35f6:	bff5                	j	35f2 <killstatus+0x60>
       printf("%s: status should be -1\n", s);
    35f8:	85d2                	mv	a1,s4
    35fa:	00003517          	auipc	a0,0x3
    35fe:	6ce50513          	addi	a0,a0,1742 # 6cc8 <malloc+0x1a74>
    3602:	39f010ef          	jal	51a0 <printf>
       exit(1);
    3606:	4505                	li	a0,1
    3608:	768010ef          	jal	4d70 <exit>

000000000000360c <preempt>:
{
    360c:	7139                	addi	sp,sp,-64
    360e:	fc06                	sd	ra,56(sp)
    3610:	f822                	sd	s0,48(sp)
    3612:	f426                	sd	s1,40(sp)
    3614:	f04a                	sd	s2,32(sp)
    3616:	ec4e                	sd	s3,24(sp)
    3618:	e852                	sd	s4,16(sp)
    361a:	0080                	addi	s0,sp,64
    361c:	892a                	mv	s2,a0
  pid1 = fork();
    361e:	74a010ef          	jal	4d68 <fork>
  if(pid1 < 0) {
    3622:	00054563          	bltz	a0,362c <preempt+0x20>
    3626:	84aa                	mv	s1,a0
  if(pid1 == 0)
    3628:	ed01                	bnez	a0,3640 <preempt+0x34>
    for(;;)
    362a:	a001                	j	362a <preempt+0x1e>
    printf("%s: fork failed", s);
    362c:	85ca                	mv	a1,s2
    362e:	00002517          	auipc	a0,0x2
    3632:	7aa50513          	addi	a0,a0,1962 # 5dd8 <malloc+0xb84>
    3636:	36b010ef          	jal	51a0 <printf>
    exit(1);
    363a:	4505                	li	a0,1
    363c:	734010ef          	jal	4d70 <exit>
  pid2 = fork();
    3640:	728010ef          	jal	4d68 <fork>
    3644:	89aa                	mv	s3,a0
  if(pid2 < 0) {
    3646:	00054463          	bltz	a0,364e <preempt+0x42>
  if(pid2 == 0)
    364a:	ed01                	bnez	a0,3662 <preempt+0x56>
    for(;;)
    364c:	a001                	j	364c <preempt+0x40>
    printf("%s: fork failed\n", s);
    364e:	85ca                	mv	a1,s2
    3650:	00002517          	auipc	a0,0x2
    3654:	5c850513          	addi	a0,a0,1480 # 5c18 <malloc+0x9c4>
    3658:	349010ef          	jal	51a0 <printf>
    exit(1);
    365c:	4505                	li	a0,1
    365e:	712010ef          	jal	4d70 <exit>
  pipe(pfds);
    3662:	fc840513          	addi	a0,s0,-56
    3666:	71a010ef          	jal	4d80 <pipe>
  pid3 = fork();
    366a:	6fe010ef          	jal	4d68 <fork>
    366e:	8a2a                	mv	s4,a0
  if(pid3 < 0) {
    3670:	02054863          	bltz	a0,36a0 <preempt+0x94>
  if(pid3 == 0){
    3674:	e921                	bnez	a0,36c4 <preempt+0xb8>
    close(pfds[0]);
    3676:	fc842503          	lw	a0,-56(s0)
    367a:	71e010ef          	jal	4d98 <close>
    if(write(pfds[1], "x", 1) != 1)
    367e:	4605                	li	a2,1
    3680:	00002597          	auipc	a1,0x2
    3684:	d7858593          	addi	a1,a1,-648 # 53f8 <malloc+0x1a4>
    3688:	fcc42503          	lw	a0,-52(s0)
    368c:	704010ef          	jal	4d90 <write>
    3690:	4785                	li	a5,1
    3692:	02f51163          	bne	a0,a5,36b4 <preempt+0xa8>
    close(pfds[1]);
    3696:	fcc42503          	lw	a0,-52(s0)
    369a:	6fe010ef          	jal	4d98 <close>
    for(;;)
    369e:	a001                	j	369e <preempt+0x92>
     printf("%s: fork failed\n", s);
    36a0:	85ca                	mv	a1,s2
    36a2:	00002517          	auipc	a0,0x2
    36a6:	57650513          	addi	a0,a0,1398 # 5c18 <malloc+0x9c4>
    36aa:	2f7010ef          	jal	51a0 <printf>
     exit(1);
    36ae:	4505                	li	a0,1
    36b0:	6c0010ef          	jal	4d70 <exit>
      printf("%s: preempt write error", s);
    36b4:	85ca                	mv	a1,s2
    36b6:	00003517          	auipc	a0,0x3
    36ba:	63250513          	addi	a0,a0,1586 # 6ce8 <malloc+0x1a94>
    36be:	2e3010ef          	jal	51a0 <printf>
    36c2:	bfd1                	j	3696 <preempt+0x8a>
  close(pfds[1]);
    36c4:	fcc42503          	lw	a0,-52(s0)
    36c8:	6d0010ef          	jal	4d98 <close>
  if(read(pfds[0], buf, sizeof(buf)) != 1){
    36cc:	660d                	lui	a2,0x3
    36ce:	00009597          	auipc	a1,0x9
    36d2:	5da58593          	addi	a1,a1,1498 # cca8 <buf>
    36d6:	fc842503          	lw	a0,-56(s0)
    36da:	6ae010ef          	jal	4d88 <read>
    36de:	4785                	li	a5,1
    36e0:	02f50163          	beq	a0,a5,3702 <preempt+0xf6>
    printf("%s: preempt read error", s);
    36e4:	85ca                	mv	a1,s2
    36e6:	00003517          	auipc	a0,0x3
    36ea:	61a50513          	addi	a0,a0,1562 # 6d00 <malloc+0x1aac>
    36ee:	2b3010ef          	jal	51a0 <printf>
}
    36f2:	70e2                	ld	ra,56(sp)
    36f4:	7442                	ld	s0,48(sp)
    36f6:	74a2                	ld	s1,40(sp)
    36f8:	7902                	ld	s2,32(sp)
    36fa:	69e2                	ld	s3,24(sp)
    36fc:	6a42                	ld	s4,16(sp)
    36fe:	6121                	addi	sp,sp,64
    3700:	8082                	ret
  close(pfds[0]);
    3702:	fc842503          	lw	a0,-56(s0)
    3706:	692010ef          	jal	4d98 <close>
  printf("kill... ");
    370a:	00003517          	auipc	a0,0x3
    370e:	60e50513          	addi	a0,a0,1550 # 6d18 <malloc+0x1ac4>
    3712:	28f010ef          	jal	51a0 <printf>
  kill(pid1);
    3716:	8526                	mv	a0,s1
    3718:	688010ef          	jal	4da0 <kill>
  kill(pid2);
    371c:	854e                	mv	a0,s3
    371e:	682010ef          	jal	4da0 <kill>
  kill(pid3);
    3722:	8552                	mv	a0,s4
    3724:	67c010ef          	jal	4da0 <kill>
  printf("wait... ");
    3728:	00003517          	auipc	a0,0x3
    372c:	60050513          	addi	a0,a0,1536 # 6d28 <malloc+0x1ad4>
    3730:	271010ef          	jal	51a0 <printf>
  wait(0);
    3734:	4501                	li	a0,0
    3736:	642010ef          	jal	4d78 <wait>
  wait(0);
    373a:	4501                	li	a0,0
    373c:	63c010ef          	jal	4d78 <wait>
  wait(0);
    3740:	4501                	li	a0,0
    3742:	636010ef          	jal	4d78 <wait>
    3746:	b775                	j	36f2 <preempt+0xe6>

0000000000003748 <reparent>:
{
    3748:	7179                	addi	sp,sp,-48
    374a:	f406                	sd	ra,40(sp)
    374c:	f022                	sd	s0,32(sp)
    374e:	ec26                	sd	s1,24(sp)
    3750:	e84a                	sd	s2,16(sp)
    3752:	e44e                	sd	s3,8(sp)
    3754:	e052                	sd	s4,0(sp)
    3756:	1800                	addi	s0,sp,48
    3758:	89aa                	mv	s3,a0
  int master_pid = getpid();
    375a:	696010ef          	jal	4df0 <getpid>
    375e:	8a2a                	mv	s4,a0
    3760:	0c800913          	li	s2,200
    int pid = fork();
    3764:	604010ef          	jal	4d68 <fork>
    3768:	84aa                	mv	s1,a0
    if(pid < 0){
    376a:	00054e63          	bltz	a0,3786 <reparent+0x3e>
    if(pid){
    376e:	c121                	beqz	a0,37ae <reparent+0x66>
      if(wait(0) != pid){
    3770:	4501                	li	a0,0
    3772:	606010ef          	jal	4d78 <wait>
    3776:	02951263          	bne	a0,s1,379a <reparent+0x52>
  for(int i = 0; i < 200; i++){
    377a:	397d                	addiw	s2,s2,-1
    377c:	fe0914e3          	bnez	s2,3764 <reparent+0x1c>
  exit(0);
    3780:	4501                	li	a0,0
    3782:	5ee010ef          	jal	4d70 <exit>
      printf("%s: fork failed\n", s);
    3786:	85ce                	mv	a1,s3
    3788:	00002517          	auipc	a0,0x2
    378c:	49050513          	addi	a0,a0,1168 # 5c18 <malloc+0x9c4>
    3790:	211010ef          	jal	51a0 <printf>
      exit(1);
    3794:	4505                	li	a0,1
    3796:	5da010ef          	jal	4d70 <exit>
        printf("%s: wait wrong pid\n", s);
    379a:	85ce                	mv	a1,s3
    379c:	00002517          	auipc	a0,0x2
    37a0:	60450513          	addi	a0,a0,1540 # 5da0 <malloc+0xb4c>
    37a4:	1fd010ef          	jal	51a0 <printf>
        exit(1);
    37a8:	4505                	li	a0,1
    37aa:	5c6010ef          	jal	4d70 <exit>
      int pid2 = fork();
    37ae:	5ba010ef          	jal	4d68 <fork>
      if(pid2 < 0){
    37b2:	00054563          	bltz	a0,37bc <reparent+0x74>
      exit(0);
    37b6:	4501                	li	a0,0
    37b8:	5b8010ef          	jal	4d70 <exit>
        kill(master_pid);
    37bc:	8552                	mv	a0,s4
    37be:	5e2010ef          	jal	4da0 <kill>
        exit(1);
    37c2:	4505                	li	a0,1
    37c4:	5ac010ef          	jal	4d70 <exit>

00000000000037c8 <sbrkfail>:
{
    37c8:	7175                	addi	sp,sp,-144
    37ca:	e506                	sd	ra,136(sp)
    37cc:	e122                	sd	s0,128(sp)
    37ce:	fca6                	sd	s1,120(sp)
    37d0:	f8ca                	sd	s2,112(sp)
    37d2:	f4ce                	sd	s3,104(sp)
    37d4:	f0d2                	sd	s4,96(sp)
    37d6:	ecd6                	sd	s5,88(sp)
    37d8:	e8da                	sd	s6,80(sp)
    37da:	e4de                	sd	s7,72(sp)
    37dc:	0900                	addi	s0,sp,144
    37de:	8b2a                	mv	s6,a0
  if(pipe(fds) != 0){
    37e0:	fa040513          	addi	a0,s0,-96
    37e4:	59c010ef          	jal	4d80 <pipe>
    37e8:	e919                	bnez	a0,37fe <sbrkfail+0x36>
    37ea:	8aaa                	mv	s5,a0
    37ec:	f7040493          	addi	s1,s0,-144
    37f0:	f9840993          	addi	s3,s0,-104
    37f4:	8926                	mv	s2,s1
    if(pids[i] != -1) {
    37f6:	5a7d                	li	s4,-1
      if(scratch == '0')
    37f8:	03000b93          	li	s7,48
    37fc:	a08d                	j	385e <sbrkfail+0x96>
    printf("%s: pipe() failed\n", s);
    37fe:	85da                	mv	a1,s6
    3800:	00002517          	auipc	a0,0x2
    3804:	52050513          	addi	a0,a0,1312 # 5d20 <malloc+0xacc>
    3808:	199010ef          	jal	51a0 <printf>
    exit(1);
    380c:	4505                	li	a0,1
    380e:	562010ef          	jal	4d70 <exit>
      if (sbrk(BIG - (uint64)sbrk(0)) ==  (char*)SBRK_ERROR)
    3812:	52a010ef          	jal	4d3c <sbrk>
    3816:	064007b7          	lui	a5,0x6400
    381a:	40a7853b          	subw	a0,a5,a0
    381e:	51e010ef          	jal	4d3c <sbrk>
    3822:	57fd                	li	a5,-1
    3824:	02f50063          	beq	a0,a5,3844 <sbrkfail+0x7c>
        write(fds[1], "1", 1);
    3828:	4605                	li	a2,1
    382a:	00004597          	auipc	a1,0x4
    382e:	dbe58593          	addi	a1,a1,-578 # 75e8 <malloc+0x2394>
    3832:	fa442503          	lw	a0,-92(s0)
    3836:	55a010ef          	jal	4d90 <write>
      for(;;) pause(1000);
    383a:	3e800513          	li	a0,1000
    383e:	5c2010ef          	jal	4e00 <pause>
    3842:	bfe5                	j	383a <sbrkfail+0x72>
        write(fds[1], "0", 1);
    3844:	4605                	li	a2,1
    3846:	00003597          	auipc	a1,0x3
    384a:	4f258593          	addi	a1,a1,1266 # 6d38 <malloc+0x1ae4>
    384e:	fa442503          	lw	a0,-92(s0)
    3852:	53e010ef          	jal	4d90 <write>
    3856:	b7d5                	j	383a <sbrkfail+0x72>
  for(i = 0; i < sizeof(pids)/sizeof(pids[0]); i++){
    3858:	0911                	addi	s2,s2,4
    385a:	03390663          	beq	s2,s3,3886 <sbrkfail+0xbe>
    if((pids[i] = fork()) == 0){
    385e:	50a010ef          	jal	4d68 <fork>
    3862:	00a92023          	sw	a0,0(s2)
    3866:	d555                	beqz	a0,3812 <sbrkfail+0x4a>
    if(pids[i] != -1) {
    3868:	ff4508e3          	beq	a0,s4,3858 <sbrkfail+0x90>
      read(fds[0], &scratch, 1);
    386c:	4605                	li	a2,1
    386e:	f9f40593          	addi	a1,s0,-97
    3872:	fa042503          	lw	a0,-96(s0)
    3876:	512010ef          	jal	4d88 <read>
      if(scratch == '0')
    387a:	f9f44783          	lbu	a5,-97(s0)
    387e:	fd779de3          	bne	a5,s7,3858 <sbrkfail+0x90>
        failed = 1;
    3882:	4a85                	li	s5,1
    3884:	bfd1                	j	3858 <sbrkfail+0x90>
  if(!failed) {
    3886:	000a8863          	beqz	s5,3896 <sbrkfail+0xce>
  c = sbrk(PGSIZE);
    388a:	6505                	lui	a0,0x1
    388c:	4b0010ef          	jal	4d3c <sbrk>
    3890:	8a2a                	mv	s4,a0
    if(pids[i] == -1)
    3892:	597d                	li	s2,-1
    3894:	a821                	j	38ac <sbrkfail+0xe4>
    printf("%s: no allocation failed; allocate more?\n", s);
    3896:	85da                	mv	a1,s6
    3898:	00003517          	auipc	a0,0x3
    389c:	4a850513          	addi	a0,a0,1192 # 6d40 <malloc+0x1aec>
    38a0:	101010ef          	jal	51a0 <printf>
    38a4:	b7dd                	j	388a <sbrkfail+0xc2>
  for(i = 0; i < sizeof(pids)/sizeof(pids[0]); i++){
    38a6:	0491                	addi	s1,s1,4
    38a8:	01348b63          	beq	s1,s3,38be <sbrkfail+0xf6>
    if(pids[i] == -1)
    38ac:	4088                	lw	a0,0(s1)
    38ae:	ff250ce3          	beq	a0,s2,38a6 <sbrkfail+0xde>
    kill(pids[i]);
    38b2:	4ee010ef          	jal	4da0 <kill>
    wait(0);
    38b6:	4501                	li	a0,0
    38b8:	4c0010ef          	jal	4d78 <wait>
    38bc:	b7ed                	j	38a6 <sbrkfail+0xde>
  if(c == (char*)SBRK_ERROR){
    38be:	57fd                	li	a5,-1
    38c0:	02fa0a63          	beq	s4,a5,38f4 <sbrkfail+0x12c>
  pid = fork();
    38c4:	4a4010ef          	jal	4d68 <fork>
  if(pid < 0){
    38c8:	04054063          	bltz	a0,3908 <sbrkfail+0x140>
  if(pid == 0){
    38cc:	e939                	bnez	a0,3922 <sbrkfail+0x15a>
    a = sbrk(10*BIG);
    38ce:	3e800537          	lui	a0,0x3e800
    38d2:	46a010ef          	jal	4d3c <sbrk>
    if(a == (char*)SBRK_ERROR){
    38d6:	57fd                	li	a5,-1
    38d8:	04f50263          	beq	a0,a5,391c <sbrkfail+0x154>
    printf("%s: allocate a lot of memory succeeded %d\n", s, 10*BIG);
    38dc:	3e800637          	lui	a2,0x3e800
    38e0:	85da                	mv	a1,s6
    38e2:	00003517          	auipc	a0,0x3
    38e6:	4ae50513          	addi	a0,a0,1198 # 6d90 <malloc+0x1b3c>
    38ea:	0b7010ef          	jal	51a0 <printf>
    exit(1);
    38ee:	4505                	li	a0,1
    38f0:	480010ef          	jal	4d70 <exit>
    printf("%s: failed sbrk leaked memory\n", s);
    38f4:	85da                	mv	a1,s6
    38f6:	00003517          	auipc	a0,0x3
    38fa:	47a50513          	addi	a0,a0,1146 # 6d70 <malloc+0x1b1c>
    38fe:	0a3010ef          	jal	51a0 <printf>
    exit(1);
    3902:	4505                	li	a0,1
    3904:	46c010ef          	jal	4d70 <exit>
    printf("%s: fork failed\n", s);
    3908:	85da                	mv	a1,s6
    390a:	00002517          	auipc	a0,0x2
    390e:	30e50513          	addi	a0,a0,782 # 5c18 <malloc+0x9c4>
    3912:	08f010ef          	jal	51a0 <printf>
    exit(1);
    3916:	4505                	li	a0,1
    3918:	458010ef          	jal	4d70 <exit>
      exit(0);
    391c:	4501                	li	a0,0
    391e:	452010ef          	jal	4d70 <exit>
  wait(&xstatus);
    3922:	fac40513          	addi	a0,s0,-84
    3926:	452010ef          	jal	4d78 <wait>
  if(xstatus != 0)
    392a:	fac42783          	lw	a5,-84(s0)
    392e:	ef81                	bnez	a5,3946 <sbrkfail+0x17e>
}
    3930:	60aa                	ld	ra,136(sp)
    3932:	640a                	ld	s0,128(sp)
    3934:	74e6                	ld	s1,120(sp)
    3936:	7946                	ld	s2,112(sp)
    3938:	79a6                	ld	s3,104(sp)
    393a:	7a06                	ld	s4,96(sp)
    393c:	6ae6                	ld	s5,88(sp)
    393e:	6b46                	ld	s6,80(sp)
    3940:	6ba6                	ld	s7,72(sp)
    3942:	6149                	addi	sp,sp,144
    3944:	8082                	ret
    exit(1);
    3946:	4505                	li	a0,1
    3948:	428010ef          	jal	4d70 <exit>

000000000000394c <mem>:
{
    394c:	7139                	addi	sp,sp,-64
    394e:	fc06                	sd	ra,56(sp)
    3950:	f822                	sd	s0,48(sp)
    3952:	f426                	sd	s1,40(sp)
    3954:	f04a                	sd	s2,32(sp)
    3956:	ec4e                	sd	s3,24(sp)
    3958:	0080                	addi	s0,sp,64
    395a:	89aa                	mv	s3,a0
  if((pid = fork()) == 0){
    395c:	40c010ef          	jal	4d68 <fork>
    m1 = 0;
    3960:	4481                	li	s1,0
    while((m2 = malloc(10001)) != 0){
    3962:	6909                	lui	s2,0x2
    3964:	71190913          	addi	s2,s2,1809 # 2711 <diskfull+0x99>
  if((pid = fork()) == 0){
    3968:	cd11                	beqz	a0,3984 <mem+0x38>
    wait(&xstatus);
    396a:	fcc40513          	addi	a0,s0,-52
    396e:	40a010ef          	jal	4d78 <wait>
    if(xstatus == -1){
    3972:	fcc42503          	lw	a0,-52(s0)
    3976:	57fd                	li	a5,-1
    3978:	04f50363          	beq	a0,a5,39be <mem+0x72>
    exit(xstatus);
    397c:	3f4010ef          	jal	4d70 <exit>
      *(char**)m2 = m1;
    3980:	e104                	sd	s1,0(a0)
      m1 = m2;
    3982:	84aa                	mv	s1,a0
    while((m2 = malloc(10001)) != 0){
    3984:	854a                	mv	a0,s2
    3986:	0cf010ef          	jal	5254 <malloc>
    398a:	f97d                	bnez	a0,3980 <mem+0x34>
    while(m1){
    398c:	c491                	beqz	s1,3998 <mem+0x4c>
      m2 = *(char**)m1;
    398e:	8526                	mv	a0,s1
    3990:	6084                	ld	s1,0(s1)
      free(m1);
    3992:	041010ef          	jal	51d2 <free>
    while(m1){
    3996:	fce5                	bnez	s1,398e <mem+0x42>
    m1 = malloc(1024*20);
    3998:	6515                	lui	a0,0x5
    399a:	0bb010ef          	jal	5254 <malloc>
    if(m1 == 0){
    399e:	c511                	beqz	a0,39aa <mem+0x5e>
    free(m1);
    39a0:	033010ef          	jal	51d2 <free>
    exit(0);
    39a4:	4501                	li	a0,0
    39a6:	3ca010ef          	jal	4d70 <exit>
      printf("%s: couldn't allocate mem?!!\n", s);
    39aa:	85ce                	mv	a1,s3
    39ac:	00003517          	auipc	a0,0x3
    39b0:	41450513          	addi	a0,a0,1044 # 6dc0 <malloc+0x1b6c>
    39b4:	7ec010ef          	jal	51a0 <printf>
      exit(1);
    39b8:	4505                	li	a0,1
    39ba:	3b6010ef          	jal	4d70 <exit>
      exit(0);
    39be:	4501                	li	a0,0
    39c0:	3b0010ef          	jal	4d70 <exit>

00000000000039c4 <sharedfd>:
{
    39c4:	7159                	addi	sp,sp,-112
    39c6:	f486                	sd	ra,104(sp)
    39c8:	f0a2                	sd	s0,96(sp)
    39ca:	e0d2                	sd	s4,64(sp)
    39cc:	1880                	addi	s0,sp,112
    39ce:	8a2a                	mv	s4,a0
  unlink("sharedfd");
    39d0:	00003517          	auipc	a0,0x3
    39d4:	41050513          	addi	a0,a0,1040 # 6de0 <malloc+0x1b8c>
    39d8:	3e8010ef          	jal	4dc0 <unlink>
  fd = open("sharedfd", O_CREATE|O_RDWR);
    39dc:	20200593          	li	a1,514
    39e0:	00003517          	auipc	a0,0x3
    39e4:	40050513          	addi	a0,a0,1024 # 6de0 <malloc+0x1b8c>
    39e8:	3c8010ef          	jal	4db0 <open>
  if(fd < 0){
    39ec:	04054863          	bltz	a0,3a3c <sharedfd+0x78>
    39f0:	eca6                	sd	s1,88(sp)
    39f2:	e8ca                	sd	s2,80(sp)
    39f4:	e4ce                	sd	s3,72(sp)
    39f6:	fc56                	sd	s5,56(sp)
    39f8:	f85a                	sd	s6,48(sp)
    39fa:	f45e                	sd	s7,40(sp)
    39fc:	892a                	mv	s2,a0
  pid = fork();
    39fe:	36a010ef          	jal	4d68 <fork>
    3a02:	89aa                	mv	s3,a0
  memset(buf, pid==0?'c':'p', sizeof(buf));
    3a04:	07000593          	li	a1,112
    3a08:	e119                	bnez	a0,3a0e <sharedfd+0x4a>
    3a0a:	06300593          	li	a1,99
    3a0e:	4629                	li	a2,10
    3a10:	fa040513          	addi	a0,s0,-96
    3a14:	14a010ef          	jal	4b5e <memset>
    3a18:	3e800493          	li	s1,1000
    if(write(fd, buf, sizeof(buf)) != sizeof(buf)){
    3a1c:	4629                	li	a2,10
    3a1e:	fa040593          	addi	a1,s0,-96
    3a22:	854a                	mv	a0,s2
    3a24:	36c010ef          	jal	4d90 <write>
    3a28:	47a9                	li	a5,10
    3a2a:	02f51963          	bne	a0,a5,3a5c <sharedfd+0x98>
  for(i = 0; i < N; i++){
    3a2e:	34fd                	addiw	s1,s1,-1
    3a30:	f4f5                	bnez	s1,3a1c <sharedfd+0x58>
  if(pid == 0) {
    3a32:	02099f63          	bnez	s3,3a70 <sharedfd+0xac>
    exit(0);
    3a36:	4501                	li	a0,0
    3a38:	338010ef          	jal	4d70 <exit>
    3a3c:	eca6                	sd	s1,88(sp)
    3a3e:	e8ca                	sd	s2,80(sp)
    3a40:	e4ce                	sd	s3,72(sp)
    3a42:	fc56                	sd	s5,56(sp)
    3a44:	f85a                	sd	s6,48(sp)
    3a46:	f45e                	sd	s7,40(sp)
    printf("%s: cannot open sharedfd for writing", s);
    3a48:	85d2                	mv	a1,s4
    3a4a:	00003517          	auipc	a0,0x3
    3a4e:	3a650513          	addi	a0,a0,934 # 6df0 <malloc+0x1b9c>
    3a52:	74e010ef          	jal	51a0 <printf>
    exit(1);
    3a56:	4505                	li	a0,1
    3a58:	318010ef          	jal	4d70 <exit>
      printf("%s: write sharedfd failed\n", s);
    3a5c:	85d2                	mv	a1,s4
    3a5e:	00003517          	auipc	a0,0x3
    3a62:	3ba50513          	addi	a0,a0,954 # 6e18 <malloc+0x1bc4>
    3a66:	73a010ef          	jal	51a0 <printf>
      exit(1);
    3a6a:	4505                	li	a0,1
    3a6c:	304010ef          	jal	4d70 <exit>
    wait(&xstatus);
    3a70:	f9c40513          	addi	a0,s0,-100
    3a74:	304010ef          	jal	4d78 <wait>
    if(xstatus != 0)
    3a78:	f9c42983          	lw	s3,-100(s0)
    3a7c:	00098563          	beqz	s3,3a86 <sharedfd+0xc2>
      exit(xstatus);
    3a80:	854e                	mv	a0,s3
    3a82:	2ee010ef          	jal	4d70 <exit>
  close(fd);
    3a86:	854a                	mv	a0,s2
    3a88:	310010ef          	jal	4d98 <close>
  fd = open("sharedfd", 0);
    3a8c:	4581                	li	a1,0
    3a8e:	00003517          	auipc	a0,0x3
    3a92:	35250513          	addi	a0,a0,850 # 6de0 <malloc+0x1b8c>
    3a96:	31a010ef          	jal	4db0 <open>
    3a9a:	8baa                	mv	s7,a0
  nc = np = 0;
    3a9c:	8ace                	mv	s5,s3
  if(fd < 0){
    3a9e:	02054363          	bltz	a0,3ac4 <sharedfd+0x100>
    3aa2:	faa40913          	addi	s2,s0,-86
      if(buf[i] == 'c')
    3aa6:	06300493          	li	s1,99
      if(buf[i] == 'p')
    3aaa:	07000b13          	li	s6,112
  while((n = read(fd, buf, sizeof(buf))) > 0){
    3aae:	4629                	li	a2,10
    3ab0:	fa040593          	addi	a1,s0,-96
    3ab4:	855e                	mv	a0,s7
    3ab6:	2d2010ef          	jal	4d88 <read>
    3aba:	02a05b63          	blez	a0,3af0 <sharedfd+0x12c>
    3abe:	fa040793          	addi	a5,s0,-96
    3ac2:	a839                	j	3ae0 <sharedfd+0x11c>
    printf("%s: cannot open sharedfd for reading\n", s);
    3ac4:	85d2                	mv	a1,s4
    3ac6:	00003517          	auipc	a0,0x3
    3aca:	37250513          	addi	a0,a0,882 # 6e38 <malloc+0x1be4>
    3ace:	6d2010ef          	jal	51a0 <printf>
    exit(1);
    3ad2:	4505                	li	a0,1
    3ad4:	29c010ef          	jal	4d70 <exit>
        nc++;
    3ad8:	2985                	addiw	s3,s3,1
    for(i = 0; i < sizeof(buf); i++){
    3ada:	0785                	addi	a5,a5,1 # 6400001 <base+0x63f0359>
    3adc:	fd2789e3          	beq	a5,s2,3aae <sharedfd+0xea>
      if(buf[i] == 'c')
    3ae0:	0007c703          	lbu	a4,0(a5)
    3ae4:	fe970ae3          	beq	a4,s1,3ad8 <sharedfd+0x114>
      if(buf[i] == 'p')
    3ae8:	ff6719e3          	bne	a4,s6,3ada <sharedfd+0x116>
        np++;
    3aec:	2a85                	addiw	s5,s5,1
    3aee:	b7f5                	j	3ada <sharedfd+0x116>
  close(fd);
    3af0:	855e                	mv	a0,s7
    3af2:	2a6010ef          	jal	4d98 <close>
  unlink("sharedfd");
    3af6:	00003517          	auipc	a0,0x3
    3afa:	2ea50513          	addi	a0,a0,746 # 6de0 <malloc+0x1b8c>
    3afe:	2c2010ef          	jal	4dc0 <unlink>
  if(nc == N*SZ && np == N*SZ){
    3b02:	6789                	lui	a5,0x2
    3b04:	71078793          	addi	a5,a5,1808 # 2710 <diskfull+0x98>
    3b08:	00f99763          	bne	s3,a5,3b16 <sharedfd+0x152>
    3b0c:	6789                	lui	a5,0x2
    3b0e:	71078793          	addi	a5,a5,1808 # 2710 <diskfull+0x98>
    3b12:	00fa8c63          	beq	s5,a5,3b2a <sharedfd+0x166>
    printf("%s: nc/np test fails\n", s);
    3b16:	85d2                	mv	a1,s4
    3b18:	00003517          	auipc	a0,0x3
    3b1c:	34850513          	addi	a0,a0,840 # 6e60 <malloc+0x1c0c>
    3b20:	680010ef          	jal	51a0 <printf>
    exit(1);
    3b24:	4505                	li	a0,1
    3b26:	24a010ef          	jal	4d70 <exit>
    exit(0);
    3b2a:	4501                	li	a0,0
    3b2c:	244010ef          	jal	4d70 <exit>

0000000000003b30 <fourfiles>:
{
    3b30:	7135                	addi	sp,sp,-160
    3b32:	ed06                	sd	ra,152(sp)
    3b34:	e922                	sd	s0,144(sp)
    3b36:	e526                	sd	s1,136(sp)
    3b38:	e14a                	sd	s2,128(sp)
    3b3a:	fcce                	sd	s3,120(sp)
    3b3c:	f8d2                	sd	s4,112(sp)
    3b3e:	f4d6                	sd	s5,104(sp)
    3b40:	f0da                	sd	s6,96(sp)
    3b42:	ecde                	sd	s7,88(sp)
    3b44:	e8e2                	sd	s8,80(sp)
    3b46:	e4e6                	sd	s9,72(sp)
    3b48:	e0ea                	sd	s10,64(sp)
    3b4a:	fc6e                	sd	s11,56(sp)
    3b4c:	1100                	addi	s0,sp,160
    3b4e:	8caa                	mv	s9,a0
  char *names[] = { "f0", "f1", "f2", "f3" };
    3b50:	00003797          	auipc	a5,0x3
    3b54:	32878793          	addi	a5,a5,808 # 6e78 <malloc+0x1c24>
    3b58:	f6f43823          	sd	a5,-144(s0)
    3b5c:	00003797          	auipc	a5,0x3
    3b60:	32478793          	addi	a5,a5,804 # 6e80 <malloc+0x1c2c>
    3b64:	f6f43c23          	sd	a5,-136(s0)
    3b68:	00003797          	auipc	a5,0x3
    3b6c:	32078793          	addi	a5,a5,800 # 6e88 <malloc+0x1c34>
    3b70:	f8f43023          	sd	a5,-128(s0)
    3b74:	00003797          	auipc	a5,0x3
    3b78:	31c78793          	addi	a5,a5,796 # 6e90 <malloc+0x1c3c>
    3b7c:	f8f43423          	sd	a5,-120(s0)
  for(pi = 0; pi < NCHILD; pi++){
    3b80:	f7040b93          	addi	s7,s0,-144
  char *names[] = { "f0", "f1", "f2", "f3" };
    3b84:	895e                	mv	s2,s7
  for(pi = 0; pi < NCHILD; pi++){
    3b86:	4481                	li	s1,0
    3b88:	4a11                	li	s4,4
    fname = names[pi];
    3b8a:	00093983          	ld	s3,0(s2)
    unlink(fname);
    3b8e:	854e                	mv	a0,s3
    3b90:	230010ef          	jal	4dc0 <unlink>
    pid = fork();
    3b94:	1d4010ef          	jal	4d68 <fork>
    if(pid < 0){
    3b98:	02054e63          	bltz	a0,3bd4 <fourfiles+0xa4>
    if(pid == 0){
    3b9c:	c531                	beqz	a0,3be8 <fourfiles+0xb8>
  for(pi = 0; pi < NCHILD; pi++){
    3b9e:	2485                	addiw	s1,s1,1
    3ba0:	0921                	addi	s2,s2,8
    3ba2:	ff4494e3          	bne	s1,s4,3b8a <fourfiles+0x5a>
    3ba6:	4491                	li	s1,4
    wait(&xstatus);
    3ba8:	f6c40513          	addi	a0,s0,-148
    3bac:	1cc010ef          	jal	4d78 <wait>
    if(xstatus != 0)
    3bb0:	f6c42a83          	lw	s5,-148(s0)
    3bb4:	0a0a9463          	bnez	s5,3c5c <fourfiles+0x12c>
  for(pi = 0; pi < NCHILD; pi++){
    3bb8:	34fd                	addiw	s1,s1,-1
    3bba:	f4fd                	bnez	s1,3ba8 <fourfiles+0x78>
    3bbc:	03000b13          	li	s6,48
    while((n = read(fd, buf, sizeof(buf))) > 0){
    3bc0:	00009a17          	auipc	s4,0x9
    3bc4:	0e8a0a13          	addi	s4,s4,232 # cca8 <buf>
    if(total != N*SZ){
    3bc8:	6d05                	lui	s10,0x1
    3bca:	770d0d13          	addi	s10,s10,1904 # 1770 <forkfork+0x1e>
  for(i = 0; i < NCHILD; i++){
    3bce:	03400d93          	li	s11,52
    3bd2:	a0ed                	j	3cbc <fourfiles+0x18c>
      printf("%s: fork failed\n", s);
    3bd4:	85e6                	mv	a1,s9
    3bd6:	00002517          	auipc	a0,0x2
    3bda:	04250513          	addi	a0,a0,66 # 5c18 <malloc+0x9c4>
    3bde:	5c2010ef          	jal	51a0 <printf>
      exit(1);
    3be2:	4505                	li	a0,1
    3be4:	18c010ef          	jal	4d70 <exit>
      fd = open(fname, O_CREATE | O_RDWR);
    3be8:	20200593          	li	a1,514
    3bec:	854e                	mv	a0,s3
    3bee:	1c2010ef          	jal	4db0 <open>
    3bf2:	892a                	mv	s2,a0
      if(fd < 0){
    3bf4:	04054163          	bltz	a0,3c36 <fourfiles+0x106>
      memset(buf, '0'+pi, SZ);
    3bf8:	1f400613          	li	a2,500
    3bfc:	0304859b          	addiw	a1,s1,48
    3c00:	00009517          	auipc	a0,0x9
    3c04:	0a850513          	addi	a0,a0,168 # cca8 <buf>
    3c08:	757000ef          	jal	4b5e <memset>
    3c0c:	44b1                	li	s1,12
        if((n = write(fd, buf, SZ)) != SZ){
    3c0e:	00009997          	auipc	s3,0x9
    3c12:	09a98993          	addi	s3,s3,154 # cca8 <buf>
    3c16:	1f400613          	li	a2,500
    3c1a:	85ce                	mv	a1,s3
    3c1c:	854a                	mv	a0,s2
    3c1e:	172010ef          	jal	4d90 <write>
    3c22:	85aa                	mv	a1,a0
    3c24:	1f400793          	li	a5,500
    3c28:	02f51163          	bne	a0,a5,3c4a <fourfiles+0x11a>
      for(i = 0; i < N; i++){
    3c2c:	34fd                	addiw	s1,s1,-1
    3c2e:	f4e5                	bnez	s1,3c16 <fourfiles+0xe6>
      exit(0);
    3c30:	4501                	li	a0,0
    3c32:	13e010ef          	jal	4d70 <exit>
        printf("%s: create failed\n", s);
    3c36:	85e6                	mv	a1,s9
    3c38:	00002517          	auipc	a0,0x2
    3c3c:	07850513          	addi	a0,a0,120 # 5cb0 <malloc+0xa5c>
    3c40:	560010ef          	jal	51a0 <printf>
        exit(1);
    3c44:	4505                	li	a0,1
    3c46:	12a010ef          	jal	4d70 <exit>
          printf("write failed %d\n", n);
    3c4a:	00003517          	auipc	a0,0x3
    3c4e:	24e50513          	addi	a0,a0,590 # 6e98 <malloc+0x1c44>
    3c52:	54e010ef          	jal	51a0 <printf>
          exit(1);
    3c56:	4505                	li	a0,1
    3c58:	118010ef          	jal	4d70 <exit>
      exit(xstatus);
    3c5c:	8556                	mv	a0,s5
    3c5e:	112010ef          	jal	4d70 <exit>
          printf("%s: wrong char\n", s);
    3c62:	85e6                	mv	a1,s9
    3c64:	00003517          	auipc	a0,0x3
    3c68:	24c50513          	addi	a0,a0,588 # 6eb0 <malloc+0x1c5c>
    3c6c:	534010ef          	jal	51a0 <printf>
          exit(1);
    3c70:	4505                	li	a0,1
    3c72:	0fe010ef          	jal	4d70 <exit>
      total += n;
    3c76:	00a9093b          	addw	s2,s2,a0
    while((n = read(fd, buf, sizeof(buf))) > 0){
    3c7a:	660d                	lui	a2,0x3
    3c7c:	85d2                	mv	a1,s4
    3c7e:	854e                	mv	a0,s3
    3c80:	108010ef          	jal	4d88 <read>
    3c84:	02a05063          	blez	a0,3ca4 <fourfiles+0x174>
    3c88:	00009797          	auipc	a5,0x9
    3c8c:	02078793          	addi	a5,a5,32 # cca8 <buf>
    3c90:	00f506b3          	add	a3,a0,a5
        if(buf[j] != '0'+i){
    3c94:	0007c703          	lbu	a4,0(a5)
    3c98:	fc9715e3          	bne	a4,s1,3c62 <fourfiles+0x132>
      for(j = 0; j < n; j++){
    3c9c:	0785                	addi	a5,a5,1
    3c9e:	fed79be3          	bne	a5,a3,3c94 <fourfiles+0x164>
    3ca2:	bfd1                	j	3c76 <fourfiles+0x146>
    close(fd);
    3ca4:	854e                	mv	a0,s3
    3ca6:	0f2010ef          	jal	4d98 <close>
    if(total != N*SZ){
    3caa:	03a91463          	bne	s2,s10,3cd2 <fourfiles+0x1a2>
    unlink(fname);
    3cae:	8562                	mv	a0,s8
    3cb0:	110010ef          	jal	4dc0 <unlink>
  for(i = 0; i < NCHILD; i++){
    3cb4:	0ba1                	addi	s7,s7,8
    3cb6:	2b05                	addiw	s6,s6,1
    3cb8:	03bb0763          	beq	s6,s11,3ce6 <fourfiles+0x1b6>
    fname = names[i];
    3cbc:	000bbc03          	ld	s8,0(s7)
    fd = open(fname, 0);
    3cc0:	4581                	li	a1,0
    3cc2:	8562                	mv	a0,s8
    3cc4:	0ec010ef          	jal	4db0 <open>
    3cc8:	89aa                	mv	s3,a0
    total = 0;
    3cca:	8956                	mv	s2,s5
        if(buf[j] != '0'+i){
    3ccc:	000b049b          	sext.w	s1,s6
    while((n = read(fd, buf, sizeof(buf))) > 0){
    3cd0:	b76d                	j	3c7a <fourfiles+0x14a>
      printf("wrong length %d\n", total);
    3cd2:	85ca                	mv	a1,s2
    3cd4:	00003517          	auipc	a0,0x3
    3cd8:	1ec50513          	addi	a0,a0,492 # 6ec0 <malloc+0x1c6c>
    3cdc:	4c4010ef          	jal	51a0 <printf>
      exit(1);
    3ce0:	4505                	li	a0,1
    3ce2:	08e010ef          	jal	4d70 <exit>
}
    3ce6:	60ea                	ld	ra,152(sp)
    3ce8:	644a                	ld	s0,144(sp)
    3cea:	64aa                	ld	s1,136(sp)
    3cec:	690a                	ld	s2,128(sp)
    3cee:	79e6                	ld	s3,120(sp)
    3cf0:	7a46                	ld	s4,112(sp)
    3cf2:	7aa6                	ld	s5,104(sp)
    3cf4:	7b06                	ld	s6,96(sp)
    3cf6:	6be6                	ld	s7,88(sp)
    3cf8:	6c46                	ld	s8,80(sp)
    3cfa:	6ca6                	ld	s9,72(sp)
    3cfc:	6d06                	ld	s10,64(sp)
    3cfe:	7de2                	ld	s11,56(sp)
    3d00:	610d                	addi	sp,sp,160
    3d02:	8082                	ret

0000000000003d04 <concreate>:
{
    3d04:	7135                	addi	sp,sp,-160
    3d06:	ed06                	sd	ra,152(sp)
    3d08:	e922                	sd	s0,144(sp)
    3d0a:	e526                	sd	s1,136(sp)
    3d0c:	e14a                	sd	s2,128(sp)
    3d0e:	fcce                	sd	s3,120(sp)
    3d10:	f8d2                	sd	s4,112(sp)
    3d12:	f4d6                	sd	s5,104(sp)
    3d14:	f0da                	sd	s6,96(sp)
    3d16:	ecde                	sd	s7,88(sp)
    3d18:	1100                	addi	s0,sp,160
    3d1a:	89aa                	mv	s3,a0
  file[0] = 'C';
    3d1c:	04300793          	li	a5,67
    3d20:	faf40423          	sb	a5,-88(s0)
  file[2] = '\0';
    3d24:	fa040523          	sb	zero,-86(s0)
  for(i = 0; i < N; i++){
    3d28:	4901                	li	s2,0
    if(pid && (i % 3) == 1){
    3d2a:	4b0d                	li	s6,3
    3d2c:	4a85                	li	s5,1
      link("C0", file);
    3d2e:	00003b97          	auipc	s7,0x3
    3d32:	1aab8b93          	addi	s7,s7,426 # 6ed8 <malloc+0x1c84>
  for(i = 0; i < N; i++){
    3d36:	02800a13          	li	s4,40
    3d3a:	a41d                	j	3f60 <concreate+0x25c>
      link("C0", file);
    3d3c:	fa840593          	addi	a1,s0,-88
    3d40:	855e                	mv	a0,s7
    3d42:	08e010ef          	jal	4dd0 <link>
    if(pid == 0) {
    3d46:	a411                	j	3f4a <concreate+0x246>
    } else if(pid == 0 && (i % 5) == 1){
    3d48:	4795                	li	a5,5
    3d4a:	02f9693b          	remw	s2,s2,a5
    3d4e:	4785                	li	a5,1
    3d50:	02f90563          	beq	s2,a5,3d7a <concreate+0x76>
      fd = open(file, O_CREATE | O_RDWR);
    3d54:	20200593          	li	a1,514
    3d58:	fa840513          	addi	a0,s0,-88
    3d5c:	054010ef          	jal	4db0 <open>
      if(fd < 0){
    3d60:	1e055063          	bgez	a0,3f40 <concreate+0x23c>
        printf("concreate create %s failed\n", file);
    3d64:	fa840593          	addi	a1,s0,-88
    3d68:	00003517          	auipc	a0,0x3
    3d6c:	17850513          	addi	a0,a0,376 # 6ee0 <malloc+0x1c8c>
    3d70:	430010ef          	jal	51a0 <printf>
        exit(1);
    3d74:	4505                	li	a0,1
    3d76:	7fb000ef          	jal	4d70 <exit>
      link("C0", file);
    3d7a:	fa840593          	addi	a1,s0,-88
    3d7e:	00003517          	auipc	a0,0x3
    3d82:	15a50513          	addi	a0,a0,346 # 6ed8 <malloc+0x1c84>
    3d86:	04a010ef          	jal	4dd0 <link>
      exit(0);
    3d8a:	4501                	li	a0,0
    3d8c:	7e5000ef          	jal	4d70 <exit>
        exit(1);
    3d90:	4505                	li	a0,1
    3d92:	7df000ef          	jal	4d70 <exit>
  memset(fa, 0, sizeof(fa));
    3d96:	02800613          	li	a2,40
    3d9a:	4581                	li	a1,0
    3d9c:	f8040513          	addi	a0,s0,-128
    3da0:	5bf000ef          	jal	4b5e <memset>
  fd = open(".", 0);
    3da4:	4581                	li	a1,0
    3da6:	00002517          	auipc	a0,0x2
    3daa:	cca50513          	addi	a0,a0,-822 # 5a70 <malloc+0x81c>
    3dae:	002010ef          	jal	4db0 <open>
    3db2:	892a                	mv	s2,a0
  n = 0;
    3db4:	8aa6                	mv	s5,s1
    if(de.name[0] == 'C' && de.name[2] == '\0'){
    3db6:	04300a13          	li	s4,67
      if(i < 0 || i >= sizeof(fa)){
    3dba:	02700b13          	li	s6,39
      fa[i] = 1;
    3dbe:	4b85                	li	s7,1
  while(read(fd, &de, sizeof(de)) > 0){
    3dc0:	4641                	li	a2,16
    3dc2:	f7040593          	addi	a1,s0,-144
    3dc6:	854a                	mv	a0,s2
    3dc8:	7c1000ef          	jal	4d88 <read>
    3dcc:	06a05a63          	blez	a0,3e40 <concreate+0x13c>
    if(de.inum == 0)
    3dd0:	f7045783          	lhu	a5,-144(s0)
    3dd4:	d7f5                	beqz	a5,3dc0 <concreate+0xbc>
    if(de.name[0] == 'C' && de.name[2] == '\0'){
    3dd6:	f7244783          	lbu	a5,-142(s0)
    3dda:	ff4793e3          	bne	a5,s4,3dc0 <concreate+0xbc>
    3dde:	f7444783          	lbu	a5,-140(s0)
    3de2:	fff9                	bnez	a5,3dc0 <concreate+0xbc>
      i = de.name[1] - '0';
    3de4:	f7344783          	lbu	a5,-141(s0)
    3de8:	fd07879b          	addiw	a5,a5,-48
    3dec:	0007871b          	sext.w	a4,a5
      if(i < 0 || i >= sizeof(fa)){
    3df0:	02eb6063          	bltu	s6,a4,3e10 <concreate+0x10c>
      if(fa[i]){
    3df4:	fb070793          	addi	a5,a4,-80
    3df8:	97a2                	add	a5,a5,s0
    3dfa:	fd07c783          	lbu	a5,-48(a5)
    3dfe:	e78d                	bnez	a5,3e28 <concreate+0x124>
      fa[i] = 1;
    3e00:	fb070793          	addi	a5,a4,-80
    3e04:	00878733          	add	a4,a5,s0
    3e08:	fd770823          	sb	s7,-48(a4)
      n++;
    3e0c:	2a85                	addiw	s5,s5,1
    3e0e:	bf4d                	j	3dc0 <concreate+0xbc>
        printf("%s: concreate weird file %s\n", s, de.name);
    3e10:	f7240613          	addi	a2,s0,-142
    3e14:	85ce                	mv	a1,s3
    3e16:	00003517          	auipc	a0,0x3
    3e1a:	0ea50513          	addi	a0,a0,234 # 6f00 <malloc+0x1cac>
    3e1e:	382010ef          	jal	51a0 <printf>
        exit(1);
    3e22:	4505                	li	a0,1
    3e24:	74d000ef          	jal	4d70 <exit>
        printf("%s: concreate duplicate file %s\n", s, de.name);
    3e28:	f7240613          	addi	a2,s0,-142
    3e2c:	85ce                	mv	a1,s3
    3e2e:	00003517          	auipc	a0,0x3
    3e32:	0f250513          	addi	a0,a0,242 # 6f20 <malloc+0x1ccc>
    3e36:	36a010ef          	jal	51a0 <printf>
        exit(1);
    3e3a:	4505                	li	a0,1
    3e3c:	735000ef          	jal	4d70 <exit>
  close(fd);
    3e40:	854a                	mv	a0,s2
    3e42:	757000ef          	jal	4d98 <close>
  if(n != N){
    3e46:	02800793          	li	a5,40
    3e4a:	00fa9763          	bne	s5,a5,3e58 <concreate+0x154>
    if(((i % 3) == 0 && pid == 0) ||
    3e4e:	4a8d                	li	s5,3
    3e50:	4b05                	li	s6,1
  for(i = 0; i < N; i++){
    3e52:	02800a13          	li	s4,40
    3e56:	a079                	j	3ee4 <concreate+0x1e0>
    printf("%s: concreate not enough files in directory listing\n", s);
    3e58:	85ce                	mv	a1,s3
    3e5a:	00003517          	auipc	a0,0x3
    3e5e:	0ee50513          	addi	a0,a0,238 # 6f48 <malloc+0x1cf4>
    3e62:	33e010ef          	jal	51a0 <printf>
    exit(1);
    3e66:	4505                	li	a0,1
    3e68:	709000ef          	jal	4d70 <exit>
      printf("%s: fork failed\n", s);
    3e6c:	85ce                	mv	a1,s3
    3e6e:	00002517          	auipc	a0,0x2
    3e72:	daa50513          	addi	a0,a0,-598 # 5c18 <malloc+0x9c4>
    3e76:	32a010ef          	jal	51a0 <printf>
      exit(1);
    3e7a:	4505                	li	a0,1
    3e7c:	6f5000ef          	jal	4d70 <exit>
      close(open(file, 0));
    3e80:	4581                	li	a1,0
    3e82:	fa840513          	addi	a0,s0,-88
    3e86:	72b000ef          	jal	4db0 <open>
    3e8a:	70f000ef          	jal	4d98 <close>
      close(open(file, 0));
    3e8e:	4581                	li	a1,0
    3e90:	fa840513          	addi	a0,s0,-88
    3e94:	71d000ef          	jal	4db0 <open>
    3e98:	701000ef          	jal	4d98 <close>
      close(open(file, 0));
    3e9c:	4581                	li	a1,0
    3e9e:	fa840513          	addi	a0,s0,-88
    3ea2:	70f000ef          	jal	4db0 <open>
    3ea6:	6f3000ef          	jal	4d98 <close>
      close(open(file, 0));
    3eaa:	4581                	li	a1,0
    3eac:	fa840513          	addi	a0,s0,-88
    3eb0:	701000ef          	jal	4db0 <open>
    3eb4:	6e5000ef          	jal	4d98 <close>
      close(open(file, 0));
    3eb8:	4581                	li	a1,0
    3eba:	fa840513          	addi	a0,s0,-88
    3ebe:	6f3000ef          	jal	4db0 <open>
    3ec2:	6d7000ef          	jal	4d98 <close>
      close(open(file, 0));
    3ec6:	4581                	li	a1,0
    3ec8:	fa840513          	addi	a0,s0,-88
    3ecc:	6e5000ef          	jal	4db0 <open>
    3ed0:	6c9000ef          	jal	4d98 <close>
    if(pid == 0)
    3ed4:	06090363          	beqz	s2,3f3a <concreate+0x236>
      wait(0);
    3ed8:	4501                	li	a0,0
    3eda:	69f000ef          	jal	4d78 <wait>
  for(i = 0; i < N; i++){
    3ede:	2485                	addiw	s1,s1,1
    3ee0:	0b448963          	beq	s1,s4,3f92 <concreate+0x28e>
    file[1] = '0' + i;
    3ee4:	0304879b          	addiw	a5,s1,48
    3ee8:	faf404a3          	sb	a5,-87(s0)
    pid = fork();
    3eec:	67d000ef          	jal	4d68 <fork>
    3ef0:	892a                	mv	s2,a0
    if(pid < 0){
    3ef2:	f6054de3          	bltz	a0,3e6c <concreate+0x168>
    if(((i % 3) == 0 && pid == 0) ||
    3ef6:	0354e73b          	remw	a4,s1,s5
    3efa:	00a767b3          	or	a5,a4,a0
    3efe:	2781                	sext.w	a5,a5
    3f00:	d3c1                	beqz	a5,3e80 <concreate+0x17c>
    3f02:	01671363          	bne	a4,s6,3f08 <concreate+0x204>
       ((i % 3) == 1 && pid != 0)){
    3f06:	fd2d                	bnez	a0,3e80 <concreate+0x17c>
      unlink(file);
    3f08:	fa840513          	addi	a0,s0,-88
    3f0c:	6b5000ef          	jal	4dc0 <unlink>
      unlink(file);
    3f10:	fa840513          	addi	a0,s0,-88
    3f14:	6ad000ef          	jal	4dc0 <unlink>
      unlink(file);
    3f18:	fa840513          	addi	a0,s0,-88
    3f1c:	6a5000ef          	jal	4dc0 <unlink>
      unlink(file);
    3f20:	fa840513          	addi	a0,s0,-88
    3f24:	69d000ef          	jal	4dc0 <unlink>
      unlink(file);
    3f28:	fa840513          	addi	a0,s0,-88
    3f2c:	695000ef          	jal	4dc0 <unlink>
      unlink(file);
    3f30:	fa840513          	addi	a0,s0,-88
    3f34:	68d000ef          	jal	4dc0 <unlink>
    3f38:	bf71                	j	3ed4 <concreate+0x1d0>
      exit(0);
    3f3a:	4501                	li	a0,0
    3f3c:	635000ef          	jal	4d70 <exit>
      close(fd);
    3f40:	659000ef          	jal	4d98 <close>
    if(pid == 0) {
    3f44:	b599                	j	3d8a <concreate+0x86>
      close(fd);
    3f46:	653000ef          	jal	4d98 <close>
      wait(&xstatus);
    3f4a:	f6c40513          	addi	a0,s0,-148
    3f4e:	62b000ef          	jal	4d78 <wait>
      if(xstatus != 0)
    3f52:	f6c42483          	lw	s1,-148(s0)
    3f56:	e2049de3          	bnez	s1,3d90 <concreate+0x8c>
  for(i = 0; i < N; i++){
    3f5a:	2905                	addiw	s2,s2,1
    3f5c:	e3490de3          	beq	s2,s4,3d96 <concreate+0x92>
    file[1] = '0' + i;
    3f60:	0309079b          	addiw	a5,s2,48
    3f64:	faf404a3          	sb	a5,-87(s0)
    unlink(file);
    3f68:	fa840513          	addi	a0,s0,-88
    3f6c:	655000ef          	jal	4dc0 <unlink>
    pid = fork();
    3f70:	5f9000ef          	jal	4d68 <fork>
    if(pid && (i % 3) == 1){
    3f74:	dc050ae3          	beqz	a0,3d48 <concreate+0x44>
    3f78:	036967bb          	remw	a5,s2,s6
    3f7c:	dd5780e3          	beq	a5,s5,3d3c <concreate+0x38>
      fd = open(file, O_CREATE | O_RDWR);
    3f80:	20200593          	li	a1,514
    3f84:	fa840513          	addi	a0,s0,-88
    3f88:	629000ef          	jal	4db0 <open>
      if(fd < 0){
    3f8c:	fa055de3          	bgez	a0,3f46 <concreate+0x242>
    3f90:	bbd1                	j	3d64 <concreate+0x60>
}
    3f92:	60ea                	ld	ra,152(sp)
    3f94:	644a                	ld	s0,144(sp)
    3f96:	64aa                	ld	s1,136(sp)
    3f98:	690a                	ld	s2,128(sp)
    3f9a:	79e6                	ld	s3,120(sp)
    3f9c:	7a46                	ld	s4,112(sp)
    3f9e:	7aa6                	ld	s5,104(sp)
    3fa0:	7b06                	ld	s6,96(sp)
    3fa2:	6be6                	ld	s7,88(sp)
    3fa4:	610d                	addi	sp,sp,160
    3fa6:	8082                	ret

0000000000003fa8 <bigfile>:
{
    3fa8:	7139                	addi	sp,sp,-64
    3faa:	fc06                	sd	ra,56(sp)
    3fac:	f822                	sd	s0,48(sp)
    3fae:	f426                	sd	s1,40(sp)
    3fb0:	f04a                	sd	s2,32(sp)
    3fb2:	ec4e                	sd	s3,24(sp)
    3fb4:	e852                	sd	s4,16(sp)
    3fb6:	e456                	sd	s5,8(sp)
    3fb8:	0080                	addi	s0,sp,64
    3fba:	8aaa                	mv	s5,a0
  unlink("bigfile.dat");
    3fbc:	00003517          	auipc	a0,0x3
    3fc0:	fc450513          	addi	a0,a0,-60 # 6f80 <malloc+0x1d2c>
    3fc4:	5fd000ef          	jal	4dc0 <unlink>
  fd = open("bigfile.dat", O_CREATE | O_RDWR);
    3fc8:	20200593          	li	a1,514
    3fcc:	00003517          	auipc	a0,0x3
    3fd0:	fb450513          	addi	a0,a0,-76 # 6f80 <malloc+0x1d2c>
    3fd4:	5dd000ef          	jal	4db0 <open>
    3fd8:	89aa                	mv	s3,a0
  for(i = 0; i < N; i++){
    3fda:	4481                	li	s1,0
    memset(buf, i, SZ);
    3fdc:	00009917          	auipc	s2,0x9
    3fe0:	ccc90913          	addi	s2,s2,-820 # cca8 <buf>
  for(i = 0; i < N; i++){
    3fe4:	4a51                	li	s4,20
  if(fd < 0){
    3fe6:	08054663          	bltz	a0,4072 <bigfile+0xca>
    memset(buf, i, SZ);
    3fea:	25800613          	li	a2,600
    3fee:	85a6                	mv	a1,s1
    3ff0:	854a                	mv	a0,s2
    3ff2:	36d000ef          	jal	4b5e <memset>
    if(write(fd, buf, SZ) != SZ){
    3ff6:	25800613          	li	a2,600
    3ffa:	85ca                	mv	a1,s2
    3ffc:	854e                	mv	a0,s3
    3ffe:	593000ef          	jal	4d90 <write>
    4002:	25800793          	li	a5,600
    4006:	08f51063          	bne	a0,a5,4086 <bigfile+0xde>
  for(i = 0; i < N; i++){
    400a:	2485                	addiw	s1,s1,1
    400c:	fd449fe3          	bne	s1,s4,3fea <bigfile+0x42>
  close(fd);
    4010:	854e                	mv	a0,s3
    4012:	587000ef          	jal	4d98 <close>
  fd = open("bigfile.dat", 0);
    4016:	4581                	li	a1,0
    4018:	00003517          	auipc	a0,0x3
    401c:	f6850513          	addi	a0,a0,-152 # 6f80 <malloc+0x1d2c>
    4020:	591000ef          	jal	4db0 <open>
    4024:	8a2a                	mv	s4,a0
  total = 0;
    4026:	4981                	li	s3,0
  for(i = 0; ; i++){
    4028:	4481                	li	s1,0
    cc = read(fd, buf, SZ/2);
    402a:	00009917          	auipc	s2,0x9
    402e:	c7e90913          	addi	s2,s2,-898 # cca8 <buf>
  if(fd < 0){
    4032:	06054463          	bltz	a0,409a <bigfile+0xf2>
    cc = read(fd, buf, SZ/2);
    4036:	12c00613          	li	a2,300
    403a:	85ca                	mv	a1,s2
    403c:	8552                	mv	a0,s4
    403e:	54b000ef          	jal	4d88 <read>
    if(cc < 0){
    4042:	06054663          	bltz	a0,40ae <bigfile+0x106>
    if(cc == 0)
    4046:	c155                	beqz	a0,40ea <bigfile+0x142>
    if(cc != SZ/2){
    4048:	12c00793          	li	a5,300
    404c:	06f51b63          	bne	a0,a5,40c2 <bigfile+0x11a>
    if(buf[0] != i/2 || buf[SZ/2-1] != i/2){
    4050:	01f4d79b          	srliw	a5,s1,0x1f
    4054:	9fa5                	addw	a5,a5,s1
    4056:	4017d79b          	sraiw	a5,a5,0x1
    405a:	00094703          	lbu	a4,0(s2)
    405e:	06f71c63          	bne	a4,a5,40d6 <bigfile+0x12e>
    4062:	12b94703          	lbu	a4,299(s2)
    4066:	06f71863          	bne	a4,a5,40d6 <bigfile+0x12e>
    total += cc;
    406a:	12c9899b          	addiw	s3,s3,300
  for(i = 0; ; i++){
    406e:	2485                	addiw	s1,s1,1
    cc = read(fd, buf, SZ/2);
    4070:	b7d9                	j	4036 <bigfile+0x8e>
    printf("%s: cannot create bigfile", s);
    4072:	85d6                	mv	a1,s5
    4074:	00003517          	auipc	a0,0x3
    4078:	f1c50513          	addi	a0,a0,-228 # 6f90 <malloc+0x1d3c>
    407c:	124010ef          	jal	51a0 <printf>
    exit(1);
    4080:	4505                	li	a0,1
    4082:	4ef000ef          	jal	4d70 <exit>
      printf("%s: write bigfile failed\n", s);
    4086:	85d6                	mv	a1,s5
    4088:	00003517          	auipc	a0,0x3
    408c:	f2850513          	addi	a0,a0,-216 # 6fb0 <malloc+0x1d5c>
    4090:	110010ef          	jal	51a0 <printf>
      exit(1);
    4094:	4505                	li	a0,1
    4096:	4db000ef          	jal	4d70 <exit>
    printf("%s: cannot open bigfile\n", s);
    409a:	85d6                	mv	a1,s5
    409c:	00003517          	auipc	a0,0x3
    40a0:	f3450513          	addi	a0,a0,-204 # 6fd0 <malloc+0x1d7c>
    40a4:	0fc010ef          	jal	51a0 <printf>
    exit(1);
    40a8:	4505                	li	a0,1
    40aa:	4c7000ef          	jal	4d70 <exit>
      printf("%s: read bigfile failed\n", s);
    40ae:	85d6                	mv	a1,s5
    40b0:	00003517          	auipc	a0,0x3
    40b4:	f4050513          	addi	a0,a0,-192 # 6ff0 <malloc+0x1d9c>
    40b8:	0e8010ef          	jal	51a0 <printf>
      exit(1);
    40bc:	4505                	li	a0,1
    40be:	4b3000ef          	jal	4d70 <exit>
      printf("%s: short read bigfile\n", s);
    40c2:	85d6                	mv	a1,s5
    40c4:	00003517          	auipc	a0,0x3
    40c8:	f4c50513          	addi	a0,a0,-180 # 7010 <malloc+0x1dbc>
    40cc:	0d4010ef          	jal	51a0 <printf>
      exit(1);
    40d0:	4505                	li	a0,1
    40d2:	49f000ef          	jal	4d70 <exit>
      printf("%s: read bigfile wrong data\n", s);
    40d6:	85d6                	mv	a1,s5
    40d8:	00003517          	auipc	a0,0x3
    40dc:	f5050513          	addi	a0,a0,-176 # 7028 <malloc+0x1dd4>
    40e0:	0c0010ef          	jal	51a0 <printf>
      exit(1);
    40e4:	4505                	li	a0,1
    40e6:	48b000ef          	jal	4d70 <exit>
  close(fd);
    40ea:	8552                	mv	a0,s4
    40ec:	4ad000ef          	jal	4d98 <close>
  if(total != N*SZ){
    40f0:	678d                	lui	a5,0x3
    40f2:	ee078793          	addi	a5,a5,-288 # 2ee0 <subdir+0x45c>
    40f6:	02f99163          	bne	s3,a5,4118 <bigfile+0x170>
  unlink("bigfile.dat");
    40fa:	00003517          	auipc	a0,0x3
    40fe:	e8650513          	addi	a0,a0,-378 # 6f80 <malloc+0x1d2c>
    4102:	4bf000ef          	jal	4dc0 <unlink>
}
    4106:	70e2                	ld	ra,56(sp)
    4108:	7442                	ld	s0,48(sp)
    410a:	74a2                	ld	s1,40(sp)
    410c:	7902                	ld	s2,32(sp)
    410e:	69e2                	ld	s3,24(sp)
    4110:	6a42                	ld	s4,16(sp)
    4112:	6aa2                	ld	s5,8(sp)
    4114:	6121                	addi	sp,sp,64
    4116:	8082                	ret
    printf("%s: read bigfile wrong total\n", s);
    4118:	85d6                	mv	a1,s5
    411a:	00003517          	auipc	a0,0x3
    411e:	f2e50513          	addi	a0,a0,-210 # 7048 <malloc+0x1df4>
    4122:	07e010ef          	jal	51a0 <printf>
    exit(1);
    4126:	4505                	li	a0,1
    4128:	449000ef          	jal	4d70 <exit>

000000000000412c <bigargtest>:
{
    412c:	7121                	addi	sp,sp,-448
    412e:	ff06                	sd	ra,440(sp)
    4130:	fb22                	sd	s0,432(sp)
    4132:	f726                	sd	s1,424(sp)
    4134:	0380                	addi	s0,sp,448
    4136:	84aa                	mv	s1,a0
  unlink("bigarg-ok");
    4138:	00003517          	auipc	a0,0x3
    413c:	f3050513          	addi	a0,a0,-208 # 7068 <malloc+0x1e14>
    4140:	481000ef          	jal	4dc0 <unlink>
  pid = fork();
    4144:	425000ef          	jal	4d68 <fork>
  if(pid == 0){
    4148:	c915                	beqz	a0,417c <bigargtest+0x50>
  } else if(pid < 0){
    414a:	08054a63          	bltz	a0,41de <bigargtest+0xb2>
  wait(&xstatus);
    414e:	fdc40513          	addi	a0,s0,-36
    4152:	427000ef          	jal	4d78 <wait>
  if(xstatus != 0)
    4156:	fdc42503          	lw	a0,-36(s0)
    415a:	ed41                	bnez	a0,41f2 <bigargtest+0xc6>
  fd = open("bigarg-ok", 0);
    415c:	4581                	li	a1,0
    415e:	00003517          	auipc	a0,0x3
    4162:	f0a50513          	addi	a0,a0,-246 # 7068 <malloc+0x1e14>
    4166:	44b000ef          	jal	4db0 <open>
  if(fd < 0){
    416a:	08054663          	bltz	a0,41f6 <bigargtest+0xca>
  close(fd);
    416e:	42b000ef          	jal	4d98 <close>
}
    4172:	70fa                	ld	ra,440(sp)
    4174:	745a                	ld	s0,432(sp)
    4176:	74ba                	ld	s1,424(sp)
    4178:	6139                	addi	sp,sp,448
    417a:	8082                	ret
    memset(big, ' ', sizeof(big));
    417c:	19000613          	li	a2,400
    4180:	02000593          	li	a1,32
    4184:	e4840513          	addi	a0,s0,-440
    4188:	1d7000ef          	jal	4b5e <memset>
    big[sizeof(big)-1] = '\0';
    418c:	fc040ba3          	sb	zero,-41(s0)
    for(i = 0; i < MAXARG-1; i++)
    4190:	00005797          	auipc	a5,0x5
    4194:	30078793          	addi	a5,a5,768 # 9490 <args.1>
    4198:	00005697          	auipc	a3,0x5
    419c:	3f068693          	addi	a3,a3,1008 # 9588 <args.1+0xf8>
      args[i] = big;
    41a0:	e4840713          	addi	a4,s0,-440
    41a4:	e398                	sd	a4,0(a5)
    for(i = 0; i < MAXARG-1; i++)
    41a6:	07a1                	addi	a5,a5,8
    41a8:	fed79ee3          	bne	a5,a3,41a4 <bigargtest+0x78>
    args[MAXARG-1] = 0;
    41ac:	00005597          	auipc	a1,0x5
    41b0:	2e458593          	addi	a1,a1,740 # 9490 <args.1>
    41b4:	0e05bc23          	sd	zero,248(a1)
    exec("echo", args);
    41b8:	00001517          	auipc	a0,0x1
    41bc:	1d050513          	addi	a0,a0,464 # 5388 <malloc+0x134>
    41c0:	3e9000ef          	jal	4da8 <exec>
    fd = open("bigarg-ok", O_CREATE);
    41c4:	20000593          	li	a1,512
    41c8:	00003517          	auipc	a0,0x3
    41cc:	ea050513          	addi	a0,a0,-352 # 7068 <malloc+0x1e14>
    41d0:	3e1000ef          	jal	4db0 <open>
    close(fd);
    41d4:	3c5000ef          	jal	4d98 <close>
    exit(0);
    41d8:	4501                	li	a0,0
    41da:	397000ef          	jal	4d70 <exit>
    printf("%s: bigargtest: fork failed\n", s);
    41de:	85a6                	mv	a1,s1
    41e0:	00003517          	auipc	a0,0x3
    41e4:	e9850513          	addi	a0,a0,-360 # 7078 <malloc+0x1e24>
    41e8:	7b9000ef          	jal	51a0 <printf>
    exit(1);
    41ec:	4505                	li	a0,1
    41ee:	383000ef          	jal	4d70 <exit>
    exit(xstatus);
    41f2:	37f000ef          	jal	4d70 <exit>
    printf("%s: bigarg test failed!\n", s);
    41f6:	85a6                	mv	a1,s1
    41f8:	00003517          	auipc	a0,0x3
    41fc:	ea050513          	addi	a0,a0,-352 # 7098 <malloc+0x1e44>
    4200:	7a1000ef          	jal	51a0 <printf>
    exit(1);
    4204:	4505                	li	a0,1
    4206:	36b000ef          	jal	4d70 <exit>

000000000000420a <lazy_alloc>:
{
    420a:	1141                	addi	sp,sp,-16
    420c:	e406                	sd	ra,8(sp)
    420e:	e022                	sd	s0,0(sp)
    4210:	0800                	addi	s0,sp,16
  prev_end = sbrklazy(REGION_SZ);
    4212:	40000537          	lui	a0,0x40000
    4216:	33d000ef          	jal	4d52 <sbrklazy>
  if (prev_end == (char *) SBRK_ERROR) {
    421a:	57fd                	li	a5,-1
    421c:	02f50a63          	beq	a0,a5,4250 <lazy_alloc+0x46>
  for (i = prev_end + PGSIZE; i < new_end; i += 64 * PGSIZE)
    4220:	6605                	lui	a2,0x1
    4222:	962a                	add	a2,a2,a0
    4224:	400017b7          	lui	a5,0x40001
    4228:	00f50733          	add	a4,a0,a5
    422c:	87b2                	mv	a5,a2
    422e:	000406b7          	lui	a3,0x40
    *(char **)i = i;
    4232:	e39c                	sd	a5,0(a5)
  for (i = prev_end + PGSIZE; i < new_end; i += 64 * PGSIZE)
    4234:	97b6                	add	a5,a5,a3
    4236:	fee79ee3          	bne	a5,a4,4232 <lazy_alloc+0x28>
  for (i = prev_end + PGSIZE; i < new_end; i += 64 * PGSIZE) {
    423a:	000406b7          	lui	a3,0x40
    if (*(char **)i != i) {
    423e:	621c                	ld	a5,0(a2)
    4240:	02c79163          	bne	a5,a2,4262 <lazy_alloc+0x58>
  for (i = prev_end + PGSIZE; i < new_end; i += 64 * PGSIZE) {
    4244:	9636                	add	a2,a2,a3
    4246:	fee61ce3          	bne	a2,a4,423e <lazy_alloc+0x34>
  exit(0);
    424a:	4501                	li	a0,0
    424c:	325000ef          	jal	4d70 <exit>
    printf("sbrklazy() failed\n");
    4250:	00003517          	auipc	a0,0x3
    4254:	e6850513          	addi	a0,a0,-408 # 70b8 <malloc+0x1e64>
    4258:	749000ef          	jal	51a0 <printf>
    exit(1);
    425c:	4505                	li	a0,1
    425e:	313000ef          	jal	4d70 <exit>
      printf("failed to read value from memory\n");
    4262:	00003517          	auipc	a0,0x3
    4266:	e6e50513          	addi	a0,a0,-402 # 70d0 <malloc+0x1e7c>
    426a:	737000ef          	jal	51a0 <printf>
      exit(1);
    426e:	4505                	li	a0,1
    4270:	301000ef          	jal	4d70 <exit>

0000000000004274 <lazy_unmap>:
{
    4274:	7139                	addi	sp,sp,-64
    4276:	fc06                	sd	ra,56(sp)
    4278:	f822                	sd	s0,48(sp)
    427a:	0080                	addi	s0,sp,64
  prev_end = sbrklazy(REGION_SZ);
    427c:	40000537          	lui	a0,0x40000
    4280:	2d3000ef          	jal	4d52 <sbrklazy>
  if (prev_end == (char*)SBRK_ERROR) {
    4284:	57fd                	li	a5,-1
    4286:	04f50663          	beq	a0,a5,42d2 <lazy_unmap+0x5e>
    428a:	f426                	sd	s1,40(sp)
    428c:	f04a                	sd	s2,32(sp)
    428e:	ec4e                	sd	s3,24(sp)
  for (i = prev_end + PGSIZE; i < new_end; i += PGSIZE * PGSIZE)
    4290:	6905                	lui	s2,0x1
    4292:	992a                	add	s2,s2,a0
    4294:	400017b7          	lui	a5,0x40001
    4298:	00f504b3          	add	s1,a0,a5
    429c:	87ca                	mv	a5,s2
    429e:	01000737          	lui	a4,0x1000
    *(char **)i = i;
    42a2:	e39c                	sd	a5,0(a5)
  for (i = prev_end + PGSIZE; i < new_end; i += PGSIZE * PGSIZE)
    42a4:	97ba                	add	a5,a5,a4
    42a6:	fe979ee3          	bne	a5,s1,42a2 <lazy_unmap+0x2e>
  for (i = prev_end + PGSIZE; i < new_end; i += PGSIZE * PGSIZE) {
    42aa:	010009b7          	lui	s3,0x1000
    pid = fork();
    42ae:	2bb000ef          	jal	4d68 <fork>
    if (pid < 0) {
    42b2:	02054c63          	bltz	a0,42ea <lazy_unmap+0x76>
    } else if (pid == 0) {
    42b6:	c139                	beqz	a0,42fc <lazy_unmap+0x88>
      wait(&status);
    42b8:	fcc40513          	addi	a0,s0,-52
    42bc:	2bd000ef          	jal	4d78 <wait>
      if (status == 0) {
    42c0:	fcc42783          	lw	a5,-52(s0)
    42c4:	c7a9                	beqz	a5,430e <lazy_unmap+0x9a>
  for (i = prev_end + PGSIZE; i < new_end; i += PGSIZE * PGSIZE) {
    42c6:	994e                	add	s2,s2,s3
    42c8:	fe9913e3          	bne	s2,s1,42ae <lazy_unmap+0x3a>
  exit(0);
    42cc:	4501                	li	a0,0
    42ce:	2a3000ef          	jal	4d70 <exit>
    42d2:	f426                	sd	s1,40(sp)
    42d4:	f04a                	sd	s2,32(sp)
    42d6:	ec4e                	sd	s3,24(sp)
    printf("sbrklazy() failed\n");
    42d8:	00003517          	auipc	a0,0x3
    42dc:	de050513          	addi	a0,a0,-544 # 70b8 <malloc+0x1e64>
    42e0:	6c1000ef          	jal	51a0 <printf>
    exit(1);
    42e4:	4505                	li	a0,1
    42e6:	28b000ef          	jal	4d70 <exit>
      printf("error forking\n");
    42ea:	00003517          	auipc	a0,0x3
    42ee:	e0e50513          	addi	a0,a0,-498 # 70f8 <malloc+0x1ea4>
    42f2:	6af000ef          	jal	51a0 <printf>
      exit(1);
    42f6:	4505                	li	a0,1
    42f8:	279000ef          	jal	4d70 <exit>
      sbrklazy(-1L * REGION_SZ);
    42fc:	c0000537          	lui	a0,0xc0000
    4300:	253000ef          	jal	4d52 <sbrklazy>
      *(char **)i = i;
    4304:	01293023          	sd	s2,0(s2) # 1000 <badarg>
      exit(0);
    4308:	4501                	li	a0,0
    430a:	267000ef          	jal	4d70 <exit>
        printf("memory not unmapped\n");
    430e:	00003517          	auipc	a0,0x3
    4312:	dfa50513          	addi	a0,a0,-518 # 7108 <malloc+0x1eb4>
    4316:	68b000ef          	jal	51a0 <printf>
        exit(1);
    431a:	4505                	li	a0,1
    431c:	255000ef          	jal	4d70 <exit>

0000000000004320 <lazy_copy>:
{
    4320:	7159                	addi	sp,sp,-112
    4322:	f486                	sd	ra,104(sp)
    4324:	f0a2                	sd	s0,96(sp)
    4326:	eca6                	sd	s1,88(sp)
    4328:	e8ca                	sd	s2,80(sp)
    432a:	e4ce                	sd	s3,72(sp)
    432c:	e0d2                	sd	s4,64(sp)
    432e:	fc56                	sd	s5,56(sp)
    4330:	f85a                	sd	s6,48(sp)
    4332:	1880                	addi	s0,sp,112
    char *p = sbrk(0);
    4334:	4501                	li	a0,0
    4336:	207000ef          	jal	4d3c <sbrk>
    433a:	84aa                	mv	s1,a0
    sbrklazy(4*PGSIZE);
    433c:	6511                	lui	a0,0x4
    433e:	215000ef          	jal	4d52 <sbrklazy>
    open(p + 8192, 0);
    4342:	4581                	li	a1,0
    4344:	6509                	lui	a0,0x2
    4346:	9526                	add	a0,a0,s1
    4348:	269000ef          	jal	4db0 <open>
    void *xx = sbrk(0);
    434c:	4501                	li	a0,0
    434e:	1ef000ef          	jal	4d3c <sbrk>
    4352:	84aa                	mv	s1,a0
    void *ret = sbrk(-(((uint64) xx)+1));
    4354:	fff54513          	not	a0,a0
    4358:	2501                	sext.w	a0,a0
    435a:	1e3000ef          	jal	4d3c <sbrk>
    if(ret != xx){
    435e:	00a48c63          	beq	s1,a0,4376 <lazy_copy+0x56>
    4362:	85aa                	mv	a1,a0
      printf("sbrk(sbrk(0)+1) returned %p, not old sz\n", ret);
    4364:	00003517          	auipc	a0,0x3
    4368:	dbc50513          	addi	a0,a0,-580 # 7120 <malloc+0x1ecc>
    436c:	635000ef          	jal	51a0 <printf>
      exit(1);
    4370:	4505                	li	a0,1
    4372:	1ff000ef          	jal	4d70 <exit>
  unsigned long bad[] = {
    4376:	00003797          	auipc	a5,0x3
    437a:	54a78793          	addi	a5,a5,1354 # 78c0 <malloc+0x266c>
    437e:	7fa8                	ld	a0,120(a5)
    4380:	63cc                	ld	a1,128(a5)
    4382:	67d0                	ld	a2,136(a5)
    4384:	6bd4                	ld	a3,144(a5)
    4386:	6fd8                	ld	a4,152(a5)
    4388:	73dc                	ld	a5,160(a5)
    438a:	f8a43823          	sd	a0,-112(s0)
    438e:	f8b43c23          	sd	a1,-104(s0)
    4392:	fac43023          	sd	a2,-96(s0)
    4396:	fad43423          	sd	a3,-88(s0)
    439a:	fae43823          	sd	a4,-80(s0)
    439e:	faf43c23          	sd	a5,-72(s0)
  for(int i = 0; i < sizeof(bad)/sizeof(bad[0]); i++){
    43a2:	f9040913          	addi	s2,s0,-112
    43a6:	fc040b13          	addi	s6,s0,-64
    int fd = open("README", 0);
    43aa:	00001a17          	auipc	s4,0x1
    43ae:	1b6a0a13          	addi	s4,s4,438 # 5560 <malloc+0x30c>
    fd = open("junk", O_CREATE|O_RDWR|O_TRUNC);
    43b2:	00001a97          	auipc	s5,0x1
    43b6:	0bea8a93          	addi	s5,s5,190 # 5470 <malloc+0x21c>
    int fd = open("README", 0);
    43ba:	4581                	li	a1,0
    43bc:	8552                	mv	a0,s4
    43be:	1f3000ef          	jal	4db0 <open>
    43c2:	84aa                	mv	s1,a0
    if(fd < 0) { printf("cannot open README\n"); exit(1); }
    43c4:	04054663          	bltz	a0,4410 <lazy_copy+0xf0>
    if(read(fd, (char*)bad[i], 512) >= 0) { printf("read succeeded\n");  exit(1); }
    43c8:	00093983          	ld	s3,0(s2)
    43cc:	20000613          	li	a2,512
    43d0:	85ce                	mv	a1,s3
    43d2:	1b7000ef          	jal	4d88 <read>
    43d6:	04055663          	bgez	a0,4422 <lazy_copy+0x102>
    close(fd);
    43da:	8526                	mv	a0,s1
    43dc:	1bd000ef          	jal	4d98 <close>
    fd = open("junk", O_CREATE|O_RDWR|O_TRUNC);
    43e0:	60200593          	li	a1,1538
    43e4:	8556                	mv	a0,s5
    43e6:	1cb000ef          	jal	4db0 <open>
    43ea:	84aa                	mv	s1,a0
    if(fd < 0) { printf("cannot open junk\n"); exit(1); }
    43ec:	04054463          	bltz	a0,4434 <lazy_copy+0x114>
    if(write(fd, (char*)bad[i], 512) >= 0) { printf("write succeeded\n"); exit(1); }
    43f0:	20000613          	li	a2,512
    43f4:	85ce                	mv	a1,s3
    43f6:	19b000ef          	jal	4d90 <write>
    43fa:	04055663          	bgez	a0,4446 <lazy_copy+0x126>
    close(fd);
    43fe:	8526                	mv	a0,s1
    4400:	199000ef          	jal	4d98 <close>
  for(int i = 0; i < sizeof(bad)/sizeof(bad[0]); i++){
    4404:	0921                	addi	s2,s2,8
    4406:	fb691ae3          	bne	s2,s6,43ba <lazy_copy+0x9a>
  exit(0);
    440a:	4501                	li	a0,0
    440c:	165000ef          	jal	4d70 <exit>
    if(fd < 0) { printf("cannot open README\n"); exit(1); }
    4410:	00003517          	auipc	a0,0x3
    4414:	d4050513          	addi	a0,a0,-704 # 7150 <malloc+0x1efc>
    4418:	589000ef          	jal	51a0 <printf>
    441c:	4505                	li	a0,1
    441e:	153000ef          	jal	4d70 <exit>
    if(read(fd, (char*)bad[i], 512) >= 0) { printf("read succeeded\n");  exit(1); }
    4422:	00003517          	auipc	a0,0x3
    4426:	d4650513          	addi	a0,a0,-698 # 7168 <malloc+0x1f14>
    442a:	577000ef          	jal	51a0 <printf>
    442e:	4505                	li	a0,1
    4430:	141000ef          	jal	4d70 <exit>
    if(fd < 0) { printf("cannot open junk\n"); exit(1); }
    4434:	00003517          	auipc	a0,0x3
    4438:	d4450513          	addi	a0,a0,-700 # 7178 <malloc+0x1f24>
    443c:	565000ef          	jal	51a0 <printf>
    4440:	4505                	li	a0,1
    4442:	12f000ef          	jal	4d70 <exit>
    if(write(fd, (char*)bad[i], 512) >= 0) { printf("write succeeded\n"); exit(1); }
    4446:	00003517          	auipc	a0,0x3
    444a:	d4a50513          	addi	a0,a0,-694 # 7190 <malloc+0x1f3c>
    444e:	553000ef          	jal	51a0 <printf>
    4452:	4505                	li	a0,1
    4454:	11d000ef          	jal	4d70 <exit>

0000000000004458 <lazy_sbrk>:
{
    4458:	1101                	addi	sp,sp,-32
    445a:	ec06                	sd	ra,24(sp)
    445c:	e822                	sd	s0,16(sp)
    445e:	e426                	sd	s1,8(sp)
    4460:	e04a                	sd	s2,0(sp)
    4462:	1000                	addi	s0,sp,32
  char *p = sbrk(0);
    4464:	4501                	li	a0,0
    4466:	0d7000ef          	jal	4d3c <sbrk>
    446a:	84aa                	mv	s1,a0
  while ((uint64)p < MAXVA-(1<<30)) {
    446c:	0ff00793          	li	a5,255
    4470:	07fa                	slli	a5,a5,0x1e
    4472:	00f57d63          	bgeu	a0,a5,448c <lazy_sbrk+0x34>
    4476:	893e                	mv	s2,a5
    p = sbrklazy(1<<30);
    4478:	40000537          	lui	a0,0x40000
    447c:	0d7000ef          	jal	4d52 <sbrklazy>
    p = sbrklazy(0);
    4480:	4501                	li	a0,0
    4482:	0d1000ef          	jal	4d52 <sbrklazy>
    4486:	84aa                	mv	s1,a0
  while ((uint64)p < MAXVA-(1<<30)) {
    4488:	ff2568e3          	bltu	a0,s2,4478 <lazy_sbrk+0x20>
  int n = TRAPFRAME-PGSIZE-(uint64)p;
    448c:	7975                	lui	s2,0xffffd
    448e:	4099093b          	subw	s2,s2,s1
  char *p1 = sbrklazy(n);
    4492:	854a                	mv	a0,s2
    4494:	0bf000ef          	jal	4d52 <sbrklazy>
    4498:	862a                	mv	a2,a0
  if (p1 < 0 || p1 != p) {
    449a:	00950d63          	beq	a0,s1,44b4 <lazy_sbrk+0x5c>
    printf("sbrklazy(%d) returned %p, not expected %p\n", n, p1, p);
    449e:	86a6                	mv	a3,s1
    44a0:	85ca                	mv	a1,s2
    44a2:	00003517          	auipc	a0,0x3
    44a6:	d0650513          	addi	a0,a0,-762 # 71a8 <malloc+0x1f54>
    44aa:	4f7000ef          	jal	51a0 <printf>
    exit(1);
    44ae:	4505                	li	a0,1
    44b0:	0c1000ef          	jal	4d70 <exit>
  p = sbrk(PGSIZE);
    44b4:	6505                	lui	a0,0x1
    44b6:	087000ef          	jal	4d3c <sbrk>
    44ba:	862a                	mv	a2,a0
  if (p < 0 || (uint64)p != TRAPFRAME-PGSIZE) {
    44bc:	040007b7          	lui	a5,0x4000
    44c0:	17f5                	addi	a5,a5,-3 # 3fffffd <base+0x3ff0355>
    44c2:	07b2                	slli	a5,a5,0xc
    44c4:	00f50c63          	beq	a0,a5,44dc <lazy_sbrk+0x84>
    printf("sbrk(%d) returned %p, not expected TRAPFRAME-PGSIZE\n", PGSIZE, p);
    44c8:	6585                	lui	a1,0x1
    44ca:	00003517          	auipc	a0,0x3
    44ce:	d0e50513          	addi	a0,a0,-754 # 71d8 <malloc+0x1f84>
    44d2:	4cf000ef          	jal	51a0 <printf>
    exit(1);
    44d6:	4505                	li	a0,1
    44d8:	099000ef          	jal	4d70 <exit>
  p[0] = 1;
    44dc:	040007b7          	lui	a5,0x4000
    44e0:	17f5                	addi	a5,a5,-3 # 3fffffd <base+0x3ff0355>
    44e2:	07b2                	slli	a5,a5,0xc
    44e4:	4705                	li	a4,1
    44e6:	00e78023          	sb	a4,0(a5)
  if (p[1] != 0) {
    44ea:	0017c783          	lbu	a5,1(a5)
    44ee:	cb91                	beqz	a5,4502 <lazy_sbrk+0xaa>
    printf("sbrk() returned non-zero-filled memory\n");
    44f0:	00003517          	auipc	a0,0x3
    44f4:	d2050513          	addi	a0,a0,-736 # 7210 <malloc+0x1fbc>
    44f8:	4a9000ef          	jal	51a0 <printf>
    exit(1);
    44fc:	4505                	li	a0,1
    44fe:	073000ef          	jal	4d70 <exit>
  p = sbrk(1);
    4502:	4505                	li	a0,1
    4504:	039000ef          	jal	4d3c <sbrk>
    4508:	85aa                	mv	a1,a0
  if ((uint64)p != -1) {
    450a:	57fd                	li	a5,-1
    450c:	00f50b63          	beq	a0,a5,4522 <lazy_sbrk+0xca>
    printf("sbrk(1) returned %p, expected error\n", p);
    4510:	00003517          	auipc	a0,0x3
    4514:	d2850513          	addi	a0,a0,-728 # 7238 <malloc+0x1fe4>
    4518:	489000ef          	jal	51a0 <printf>
    exit(1);
    451c:	4505                	li	a0,1
    451e:	053000ef          	jal	4d70 <exit>
  p = sbrklazy(1);
    4522:	4505                	li	a0,1
    4524:	02f000ef          	jal	4d52 <sbrklazy>
    4528:	85aa                	mv	a1,a0
  if ((uint64)p != -1) {
    452a:	57fd                	li	a5,-1
    452c:	00f50b63          	beq	a0,a5,4542 <lazy_sbrk+0xea>
    printf("sbrklazy(1) returned %p, expected error\n", p);
    4530:	00003517          	auipc	a0,0x3
    4534:	d3050513          	addi	a0,a0,-720 # 7260 <malloc+0x200c>
    4538:	469000ef          	jal	51a0 <printf>
    exit(1);
    453c:	4505                	li	a0,1
    453e:	033000ef          	jal	4d70 <exit>
  exit(0);
    4542:	4501                	li	a0,0
    4544:	02d000ef          	jal	4d70 <exit>

0000000000004548 <sbrkmuch>:
{
    4548:	7179                	addi	sp,sp,-48
    454a:	f406                	sd	ra,40(sp)
    454c:	f022                	sd	s0,32(sp)
    454e:	ec26                	sd	s1,24(sp)
    4550:	e84a                	sd	s2,16(sp)
    4552:	e44e                	sd	s3,8(sp)
    4554:	e052                	sd	s4,0(sp)
    4556:	1800                	addi	s0,sp,48
    4558:	89aa                	mv	s3,a0
  oldbrk = sbrk(0);
    455a:	4501                	li	a0,0
    455c:	7e0000ef          	jal	4d3c <sbrk>
    4560:	892a                	mv	s2,a0
  a = sbrk(0);
    4562:	4501                	li	a0,0
    4564:	7d8000ef          	jal	4d3c <sbrk>
    4568:	84aa                	mv	s1,a0
  p = sbrk(amt);
    456a:	06400537          	lui	a0,0x6400
    456e:	9d05                	subw	a0,a0,s1
    4570:	7cc000ef          	jal	4d3c <sbrk>
  if (p != a) {
    4574:	08a49763          	bne	s1,a0,4602 <sbrkmuch+0xba>
  *lastaddr = 99;
    4578:	064007b7          	lui	a5,0x6400
    457c:	06300713          	li	a4,99
    4580:	fee78fa3          	sb	a4,-1(a5) # 63fffff <base+0x63f0357>
  a = sbrk(0);
    4584:	4501                	li	a0,0
    4586:	7b6000ef          	jal	4d3c <sbrk>
    458a:	84aa                	mv	s1,a0
  c = sbrk(-PGSIZE);
    458c:	757d                	lui	a0,0xfffff
    458e:	7ae000ef          	jal	4d3c <sbrk>
  if(c == (char*)SBRK_ERROR){
    4592:	57fd                	li	a5,-1
    4594:	08f50163          	beq	a0,a5,4616 <sbrkmuch+0xce>
  c = sbrk(0);
    4598:	4501                	li	a0,0
    459a:	7a2000ef          	jal	4d3c <sbrk>
  if(c != a - PGSIZE){
    459e:	77fd                	lui	a5,0xfffff
    45a0:	97a6                	add	a5,a5,s1
    45a2:	08f51463          	bne	a0,a5,462a <sbrkmuch+0xe2>
  a = sbrk(0);
    45a6:	4501                	li	a0,0
    45a8:	794000ef          	jal	4d3c <sbrk>
    45ac:	84aa                	mv	s1,a0
  c = sbrk(PGSIZE);
    45ae:	6505                	lui	a0,0x1
    45b0:	78c000ef          	jal	4d3c <sbrk>
    45b4:	8a2a                	mv	s4,a0
  if(c != a || sbrk(0) != a + PGSIZE){
    45b6:	08a49663          	bne	s1,a0,4642 <sbrkmuch+0xfa>
    45ba:	4501                	li	a0,0
    45bc:	780000ef          	jal	4d3c <sbrk>
    45c0:	6785                	lui	a5,0x1
    45c2:	97a6                	add	a5,a5,s1
    45c4:	06f51f63          	bne	a0,a5,4642 <sbrkmuch+0xfa>
  if(*lastaddr == 99){
    45c8:	064007b7          	lui	a5,0x6400
    45cc:	fff7c703          	lbu	a4,-1(a5) # 63fffff <base+0x63f0357>
    45d0:	06300793          	li	a5,99
    45d4:	08f70363          	beq	a4,a5,465a <sbrkmuch+0x112>
  a = sbrk(0);
    45d8:	4501                	li	a0,0
    45da:	762000ef          	jal	4d3c <sbrk>
    45de:	84aa                	mv	s1,a0
  c = sbrk(-(sbrk(0) - oldbrk));
    45e0:	4501                	li	a0,0
    45e2:	75a000ef          	jal	4d3c <sbrk>
    45e6:	40a9053b          	subw	a0,s2,a0
    45ea:	752000ef          	jal	4d3c <sbrk>
  if(c != a){
    45ee:	08a49063          	bne	s1,a0,466e <sbrkmuch+0x126>
}
    45f2:	70a2                	ld	ra,40(sp)
    45f4:	7402                	ld	s0,32(sp)
    45f6:	64e2                	ld	s1,24(sp)
    45f8:	6942                	ld	s2,16(sp)
    45fa:	69a2                	ld	s3,8(sp)
    45fc:	6a02                	ld	s4,0(sp)
    45fe:	6145                	addi	sp,sp,48
    4600:	8082                	ret
    printf("%s: sbrk test failed to grow big address space; enough phys mem?\n", s);
    4602:	85ce                	mv	a1,s3
    4604:	00003517          	auipc	a0,0x3
    4608:	c8c50513          	addi	a0,a0,-884 # 7290 <malloc+0x203c>
    460c:	395000ef          	jal	51a0 <printf>
    exit(1);
    4610:	4505                	li	a0,1
    4612:	75e000ef          	jal	4d70 <exit>
    printf("%s: sbrk could not deallocate\n", s);
    4616:	85ce                	mv	a1,s3
    4618:	00003517          	auipc	a0,0x3
    461c:	cc050513          	addi	a0,a0,-832 # 72d8 <malloc+0x2084>
    4620:	381000ef          	jal	51a0 <printf>
    exit(1);
    4624:	4505                	li	a0,1
    4626:	74a000ef          	jal	4d70 <exit>
    printf("%s: sbrk deallocation produced wrong address, a %p c %p\n", s, a, c);
    462a:	86aa                	mv	a3,a0
    462c:	8626                	mv	a2,s1
    462e:	85ce                	mv	a1,s3
    4630:	00003517          	auipc	a0,0x3
    4634:	cc850513          	addi	a0,a0,-824 # 72f8 <malloc+0x20a4>
    4638:	369000ef          	jal	51a0 <printf>
    exit(1);
    463c:	4505                	li	a0,1
    463e:	732000ef          	jal	4d70 <exit>
    printf("%s: sbrk re-allocation failed, a %p c %p\n", s, a, c);
    4642:	86d2                	mv	a3,s4
    4644:	8626                	mv	a2,s1
    4646:	85ce                	mv	a1,s3
    4648:	00003517          	auipc	a0,0x3
    464c:	cf050513          	addi	a0,a0,-784 # 7338 <malloc+0x20e4>
    4650:	351000ef          	jal	51a0 <printf>
    exit(1);
    4654:	4505                	li	a0,1
    4656:	71a000ef          	jal	4d70 <exit>
    printf("%s: sbrk de-allocation didn't really deallocate\n", s);
    465a:	85ce                	mv	a1,s3
    465c:	00003517          	auipc	a0,0x3
    4660:	d0c50513          	addi	a0,a0,-756 # 7368 <malloc+0x2114>
    4664:	33d000ef          	jal	51a0 <printf>
    exit(1);
    4668:	4505                	li	a0,1
    466a:	706000ef          	jal	4d70 <exit>
    printf("%s: sbrk downsize failed, a %p c %p\n", s, a, c);
    466e:	86aa                	mv	a3,a0
    4670:	8626                	mv	a2,s1
    4672:	85ce                	mv	a1,s3
    4674:	00003517          	auipc	a0,0x3
    4678:	d2c50513          	addi	a0,a0,-724 # 73a0 <malloc+0x214c>
    467c:	325000ef          	jal	51a0 <printf>
    exit(1);
    4680:	4505                	li	a0,1
    4682:	6ee000ef          	jal	4d70 <exit>

0000000000004686 <fsfull>:
{
    4686:	7135                	addi	sp,sp,-160
    4688:	ed06                	sd	ra,152(sp)
    468a:	e922                	sd	s0,144(sp)
    468c:	e526                	sd	s1,136(sp)
    468e:	e14a                	sd	s2,128(sp)
    4690:	fcce                	sd	s3,120(sp)
    4692:	f8d2                	sd	s4,112(sp)
    4694:	f4d6                	sd	s5,104(sp)
    4696:	f0da                	sd	s6,96(sp)
    4698:	ecde                	sd	s7,88(sp)
    469a:	e8e2                	sd	s8,80(sp)
    469c:	e4e6                	sd	s9,72(sp)
    469e:	e0ea                	sd	s10,64(sp)
    46a0:	1100                	addi	s0,sp,160
  printf("fsfull test\n");
    46a2:	00003517          	auipc	a0,0x3
    46a6:	d2650513          	addi	a0,a0,-730 # 73c8 <malloc+0x2174>
    46aa:	2f7000ef          	jal	51a0 <printf>
  for(nfiles = 0; ; nfiles++){
    46ae:	4481                	li	s1,0
    name[0] = 'f';
    46b0:	06600d13          	li	s10,102
    name[1] = '0' + nfiles / 1000;
    46b4:	3e800c13          	li	s8,1000
    name[2] = '0' + (nfiles % 1000) / 100;
    46b8:	06400b93          	li	s7,100
    name[3] = '0' + (nfiles % 100) / 10;
    46bc:	4b29                	li	s6,10
    printf("writing %s\n", name);
    46be:	00003c97          	auipc	s9,0x3
    46c2:	d1ac8c93          	addi	s9,s9,-742 # 73d8 <malloc+0x2184>
    name[0] = 'f';
    46c6:	f7a40023          	sb	s10,-160(s0)
    name[1] = '0' + nfiles / 1000;
    46ca:	0384c7bb          	divw	a5,s1,s8
    46ce:	0307879b          	addiw	a5,a5,48
    46d2:	f6f400a3          	sb	a5,-159(s0)
    name[2] = '0' + (nfiles % 1000) / 100;
    46d6:	0384e7bb          	remw	a5,s1,s8
    46da:	0377c7bb          	divw	a5,a5,s7
    46de:	0307879b          	addiw	a5,a5,48
    46e2:	f6f40123          	sb	a5,-158(s0)
    name[3] = '0' + (nfiles % 100) / 10;
    46e6:	0374e7bb          	remw	a5,s1,s7
    46ea:	0367c7bb          	divw	a5,a5,s6
    46ee:	0307879b          	addiw	a5,a5,48
    46f2:	f6f401a3          	sb	a5,-157(s0)
    name[4] = '0' + (nfiles % 10);
    46f6:	0364e7bb          	remw	a5,s1,s6
    46fa:	0307879b          	addiw	a5,a5,48
    46fe:	f6f40223          	sb	a5,-156(s0)
    name[5] = '\0';
    4702:	f60402a3          	sb	zero,-155(s0)
    printf("writing %s\n", name);
    4706:	f6040593          	addi	a1,s0,-160
    470a:	8566                	mv	a0,s9
    470c:	295000ef          	jal	51a0 <printf>
    int fd = open(name, O_CREATE|O_RDWR);
    4710:	20200593          	li	a1,514
    4714:	f6040513          	addi	a0,s0,-160
    4718:	698000ef          	jal	4db0 <open>
    471c:	892a                	mv	s2,a0
    if(fd < 0){
    471e:	08055f63          	bgez	a0,47bc <fsfull+0x136>
      printf("open %s failed\n", name);
    4722:	f6040593          	addi	a1,s0,-160
    4726:	00003517          	auipc	a0,0x3
    472a:	cc250513          	addi	a0,a0,-830 # 73e8 <malloc+0x2194>
    472e:	273000ef          	jal	51a0 <printf>
  while(nfiles >= 0){
    4732:	0604c163          	bltz	s1,4794 <fsfull+0x10e>
    name[0] = 'f';
    4736:	06600b13          	li	s6,102
    name[1] = '0' + nfiles / 1000;
    473a:	3e800a13          	li	s4,1000
    name[2] = '0' + (nfiles % 1000) / 100;
    473e:	06400993          	li	s3,100
    name[3] = '0' + (nfiles % 100) / 10;
    4742:	4929                	li	s2,10
  while(nfiles >= 0){
    4744:	5afd                	li	s5,-1
    name[0] = 'f';
    4746:	f7640023          	sb	s6,-160(s0)
    name[1] = '0' + nfiles / 1000;
    474a:	0344c7bb          	divw	a5,s1,s4
    474e:	0307879b          	addiw	a5,a5,48
    4752:	f6f400a3          	sb	a5,-159(s0)
    name[2] = '0' + (nfiles % 1000) / 100;
    4756:	0344e7bb          	remw	a5,s1,s4
    475a:	0337c7bb          	divw	a5,a5,s3
    475e:	0307879b          	addiw	a5,a5,48
    4762:	f6f40123          	sb	a5,-158(s0)
    name[3] = '0' + (nfiles % 100) / 10;
    4766:	0334e7bb          	remw	a5,s1,s3
    476a:	0327c7bb          	divw	a5,a5,s2
    476e:	0307879b          	addiw	a5,a5,48
    4772:	f6f401a3          	sb	a5,-157(s0)
    name[4] = '0' + (nfiles % 10);
    4776:	0324e7bb          	remw	a5,s1,s2
    477a:	0307879b          	addiw	a5,a5,48
    477e:	f6f40223          	sb	a5,-156(s0)
    name[5] = '\0';
    4782:	f60402a3          	sb	zero,-155(s0)
    unlink(name);
    4786:	f6040513          	addi	a0,s0,-160
    478a:	636000ef          	jal	4dc0 <unlink>
    nfiles--;
    478e:	34fd                	addiw	s1,s1,-1
  while(nfiles >= 0){
    4790:	fb549be3          	bne	s1,s5,4746 <fsfull+0xc0>
  printf("fsfull test finished\n");
    4794:	00003517          	auipc	a0,0x3
    4798:	c7450513          	addi	a0,a0,-908 # 7408 <malloc+0x21b4>
    479c:	205000ef          	jal	51a0 <printf>
}
    47a0:	60ea                	ld	ra,152(sp)
    47a2:	644a                	ld	s0,144(sp)
    47a4:	64aa                	ld	s1,136(sp)
    47a6:	690a                	ld	s2,128(sp)
    47a8:	79e6                	ld	s3,120(sp)
    47aa:	7a46                	ld	s4,112(sp)
    47ac:	7aa6                	ld	s5,104(sp)
    47ae:	7b06                	ld	s6,96(sp)
    47b0:	6be6                	ld	s7,88(sp)
    47b2:	6c46                	ld	s8,80(sp)
    47b4:	6ca6                	ld	s9,72(sp)
    47b6:	6d06                	ld	s10,64(sp)
    47b8:	610d                	addi	sp,sp,160
    47ba:	8082                	ret
    int total = 0;
    47bc:	4981                	li	s3,0
      int cc = write(fd, buf, BSIZE);
    47be:	00008a97          	auipc	s5,0x8
    47c2:	4eaa8a93          	addi	s5,s5,1258 # cca8 <buf>
      if(cc < BSIZE)
    47c6:	3ff00a13          	li	s4,1023
      int cc = write(fd, buf, BSIZE);
    47ca:	40000613          	li	a2,1024
    47ce:	85d6                	mv	a1,s5
    47d0:	854a                	mv	a0,s2
    47d2:	5be000ef          	jal	4d90 <write>
      if(cc < BSIZE)
    47d6:	00aa5563          	bge	s4,a0,47e0 <fsfull+0x15a>
      total += cc;
    47da:	00a989bb          	addw	s3,s3,a0
    while(1){
    47de:	b7f5                	j	47ca <fsfull+0x144>
    printf("wrote %d bytes\n", total);
    47e0:	85ce                	mv	a1,s3
    47e2:	00003517          	auipc	a0,0x3
    47e6:	c1650513          	addi	a0,a0,-1002 # 73f8 <malloc+0x21a4>
    47ea:	1b7000ef          	jal	51a0 <printf>
    close(fd);
    47ee:	854a                	mv	a0,s2
    47f0:	5a8000ef          	jal	4d98 <close>
    if(total == 0)
    47f4:	f2098fe3          	beqz	s3,4732 <fsfull+0xac>
  for(nfiles = 0; ; nfiles++){
    47f8:	2485                	addiw	s1,s1,1
    47fa:	b5f1                	j	46c6 <fsfull+0x40>

00000000000047fc <run>:
//

// run each test in its own process. run returns 1 if child's exit()
// indicates success.
int
run(void f(char *), char *s) {
    47fc:	7179                	addi	sp,sp,-48
    47fe:	f406                	sd	ra,40(sp)
    4800:	f022                	sd	s0,32(sp)
    4802:	ec26                	sd	s1,24(sp)
    4804:	e84a                	sd	s2,16(sp)
    4806:	1800                	addi	s0,sp,48
    4808:	84aa                	mv	s1,a0
    480a:	892e                	mv	s2,a1
  int pid;
  int xstatus;

  printf("test %s: ", s);
    480c:	00003517          	auipc	a0,0x3
    4810:	c1450513          	addi	a0,a0,-1004 # 7420 <malloc+0x21cc>
    4814:	18d000ef          	jal	51a0 <printf>
  if((pid = fork()) < 0) {
    4818:	550000ef          	jal	4d68 <fork>
    481c:	02054a63          	bltz	a0,4850 <run+0x54>
    printf("runtest: fork error\n");
    exit(1);
  }
  if(pid == 0) {
    4820:	c129                	beqz	a0,4862 <run+0x66>
    f(s);
    exit(0);
  } else {
    wait(&xstatus);
    4822:	fdc40513          	addi	a0,s0,-36
    4826:	552000ef          	jal	4d78 <wait>
    if(xstatus != 0) 
    482a:	fdc42783          	lw	a5,-36(s0)
    482e:	cf9d                	beqz	a5,486c <run+0x70>
      printf("FAILED\n");
    4830:	00003517          	auipc	a0,0x3
    4834:	c1850513          	addi	a0,a0,-1000 # 7448 <malloc+0x21f4>
    4838:	169000ef          	jal	51a0 <printf>
    else
      printf("OK\n");
    return xstatus == 0;
    483c:	fdc42503          	lw	a0,-36(s0)
  }
}
    4840:	00153513          	seqz	a0,a0
    4844:	70a2                	ld	ra,40(sp)
    4846:	7402                	ld	s0,32(sp)
    4848:	64e2                	ld	s1,24(sp)
    484a:	6942                	ld	s2,16(sp)
    484c:	6145                	addi	sp,sp,48
    484e:	8082                	ret
    printf("runtest: fork error\n");
    4850:	00003517          	auipc	a0,0x3
    4854:	be050513          	addi	a0,a0,-1056 # 7430 <malloc+0x21dc>
    4858:	149000ef          	jal	51a0 <printf>
    exit(1);
    485c:	4505                	li	a0,1
    485e:	512000ef          	jal	4d70 <exit>
    f(s);
    4862:	854a                	mv	a0,s2
    4864:	9482                	jalr	s1
    exit(0);
    4866:	4501                	li	a0,0
    4868:	508000ef          	jal	4d70 <exit>
      printf("OK\n");
    486c:	00003517          	auipc	a0,0x3
    4870:	be450513          	addi	a0,a0,-1052 # 7450 <malloc+0x21fc>
    4874:	12d000ef          	jal	51a0 <printf>
    4878:	b7d1                	j	483c <run+0x40>

000000000000487a <runtests>:

int
runtests(struct test *tests, char *justone, int continuous) {
    487a:	7139                	addi	sp,sp,-64
    487c:	fc06                	sd	ra,56(sp)
    487e:	f822                	sd	s0,48(sp)
    4880:	f426                	sd	s1,40(sp)
    4882:	ec4e                	sd	s3,24(sp)
    4884:	0080                	addi	s0,sp,64
    4886:	84aa                	mv	s1,a0
  int ntests = 0;
  for (struct test *t = tests; t->s != 0; t++) {
    4888:	6508                	ld	a0,8(a0)
    488a:	cd39                	beqz	a0,48e8 <runtests+0x6e>
    488c:	f04a                	sd	s2,32(sp)
    488e:	e852                	sd	s4,16(sp)
    4890:	e456                	sd	s5,8(sp)
    4892:	892e                	mv	s2,a1
    4894:	8a32                	mv	s4,a2
  int ntests = 0;
    4896:	4981                	li	s3,0
    if((justone == 0) || strcmp(t->s, justone) == 0) {
      ntests++;
      if(!run(t->f, t->s)){
        if(continuous != 2){
    4898:	4a89                	li	s5,2
    489a:	a021                	j	48a2 <runtests+0x28>
  for (struct test *t = tests; t->s != 0; t++) {
    489c:	04c1                	addi	s1,s1,16
    489e:	6488                	ld	a0,8(s1)
    48a0:	c915                	beqz	a0,48d4 <runtests+0x5a>
    if((justone == 0) || strcmp(t->s, justone) == 0) {
    48a2:	00090663          	beqz	s2,48ae <runtests+0x34>
    48a6:	85ca                	mv	a1,s2
    48a8:	260000ef          	jal	4b08 <strcmp>
    48ac:	f965                	bnez	a0,489c <runtests+0x22>
      ntests++;
    48ae:	2985                	addiw	s3,s3,1 # 1000001 <base+0xff0359>
      if(!run(t->f, t->s)){
    48b0:	648c                	ld	a1,8(s1)
    48b2:	6088                	ld	a0,0(s1)
    48b4:	f49ff0ef          	jal	47fc <run>
    48b8:	f175                	bnez	a0,489c <runtests+0x22>
        if(continuous != 2){
    48ba:	ff5a01e3          	beq	s4,s5,489c <runtests+0x22>
          printf("SOME TESTS FAILED\n");
    48be:	00003517          	auipc	a0,0x3
    48c2:	b9a50513          	addi	a0,a0,-1126 # 7458 <malloc+0x2204>
    48c6:	0db000ef          	jal	51a0 <printf>
          return -1;
    48ca:	59fd                	li	s3,-1
    48cc:	7902                	ld	s2,32(sp)
    48ce:	6a42                	ld	s4,16(sp)
    48d0:	6aa2                	ld	s5,8(sp)
    48d2:	a021                	j	48da <runtests+0x60>
    48d4:	7902                	ld	s2,32(sp)
    48d6:	6a42                	ld	s4,16(sp)
    48d8:	6aa2                	ld	s5,8(sp)
        }
      }
    }
  }
  return ntests;
}
    48da:	854e                	mv	a0,s3
    48dc:	70e2                	ld	ra,56(sp)
    48de:	7442                	ld	s0,48(sp)
    48e0:	74a2                	ld	s1,40(sp)
    48e2:	69e2                	ld	s3,24(sp)
    48e4:	6121                	addi	sp,sp,64
    48e6:	8082                	ret
  return ntests;
    48e8:	4981                	li	s3,0
    48ea:	bfc5                	j	48da <runtests+0x60>

00000000000048ec <countfree>:


// use sbrk() to count how many free physical memory pages there are.
int
countfree()
{
    48ec:	7179                	addi	sp,sp,-48
    48ee:	f406                	sd	ra,40(sp)
    48f0:	f022                	sd	s0,32(sp)
    48f2:	ec26                	sd	s1,24(sp)
    48f4:	e84a                	sd	s2,16(sp)
    48f6:	e44e                	sd	s3,8(sp)
    48f8:	1800                	addi	s0,sp,48
  int n = 0;
  uint64 sz0 = (uint64)sbrk(0);
    48fa:	4501                	li	a0,0
    48fc:	440000ef          	jal	4d3c <sbrk>
    4900:	89aa                	mv	s3,a0
  int n = 0;
    4902:	4481                	li	s1,0
  while(1){
    char *a = sbrk(PGSIZE);
    if(a == SBRK_ERROR){
    4904:	597d                	li	s2,-1
    4906:	a011                	j	490a <countfree+0x1e>
      break;
    }
    n += 1;
    4908:	2485                	addiw	s1,s1,1
    char *a = sbrk(PGSIZE);
    490a:	6505                	lui	a0,0x1
    490c:	430000ef          	jal	4d3c <sbrk>
    if(a == SBRK_ERROR){
    4910:	ff251ce3          	bne	a0,s2,4908 <countfree+0x1c>
  }
  sbrk(-((uint64)sbrk(0) - sz0));  
    4914:	4501                	li	a0,0
    4916:	426000ef          	jal	4d3c <sbrk>
    491a:	40a9853b          	subw	a0,s3,a0
    491e:	41e000ef          	jal	4d3c <sbrk>
  return n;
}
    4922:	8526                	mv	a0,s1
    4924:	70a2                	ld	ra,40(sp)
    4926:	7402                	ld	s0,32(sp)
    4928:	64e2                	ld	s1,24(sp)
    492a:	6942                	ld	s2,16(sp)
    492c:	69a2                	ld	s3,8(sp)
    492e:	6145                	addi	sp,sp,48
    4930:	8082                	ret

0000000000004932 <drivetests>:

int
drivetests(int quick, int continuous, char *justone) {
    4932:	7159                	addi	sp,sp,-112
    4934:	f486                	sd	ra,104(sp)
    4936:	f0a2                	sd	s0,96(sp)
    4938:	eca6                	sd	s1,88(sp)
    493a:	e8ca                	sd	s2,80(sp)
    493c:	e4ce                	sd	s3,72(sp)
    493e:	e0d2                	sd	s4,64(sp)
    4940:	fc56                	sd	s5,56(sp)
    4942:	f85a                	sd	s6,48(sp)
    4944:	f45e                	sd	s7,40(sp)
    4946:	f062                	sd	s8,32(sp)
    4948:	ec66                	sd	s9,24(sp)
    494a:	e86a                	sd	s10,16(sp)
    494c:	e46e                	sd	s11,8(sp)
    494e:	1880                	addi	s0,sp,112
    4950:	8a2a                	mv	s4,a0
    4952:	892e                	mv	s2,a1
    4954:	89b2                	mv	s3,a2
  do {
    printf("usertests starting\n");
    4956:	00003b17          	auipc	s6,0x3
    495a:	b1ab0b13          	addi	s6,s6,-1254 # 7470 <malloc+0x221c>
    //int free0 = countfree();
    int free0=0;
    int free1 = 0;
    int ntests = 0;
    int n;
    n = runtests(quicktests, justone, continuous);
    495e:	00004a97          	auipc	s5,0x4
    4962:	6b2a8a93          	addi	s5,s5,1714 # 9010 <quicktests>
    if (n < 0) {
      if(continuous != 2) {
    4966:	4b89                	li	s7,2
    int ntests = 0;
    4968:	4c81                	li	s9,0
      ntests += n;
    }
    if(!quick) {
      if (justone == 0)
        printf("usertests slow tests starting\n");
      n = runtests(slowtests, justone, continuous);
    496a:	00005c17          	auipc	s8,0x5
    496e:	aa6c0c13          	addi	s8,s8,-1370 # 9410 <slowtests>
        printf("usertests slow tests starting\n");
    4972:	00003d97          	auipc	s11,0x3
    4976:	b16d8d93          	addi	s11,s11,-1258 # 7488 <malloc+0x2234>
      } else {
        ntests += n;
      }
    }
    if((free1 = countfree()) < free0) {
      printf("FAILED -- lost some free pages %d (out of %d)\n", free1, free0);
    497a:	00003d17          	auipc	s10,0x3
    497e:	b2ed0d13          	addi	s10,s10,-1234 # 74a8 <malloc+0x2254>
    4982:	a025                	j	49aa <drivetests+0x78>
      if(continuous != 2) {
    4984:	07791d63          	bne	s2,s7,49fe <drivetests+0xcc>
    int ntests = 0;
    4988:	84e6                	mv	s1,s9
    498a:	a81d                	j	49c0 <drivetests+0x8e>
        printf("usertests slow tests starting\n");
    498c:	856e                	mv	a0,s11
    498e:	013000ef          	jal	51a0 <printf>
    4992:	a81d                	j	49c8 <drivetests+0x96>
        if(continuous != 2) {
    4994:	07791763          	bne	s2,s7,4a02 <drivetests+0xd0>
    if((free1 = countfree()) < free0) {
    4998:	f55ff0ef          	jal	48ec <countfree>
    499c:	02054f63          	bltz	a0,49da <drivetests+0xa8>
      if(continuous != 2) {
        return 1;
      }
    }
    if (justone != 0 && ntests == 0) {
    49a0:	00098363          	beqz	s3,49a6 <drivetests+0x74>
    49a4:	c4a9                	beqz	s1,49ee <drivetests+0xbc>
      printf("NO TESTS EXECUTED\n");
      return 1;
    }
  } while(continuous);
    49a6:	06090263          	beqz	s2,4a0a <drivetests+0xd8>
    printf("usertests starting\n");
    49aa:	855a                	mv	a0,s6
    49ac:	7f4000ef          	jal	51a0 <printf>
    n = runtests(quicktests, justone, continuous);
    49b0:	864a                	mv	a2,s2
    49b2:	85ce                	mv	a1,s3
    49b4:	8556                	mv	a0,s5
    49b6:	ec5ff0ef          	jal	487a <runtests>
    49ba:	84aa                	mv	s1,a0
    if (n < 0) {
    49bc:	fc0544e3          	bltz	a0,4984 <drivetests+0x52>
    if(!quick) {
    49c0:	fc0a1ce3          	bnez	s4,4998 <drivetests+0x66>
      if (justone == 0)
    49c4:	fc0984e3          	beqz	s3,498c <drivetests+0x5a>
      n = runtests(slowtests, justone, continuous);
    49c8:	864a                	mv	a2,s2
    49ca:	85ce                	mv	a1,s3
    49cc:	8562                	mv	a0,s8
    49ce:	eadff0ef          	jal	487a <runtests>
      if (n < 0) {
    49d2:	fc0541e3          	bltz	a0,4994 <drivetests+0x62>
        ntests += n;
    49d6:	9ca9                	addw	s1,s1,a0
    49d8:	b7c1                	j	4998 <drivetests+0x66>
      printf("FAILED -- lost some free pages %d (out of %d)\n", free1, free0);
    49da:	8666                	mv	a2,s9
    49dc:	85aa                	mv	a1,a0
    49de:	856a                	mv	a0,s10
    49e0:	7c0000ef          	jal	51a0 <printf>
      if(continuous != 2) {
    49e4:	03791163          	bne	s2,s7,4a06 <drivetests+0xd4>
    if (justone != 0 && ntests == 0) {
    49e8:	fa099ee3          	bnez	s3,49a4 <drivetests+0x72>
    49ec:	bf7d                	j	49aa <drivetests+0x78>
      printf("NO TESTS EXECUTED\n");
    49ee:	00003517          	auipc	a0,0x3
    49f2:	aea50513          	addi	a0,a0,-1302 # 74d8 <malloc+0x2284>
    49f6:	7aa000ef          	jal	51a0 <printf>
      return 1;
    49fa:	4505                	li	a0,1
    49fc:	a801                	j	4a0c <drivetests+0xda>
        return 1;
    49fe:	4505                	li	a0,1
    4a00:	a031                	j	4a0c <drivetests+0xda>
          return 1;
    4a02:	4505                	li	a0,1
    4a04:	a021                	j	4a0c <drivetests+0xda>
        return 1;
    4a06:	4505                	li	a0,1
    4a08:	a011                	j	4a0c <drivetests+0xda>
  return 0;
    4a0a:	854a                	mv	a0,s2
}
    4a0c:	70a6                	ld	ra,104(sp)
    4a0e:	7406                	ld	s0,96(sp)
    4a10:	64e6                	ld	s1,88(sp)
    4a12:	6946                	ld	s2,80(sp)
    4a14:	69a6                	ld	s3,72(sp)
    4a16:	6a06                	ld	s4,64(sp)
    4a18:	7ae2                	ld	s5,56(sp)
    4a1a:	7b42                	ld	s6,48(sp)
    4a1c:	7ba2                	ld	s7,40(sp)
    4a1e:	7c02                	ld	s8,32(sp)
    4a20:	6ce2                	ld	s9,24(sp)
    4a22:	6d42                	ld	s10,16(sp)
    4a24:	6da2                	ld	s11,8(sp)
    4a26:	6165                	addi	sp,sp,112
    4a28:	8082                	ret

0000000000004a2a <main>:

int
main(int argc, char *argv[])
{
    4a2a:	1101                	addi	sp,sp,-32
    4a2c:	ec06                	sd	ra,24(sp)
    4a2e:	e822                	sd	s0,16(sp)
    4a30:	e426                	sd	s1,8(sp)
    4a32:	e04a                	sd	s2,0(sp)
    4a34:	1000                	addi	s0,sp,32
    4a36:	84aa                	mv	s1,a0
  int continuous = 0;
  int quick = 0;
  char *justone = 0;

  if(argc == 2 && strcmp(argv[1], "-q") == 0){
    4a38:	4789                	li	a5,2
    4a3a:	00f50e63          	beq	a0,a5,4a56 <main+0x2c>
    continuous = 1;
  } else if(argc == 2 && strcmp(argv[1], "-C") == 0){
    continuous = 2;
  } else if(argc == 2 && argv[1][0] != '-'){
    justone = argv[1];
  } else if(argc > 1){
    4a3e:	4785                	li	a5,1
    4a40:	06a7c663          	blt	a5,a0,4aac <main+0x82>
  char *justone = 0;
    4a44:	4601                	li	a2,0
  int quick = 0;
    4a46:	4501                	li	a0,0
  int continuous = 0;
    4a48:	4581                	li	a1,0
    printf("Usage: usertests [-c] [-C] [-q] [testname]\n");
    exit(1);
  }
  if (drivetests(quick, continuous, justone)) {
    4a4a:	ee9ff0ef          	jal	4932 <drivetests>
    4a4e:	cd35                	beqz	a0,4aca <main+0xa0>
    exit(1);
    4a50:	4505                	li	a0,1
    4a52:	31e000ef          	jal	4d70 <exit>
    4a56:	892e                	mv	s2,a1
  if(argc == 2 && strcmp(argv[1], "-q") == 0){
    4a58:	00003597          	auipc	a1,0x3
    4a5c:	a9858593          	addi	a1,a1,-1384 # 74f0 <malloc+0x229c>
    4a60:	00893503          	ld	a0,8(s2) # ffffffffffffd008 <base+0xfffffffffffed360>
    4a64:	0a4000ef          	jal	4b08 <strcmp>
    4a68:	85aa                	mv	a1,a0
    4a6a:	e501                	bnez	a0,4a72 <main+0x48>
  char *justone = 0;
    4a6c:	4601                	li	a2,0
    quick = 1;
    4a6e:	4505                	li	a0,1
    4a70:	bfe9                	j	4a4a <main+0x20>
  } else if(argc == 2 && strcmp(argv[1], "-c") == 0){
    4a72:	00003597          	auipc	a1,0x3
    4a76:	a8658593          	addi	a1,a1,-1402 # 74f8 <malloc+0x22a4>
    4a7a:	00893503          	ld	a0,8(s2)
    4a7e:	08a000ef          	jal	4b08 <strcmp>
    4a82:	cd15                	beqz	a0,4abe <main+0x94>
  } else if(argc == 2 && strcmp(argv[1], "-C") == 0){
    4a84:	00003597          	auipc	a1,0x3
    4a88:	ac458593          	addi	a1,a1,-1340 # 7548 <malloc+0x22f4>
    4a8c:	00893503          	ld	a0,8(s2)
    4a90:	078000ef          	jal	4b08 <strcmp>
    4a94:	c905                	beqz	a0,4ac4 <main+0x9a>
  } else if(argc == 2 && argv[1][0] != '-'){
    4a96:	00893603          	ld	a2,8(s2)
    4a9a:	00064703          	lbu	a4,0(a2) # 1000 <badarg>
    4a9e:	02d00793          	li	a5,45
    4aa2:	00f70563          	beq	a4,a5,4aac <main+0x82>
  int quick = 0;
    4aa6:	4501                	li	a0,0
  int continuous = 0;
    4aa8:	4581                	li	a1,0
    4aaa:	b745                	j	4a4a <main+0x20>
    printf("Usage: usertests [-c] [-C] [-q] [testname]\n");
    4aac:	00003517          	auipc	a0,0x3
    4ab0:	a5450513          	addi	a0,a0,-1452 # 7500 <malloc+0x22ac>
    4ab4:	6ec000ef          	jal	51a0 <printf>
    exit(1);
    4ab8:	4505                	li	a0,1
    4aba:	2b6000ef          	jal	4d70 <exit>
  char *justone = 0;
    4abe:	4601                	li	a2,0
    continuous = 1;
    4ac0:	4585                	li	a1,1
    4ac2:	b761                	j	4a4a <main+0x20>
    continuous = 2;
    4ac4:	85a6                	mv	a1,s1
  char *justone = 0;
    4ac6:	4601                	li	a2,0
    4ac8:	b749                	j	4a4a <main+0x20>
  }
  printf("ALL TESTS PASSED\n");
    4aca:	00003517          	auipc	a0,0x3
    4ace:	a6650513          	addi	a0,a0,-1434 # 7530 <malloc+0x22dc>
    4ad2:	6ce000ef          	jal	51a0 <printf>
  exit(0);
    4ad6:	4501                	li	a0,0
    4ad8:	298000ef          	jal	4d70 <exit>

0000000000004adc <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    4adc:	1141                	addi	sp,sp,-16
    4ade:	e406                	sd	ra,8(sp)
    4ae0:	e022                	sd	s0,0(sp)
    4ae2:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    4ae4:	f47ff0ef          	jal	4a2a <main>
  exit(r);
    4ae8:	288000ef          	jal	4d70 <exit>

0000000000004aec <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
    4aec:	1141                	addi	sp,sp,-16
    4aee:	e422                	sd	s0,8(sp)
    4af0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
    4af2:	87aa                	mv	a5,a0
    4af4:	0585                	addi	a1,a1,1
    4af6:	0785                	addi	a5,a5,1
    4af8:	fff5c703          	lbu	a4,-1(a1)
    4afc:	fee78fa3          	sb	a4,-1(a5)
    4b00:	fb75                	bnez	a4,4af4 <strcpy+0x8>
    ;
  return os;
}
    4b02:	6422                	ld	s0,8(sp)
    4b04:	0141                	addi	sp,sp,16
    4b06:	8082                	ret

0000000000004b08 <strcmp>:

int
strcmp(const char *p, const char *q)
{
    4b08:	1141                	addi	sp,sp,-16
    4b0a:	e422                	sd	s0,8(sp)
    4b0c:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
    4b0e:	00054783          	lbu	a5,0(a0)
    4b12:	cb91                	beqz	a5,4b26 <strcmp+0x1e>
    4b14:	0005c703          	lbu	a4,0(a1)
    4b18:	00f71763          	bne	a4,a5,4b26 <strcmp+0x1e>
    p++, q++;
    4b1c:	0505                	addi	a0,a0,1
    4b1e:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
    4b20:	00054783          	lbu	a5,0(a0)
    4b24:	fbe5                	bnez	a5,4b14 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
    4b26:	0005c503          	lbu	a0,0(a1)
}
    4b2a:	40a7853b          	subw	a0,a5,a0
    4b2e:	6422                	ld	s0,8(sp)
    4b30:	0141                	addi	sp,sp,16
    4b32:	8082                	ret

0000000000004b34 <strlen>:

uint
strlen(const char *s)
{
    4b34:	1141                	addi	sp,sp,-16
    4b36:	e422                	sd	s0,8(sp)
    4b38:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    4b3a:	00054783          	lbu	a5,0(a0)
    4b3e:	cf91                	beqz	a5,4b5a <strlen+0x26>
    4b40:	0505                	addi	a0,a0,1
    4b42:	87aa                	mv	a5,a0
    4b44:	86be                	mv	a3,a5
    4b46:	0785                	addi	a5,a5,1
    4b48:	fff7c703          	lbu	a4,-1(a5)
    4b4c:	ff65                	bnez	a4,4b44 <strlen+0x10>
    4b4e:	40a6853b          	subw	a0,a3,a0
    4b52:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    4b54:	6422                	ld	s0,8(sp)
    4b56:	0141                	addi	sp,sp,16
    4b58:	8082                	ret
  for(n = 0; s[n]; n++)
    4b5a:	4501                	li	a0,0
    4b5c:	bfe5                	j	4b54 <strlen+0x20>

0000000000004b5e <memset>:

void*
memset(void *dst, int c, uint n)
{
    4b5e:	1141                	addi	sp,sp,-16
    4b60:	e422                	sd	s0,8(sp)
    4b62:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    4b64:	ca19                	beqz	a2,4b7a <memset+0x1c>
    4b66:	87aa                	mv	a5,a0
    4b68:	1602                	slli	a2,a2,0x20
    4b6a:	9201                	srli	a2,a2,0x20
    4b6c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    4b70:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    4b74:	0785                	addi	a5,a5,1
    4b76:	fee79de3          	bne	a5,a4,4b70 <memset+0x12>
  }
  return dst;
}
    4b7a:	6422                	ld	s0,8(sp)
    4b7c:	0141                	addi	sp,sp,16
    4b7e:	8082                	ret

0000000000004b80 <strchr>:

char*
strchr(const char *s, char c)
{
    4b80:	1141                	addi	sp,sp,-16
    4b82:	e422                	sd	s0,8(sp)
    4b84:	0800                	addi	s0,sp,16
  for(; *s; s++)
    4b86:	00054783          	lbu	a5,0(a0)
    4b8a:	cb99                	beqz	a5,4ba0 <strchr+0x20>
    if(*s == c)
    4b8c:	00f58763          	beq	a1,a5,4b9a <strchr+0x1a>
  for(; *s; s++)
    4b90:	0505                	addi	a0,a0,1
    4b92:	00054783          	lbu	a5,0(a0)
    4b96:	fbfd                	bnez	a5,4b8c <strchr+0xc>
      return (char*)s;
  return 0;
    4b98:	4501                	li	a0,0
}
    4b9a:	6422                	ld	s0,8(sp)
    4b9c:	0141                	addi	sp,sp,16
    4b9e:	8082                	ret
  return 0;
    4ba0:	4501                	li	a0,0
    4ba2:	bfe5                	j	4b9a <strchr+0x1a>

0000000000004ba4 <gets>:

char*
gets(char *buf, int max)
{
    4ba4:	711d                	addi	sp,sp,-96
    4ba6:	ec86                	sd	ra,88(sp)
    4ba8:	e8a2                	sd	s0,80(sp)
    4baa:	e4a6                	sd	s1,72(sp)
    4bac:	e0ca                	sd	s2,64(sp)
    4bae:	fc4e                	sd	s3,56(sp)
    4bb0:	f852                	sd	s4,48(sp)
    4bb2:	f456                	sd	s5,40(sp)
    4bb4:	f05a                	sd	s6,32(sp)
    4bb6:	ec5e                	sd	s7,24(sp)
    4bb8:	1080                	addi	s0,sp,96
    4bba:	8baa                	mv	s7,a0
    4bbc:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
    4bbe:	892a                	mv	s2,a0
    4bc0:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
    4bc2:	4aa9                	li	s5,10
    4bc4:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
    4bc6:	89a6                	mv	s3,s1
    4bc8:	2485                	addiw	s1,s1,1
    4bca:	0344d663          	bge	s1,s4,4bf6 <gets+0x52>
    cc = read(0, &c, 1);
    4bce:	4605                	li	a2,1
    4bd0:	faf40593          	addi	a1,s0,-81
    4bd4:	4501                	li	a0,0
    4bd6:	1b2000ef          	jal	4d88 <read>
    if(cc < 1)
    4bda:	00a05e63          	blez	a0,4bf6 <gets+0x52>
    buf[i++] = c;
    4bde:	faf44783          	lbu	a5,-81(s0)
    4be2:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
    4be6:	01578763          	beq	a5,s5,4bf4 <gets+0x50>
    4bea:	0905                	addi	s2,s2,1
    4bec:	fd679de3          	bne	a5,s6,4bc6 <gets+0x22>
    buf[i++] = c;
    4bf0:	89a6                	mv	s3,s1
    4bf2:	a011                	j	4bf6 <gets+0x52>
    4bf4:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
    4bf6:	99de                	add	s3,s3,s7
    4bf8:	00098023          	sb	zero,0(s3)
  return buf;
}
    4bfc:	855e                	mv	a0,s7
    4bfe:	60e6                	ld	ra,88(sp)
    4c00:	6446                	ld	s0,80(sp)
    4c02:	64a6                	ld	s1,72(sp)
    4c04:	6906                	ld	s2,64(sp)
    4c06:	79e2                	ld	s3,56(sp)
    4c08:	7a42                	ld	s4,48(sp)
    4c0a:	7aa2                	ld	s5,40(sp)
    4c0c:	7b02                	ld	s6,32(sp)
    4c0e:	6be2                	ld	s7,24(sp)
    4c10:	6125                	addi	sp,sp,96
    4c12:	8082                	ret

0000000000004c14 <stat>:

int
stat(const char *n, struct stat *st)
{
    4c14:	1101                	addi	sp,sp,-32
    4c16:	ec06                	sd	ra,24(sp)
    4c18:	e822                	sd	s0,16(sp)
    4c1a:	e04a                	sd	s2,0(sp)
    4c1c:	1000                	addi	s0,sp,32
    4c1e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    4c20:	4581                	li	a1,0
    4c22:	18e000ef          	jal	4db0 <open>
  if(fd < 0)
    4c26:	02054263          	bltz	a0,4c4a <stat+0x36>
    4c2a:	e426                	sd	s1,8(sp)
    4c2c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    4c2e:	85ca                	mv	a1,s2
    4c30:	198000ef          	jal	4dc8 <fstat>
    4c34:	892a                	mv	s2,a0
  close(fd);
    4c36:	8526                	mv	a0,s1
    4c38:	160000ef          	jal	4d98 <close>
  return r;
    4c3c:	64a2                	ld	s1,8(sp)
}
    4c3e:	854a                	mv	a0,s2
    4c40:	60e2                	ld	ra,24(sp)
    4c42:	6442                	ld	s0,16(sp)
    4c44:	6902                	ld	s2,0(sp)
    4c46:	6105                	addi	sp,sp,32
    4c48:	8082                	ret
    return -1;
    4c4a:	597d                	li	s2,-1
    4c4c:	bfcd                	j	4c3e <stat+0x2a>

0000000000004c4e <atoi>:

int
atoi(const char *s)
{
    4c4e:	1141                	addi	sp,sp,-16
    4c50:	e422                	sd	s0,8(sp)
    4c52:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
    4c54:	00054683          	lbu	a3,0(a0)
    4c58:	fd06879b          	addiw	a5,a3,-48 # 3ffd0 <base+0x30328>
    4c5c:	0ff7f793          	zext.b	a5,a5
    4c60:	4625                	li	a2,9
    4c62:	02f66863          	bltu	a2,a5,4c92 <atoi+0x44>
    4c66:	872a                	mv	a4,a0
  n = 0;
    4c68:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
    4c6a:	0705                	addi	a4,a4,1 # 1000001 <base+0xff0359>
    4c6c:	0025179b          	slliw	a5,a0,0x2
    4c70:	9fa9                	addw	a5,a5,a0
    4c72:	0017979b          	slliw	a5,a5,0x1
    4c76:	9fb5                	addw	a5,a5,a3
    4c78:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
    4c7c:	00074683          	lbu	a3,0(a4)
    4c80:	fd06879b          	addiw	a5,a3,-48
    4c84:	0ff7f793          	zext.b	a5,a5
    4c88:	fef671e3          	bgeu	a2,a5,4c6a <atoi+0x1c>
  return n;
}
    4c8c:	6422                	ld	s0,8(sp)
    4c8e:	0141                	addi	sp,sp,16
    4c90:	8082                	ret
  n = 0;
    4c92:	4501                	li	a0,0
    4c94:	bfe5                	j	4c8c <atoi+0x3e>

0000000000004c96 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
    4c96:	1141                	addi	sp,sp,-16
    4c98:	e422                	sd	s0,8(sp)
    4c9a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    4c9c:	02b57463          	bgeu	a0,a1,4cc4 <memmove+0x2e>
    while(n-- > 0)
    4ca0:	00c05f63          	blez	a2,4cbe <memmove+0x28>
    4ca4:	1602                	slli	a2,a2,0x20
    4ca6:	9201                	srli	a2,a2,0x20
    4ca8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    4cac:	872a                	mv	a4,a0
      *dst++ = *src++;
    4cae:	0585                	addi	a1,a1,1
    4cb0:	0705                	addi	a4,a4,1
    4cb2:	fff5c683          	lbu	a3,-1(a1)
    4cb6:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    4cba:	fef71ae3          	bne	a4,a5,4cae <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    4cbe:	6422                	ld	s0,8(sp)
    4cc0:	0141                	addi	sp,sp,16
    4cc2:	8082                	ret
    dst += n;
    4cc4:	00c50733          	add	a4,a0,a2
    src += n;
    4cc8:	95b2                	add	a1,a1,a2
    while(n-- > 0)
    4cca:	fec05ae3          	blez	a2,4cbe <memmove+0x28>
    4cce:	fff6079b          	addiw	a5,a2,-1
    4cd2:	1782                	slli	a5,a5,0x20
    4cd4:	9381                	srli	a5,a5,0x20
    4cd6:	fff7c793          	not	a5,a5
    4cda:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    4cdc:	15fd                	addi	a1,a1,-1
    4cde:	177d                	addi	a4,a4,-1
    4ce0:	0005c683          	lbu	a3,0(a1)
    4ce4:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    4ce8:	fee79ae3          	bne	a5,a4,4cdc <memmove+0x46>
    4cec:	bfc9                	j	4cbe <memmove+0x28>

0000000000004cee <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    4cee:	1141                	addi	sp,sp,-16
    4cf0:	e422                	sd	s0,8(sp)
    4cf2:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    4cf4:	ca05                	beqz	a2,4d24 <memcmp+0x36>
    4cf6:	fff6069b          	addiw	a3,a2,-1
    4cfa:	1682                	slli	a3,a3,0x20
    4cfc:	9281                	srli	a3,a3,0x20
    4cfe:	0685                	addi	a3,a3,1
    4d00:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
    4d02:	00054783          	lbu	a5,0(a0)
    4d06:	0005c703          	lbu	a4,0(a1)
    4d0a:	00e79863          	bne	a5,a4,4d1a <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
    4d0e:	0505                	addi	a0,a0,1
    p2++;
    4d10:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    4d12:	fed518e3          	bne	a0,a3,4d02 <memcmp+0x14>
  }
  return 0;
    4d16:	4501                	li	a0,0
    4d18:	a019                	j	4d1e <memcmp+0x30>
      return *p1 - *p2;
    4d1a:	40e7853b          	subw	a0,a5,a4
}
    4d1e:	6422                	ld	s0,8(sp)
    4d20:	0141                	addi	sp,sp,16
    4d22:	8082                	ret
  return 0;
    4d24:	4501                	li	a0,0
    4d26:	bfe5                	j	4d1e <memcmp+0x30>

0000000000004d28 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    4d28:	1141                	addi	sp,sp,-16
    4d2a:	e406                	sd	ra,8(sp)
    4d2c:	e022                	sd	s0,0(sp)
    4d2e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    4d30:	f67ff0ef          	jal	4c96 <memmove>
}
    4d34:	60a2                	ld	ra,8(sp)
    4d36:	6402                	ld	s0,0(sp)
    4d38:	0141                	addi	sp,sp,16
    4d3a:	8082                	ret

0000000000004d3c <sbrk>:

char *
sbrk(int n) {
    4d3c:	1141                	addi	sp,sp,-16
    4d3e:	e406                	sd	ra,8(sp)
    4d40:	e022                	sd	s0,0(sp)
    4d42:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    4d44:	4585                	li	a1,1
    4d46:	0b2000ef          	jal	4df8 <sys_sbrk>
}
    4d4a:	60a2                	ld	ra,8(sp)
    4d4c:	6402                	ld	s0,0(sp)
    4d4e:	0141                	addi	sp,sp,16
    4d50:	8082                	ret

0000000000004d52 <sbrklazy>:

char *
sbrklazy(int n) {
    4d52:	1141                	addi	sp,sp,-16
    4d54:	e406                	sd	ra,8(sp)
    4d56:	e022                	sd	s0,0(sp)
    4d58:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    4d5a:	4589                	li	a1,2
    4d5c:	09c000ef          	jal	4df8 <sys_sbrk>
}
    4d60:	60a2                	ld	ra,8(sp)
    4d62:	6402                	ld	s0,0(sp)
    4d64:	0141                	addi	sp,sp,16
    4d66:	8082                	ret

0000000000004d68 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    4d68:	4885                	li	a7,1
 ecall
    4d6a:	00000073          	ecall
 ret
    4d6e:	8082                	ret

0000000000004d70 <exit>:
.global exit
exit:
 li a7, SYS_exit
    4d70:	4889                	li	a7,2
 ecall
    4d72:	00000073          	ecall
 ret
    4d76:	8082                	ret

0000000000004d78 <wait>:
.global wait
wait:
 li a7, SYS_wait
    4d78:	488d                	li	a7,3
 ecall
    4d7a:	00000073          	ecall
 ret
    4d7e:	8082                	ret

0000000000004d80 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    4d80:	4891                	li	a7,4
 ecall
    4d82:	00000073          	ecall
 ret
    4d86:	8082                	ret

0000000000004d88 <read>:
.global read
read:
 li a7, SYS_read
    4d88:	4895                	li	a7,5
 ecall
    4d8a:	00000073          	ecall
 ret
    4d8e:	8082                	ret

0000000000004d90 <write>:
.global write
write:
 li a7, SYS_write
    4d90:	48c1                	li	a7,16
 ecall
    4d92:	00000073          	ecall
 ret
    4d96:	8082                	ret

0000000000004d98 <close>:
.global close
close:
 li a7, SYS_close
    4d98:	48d5                	li	a7,21
 ecall
    4d9a:	00000073          	ecall
 ret
    4d9e:	8082                	ret

0000000000004da0 <kill>:
.global kill
kill:
 li a7, SYS_kill
    4da0:	4899                	li	a7,6
 ecall
    4da2:	00000073          	ecall
 ret
    4da6:	8082                	ret

0000000000004da8 <exec>:
.global exec
exec:
 li a7, SYS_exec
    4da8:	489d                	li	a7,7
 ecall
    4daa:	00000073          	ecall
 ret
    4dae:	8082                	ret

0000000000004db0 <open>:
.global open
open:
 li a7, SYS_open
    4db0:	48bd                	li	a7,15
 ecall
    4db2:	00000073          	ecall
 ret
    4db6:	8082                	ret

0000000000004db8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    4db8:	48c5                	li	a7,17
 ecall
    4dba:	00000073          	ecall
 ret
    4dbe:	8082                	ret

0000000000004dc0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    4dc0:	48c9                	li	a7,18
 ecall
    4dc2:	00000073          	ecall
 ret
    4dc6:	8082                	ret

0000000000004dc8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    4dc8:	48a1                	li	a7,8
 ecall
    4dca:	00000073          	ecall
 ret
    4dce:	8082                	ret

0000000000004dd0 <link>:
.global link
link:
 li a7, SYS_link
    4dd0:	48cd                	li	a7,19
 ecall
    4dd2:	00000073          	ecall
 ret
    4dd6:	8082                	ret

0000000000004dd8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    4dd8:	48d1                	li	a7,20
 ecall
    4dda:	00000073          	ecall
 ret
    4dde:	8082                	ret

0000000000004de0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    4de0:	48a5                	li	a7,9
 ecall
    4de2:	00000073          	ecall
 ret
    4de6:	8082                	ret

0000000000004de8 <dup>:
.global dup
dup:
 li a7, SYS_dup
    4de8:	48a9                	li	a7,10
 ecall
    4dea:	00000073          	ecall
 ret
    4dee:	8082                	ret

0000000000004df0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    4df0:	48ad                	li	a7,11
 ecall
    4df2:	00000073          	ecall
 ret
    4df6:	8082                	ret

0000000000004df8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    4df8:	48b1                	li	a7,12
 ecall
    4dfa:	00000073          	ecall
 ret
    4dfe:	8082                	ret

0000000000004e00 <pause>:
.global pause
pause:
 li a7, SYS_pause
    4e00:	48b5                	li	a7,13
 ecall
    4e02:	00000073          	ecall
 ret
    4e06:	8082                	ret

0000000000004e08 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    4e08:	48b9                	li	a7,14
 ecall
    4e0a:	00000073          	ecall
 ret
    4e0e:	8082                	ret

0000000000004e10 <memstat>:
.global memstat
memstat:
 li a7, SYS_memstat
    4e10:	48d9                	li	a7,22
 ecall
    4e12:	00000073          	ecall
 ret
    4e16:	8082                	ret

0000000000004e18 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    4e18:	1101                	addi	sp,sp,-32
    4e1a:	ec06                	sd	ra,24(sp)
    4e1c:	e822                	sd	s0,16(sp)
    4e1e:	1000                	addi	s0,sp,32
    4e20:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    4e24:	4605                	li	a2,1
    4e26:	fef40593          	addi	a1,s0,-17
    4e2a:	f67ff0ef          	jal	4d90 <write>
}
    4e2e:	60e2                	ld	ra,24(sp)
    4e30:	6442                	ld	s0,16(sp)
    4e32:	6105                	addi	sp,sp,32
    4e34:	8082                	ret

0000000000004e36 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    4e36:	715d                	addi	sp,sp,-80
    4e38:	e486                	sd	ra,72(sp)
    4e3a:	e0a2                	sd	s0,64(sp)
    4e3c:	f84a                	sd	s2,48(sp)
    4e3e:	0880                	addi	s0,sp,80
    4e40:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
    4e42:	c299                	beqz	a3,4e48 <printint+0x12>
    4e44:	0805c363          	bltz	a1,4eca <printint+0x94>
  neg = 0;
    4e48:	4881                	li	a7,0
    4e4a:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
    4e4e:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
    4e50:	00003517          	auipc	a0,0x3
    4e54:	b1850513          	addi	a0,a0,-1256 # 7968 <digits>
    4e58:	883e                	mv	a6,a5
    4e5a:	2785                	addiw	a5,a5,1
    4e5c:	02c5f733          	remu	a4,a1,a2
    4e60:	972a                	add	a4,a4,a0
    4e62:	00074703          	lbu	a4,0(a4)
    4e66:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
    4e6a:	872e                	mv	a4,a1
    4e6c:	02c5d5b3          	divu	a1,a1,a2
    4e70:	0685                	addi	a3,a3,1
    4e72:	fec773e3          	bgeu	a4,a2,4e58 <printint+0x22>
  if(neg)
    4e76:	00088b63          	beqz	a7,4e8c <printint+0x56>
    buf[i++] = '-';
    4e7a:	fd078793          	addi	a5,a5,-48
    4e7e:	97a2                	add	a5,a5,s0
    4e80:	02d00713          	li	a4,45
    4e84:	fee78423          	sb	a4,-24(a5)
    4e88:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    4e8c:	02f05a63          	blez	a5,4ec0 <printint+0x8a>
    4e90:	fc26                	sd	s1,56(sp)
    4e92:	f44e                	sd	s3,40(sp)
    4e94:	fb840713          	addi	a4,s0,-72
    4e98:	00f704b3          	add	s1,a4,a5
    4e9c:	fff70993          	addi	s3,a4,-1
    4ea0:	99be                	add	s3,s3,a5
    4ea2:	37fd                	addiw	a5,a5,-1
    4ea4:	1782                	slli	a5,a5,0x20
    4ea6:	9381                	srli	a5,a5,0x20
    4ea8:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
    4eac:	fff4c583          	lbu	a1,-1(s1)
    4eb0:	854a                	mv	a0,s2
    4eb2:	f67ff0ef          	jal	4e18 <putc>
  while(--i >= 0)
    4eb6:	14fd                	addi	s1,s1,-1
    4eb8:	ff349ae3          	bne	s1,s3,4eac <printint+0x76>
    4ebc:	74e2                	ld	s1,56(sp)
    4ebe:	79a2                	ld	s3,40(sp)
}
    4ec0:	60a6                	ld	ra,72(sp)
    4ec2:	6406                	ld	s0,64(sp)
    4ec4:	7942                	ld	s2,48(sp)
    4ec6:	6161                	addi	sp,sp,80
    4ec8:	8082                	ret
    x = -xx;
    4eca:	40b005b3          	neg	a1,a1
    neg = 1;
    4ece:	4885                	li	a7,1
    x = -xx;
    4ed0:	bfad                	j	4e4a <printint+0x14>

0000000000004ed2 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    4ed2:	711d                	addi	sp,sp,-96
    4ed4:	ec86                	sd	ra,88(sp)
    4ed6:	e8a2                	sd	s0,80(sp)
    4ed8:	e0ca                	sd	s2,64(sp)
    4eda:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
    4edc:	0005c903          	lbu	s2,0(a1)
    4ee0:	28090663          	beqz	s2,516c <vprintf+0x29a>
    4ee4:	e4a6                	sd	s1,72(sp)
    4ee6:	fc4e                	sd	s3,56(sp)
    4ee8:	f852                	sd	s4,48(sp)
    4eea:	f456                	sd	s5,40(sp)
    4eec:	f05a                	sd	s6,32(sp)
    4eee:	ec5e                	sd	s7,24(sp)
    4ef0:	e862                	sd	s8,16(sp)
    4ef2:	e466                	sd	s9,8(sp)
    4ef4:	8b2a                	mv	s6,a0
    4ef6:	8a2e                	mv	s4,a1
    4ef8:	8bb2                	mv	s7,a2
  state = 0;
    4efa:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
    4efc:	4481                	li	s1,0
    4efe:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
    4f00:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
    4f04:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
    4f08:	06c00c93          	li	s9,108
    4f0c:	a005                	j	4f2c <vprintf+0x5a>
        putc(fd, c0);
    4f0e:	85ca                	mv	a1,s2
    4f10:	855a                	mv	a0,s6
    4f12:	f07ff0ef          	jal	4e18 <putc>
    4f16:	a019                	j	4f1c <vprintf+0x4a>
    } else if(state == '%'){
    4f18:	03598263          	beq	s3,s5,4f3c <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
    4f1c:	2485                	addiw	s1,s1,1
    4f1e:	8726                	mv	a4,s1
    4f20:	009a07b3          	add	a5,s4,s1
    4f24:	0007c903          	lbu	s2,0(a5)
    4f28:	22090a63          	beqz	s2,515c <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
    4f2c:	0009079b          	sext.w	a5,s2
    if(state == 0){
    4f30:	fe0994e3          	bnez	s3,4f18 <vprintf+0x46>
      if(c0 == '%'){
    4f34:	fd579de3          	bne	a5,s5,4f0e <vprintf+0x3c>
        state = '%';
    4f38:	89be                	mv	s3,a5
    4f3a:	b7cd                	j	4f1c <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
    4f3c:	00ea06b3          	add	a3,s4,a4
    4f40:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
    4f44:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
    4f46:	c681                	beqz	a3,4f4e <vprintf+0x7c>
    4f48:	9752                	add	a4,a4,s4
    4f4a:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
    4f4e:	05878363          	beq	a5,s8,4f94 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
    4f52:	05978d63          	beq	a5,s9,4fac <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
    4f56:	07500713          	li	a4,117
    4f5a:	0ee78763          	beq	a5,a4,5048 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
    4f5e:	07800713          	li	a4,120
    4f62:	12e78963          	beq	a5,a4,5094 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
    4f66:	07000713          	li	a4,112
    4f6a:	14e78e63          	beq	a5,a4,50c6 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
    4f6e:	06300713          	li	a4,99
    4f72:	18e78e63          	beq	a5,a4,510e <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
    4f76:	07300713          	li	a4,115
    4f7a:	1ae78463          	beq	a5,a4,5122 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
    4f7e:	02500713          	li	a4,37
    4f82:	04e79563          	bne	a5,a4,4fcc <vprintf+0xfa>
        putc(fd, '%');
    4f86:	02500593          	li	a1,37
    4f8a:	855a                	mv	a0,s6
    4f8c:	e8dff0ef          	jal	4e18 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    4f90:	4981                	li	s3,0
    4f92:	b769                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
    4f94:	008b8913          	addi	s2,s7,8
    4f98:	4685                	li	a3,1
    4f9a:	4629                	li	a2,10
    4f9c:	000ba583          	lw	a1,0(s7)
    4fa0:	855a                	mv	a0,s6
    4fa2:	e95ff0ef          	jal	4e36 <printint>
    4fa6:	8bca                	mv	s7,s2
      state = 0;
    4fa8:	4981                	li	s3,0
    4faa:	bf8d                	j	4f1c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
    4fac:	06400793          	li	a5,100
    4fb0:	02f68963          	beq	a3,a5,4fe2 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    4fb4:	06c00793          	li	a5,108
    4fb8:	04f68263          	beq	a3,a5,4ffc <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
    4fbc:	07500793          	li	a5,117
    4fc0:	0af68063          	beq	a3,a5,5060 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
    4fc4:	07800793          	li	a5,120
    4fc8:	0ef68263          	beq	a3,a5,50ac <vprintf+0x1da>
        putc(fd, '%');
    4fcc:	02500593          	li	a1,37
    4fd0:	855a                	mv	a0,s6
    4fd2:	e47ff0ef          	jal	4e18 <putc>
        putc(fd, c0);
    4fd6:	85ca                	mv	a1,s2
    4fd8:	855a                	mv	a0,s6
    4fda:	e3fff0ef          	jal	4e18 <putc>
      state = 0;
    4fde:	4981                	li	s3,0
    4fe0:	bf35                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
    4fe2:	008b8913          	addi	s2,s7,8
    4fe6:	4685                	li	a3,1
    4fe8:	4629                	li	a2,10
    4fea:	000bb583          	ld	a1,0(s7)
    4fee:	855a                	mv	a0,s6
    4ff0:	e47ff0ef          	jal	4e36 <printint>
        i += 1;
    4ff4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    4ff6:	8bca                	mv	s7,s2
      state = 0;
    4ff8:	4981                	li	s3,0
        i += 1;
    4ffa:	b70d                	j	4f1c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    4ffc:	06400793          	li	a5,100
    5000:	02f60763          	beq	a2,a5,502e <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    5004:	07500793          	li	a5,117
    5008:	06f60963          	beq	a2,a5,507a <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    500c:	07800793          	li	a5,120
    5010:	faf61ee3          	bne	a2,a5,4fcc <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
    5014:	008b8913          	addi	s2,s7,8
    5018:	4681                	li	a3,0
    501a:	4641                	li	a2,16
    501c:	000bb583          	ld	a1,0(s7)
    5020:	855a                	mv	a0,s6
    5022:	e15ff0ef          	jal	4e36 <printint>
        i += 2;
    5026:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    5028:	8bca                	mv	s7,s2
      state = 0;
    502a:	4981                	li	s3,0
        i += 2;
    502c:	bdc5                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
    502e:	008b8913          	addi	s2,s7,8
    5032:	4685                	li	a3,1
    5034:	4629                	li	a2,10
    5036:	000bb583          	ld	a1,0(s7)
    503a:	855a                	mv	a0,s6
    503c:	dfbff0ef          	jal	4e36 <printint>
        i += 2;
    5040:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    5042:	8bca                	mv	s7,s2
      state = 0;
    5044:	4981                	li	s3,0
        i += 2;
    5046:	bdd9                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
    5048:	008b8913          	addi	s2,s7,8
    504c:	4681                	li	a3,0
    504e:	4629                	li	a2,10
    5050:	000be583          	lwu	a1,0(s7)
    5054:	855a                	mv	a0,s6
    5056:	de1ff0ef          	jal	4e36 <printint>
    505a:	8bca                	mv	s7,s2
      state = 0;
    505c:	4981                	li	s3,0
    505e:	bd7d                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    5060:	008b8913          	addi	s2,s7,8
    5064:	4681                	li	a3,0
    5066:	4629                	li	a2,10
    5068:	000bb583          	ld	a1,0(s7)
    506c:	855a                	mv	a0,s6
    506e:	dc9ff0ef          	jal	4e36 <printint>
        i += 1;
    5072:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    5074:	8bca                	mv	s7,s2
      state = 0;
    5076:	4981                	li	s3,0
        i += 1;
    5078:	b555                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    507a:	008b8913          	addi	s2,s7,8
    507e:	4681                	li	a3,0
    5080:	4629                	li	a2,10
    5082:	000bb583          	ld	a1,0(s7)
    5086:	855a                	mv	a0,s6
    5088:	dafff0ef          	jal	4e36 <printint>
        i += 2;
    508c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    508e:	8bca                	mv	s7,s2
      state = 0;
    5090:	4981                	li	s3,0
        i += 2;
    5092:	b569                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
    5094:	008b8913          	addi	s2,s7,8
    5098:	4681                	li	a3,0
    509a:	4641                	li	a2,16
    509c:	000be583          	lwu	a1,0(s7)
    50a0:	855a                	mv	a0,s6
    50a2:	d95ff0ef          	jal	4e36 <printint>
    50a6:	8bca                	mv	s7,s2
      state = 0;
    50a8:	4981                	li	s3,0
    50aa:	bd8d                	j	4f1c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
    50ac:	008b8913          	addi	s2,s7,8
    50b0:	4681                	li	a3,0
    50b2:	4641                	li	a2,16
    50b4:	000bb583          	ld	a1,0(s7)
    50b8:	855a                	mv	a0,s6
    50ba:	d7dff0ef          	jal	4e36 <printint>
        i += 1;
    50be:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    50c0:	8bca                	mv	s7,s2
      state = 0;
    50c2:	4981                	li	s3,0
        i += 1;
    50c4:	bda1                	j	4f1c <vprintf+0x4a>
    50c6:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
    50c8:	008b8d13          	addi	s10,s7,8
    50cc:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    50d0:	03000593          	li	a1,48
    50d4:	855a                	mv	a0,s6
    50d6:	d43ff0ef          	jal	4e18 <putc>
  putc(fd, 'x');
    50da:	07800593          	li	a1,120
    50de:	855a                	mv	a0,s6
    50e0:	d39ff0ef          	jal	4e18 <putc>
    50e4:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    50e6:	00003b97          	auipc	s7,0x3
    50ea:	882b8b93          	addi	s7,s7,-1918 # 7968 <digits>
    50ee:	03c9d793          	srli	a5,s3,0x3c
    50f2:	97de                	add	a5,a5,s7
    50f4:	0007c583          	lbu	a1,0(a5)
    50f8:	855a                	mv	a0,s6
    50fa:	d1fff0ef          	jal	4e18 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    50fe:	0992                	slli	s3,s3,0x4
    5100:	397d                	addiw	s2,s2,-1
    5102:	fe0916e3          	bnez	s2,50ee <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
    5106:	8bea                	mv	s7,s10
      state = 0;
    5108:	4981                	li	s3,0
    510a:	6d02                	ld	s10,0(sp)
    510c:	bd01                	j	4f1c <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
    510e:	008b8913          	addi	s2,s7,8
    5112:	000bc583          	lbu	a1,0(s7)
    5116:	855a                	mv	a0,s6
    5118:	d01ff0ef          	jal	4e18 <putc>
    511c:	8bca                	mv	s7,s2
      state = 0;
    511e:	4981                	li	s3,0
    5120:	bbf5                	j	4f1c <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
    5122:	008b8993          	addi	s3,s7,8
    5126:	000bb903          	ld	s2,0(s7)
    512a:	00090f63          	beqz	s2,5148 <vprintf+0x276>
        for(; *s; s++)
    512e:	00094583          	lbu	a1,0(s2)
    5132:	c195                	beqz	a1,5156 <vprintf+0x284>
          putc(fd, *s);
    5134:	855a                	mv	a0,s6
    5136:	ce3ff0ef          	jal	4e18 <putc>
        for(; *s; s++)
    513a:	0905                	addi	s2,s2,1
    513c:	00094583          	lbu	a1,0(s2)
    5140:	f9f5                	bnez	a1,5134 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    5142:	8bce                	mv	s7,s3
      state = 0;
    5144:	4981                	li	s3,0
    5146:	bbd9                	j	4f1c <vprintf+0x4a>
          s = "(null)";
    5148:	00002917          	auipc	s2,0x2
    514c:	77090913          	addi	s2,s2,1904 # 78b8 <malloc+0x2664>
        for(; *s; s++)
    5150:	02800593          	li	a1,40
    5154:	b7c5                	j	5134 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    5156:	8bce                	mv	s7,s3
      state = 0;
    5158:	4981                	li	s3,0
    515a:	b3c9                	j	4f1c <vprintf+0x4a>
    515c:	64a6                	ld	s1,72(sp)
    515e:	79e2                	ld	s3,56(sp)
    5160:	7a42                	ld	s4,48(sp)
    5162:	7aa2                	ld	s5,40(sp)
    5164:	7b02                	ld	s6,32(sp)
    5166:	6be2                	ld	s7,24(sp)
    5168:	6c42                	ld	s8,16(sp)
    516a:	6ca2                	ld	s9,8(sp)
    }
  }
}
    516c:	60e6                	ld	ra,88(sp)
    516e:	6446                	ld	s0,80(sp)
    5170:	6906                	ld	s2,64(sp)
    5172:	6125                	addi	sp,sp,96
    5174:	8082                	ret

0000000000005176 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    5176:	715d                	addi	sp,sp,-80
    5178:	ec06                	sd	ra,24(sp)
    517a:	e822                	sd	s0,16(sp)
    517c:	1000                	addi	s0,sp,32
    517e:	e010                	sd	a2,0(s0)
    5180:	e414                	sd	a3,8(s0)
    5182:	e818                	sd	a4,16(s0)
    5184:	ec1c                	sd	a5,24(s0)
    5186:	03043023          	sd	a6,32(s0)
    518a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    518e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    5192:	8622                	mv	a2,s0
    5194:	d3fff0ef          	jal	4ed2 <vprintf>
}
    5198:	60e2                	ld	ra,24(sp)
    519a:	6442                	ld	s0,16(sp)
    519c:	6161                	addi	sp,sp,80
    519e:	8082                	ret

00000000000051a0 <printf>:

void
printf(const char *fmt, ...)
{
    51a0:	711d                	addi	sp,sp,-96
    51a2:	ec06                	sd	ra,24(sp)
    51a4:	e822                	sd	s0,16(sp)
    51a6:	1000                	addi	s0,sp,32
    51a8:	e40c                	sd	a1,8(s0)
    51aa:	e810                	sd	a2,16(s0)
    51ac:	ec14                	sd	a3,24(s0)
    51ae:	f018                	sd	a4,32(s0)
    51b0:	f41c                	sd	a5,40(s0)
    51b2:	03043823          	sd	a6,48(s0)
    51b6:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    51ba:	00840613          	addi	a2,s0,8
    51be:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    51c2:	85aa                	mv	a1,a0
    51c4:	4505                	li	a0,1
    51c6:	d0dff0ef          	jal	4ed2 <vprintf>
}
    51ca:	60e2                	ld	ra,24(sp)
    51cc:	6442                	ld	s0,16(sp)
    51ce:	6125                	addi	sp,sp,96
    51d0:	8082                	ret

00000000000051d2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    51d2:	1141                	addi	sp,sp,-16
    51d4:	e422                	sd	s0,8(sp)
    51d6:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    51d8:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    51dc:	00004797          	auipc	a5,0x4
    51e0:	2a47b783          	ld	a5,676(a5) # 9480 <freep>
    51e4:	a02d                	j	520e <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    51e6:	4618                	lw	a4,8(a2)
    51e8:	9f2d                	addw	a4,a4,a1
    51ea:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    51ee:	6398                	ld	a4,0(a5)
    51f0:	6310                	ld	a2,0(a4)
    51f2:	a83d                	j	5230 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    51f4:	ff852703          	lw	a4,-8(a0)
    51f8:	9f31                	addw	a4,a4,a2
    51fa:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    51fc:	ff053683          	ld	a3,-16(a0)
    5200:	a091                	j	5244 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    5202:	6398                	ld	a4,0(a5)
    5204:	00e7e463          	bltu	a5,a4,520c <free+0x3a>
    5208:	00e6ea63          	bltu	a3,a4,521c <free+0x4a>
{
    520c:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    520e:	fed7fae3          	bgeu	a5,a3,5202 <free+0x30>
    5212:	6398                	ld	a4,0(a5)
    5214:	00e6e463          	bltu	a3,a4,521c <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    5218:	fee7eae3          	bltu	a5,a4,520c <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    521c:	ff852583          	lw	a1,-8(a0)
    5220:	6390                	ld	a2,0(a5)
    5222:	02059813          	slli	a6,a1,0x20
    5226:	01c85713          	srli	a4,a6,0x1c
    522a:	9736                	add	a4,a4,a3
    522c:	fae60de3          	beq	a2,a4,51e6 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    5230:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    5234:	4790                	lw	a2,8(a5)
    5236:	02061593          	slli	a1,a2,0x20
    523a:	01c5d713          	srli	a4,a1,0x1c
    523e:	973e                	add	a4,a4,a5
    5240:	fae68ae3          	beq	a3,a4,51f4 <free+0x22>
    p->s.ptr = bp->s.ptr;
    5244:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    5246:	00004717          	auipc	a4,0x4
    524a:	22f73d23          	sd	a5,570(a4) # 9480 <freep>
}
    524e:	6422                	ld	s0,8(sp)
    5250:	0141                	addi	sp,sp,16
    5252:	8082                	ret

0000000000005254 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    5254:	7139                	addi	sp,sp,-64
    5256:	fc06                	sd	ra,56(sp)
    5258:	f822                	sd	s0,48(sp)
    525a:	f426                	sd	s1,40(sp)
    525c:	ec4e                	sd	s3,24(sp)
    525e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    5260:	02051493          	slli	s1,a0,0x20
    5264:	9081                	srli	s1,s1,0x20
    5266:	04bd                	addi	s1,s1,15
    5268:	8091                	srli	s1,s1,0x4
    526a:	0014899b          	addiw	s3,s1,1
    526e:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    5270:	00004517          	auipc	a0,0x4
    5274:	21053503          	ld	a0,528(a0) # 9480 <freep>
    5278:	c915                	beqz	a0,52ac <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    527a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    527c:	4798                	lw	a4,8(a5)
    527e:	08977a63          	bgeu	a4,s1,5312 <malloc+0xbe>
    5282:	f04a                	sd	s2,32(sp)
    5284:	e852                	sd	s4,16(sp)
    5286:	e456                	sd	s5,8(sp)
    5288:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    528a:	8a4e                	mv	s4,s3
    528c:	0009871b          	sext.w	a4,s3
    5290:	6685                	lui	a3,0x1
    5292:	00d77363          	bgeu	a4,a3,5298 <malloc+0x44>
    5296:	6a05                	lui	s4,0x1
    5298:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    529c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    52a0:	00004917          	auipc	s2,0x4
    52a4:	1e090913          	addi	s2,s2,480 # 9480 <freep>
  if(p == SBRK_ERROR)
    52a8:	5afd                	li	s5,-1
    52aa:	a081                	j	52ea <malloc+0x96>
    52ac:	f04a                	sd	s2,32(sp)
    52ae:	e852                	sd	s4,16(sp)
    52b0:	e456                	sd	s5,8(sp)
    52b2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    52b4:	0000b797          	auipc	a5,0xb
    52b8:	9f478793          	addi	a5,a5,-1548 # fca8 <base>
    52bc:	00004717          	auipc	a4,0x4
    52c0:	1cf73223          	sd	a5,452(a4) # 9480 <freep>
    52c4:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    52c6:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    52ca:	b7c1                	j	528a <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    52cc:	6398                	ld	a4,0(a5)
    52ce:	e118                	sd	a4,0(a0)
    52d0:	a8a9                	j	532a <malloc+0xd6>
  hp->s.size = nu;
    52d2:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    52d6:	0541                	addi	a0,a0,16
    52d8:	efbff0ef          	jal	51d2 <free>
  return freep;
    52dc:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    52e0:	c12d                	beqz	a0,5342 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    52e2:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    52e4:	4798                	lw	a4,8(a5)
    52e6:	02977263          	bgeu	a4,s1,530a <malloc+0xb6>
    if(p == freep)
    52ea:	00093703          	ld	a4,0(s2)
    52ee:	853e                	mv	a0,a5
    52f0:	fef719e3          	bne	a4,a5,52e2 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    52f4:	8552                	mv	a0,s4
    52f6:	a47ff0ef          	jal	4d3c <sbrk>
  if(p == SBRK_ERROR)
    52fa:	fd551ce3          	bne	a0,s5,52d2 <malloc+0x7e>
        return 0;
    52fe:	4501                	li	a0,0
    5300:	7902                	ld	s2,32(sp)
    5302:	6a42                	ld	s4,16(sp)
    5304:	6aa2                	ld	s5,8(sp)
    5306:	6b02                	ld	s6,0(sp)
    5308:	a03d                	j	5336 <malloc+0xe2>
    530a:	7902                	ld	s2,32(sp)
    530c:	6a42                	ld	s4,16(sp)
    530e:	6aa2                	ld	s5,8(sp)
    5310:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    5312:	fae48de3          	beq	s1,a4,52cc <malloc+0x78>
        p->s.size -= nunits;
    5316:	4137073b          	subw	a4,a4,s3
    531a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    531c:	02071693          	slli	a3,a4,0x20
    5320:	01c6d713          	srli	a4,a3,0x1c
    5324:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    5326:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    532a:	00004717          	auipc	a4,0x4
    532e:	14a73b23          	sd	a0,342(a4) # 9480 <freep>
      return (void*)(p + 1);
    5332:	01078513          	addi	a0,a5,16
  }
}
    5336:	70e2                	ld	ra,56(sp)
    5338:	7442                	ld	s0,48(sp)
    533a:	74a2                	ld	s1,40(sp)
    533c:	69e2                	ld	s3,24(sp)
    533e:	6121                	addi	sp,sp,64
    5340:	8082                	ret
    5342:	7902                	ld	s2,32(sp)
    5344:	6a42                	ld	s4,16(sp)
    5346:	6aa2                	ld	s5,8(sp)
    5348:	6b02                	ld	s6,0(sp)
    534a:	b7f5                	j	5336 <malloc+0xe2>
