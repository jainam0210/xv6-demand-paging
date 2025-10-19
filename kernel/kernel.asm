
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000c117          	auipc	sp,0xc
    80000004:	bf813103          	ld	sp,-1032(sp) # 8000bbf8 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	slli	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	addi	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	addi	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ff934b7>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	dbc78793          	addi	a5,a5,-580 # 80000e3c <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a2:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srli	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	addi	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	7119                	addi	sp,sp,-128
    800000d2:	fc86                	sd	ra,120(sp)
    800000d4:	f8a2                	sd	s0,112(sp)
    800000d6:	f4a6                	sd	s1,104(sp)
    800000d8:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while(i < n){
    800000da:	06c05a63          	blez	a2,8000014e <consolewrite+0x7e>
    800000de:	f0ca                	sd	s2,96(sp)
    800000e0:	ecce                	sd	s3,88(sp)
    800000e2:	e8d2                	sd	s4,80(sp)
    800000e4:	e4d6                	sd	s5,72(sp)
    800000e6:	e0da                	sd	s6,64(sp)
    800000e8:	fc5e                	sd	s7,56(sp)
    800000ea:	f862                	sd	s8,48(sp)
    800000ec:	f466                	sd	s9,40(sp)
    800000ee:	8aaa                	mv	s5,a0
    800000f0:	8b2e                	mv	s6,a1
    800000f2:	8a32                	mv	s4,a2
  int i = 0;
    800000f4:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000f6:	02000c13          	li	s8,32
    800000fa:	02000c93          	li	s9,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    800000fe:	5bfd                	li	s7,-1
    80000100:	a035                	j	8000012c <consolewrite+0x5c>
    if(nn > n - i)
    80000102:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000106:	86ce                	mv	a3,s3
    80000108:	01648633          	add	a2,s1,s6
    8000010c:	85d6                	mv	a1,s5
    8000010e:	f8040513          	addi	a0,s0,-128
    80000112:	212030ef          	jal	80003324 <either_copyin>
    80000116:	03750e63          	beq	a0,s7,80000152 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011a:	85ce                	mv	a1,s3
    8000011c:	f8040513          	addi	a0,s0,-128
    80000120:	778000ef          	jal	80000898 <uartwrite>
    i += nn;
    80000124:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80000128:	0144da63          	bge	s1,s4,8000013c <consolewrite+0x6c>
    if(nn > n - i)
    8000012c:	409a093b          	subw	s2,s4,s1
    80000130:	0009079b          	sext.w	a5,s2
    80000134:	fcfc57e3          	bge	s8,a5,80000102 <consolewrite+0x32>
    80000138:	8966                	mv	s2,s9
    8000013a:	b7e1                	j	80000102 <consolewrite+0x32>
    8000013c:	7906                	ld	s2,96(sp)
    8000013e:	69e6                	ld	s3,88(sp)
    80000140:	6a46                	ld	s4,80(sp)
    80000142:	6aa6                	ld	s5,72(sp)
    80000144:	6b06                	ld	s6,64(sp)
    80000146:	7be2                	ld	s7,56(sp)
    80000148:	7c42                	ld	s8,48(sp)
    8000014a:	7ca2                	ld	s9,40(sp)
    8000014c:	a819                	j	80000162 <consolewrite+0x92>
  int i = 0;
    8000014e:	4481                	li	s1,0
    80000150:	a809                	j	80000162 <consolewrite+0x92>
    80000152:	7906                	ld	s2,96(sp)
    80000154:	69e6                	ld	s3,88(sp)
    80000156:	6a46                	ld	s4,80(sp)
    80000158:	6aa6                	ld	s5,72(sp)
    8000015a:	6b06                	ld	s6,64(sp)
    8000015c:	7be2                	ld	s7,56(sp)
    8000015e:	7c42                	ld	s8,48(sp)
    80000160:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000162:	8526                	mv	a0,s1
    80000164:	70e6                	ld	ra,120(sp)
    80000166:	7446                	ld	s0,112(sp)
    80000168:	74a6                	ld	s1,104(sp)
    8000016a:	6109                	addi	sp,sp,128
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00014517          	auipc	a0,0x14
    80000190:	ab450513          	addi	a0,a0,-1356 # 80013c40 <cons>
    80000194:	23b000ef          	jal	80000bce <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00014497          	auipc	s1,0x14
    8000019c:	aa848493          	addi	s1,s1,-1368 # 80013c40 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00014917          	auipc	s2,0x14
    800001a4:	b3890913          	addi	s2,s2,-1224 # 80013cd8 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	654020ef          	jal	8000280c <myproc>
    800001bc:	7f9020ef          	jal	800031b4 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	553020ef          	jal	80002f18 <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00014717          	auipc	a4,0x14
    800001dc:	a6870713          	addi	a4,a4,-1432 # 80013c40 <cons>
    800001e0:	0017869b          	addiw	a3,a5,1
    800001e4:	08d72c23          	sw	a3,152(a4)
    800001e8:	07f7f693          	andi	a3,a5,127
    800001ec:	9736                	add	a4,a4,a3
    800001ee:	01874703          	lbu	a4,24(a4)
    800001f2:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001f6:	4691                	li	a3,4
    800001f8:	04db8663          	beq	s7,a3,80000244 <consoleread+0xd6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001fc:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000200:	4685                	li	a3,1
    80000202:	faf40613          	addi	a2,s0,-81
    80000206:	85d2                	mv	a1,s4
    80000208:	8556                	mv	a0,s5
    8000020a:	0d0030ef          	jal	800032da <either_copyout>
    8000020e:	57fd                	li	a5,-1
    80000210:	04f50863          	beq	a0,a5,80000260 <consoleread+0xf2>
      break;

    dst++;
    80000214:	0a05                	addi	s4,s4,1
    --n;
    80000216:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80000218:	47a9                	li	a5,10
    8000021a:	04fb8d63          	beq	s7,a5,80000274 <consoleread+0x106>
    8000021e:	6be2                	ld	s7,24(sp)
    80000220:	b761                	j	800001a8 <consoleread+0x3a>
        release(&cons.lock);
    80000222:	00014517          	auipc	a0,0x14
    80000226:	a1e50513          	addi	a0,a0,-1506 # 80013c40 <cons>
    8000022a:	23d000ef          	jal	80000c66 <release>
        return -1;
    8000022e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000230:	60e6                	ld	ra,88(sp)
    80000232:	6446                	ld	s0,80(sp)
    80000234:	64a6                	ld	s1,72(sp)
    80000236:	6906                	ld	s2,64(sp)
    80000238:	79e2                	ld	s3,56(sp)
    8000023a:	7a42                	ld	s4,48(sp)
    8000023c:	7aa2                	ld	s5,40(sp)
    8000023e:	7b02                	ld	s6,32(sp)
    80000240:	6125                	addi	sp,sp,96
    80000242:	8082                	ret
      if(n < target){
    80000244:	0009871b          	sext.w	a4,s3
    80000248:	01677a63          	bgeu	a4,s6,8000025c <consoleread+0xee>
        cons.r--;
    8000024c:	00014717          	auipc	a4,0x14
    80000250:	a8f72623          	sw	a5,-1396(a4) # 80013cd8 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00014517          	auipc	a0,0x14
    80000266:	9de50513          	addi	a0,a0,-1570 # 80013c40 <cons>
    8000026a:	1fd000ef          	jal	80000c66 <release>
  return target - n;
    8000026e:	413b053b          	subw	a0,s6,s3
    80000272:	bf7d                	j	80000230 <consoleread+0xc2>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	b7f5                	j	80000262 <consoleread+0xf4>

0000000080000278 <consputc>:
{
    80000278:	1141                	addi	sp,sp,-16
    8000027a:	e406                	sd	ra,8(sp)
    8000027c:	e022                	sd	s0,0(sp)
    8000027e:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000280:	10000793          	li	a5,256
    80000284:	00f50863          	beq	a0,a5,80000294 <consputc+0x1c>
    uartputc_sync(c);
    80000288:	6a4000ef          	jal	8000092c <uartputc_sync>
}
    8000028c:	60a2                	ld	ra,8(sp)
    8000028e:	6402                	ld	s0,0(sp)
    80000290:	0141                	addi	sp,sp,16
    80000292:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000294:	4521                	li	a0,8
    80000296:	696000ef          	jal	8000092c <uartputc_sync>
    8000029a:	02000513          	li	a0,32
    8000029e:	68e000ef          	jal	8000092c <uartputc_sync>
    800002a2:	4521                	li	a0,8
    800002a4:	688000ef          	jal	8000092c <uartputc_sync>
    800002a8:	b7d5                	j	8000028c <consputc+0x14>

00000000800002aa <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002aa:	1101                	addi	sp,sp,-32
    800002ac:	ec06                	sd	ra,24(sp)
    800002ae:	e822                	sd	s0,16(sp)
    800002b0:	e426                	sd	s1,8(sp)
    800002b2:	1000                	addi	s0,sp,32
    800002b4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b6:	00014517          	auipc	a0,0x14
    800002ba:	98a50513          	addi	a0,a0,-1654 # 80013c40 <cons>
    800002be:	111000ef          	jal	80000bce <acquire>

  switch(c){
    800002c2:	47d5                	li	a5,21
    800002c4:	08f48f63          	beq	s1,a5,80000362 <consoleintr+0xb8>
    800002c8:	0297c563          	blt	a5,s1,800002f2 <consoleintr+0x48>
    800002cc:	47a1                	li	a5,8
    800002ce:	0ef48463          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    800002d2:	47c1                	li	a5,16
    800002d4:	10f49563          	bne	s1,a5,800003de <consoleintr+0x134>
  case C('P'):  // Print process list.
    procdump();
    800002d8:	096030ef          	jal	8000336e <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00014517          	auipc	a0,0x14
    800002e0:	96450513          	addi	a0,a0,-1692 # 80013c40 <cons>
    800002e4:	183000ef          	jal	80000c66 <release>
}
    800002e8:	60e2                	ld	ra,24(sp)
    800002ea:	6442                	ld	s0,16(sp)
    800002ec:	64a2                	ld	s1,8(sp)
    800002ee:	6105                	addi	sp,sp,32
    800002f0:	8082                	ret
  switch(c){
    800002f2:	07f00793          	li	a5,127
    800002f6:	0cf48063          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fa:	00014717          	auipc	a4,0x14
    800002fe:	94670713          	addi	a4,a4,-1722 # 80013c40 <cons>
    80000302:	0a072783          	lw	a5,160(a4)
    80000306:	09872703          	lw	a4,152(a4)
    8000030a:	9f99                	subw	a5,a5,a4
    8000030c:	07f00713          	li	a4,127
    80000310:	fcf766e3          	bltu	a4,a5,800002dc <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000314:	47b5                	li	a5,13
    80000316:	0cf48763          	beq	s1,a5,800003e4 <consoleintr+0x13a>
      consputc(c);
    8000031a:	8526                	mv	a0,s1
    8000031c:	f5dff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000320:	00014797          	auipc	a5,0x14
    80000324:	92078793          	addi	a5,a5,-1760 # 80013c40 <cons>
    80000328:	0a07a683          	lw	a3,160(a5)
    8000032c:	0016871b          	addiw	a4,a3,1
    80000330:	0007061b          	sext.w	a2,a4
    80000334:	0ae7a023          	sw	a4,160(a5)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	97b6                	add	a5,a5,a3
    8000033e:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	47a9                	li	a5,10
    80000344:	0cf48563          	beq	s1,a5,8000040e <consoleintr+0x164>
    80000348:	4791                	li	a5,4
    8000034a:	0cf48263          	beq	s1,a5,8000040e <consoleintr+0x164>
    8000034e:	00014797          	auipc	a5,0x14
    80000352:	98a7a783          	lw	a5,-1654(a5) # 80013cd8 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00014717          	auipc	a4,0x14
    80000368:	8dc70713          	addi	a4,a4,-1828 # 80013c40 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00014497          	auipc	s1,0x14
    80000378:	8cc48493          	addi	s1,s1,-1844 # 80013c40 <cons>
    while(cons.e != cons.w &&
    8000037c:	4929                	li	s2,10
    8000037e:	02f70863          	beq	a4,a5,800003ae <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000382:	37fd                	addiw	a5,a5,-1
    80000384:	07f7f713          	andi	a4,a5,127
    80000388:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000038a:	01874703          	lbu	a4,24(a4)
    8000038e:	03270263          	beq	a4,s2,800003b2 <consoleintr+0x108>
      cons.e--;
    80000392:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000396:	10000513          	li	a0,256
    8000039a:	edfff0ef          	jal	80000278 <consputc>
    while(cons.e != cons.w &&
    8000039e:	0a04a783          	lw	a5,160(s1)
    800003a2:	09c4a703          	lw	a4,156(s1)
    800003a6:	fcf71ee3          	bne	a4,a5,80000382 <consoleintr+0xd8>
    800003aa:	6902                	ld	s2,0(sp)
    800003ac:	bf05                	j	800002dc <consoleintr+0x32>
    800003ae:	6902                	ld	s2,0(sp)
    800003b0:	b735                	j	800002dc <consoleintr+0x32>
    800003b2:	6902                	ld	s2,0(sp)
    800003b4:	b725                	j	800002dc <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b6:	00014717          	auipc	a4,0x14
    800003ba:	88a70713          	addi	a4,a4,-1910 # 80013c40 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00014717          	auipc	a4,0x14
    800003d0:	90f72a23          	sw	a5,-1772(a4) # 80013ce0 <cons+0xa0>
      consputc(BACKSPACE);
    800003d4:	10000513          	li	a0,256
    800003d8:	ea1ff0ef          	jal	80000278 <consputc>
    800003dc:	b701                	j	800002dc <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003de:	ee048fe3          	beqz	s1,800002dc <consoleintr+0x32>
    800003e2:	bf21                	j	800002fa <consoleintr+0x50>
      consputc(c);
    800003e4:	4529                	li	a0,10
    800003e6:	e93ff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003ea:	00014797          	auipc	a5,0x14
    800003ee:	85678793          	addi	a5,a5,-1962 # 80013c40 <cons>
    800003f2:	0a07a703          	lw	a4,160(a5)
    800003f6:	0017069b          	addiw	a3,a4,1
    800003fa:	0006861b          	sext.w	a2,a3
    800003fe:	0ad7a023          	sw	a3,160(a5)
    80000402:	07f77713          	andi	a4,a4,127
    80000406:	97ba                	add	a5,a5,a4
    80000408:	4729                	li	a4,10
    8000040a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040e:	00014797          	auipc	a5,0x14
    80000412:	8cc7a723          	sw	a2,-1842(a5) # 80013cdc <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00014517          	auipc	a0,0x14
    8000041a:	8c250513          	addi	a0,a0,-1854 # 80013cd8 <cons+0x98>
    8000041e:	347020ef          	jal	80002f64 <wakeup>
    80000422:	bd6d                	j	800002dc <consoleintr+0x32>

0000000080000424 <consoleinit>:

void
consoleinit(void)
{
    80000424:	1141                	addi	sp,sp,-16
    80000426:	e406                	sd	ra,8(sp)
    80000428:	e022                	sd	s0,0(sp)
    8000042a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000042c:	00008597          	auipc	a1,0x8
    80000430:	bd458593          	addi	a1,a1,-1068 # 80008000 <etext>
    80000434:	00014517          	auipc	a0,0x14
    80000438:	80c50513          	addi	a0,a0,-2036 # 80013c40 <cons>
    8000043c:	712000ef          	jal	80000b4e <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	0006a797          	auipc	a5,0x6a
    80000448:	d6c78793          	addi	a5,a5,-660 # 8006a1b0 <devsw>
    8000044c:	00000717          	auipc	a4,0x0
    80000450:	d2270713          	addi	a4,a4,-734 # 8000016e <consoleread>
    80000454:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000456:	00000717          	auipc	a4,0x0
    8000045a:	c7a70713          	addi	a4,a4,-902 # 800000d0 <consolewrite>
    8000045e:	ef98                	sd	a4,24(a5)
}
    80000460:	60a2                	ld	ra,8(sp)
    80000462:	6402                	ld	s0,0(sp)
    80000464:	0141                	addi	sp,sp,16
    80000466:	8082                	ret

0000000080000468 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000468:	7139                	addi	sp,sp,-64
    8000046a:	fc06                	sd	ra,56(sp)
    8000046c:	f822                	sd	s0,48(sp)
    8000046e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000470:	c219                	beqz	a2,80000476 <printint+0xe>
    80000472:	08054063          	bltz	a0,800004f2 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000476:	4881                	li	a7,0
    80000478:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000047c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00008617          	auipc	a2,0x8
    80000482:	74260613          	addi	a2,a2,1858 # 80008bc0 <digits>
    80000486:	883e                	mv	a6,a5
    80000488:	2785                	addiw	a5,a5,1
    8000048a:	02b57733          	remu	a4,a0,a1
    8000048e:	9732                	add	a4,a4,a2
    80000490:	00074703          	lbu	a4,0(a4)
    80000494:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000498:	872a                	mv	a4,a0
    8000049a:	02b55533          	divu	a0,a0,a1
    8000049e:	0685                	addi	a3,a3,1
    800004a0:	feb773e3          	bgeu	a4,a1,80000486 <printint+0x1e>

  if(sign)
    800004a4:	00088a63          	beqz	a7,800004b8 <printint+0x50>
    buf[i++] = '-';
    800004a8:	1781                	addi	a5,a5,-32
    800004aa:	97a2                	add	a5,a5,s0
    800004ac:	02d00713          	li	a4,45
    800004b0:	fee78423          	sb	a4,-24(a5)
    800004b4:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    800004b8:	02f05963          	blez	a5,800004ea <printint+0x82>
    800004bc:	f426                	sd	s1,40(sp)
    800004be:	f04a                	sd	s2,32(sp)
    800004c0:	fc840713          	addi	a4,s0,-56
    800004c4:	00f704b3          	add	s1,a4,a5
    800004c8:	fff70913          	addi	s2,a4,-1
    800004cc:	993e                	add	s2,s2,a5
    800004ce:	37fd                	addiw	a5,a5,-1
    800004d0:	1782                	slli	a5,a5,0x20
    800004d2:	9381                	srli	a5,a5,0x20
    800004d4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004d8:	fff4c503          	lbu	a0,-1(s1)
    800004dc:	d9dff0ef          	jal	80000278 <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x70>
    800004e6:	74a2                	ld	s1,40(sp)
    800004e8:	7902                	ld	s2,32(sp)
}
    800004ea:	70e2                	ld	ra,56(sp)
    800004ec:	7442                	ld	s0,48(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4885                	li	a7,1
    x = -xx;
    800004f8:	b741                	j	80000478 <printint+0x10>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	e8d2                	sd	s4,80(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	8a2a                	mv	s4,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	0000b797          	auipc	a5,0xb
    8000051c:	6fc7a783          	lw	a5,1788(a5) # 8000bc14 <panicking>
    80000520:	c3a1                	beqz	a5,80000560 <printf+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	000a4503          	lbu	a0,0(s4)
    8000052e:	28050763          	beqz	a0,800007bc <printf+0x2c2>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	f0ca                	sd	s2,96(sp)
    80000536:	ecce                	sd	s3,88(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	f862                	sd	s8,48(sp)
    8000053e:	f466                	sd	s9,40(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4981                	li	s3,0
    if(cx != '%'){
    80000546:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    8000054a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    8000054e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    80000552:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000556:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    8000055a:	07000d93          	li	s11,112
    8000055e:	a01d                	j	80000584 <printf+0x8a>
    acquire(&pr.lock);
    80000560:	00013517          	auipc	a0,0x13
    80000564:	78850513          	addi	a0,a0,1928 # 80013ce8 <pr>
    80000568:	666000ef          	jal	80000bce <acquire>
    8000056c:	bf5d                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056e:	d0bff0ef          	jal	80000278 <consputc>
      continue;
    80000572:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000574:	0014899b          	addiw	s3,s1,1
    80000578:	013a07b3          	add	a5,s4,s3
    8000057c:	0007c503          	lbu	a0,0(a5)
    80000580:	20050b63          	beqz	a0,80000796 <printf+0x29c>
    if(cx != '%'){
    80000584:	ff5515e3          	bne	a0,s5,8000056e <printf+0x74>
    i++;
    80000588:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    8000058c:	009a07b3          	add	a5,s4,s1
    80000590:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000594:	20090b63          	beqz	s2,800007aa <printf+0x2b0>
    80000598:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    8000059c:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059e:	c789                	beqz	a5,800005a8 <printf+0xae>
    800005a0:	009a0733          	add	a4,s4,s1
    800005a4:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    800005a8:	03690963          	beq	s2,s6,800005da <printf+0xe0>
    } else if(c0 == 'l' && c1 == 'd'){
    800005ac:	05890363          	beq	s2,s8,800005f2 <printf+0xf8>
    } else if(c0 == 'u'){
    800005b0:	0d990663          	beq	s2,s9,8000067c <printf+0x182>
    } else if(c0 == 'x'){
    800005b4:	11a90d63          	beq	s2,s10,800006ce <printf+0x1d4>
    } else if(c0 == 'p'){
    800005b8:	15b90663          	beq	s2,s11,80000704 <printf+0x20a>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 'c'){
    800005bc:	06300793          	li	a5,99
    800005c0:	18f90563          	beq	s2,a5,8000074a <printf+0x250>
      consputc(va_arg(ap, uint));
    } else if(c0 == 's'){
    800005c4:	07300793          	li	a5,115
    800005c8:	18f90b63          	beq	s2,a5,8000075e <printf+0x264>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    800005cc:	03591b63          	bne	s2,s5,80000602 <printf+0x108>
      consputc('%');
    800005d0:	02500513          	li	a0,37
    800005d4:	ca5ff0ef          	jal	80000278 <consputc>
    800005d8:	bf71                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005da:	f8843783          	ld	a5,-120(s0)
    800005de:	00878713          	addi	a4,a5,8
    800005e2:	f8e43423          	sd	a4,-120(s0)
    800005e6:	4605                	li	a2,1
    800005e8:	45a9                	li	a1,10
    800005ea:	4388                	lw	a0,0(a5)
    800005ec:	e7dff0ef          	jal	80000468 <printint>
    800005f0:	b751                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005f2:	01678f63          	beq	a5,s6,80000610 <printf+0x116>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005f6:	03878b63          	beq	a5,s8,8000062c <printf+0x132>
    } else if(c0 == 'l' && c1 == 'u'){
    800005fa:	09978e63          	beq	a5,s9,80000696 <printf+0x19c>
    } else if(c0 == 'l' && c1 == 'x'){
    800005fe:	0fa78563          	beq	a5,s10,800006e8 <printf+0x1ee>
    } else if(c0 == 0){
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000602:	8556                	mv	a0,s5
    80000604:	c75ff0ef          	jal	80000278 <consputc>
      consputc(c0);
    80000608:	854a                	mv	a0,s2
    8000060a:	c6fff0ef          	jal	80000278 <consputc>
    8000060e:	b79d                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000610:	f8843783          	ld	a5,-120(s0)
    80000614:	00878713          	addi	a4,a5,8
    80000618:	f8e43423          	sd	a4,-120(s0)
    8000061c:	4605                	li	a2,1
    8000061e:	45a9                	li	a1,10
    80000620:	6388                	ld	a0,0(a5)
    80000622:	e47ff0ef          	jal	80000468 <printint>
      i += 1;
    80000626:	0029849b          	addiw	s1,s3,2
    8000062a:	b7a9                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    8000062c:	06400793          	li	a5,100
    80000630:	02f68863          	beq	a3,a5,80000660 <printf+0x166>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000634:	07500793          	li	a5,117
    80000638:	06f68d63          	beq	a3,a5,800006b2 <printf+0x1b8>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000063c:	07800793          	li	a5,120
    80000640:	fcf691e3          	bne	a3,a5,80000602 <printf+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000644:	f8843783          	ld	a5,-120(s0)
    80000648:	00878713          	addi	a4,a5,8
    8000064c:	f8e43423          	sd	a4,-120(s0)
    80000650:	4601                	li	a2,0
    80000652:	45c1                	li	a1,16
    80000654:	6388                	ld	a0,0(a5)
    80000656:	e13ff0ef          	jal	80000468 <printint>
      i += 2;
    8000065a:	0039849b          	addiw	s1,s3,3
    8000065e:	bf19                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000660:	f8843783          	ld	a5,-120(s0)
    80000664:	00878713          	addi	a4,a5,8
    80000668:	f8e43423          	sd	a4,-120(s0)
    8000066c:	4605                	li	a2,1
    8000066e:	45a9                	li	a1,10
    80000670:	6388                	ld	a0,0(a5)
    80000672:	df7ff0ef          	jal	80000468 <printint>
      i += 2;
    80000676:	0039849b          	addiw	s1,s3,3
    8000067a:	bded                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000067c:	f8843783          	ld	a5,-120(s0)
    80000680:	00878713          	addi	a4,a5,8
    80000684:	f8e43423          	sd	a4,-120(s0)
    80000688:	4601                	li	a2,0
    8000068a:	45a9                	li	a1,10
    8000068c:	0007e503          	lwu	a0,0(a5)
    80000690:	dd9ff0ef          	jal	80000468 <printint>
    80000694:	b5c5                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80000696:	f8843783          	ld	a5,-120(s0)
    8000069a:	00878713          	addi	a4,a5,8
    8000069e:	f8e43423          	sd	a4,-120(s0)
    800006a2:	4601                	li	a2,0
    800006a4:	45a9                	li	a1,10
    800006a6:	6388                	ld	a0,0(a5)
    800006a8:	dc1ff0ef          	jal	80000468 <printint>
      i += 1;
    800006ac:	0029849b          	addiw	s1,s3,2
    800006b0:	b5d1                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4601                	li	a2,0
    800006c0:	45a9                	li	a1,10
    800006c2:	6388                	ld	a0,0(a5)
    800006c4:	da5ff0ef          	jal	80000468 <printint>
      i += 2;
    800006c8:	0039849b          	addiw	s1,s3,3
    800006cc:	b565                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	4601                	li	a2,0
    800006dc:	45c1                	li	a1,16
    800006de:	0007e503          	lwu	a0,0(a5)
    800006e2:	d87ff0ef          	jal	80000468 <printint>
    800006e6:	b579                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006e8:	f8843783          	ld	a5,-120(s0)
    800006ec:	00878713          	addi	a4,a5,8
    800006f0:	f8e43423          	sd	a4,-120(s0)
    800006f4:	4601                	li	a2,0
    800006f6:	45c1                	li	a1,16
    800006f8:	6388                	ld	a0,0(a5)
    800006fa:	d6fff0ef          	jal	80000468 <printint>
      i += 1;
    800006fe:	0029849b          	addiw	s1,s3,2
    80000702:	bd8d                	j	80000574 <printf+0x7a>
    80000704:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000706:	f8843783          	ld	a5,-120(s0)
    8000070a:	00878713          	addi	a4,a5,8
    8000070e:	f8e43423          	sd	a4,-120(s0)
    80000712:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000716:	03000513          	li	a0,48
    8000071a:	b5fff0ef          	jal	80000278 <consputc>
  consputc('x');
    8000071e:	07800513          	li	a0,120
    80000722:	b57ff0ef          	jal	80000278 <consputc>
    80000726:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000728:	00008b97          	auipc	s7,0x8
    8000072c:	498b8b93          	addi	s7,s7,1176 # 80008bc0 <digits>
    80000730:	03c9d793          	srli	a5,s3,0x3c
    80000734:	97de                	add	a5,a5,s7
    80000736:	0007c503          	lbu	a0,0(a5)
    8000073a:	b3fff0ef          	jal	80000278 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000073e:	0992                	slli	s3,s3,0x4
    80000740:	397d                	addiw	s2,s2,-1
    80000742:	fe0917e3          	bnez	s2,80000730 <printf+0x236>
    80000746:	7be2                	ld	s7,56(sp)
    80000748:	b535                	j	80000574 <printf+0x7a>
      consputc(va_arg(ap, uint));
    8000074a:	f8843783          	ld	a5,-120(s0)
    8000074e:	00878713          	addi	a4,a5,8
    80000752:	f8e43423          	sd	a4,-120(s0)
    80000756:	4388                	lw	a0,0(a5)
    80000758:	b21ff0ef          	jal	80000278 <consputc>
    8000075c:	bd21                	j	80000574 <printf+0x7a>
      if((s = va_arg(ap, char*)) == 0)
    8000075e:	f8843783          	ld	a5,-120(s0)
    80000762:	00878713          	addi	a4,a5,8
    80000766:	f8e43423          	sd	a4,-120(s0)
    8000076a:	0007b903          	ld	s2,0(a5)
    8000076e:	00090d63          	beqz	s2,80000788 <printf+0x28e>
      for(; *s; s++)
    80000772:	00094503          	lbu	a0,0(s2)
    80000776:	de050fe3          	beqz	a0,80000574 <printf+0x7a>
        consputc(*s);
    8000077a:	affff0ef          	jal	80000278 <consputc>
      for(; *s; s++)
    8000077e:	0905                	addi	s2,s2,1
    80000780:	00094503          	lbu	a0,0(s2)
    80000784:	f97d                	bnez	a0,8000077a <printf+0x280>
    80000786:	b3fd                	j	80000574 <printf+0x7a>
        s = "(null)";
    80000788:	00008917          	auipc	s2,0x8
    8000078c:	88090913          	addi	s2,s2,-1920 # 80008008 <etext+0x8>
      for(; *s; s++)
    80000790:	02800513          	li	a0,40
    80000794:	b7dd                	j	8000077a <printf+0x280>
    80000796:	74a6                	ld	s1,104(sp)
    80000798:	7906                	ld	s2,96(sp)
    8000079a:	69e6                	ld	s3,88(sp)
    8000079c:	6aa6                	ld	s5,72(sp)
    8000079e:	6b06                	ld	s6,64(sp)
    800007a0:	7c42                	ld	s8,48(sp)
    800007a2:	7ca2                	ld	s9,40(sp)
    800007a4:	7d02                	ld	s10,32(sp)
    800007a6:	6de2                	ld	s11,24(sp)
    800007a8:	a811                	j	800007bc <printf+0x2c2>
    800007aa:	74a6                	ld	s1,104(sp)
    800007ac:	7906                	ld	s2,96(sp)
    800007ae:	69e6                	ld	s3,88(sp)
    800007b0:	6aa6                	ld	s5,72(sp)
    800007b2:	6b06                	ld	s6,64(sp)
    800007b4:	7c42                	ld	s8,48(sp)
    800007b6:	7ca2                	ld	s9,40(sp)
    800007b8:	7d02                	ld	s10,32(sp)
    800007ba:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    800007bc:	0000b797          	auipc	a5,0xb
    800007c0:	4587a783          	lw	a5,1112(a5) # 8000bc14 <panicking>
    800007c4:	c799                	beqz	a5,800007d2 <printf+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007c6:	4501                	li	a0,0
    800007c8:	70e6                	ld	ra,120(sp)
    800007ca:	7446                	ld	s0,112(sp)
    800007cc:	6a46                	ld	s4,80(sp)
    800007ce:	6129                	addi	sp,sp,192
    800007d0:	8082                	ret
    release(&pr.lock);
    800007d2:	00013517          	auipc	a0,0x13
    800007d6:	51650513          	addi	a0,a0,1302 # 80013ce8 <pr>
    800007da:	48c000ef          	jal	80000c66 <release>
  return 0;
    800007de:	b7e5                	j	800007c6 <printf+0x2cc>

00000000800007e0 <panic>:

void
panic(char *s)
{
    800007e0:	1101                	addi	sp,sp,-32
    800007e2:	ec06                	sd	ra,24(sp)
    800007e4:	e822                	sd	s0,16(sp)
    800007e6:	e426                	sd	s1,8(sp)
    800007e8:	e04a                	sd	s2,0(sp)
    800007ea:	1000                	addi	s0,sp,32
    800007ec:	84aa                	mv	s1,a0
  panicking = 1;
    800007ee:	4905                	li	s2,1
    800007f0:	0000b797          	auipc	a5,0xb
    800007f4:	4327a223          	sw	s2,1060(a5) # 8000bc14 <panicking>
  printf("panic: ");
    800007f8:	00008517          	auipc	a0,0x8
    800007fc:	82050513          	addi	a0,a0,-2016 # 80008018 <etext+0x18>
    80000800:	cfbff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000804:	85a6                	mv	a1,s1
    80000806:	00008517          	auipc	a0,0x8
    8000080a:	81a50513          	addi	a0,a0,-2022 # 80008020 <etext+0x20>
    8000080e:	cedff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000812:	0000b797          	auipc	a5,0xb
    80000816:	3f27af23          	sw	s2,1022(a5) # 8000bc10 <panicked>
  for(;;)
    8000081a:	a001                	j	8000081a <panic+0x3a>

000000008000081c <printfinit>:
    ;
}

void
printfinit(void)
{
    8000081c:	1141                	addi	sp,sp,-16
    8000081e:	e406                	sd	ra,8(sp)
    80000820:	e022                	sd	s0,0(sp)
    80000822:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000824:	00008597          	auipc	a1,0x8
    80000828:	80458593          	addi	a1,a1,-2044 # 80008028 <etext+0x28>
    8000082c:	00013517          	auipc	a0,0x13
    80000830:	4bc50513          	addi	a0,a0,1212 # 80013ce8 <pr>
    80000834:	31a000ef          	jal	80000b4e <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000840:	1141                	addi	sp,sp,-16
    80000842:	e406                	sd	ra,8(sp)
    80000844:	e022                	sd	s0,0(sp)
    80000846:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000848:	100007b7          	lui	a5,0x10000
    8000084c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000850:	10000737          	lui	a4,0x10000
    80000854:	f8000693          	li	a3,-128
    80000858:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000085c:	468d                	li	a3,3
    8000085e:	10000637          	lui	a2,0x10000
    80000862:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000866:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000086a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000086e:	10000737          	lui	a4,0x10000
    80000872:	461d                	li	a2,7
    80000874:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000878:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000087c:	00007597          	auipc	a1,0x7
    80000880:	7b458593          	addi	a1,a1,1972 # 80008030 <etext+0x30>
    80000884:	00013517          	auipc	a0,0x13
    80000888:	47c50513          	addi	a0,a0,1148 # 80013d00 <tx_lock>
    8000088c:	2c2000ef          	jal	80000b4e <initlock>
}
    80000890:	60a2                	ld	ra,8(sp)
    80000892:	6402                	ld	s0,0(sp)
    80000894:	0141                	addi	sp,sp,16
    80000896:	8082                	ret

0000000080000898 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    80000898:	715d                	addi	sp,sp,-80
    8000089a:	e486                	sd	ra,72(sp)
    8000089c:	e0a2                	sd	s0,64(sp)
    8000089e:	fc26                	sd	s1,56(sp)
    800008a0:	ec56                	sd	s5,24(sp)
    800008a2:	0880                	addi	s0,sp,80
    800008a4:	8aaa                	mv	s5,a0
    800008a6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008a8:	00013517          	auipc	a0,0x13
    800008ac:	45850513          	addi	a0,a0,1112 # 80013d00 <tx_lock>
    800008b0:	31e000ef          	jal	80000bce <acquire>

  int i = 0;
  while(i < n){ 
    800008b4:	06905063          	blez	s1,80000914 <uartwrite+0x7c>
    800008b8:	f84a                	sd	s2,48(sp)
    800008ba:	f44e                	sd	s3,40(sp)
    800008bc:	f052                	sd	s4,32(sp)
    800008be:	e85a                	sd	s6,16(sp)
    800008c0:	e45e                	sd	s7,8(sp)
    800008c2:	8a56                	mv	s4,s5
    800008c4:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    800008c6:	0000b497          	auipc	s1,0xb
    800008ca:	35648493          	addi	s1,s1,854 # 8000bc1c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00013997          	auipc	s3,0x13
    800008d2:	43298993          	addi	s3,s3,1074 # 80013d00 <tx_lock>
    800008d6:	0000b917          	auipc	s2,0xb
    800008da:	34290913          	addi	s2,s2,834 # 8000bc18 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    800008de:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008e2:	4b05                	li	s6,1
    800008e4:	a005                	j	80000904 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    800008e6:	85ce                	mv	a1,s3
    800008e8:	854a                	mv	a0,s2
    800008ea:	62e020ef          	jal	80002f18 <sleep>
    while(tx_busy != 0){
    800008ee:	409c                	lw	a5,0(s1)
    800008f0:	fbfd                	bnez	a5,800008e6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    800008f2:	000a4783          	lbu	a5,0(s4)
    800008f6:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    800008fa:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    800008fe:	0a05                	addi	s4,s4,1
    80000900:	015a0563          	beq	s4,s5,8000090a <uartwrite+0x72>
    while(tx_busy != 0){
    80000904:	409c                	lw	a5,0(s1)
    80000906:	f3e5                	bnez	a5,800008e6 <uartwrite+0x4e>
    80000908:	b7ed                	j	800008f2 <uartwrite+0x5a>
    8000090a:	7942                	ld	s2,48(sp)
    8000090c:	79a2                	ld	s3,40(sp)
    8000090e:	7a02                	ld	s4,32(sp)
    80000910:	6b42                	ld	s6,16(sp)
    80000912:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000914:	00013517          	auipc	a0,0x13
    80000918:	3ec50513          	addi	a0,a0,1004 # 80013d00 <tx_lock>
    8000091c:	34a000ef          	jal	80000c66 <release>
}
    80000920:	60a6                	ld	ra,72(sp)
    80000922:	6406                	ld	s0,64(sp)
    80000924:	74e2                	ld	s1,56(sp)
    80000926:	6ae2                	ld	s5,24(sp)
    80000928:	6161                	addi	sp,sp,80
    8000092a:	8082                	ret

000000008000092c <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000092c:	1101                	addi	sp,sp,-32
    8000092e:	ec06                	sd	ra,24(sp)
    80000930:	e822                	sd	s0,16(sp)
    80000932:	e426                	sd	s1,8(sp)
    80000934:	1000                	addi	s0,sp,32
    80000936:	84aa                	mv	s1,a0
  if(panicking == 0)
    80000938:	0000b797          	auipc	a5,0xb
    8000093c:	2dc7a783          	lw	a5,732(a5) # 8000bc14 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	0000b797          	auipc	a5,0xb
    80000946:	2ce7a783          	lw	a5,718(a5) # 8000bc10 <panicked>
    8000094a:	ef85                	bnez	a5,80000982 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000094c:	10000737          	lui	a4,0x10000
    80000950:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000952:	00074783          	lbu	a5,0(a4)
    80000956:	0207f793          	andi	a5,a5,32
    8000095a:	dfe5                	beqz	a5,80000952 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000095c:	0ff4f513          	zext.b	a0,s1
    80000960:	100007b7          	lui	a5,0x10000
    80000964:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    80000968:	0000b797          	auipc	a5,0xb
    8000096c:	2ac7a783          	lw	a5,684(a5) # 8000bc14 <panicking>
    80000970:	cb91                	beqz	a5,80000984 <uartputc_sync+0x58>
    pop_off();
}
    80000972:	60e2                	ld	ra,24(sp)
    80000974:	6442                	ld	s0,16(sp)
    80000976:	64a2                	ld	s1,8(sp)
    80000978:	6105                	addi	sp,sp,32
    8000097a:	8082                	ret
    push_off();
    8000097c:	212000ef          	jal	80000b8e <push_off>
    80000980:	b7c9                	j	80000942 <uartputc_sync+0x16>
    for(;;)
    80000982:	a001                	j	80000982 <uartputc_sync+0x56>
    pop_off();
    80000984:	28e000ef          	jal	80000c12 <pop_off>
}
    80000988:	b7ed                	j	80000972 <uartputc_sync+0x46>

000000008000098a <uartgetc>:

// try to read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098a:	1141                	addi	sp,sp,-16
    8000098c:	e422                	sd	s0,8(sp)
    8000098e:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    80000990:	100007b7          	lui	a5,0x10000
    80000994:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80000996:	0007c783          	lbu	a5,0(a5)
    8000099a:	8b85                	andi	a5,a5,1
    8000099c:	cb81                	beqz	a5,800009ac <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    8000099e:	100007b7          	lui	a5,0x10000
    800009a2:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a6:	6422                	ld	s0,8(sp)
    800009a8:	0141                	addi	sp,sp,16
    800009aa:	8082                	ret
    return -1;
    800009ac:	557d                	li	a0,-1
    800009ae:	bfe5                	j	800009a6 <uartgetc+0x1c>

00000000800009b0 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b0:	1101                	addi	sp,sp,-32
    800009b2:	ec06                	sd	ra,24(sp)
    800009b4:	e822                	sd	s0,16(sp)
    800009b6:	e426                	sd	s1,8(sp)
    800009b8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009ba:	100007b7          	lui	a5,0x10000
    800009be:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009c0:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c4:	00013517          	auipc	a0,0x13
    800009c8:	33c50513          	addi	a0,a0,828 # 80013d00 <tx_lock>
    800009cc:	202000ef          	jal	80000bce <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    800009d0:	100007b7          	lui	a5,0x10000
    800009d4:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d6:	0007c783          	lbu	a5,0(a5)
    800009da:	0207f793          	andi	a5,a5,32
    800009de:	eb89                	bnez	a5,800009f0 <uartintr+0x40>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009e0:	00013517          	auipc	a0,0x13
    800009e4:	32050513          	addi	a0,a0,800 # 80013d00 <tx_lock>
    800009e8:	27e000ef          	jal	80000c66 <release>

  // read and process incoming characters, if any.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	0000b797          	auipc	a5,0xb
    800009f4:	2207a623          	sw	zero,556(a5) # 8000bc1c <tx_busy>
    wakeup(&tx_chan);
    800009f8:	0000b517          	auipc	a0,0xb
    800009fc:	22050513          	addi	a0,a0,544 # 8000bc18 <tx_chan>
    80000a00:	564020ef          	jal	80002f64 <wakeup>
    80000a04:	bff1                	j	800009e0 <uartintr+0x30>
      break;
    consoleintr(c);
    80000a06:	8a5ff0ef          	jal	800002aa <consoleintr>
    int c = uartgetc();
    80000a0a:	f81ff0ef          	jal	8000098a <uartgetc>
    if(c == -1)
    80000a0e:	fe951ce3          	bne	a0,s1,80000a06 <uartintr+0x56>
  }
}
    80000a12:	60e2                	ld	ra,24(sp)
    80000a14:	6442                	ld	s0,16(sp)
    80000a16:	64a2                	ld	s1,8(sp)
    80000a18:	6105                	addi	sp,sp,32
    80000a1a:	8082                	ret

0000000080000a1c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a1c:	1101                	addi	sp,sp,-32
    80000a1e:	ec06                	sd	ra,24(sp)
    80000a20:	e822                	sd	s0,16(sp)
    80000a22:	e426                	sd	s1,8(sp)
    80000a24:	e04a                	sd	s2,0(sp)
    80000a26:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a28:	03451793          	slli	a5,a0,0x34
    80000a2c:	e7a9                	bnez	a5,80000a76 <kfree+0x5a>
    80000a2e:	84aa                	mv	s1,a0
    80000a30:	0006b797          	auipc	a5,0x6b
    80000a34:	91878793          	addi	a5,a5,-1768 # 8006b348 <end>
    80000a38:	02f56f63          	bltu	a0,a5,80000a76 <kfree+0x5a>
    80000a3c:	47c5                	li	a5,17
    80000a3e:	07ee                	slli	a5,a5,0x1b
    80000a40:	02f57b63          	bgeu	a0,a5,80000a76 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a44:	6605                	lui	a2,0x1
    80000a46:	4585                	li	a1,1
    80000a48:	25a000ef          	jal	80000ca2 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a4c:	00013917          	auipc	s2,0x13
    80000a50:	2cc90913          	addi	s2,s2,716 # 80013d18 <kmem>
    80000a54:	854a                	mv	a0,s2
    80000a56:	178000ef          	jal	80000bce <acquire>
  r->next = kmem.freelist;
    80000a5a:	01893783          	ld	a5,24(s2)
    80000a5e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a60:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a64:	854a                	mv	a0,s2
    80000a66:	200000ef          	jal	80000c66 <release>
}
    80000a6a:	60e2                	ld	ra,24(sp)
    80000a6c:	6442                	ld	s0,16(sp)
    80000a6e:	64a2                	ld	s1,8(sp)
    80000a70:	6902                	ld	s2,0(sp)
    80000a72:	6105                	addi	sp,sp,32
    80000a74:	8082                	ret
    panic("kfree");
    80000a76:	00007517          	auipc	a0,0x7
    80000a7a:	5c250513          	addi	a0,a0,1474 # 80008038 <etext+0x38>
    80000a7e:	d63ff0ef          	jal	800007e0 <panic>

0000000080000a82 <freerange>:
{
    80000a82:	7179                	addi	sp,sp,-48
    80000a84:	f406                	sd	ra,40(sp)
    80000a86:	f022                	sd	s0,32(sp)
    80000a88:	ec26                	sd	s1,24(sp)
    80000a8a:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a8c:	6785                	lui	a5,0x1
    80000a8e:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a92:	00e504b3          	add	s1,a0,a4
    80000a96:	777d                	lui	a4,0xfffff
    80000a98:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a9a:	94be                	add	s1,s1,a5
    80000a9c:	0295e263          	bltu	a1,s1,80000ac0 <freerange+0x3e>
    80000aa0:	e84a                	sd	s2,16(sp)
    80000aa2:	e44e                	sd	s3,8(sp)
    80000aa4:	e052                	sd	s4,0(sp)
    80000aa6:	892e                	mv	s2,a1
    kfree(p);
    80000aa8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000aaa:	6985                	lui	s3,0x1
    kfree(p);
    80000aac:	01448533          	add	a0,s1,s4
    80000ab0:	f6dff0ef          	jal	80000a1c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ab4:	94ce                	add	s1,s1,s3
    80000ab6:	fe997be3          	bgeu	s2,s1,80000aac <freerange+0x2a>
    80000aba:	6942                	ld	s2,16(sp)
    80000abc:	69a2                	ld	s3,8(sp)
    80000abe:	6a02                	ld	s4,0(sp)
}
    80000ac0:	70a2                	ld	ra,40(sp)
    80000ac2:	7402                	ld	s0,32(sp)
    80000ac4:	64e2                	ld	s1,24(sp)
    80000ac6:	6145                	addi	sp,sp,48
    80000ac8:	8082                	ret

0000000080000aca <kinit>:
{
    80000aca:	1141                	addi	sp,sp,-16
    80000acc:	e406                	sd	ra,8(sp)
    80000ace:	e022                	sd	s0,0(sp)
    80000ad0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ad2:	00007597          	auipc	a1,0x7
    80000ad6:	56e58593          	addi	a1,a1,1390 # 80008040 <etext+0x40>
    80000ada:	00013517          	auipc	a0,0x13
    80000ade:	23e50513          	addi	a0,a0,574 # 80013d18 <kmem>
    80000ae2:	06c000ef          	jal	80000b4e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ae6:	45c5                	li	a1,17
    80000ae8:	05ee                	slli	a1,a1,0x1b
    80000aea:	0006b517          	auipc	a0,0x6b
    80000aee:	85e50513          	addi	a0,a0,-1954 # 8006b348 <end>
    80000af2:	f91ff0ef          	jal	80000a82 <freerange>
}
    80000af6:	60a2                	ld	ra,8(sp)
    80000af8:	6402                	ld	s0,0(sp)
    80000afa:	0141                	addi	sp,sp,16
    80000afc:	8082                	ret

0000000080000afe <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000afe:	1101                	addi	sp,sp,-32
    80000b00:	ec06                	sd	ra,24(sp)
    80000b02:	e822                	sd	s0,16(sp)
    80000b04:	e426                	sd	s1,8(sp)
    80000b06:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b08:	00013497          	auipc	s1,0x13
    80000b0c:	21048493          	addi	s1,s1,528 # 80013d18 <kmem>
    80000b10:	8526                	mv	a0,s1
    80000b12:	0bc000ef          	jal	80000bce <acquire>
  r = kmem.freelist;
    80000b16:	6c84                	ld	s1,24(s1)
  if(r)
    80000b18:	c485                	beqz	s1,80000b40 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b1a:	609c                	ld	a5,0(s1)
    80000b1c:	00013517          	auipc	a0,0x13
    80000b20:	1fc50513          	addi	a0,a0,508 # 80013d18 <kmem>
    80000b24:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b26:	140000ef          	jal	80000c66 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b2a:	6605                	lui	a2,0x1
    80000b2c:	4595                	li	a1,5
    80000b2e:	8526                	mv	a0,s1
    80000b30:	172000ef          	jal	80000ca2 <memset>
  return (void*)r;
}
    80000b34:	8526                	mv	a0,s1
    80000b36:	60e2                	ld	ra,24(sp)
    80000b38:	6442                	ld	s0,16(sp)
    80000b3a:	64a2                	ld	s1,8(sp)
    80000b3c:	6105                	addi	sp,sp,32
    80000b3e:	8082                	ret
  release(&kmem.lock);
    80000b40:	00013517          	auipc	a0,0x13
    80000b44:	1d850513          	addi	a0,a0,472 # 80013d18 <kmem>
    80000b48:	11e000ef          	jal	80000c66 <release>
  if(r)
    80000b4c:	b7e5                	j	80000b34 <kalloc+0x36>

0000000080000b4e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b4e:	1141                	addi	sp,sp,-16
    80000b50:	e422                	sd	s0,8(sp)
    80000b52:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b54:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b56:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b5a:	00053823          	sd	zero,16(a0)
}
    80000b5e:	6422                	ld	s0,8(sp)
    80000b60:	0141                	addi	sp,sp,16
    80000b62:	8082                	ret

0000000080000b64 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b64:	411c                	lw	a5,0(a0)
    80000b66:	e399                	bnez	a5,80000b6c <holding+0x8>
    80000b68:	4501                	li	a0,0
  return r;
}
    80000b6a:	8082                	ret
{
    80000b6c:	1101                	addi	sp,sp,-32
    80000b6e:	ec06                	sd	ra,24(sp)
    80000b70:	e822                	sd	s0,16(sp)
    80000b72:	e426                	sd	s1,8(sp)
    80000b74:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b76:	6904                	ld	s1,16(a0)
    80000b78:	479010ef          	jal	800027f0 <mycpu>
    80000b7c:	40a48533          	sub	a0,s1,a0
    80000b80:	00153513          	seqz	a0,a0
}
    80000b84:	60e2                	ld	ra,24(sp)
    80000b86:	6442                	ld	s0,16(sp)
    80000b88:	64a2                	ld	s1,8(sp)
    80000b8a:	6105                	addi	sp,sp,32
    80000b8c:	8082                	ret

0000000080000b8e <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b8e:	1101                	addi	sp,sp,-32
    80000b90:	ec06                	sd	ra,24(sp)
    80000b92:	e822                	sd	s0,16(sp)
    80000b94:	e426                	sd	s1,8(sp)
    80000b96:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b98:	100024f3          	csrr	s1,sstatus
    80000b9c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000ba0:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000ba2:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000ba6:	44b010ef          	jal	800027f0 <mycpu>
    80000baa:	5d3c                	lw	a5,120(a0)
    80000bac:	cb99                	beqz	a5,80000bc2 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bae:	443010ef          	jal	800027f0 <mycpu>
    80000bb2:	5d3c                	lw	a5,120(a0)
    80000bb4:	2785                	addiw	a5,a5,1
    80000bb6:	dd3c                	sw	a5,120(a0)
}
    80000bb8:	60e2                	ld	ra,24(sp)
    80000bba:	6442                	ld	s0,16(sp)
    80000bbc:	64a2                	ld	s1,8(sp)
    80000bbe:	6105                	addi	sp,sp,32
    80000bc0:	8082                	ret
    mycpu()->intena = old;
    80000bc2:	42f010ef          	jal	800027f0 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000bc6:	8085                	srli	s1,s1,0x1
    80000bc8:	8885                	andi	s1,s1,1
    80000bca:	dd64                	sw	s1,124(a0)
    80000bcc:	b7cd                	j	80000bae <push_off+0x20>

0000000080000bce <acquire>:
{
    80000bce:	1101                	addi	sp,sp,-32
    80000bd0:	ec06                	sd	ra,24(sp)
    80000bd2:	e822                	sd	s0,16(sp)
    80000bd4:	e426                	sd	s1,8(sp)
    80000bd6:	1000                	addi	s0,sp,32
    80000bd8:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bda:	fb5ff0ef          	jal	80000b8e <push_off>
  if(holding(lk))
    80000bde:	8526                	mv	a0,s1
    80000be0:	f85ff0ef          	jal	80000b64 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be4:	4705                	li	a4,1
  if(holding(lk))
    80000be6:	e105                	bnez	a0,80000c06 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be8:	87ba                	mv	a5,a4
    80000bea:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bee:	2781                	sext.w	a5,a5
    80000bf0:	ffe5                	bnez	a5,80000be8 <acquire+0x1a>
  __sync_synchronize();
    80000bf2:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000bf6:	3fb010ef          	jal	800027f0 <mycpu>
    80000bfa:	e888                	sd	a0,16(s1)
}
    80000bfc:	60e2                	ld	ra,24(sp)
    80000bfe:	6442                	ld	s0,16(sp)
    80000c00:	64a2                	ld	s1,8(sp)
    80000c02:	6105                	addi	sp,sp,32
    80000c04:	8082                	ret
    panic("acquire");
    80000c06:	00007517          	auipc	a0,0x7
    80000c0a:	44250513          	addi	a0,a0,1090 # 80008048 <etext+0x48>
    80000c0e:	bd3ff0ef          	jal	800007e0 <panic>

0000000080000c12 <pop_off>:

void
pop_off(void)
{
    80000c12:	1141                	addi	sp,sp,-16
    80000c14:	e406                	sd	ra,8(sp)
    80000c16:	e022                	sd	s0,0(sp)
    80000c18:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c1a:	3d7010ef          	jal	800027f0 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c1e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c22:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c24:	e78d                	bnez	a5,80000c4e <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c26:	5d3c                	lw	a5,120(a0)
    80000c28:	02f05963          	blez	a5,80000c5a <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000c2c:	37fd                	addiw	a5,a5,-1
    80000c2e:	0007871b          	sext.w	a4,a5
    80000c32:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c34:	eb09                	bnez	a4,80000c46 <pop_off+0x34>
    80000c36:	5d7c                	lw	a5,124(a0)
    80000c38:	c799                	beqz	a5,80000c46 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c3a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c3e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c42:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c46:	60a2                	ld	ra,8(sp)
    80000c48:	6402                	ld	s0,0(sp)
    80000c4a:	0141                	addi	sp,sp,16
    80000c4c:	8082                	ret
    panic("pop_off - interruptible");
    80000c4e:	00007517          	auipc	a0,0x7
    80000c52:	40250513          	addi	a0,a0,1026 # 80008050 <etext+0x50>
    80000c56:	b8bff0ef          	jal	800007e0 <panic>
    panic("pop_off");
    80000c5a:	00007517          	auipc	a0,0x7
    80000c5e:	40e50513          	addi	a0,a0,1038 # 80008068 <etext+0x68>
    80000c62:	b7fff0ef          	jal	800007e0 <panic>

0000000080000c66 <release>:
{
    80000c66:	1101                	addi	sp,sp,-32
    80000c68:	ec06                	sd	ra,24(sp)
    80000c6a:	e822                	sd	s0,16(sp)
    80000c6c:	e426                	sd	s1,8(sp)
    80000c6e:	1000                	addi	s0,sp,32
    80000c70:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c72:	ef3ff0ef          	jal	80000b64 <holding>
    80000c76:	c105                	beqz	a0,80000c96 <release+0x30>
  lk->cpu = 0;
    80000c78:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000c7c:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000c80:	0310000f          	fence	rw,w
    80000c84:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c88:	f8bff0ef          	jal	80000c12 <pop_off>
}
    80000c8c:	60e2                	ld	ra,24(sp)
    80000c8e:	6442                	ld	s0,16(sp)
    80000c90:	64a2                	ld	s1,8(sp)
    80000c92:	6105                	addi	sp,sp,32
    80000c94:	8082                	ret
    panic("release");
    80000c96:	00007517          	auipc	a0,0x7
    80000c9a:	3da50513          	addi	a0,a0,986 # 80008070 <etext+0x70>
    80000c9e:	b43ff0ef          	jal	800007e0 <panic>

0000000080000ca2 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000ca2:	1141                	addi	sp,sp,-16
    80000ca4:	e422                	sd	s0,8(sp)
    80000ca6:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000ca8:	ca19                	beqz	a2,80000cbe <memset+0x1c>
    80000caa:	87aa                	mv	a5,a0
    80000cac:	1602                	slli	a2,a2,0x20
    80000cae:	9201                	srli	a2,a2,0x20
    80000cb0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000cb4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000cb8:	0785                	addi	a5,a5,1
    80000cba:	fee79de3          	bne	a5,a4,80000cb4 <memset+0x12>
  }
  return dst;
}
    80000cbe:	6422                	ld	s0,8(sp)
    80000cc0:	0141                	addi	sp,sp,16
    80000cc2:	8082                	ret

0000000080000cc4 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cc4:	1141                	addi	sp,sp,-16
    80000cc6:	e422                	sd	s0,8(sp)
    80000cc8:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000cca:	ca05                	beqz	a2,80000cfa <memcmp+0x36>
    80000ccc:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cd0:	1682                	slli	a3,a3,0x20
    80000cd2:	9281                	srli	a3,a3,0x20
    80000cd4:	0685                	addi	a3,a3,1
    80000cd6:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000cd8:	00054783          	lbu	a5,0(a0)
    80000cdc:	0005c703          	lbu	a4,0(a1)
    80000ce0:	00e79863          	bne	a5,a4,80000cf0 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000ce4:	0505                	addi	a0,a0,1
    80000ce6:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000ce8:	fed518e3          	bne	a0,a3,80000cd8 <memcmp+0x14>
  }

  return 0;
    80000cec:	4501                	li	a0,0
    80000cee:	a019                	j	80000cf4 <memcmp+0x30>
      return *s1 - *s2;
    80000cf0:	40e7853b          	subw	a0,a5,a4
}
    80000cf4:	6422                	ld	s0,8(sp)
    80000cf6:	0141                	addi	sp,sp,16
    80000cf8:	8082                	ret
  return 0;
    80000cfa:	4501                	li	a0,0
    80000cfc:	bfe5                	j	80000cf4 <memcmp+0x30>

0000000080000cfe <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000cfe:	1141                	addi	sp,sp,-16
    80000d00:	e422                	sd	s0,8(sp)
    80000d02:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d04:	c205                	beqz	a2,80000d24 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d06:	02a5e263          	bltu	a1,a0,80000d2a <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d0a:	1602                	slli	a2,a2,0x20
    80000d0c:	9201                	srli	a2,a2,0x20
    80000d0e:	00c587b3          	add	a5,a1,a2
{
    80000d12:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d14:	0585                	addi	a1,a1,1
    80000d16:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ff93cb9>
    80000d18:	fff5c683          	lbu	a3,-1(a1)
    80000d1c:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d20:	feb79ae3          	bne	a5,a1,80000d14 <memmove+0x16>

  return dst;
}
    80000d24:	6422                	ld	s0,8(sp)
    80000d26:	0141                	addi	sp,sp,16
    80000d28:	8082                	ret
  if(s < d && s + n > d){
    80000d2a:	02061693          	slli	a3,a2,0x20
    80000d2e:	9281                	srli	a3,a3,0x20
    80000d30:	00d58733          	add	a4,a1,a3
    80000d34:	fce57be3          	bgeu	a0,a4,80000d0a <memmove+0xc>
    d += n;
    80000d38:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d3a:	fff6079b          	addiw	a5,a2,-1
    80000d3e:	1782                	slli	a5,a5,0x20
    80000d40:	9381                	srli	a5,a5,0x20
    80000d42:	fff7c793          	not	a5,a5
    80000d46:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d48:	177d                	addi	a4,a4,-1
    80000d4a:	16fd                	addi	a3,a3,-1
    80000d4c:	00074603          	lbu	a2,0(a4)
    80000d50:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d54:	fef71ae3          	bne	a4,a5,80000d48 <memmove+0x4a>
    80000d58:	b7f1                	j	80000d24 <memmove+0x26>

0000000080000d5a <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d5a:	1141                	addi	sp,sp,-16
    80000d5c:	e406                	sd	ra,8(sp)
    80000d5e:	e022                	sd	s0,0(sp)
    80000d60:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d62:	f9dff0ef          	jal	80000cfe <memmove>
}
    80000d66:	60a2                	ld	ra,8(sp)
    80000d68:	6402                	ld	s0,0(sp)
    80000d6a:	0141                	addi	sp,sp,16
    80000d6c:	8082                	ret

0000000080000d6e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d6e:	1141                	addi	sp,sp,-16
    80000d70:	e422                	sd	s0,8(sp)
    80000d72:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000d74:	ce11                	beqz	a2,80000d90 <strncmp+0x22>
    80000d76:	00054783          	lbu	a5,0(a0)
    80000d7a:	cf89                	beqz	a5,80000d94 <strncmp+0x26>
    80000d7c:	0005c703          	lbu	a4,0(a1)
    80000d80:	00f71a63          	bne	a4,a5,80000d94 <strncmp+0x26>
    n--, p++, q++;
    80000d84:	367d                	addiw	a2,a2,-1
    80000d86:	0505                	addi	a0,a0,1
    80000d88:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000d8a:	f675                	bnez	a2,80000d76 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000d8c:	4501                	li	a0,0
    80000d8e:	a801                	j	80000d9e <strncmp+0x30>
    80000d90:	4501                	li	a0,0
    80000d92:	a031                	j	80000d9e <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000d94:	00054503          	lbu	a0,0(a0)
    80000d98:	0005c783          	lbu	a5,0(a1)
    80000d9c:	9d1d                	subw	a0,a0,a5
}
    80000d9e:	6422                	ld	s0,8(sp)
    80000da0:	0141                	addi	sp,sp,16
    80000da2:	8082                	ret

0000000080000da4 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000da4:	1141                	addi	sp,sp,-16
    80000da6:	e422                	sd	s0,8(sp)
    80000da8:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000daa:	87aa                	mv	a5,a0
    80000dac:	86b2                	mv	a3,a2
    80000dae:	367d                	addiw	a2,a2,-1
    80000db0:	02d05563          	blez	a3,80000dda <strncpy+0x36>
    80000db4:	0785                	addi	a5,a5,1
    80000db6:	0005c703          	lbu	a4,0(a1)
    80000dba:	fee78fa3          	sb	a4,-1(a5)
    80000dbe:	0585                	addi	a1,a1,1
    80000dc0:	f775                	bnez	a4,80000dac <strncpy+0x8>
    ;
  while(n-- > 0)
    80000dc2:	873e                	mv	a4,a5
    80000dc4:	9fb5                	addw	a5,a5,a3
    80000dc6:	37fd                	addiw	a5,a5,-1
    80000dc8:	00c05963          	blez	a2,80000dda <strncpy+0x36>
    *s++ = 0;
    80000dcc:	0705                	addi	a4,a4,1
    80000dce:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000dd2:	40e786bb          	subw	a3,a5,a4
    80000dd6:	fed04be3          	bgtz	a3,80000dcc <strncpy+0x28>
  return os;
}
    80000dda:	6422                	ld	s0,8(sp)
    80000ddc:	0141                	addi	sp,sp,16
    80000dde:	8082                	ret

0000000080000de0 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000de0:	1141                	addi	sp,sp,-16
    80000de2:	e422                	sd	s0,8(sp)
    80000de4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000de6:	02c05363          	blez	a2,80000e0c <safestrcpy+0x2c>
    80000dea:	fff6069b          	addiw	a3,a2,-1
    80000dee:	1682                	slli	a3,a3,0x20
    80000df0:	9281                	srli	a3,a3,0x20
    80000df2:	96ae                	add	a3,a3,a1
    80000df4:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000df6:	00d58963          	beq	a1,a3,80000e08 <safestrcpy+0x28>
    80000dfa:	0585                	addi	a1,a1,1
    80000dfc:	0785                	addi	a5,a5,1
    80000dfe:	fff5c703          	lbu	a4,-1(a1)
    80000e02:	fee78fa3          	sb	a4,-1(a5)
    80000e06:	fb65                	bnez	a4,80000df6 <safestrcpy+0x16>
    ;
  *s = 0;
    80000e08:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e0c:	6422                	ld	s0,8(sp)
    80000e0e:	0141                	addi	sp,sp,16
    80000e10:	8082                	ret

0000000080000e12 <strlen>:

int
strlen(const char *s)
{
    80000e12:	1141                	addi	sp,sp,-16
    80000e14:	e422                	sd	s0,8(sp)
    80000e16:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e18:	00054783          	lbu	a5,0(a0)
    80000e1c:	cf91                	beqz	a5,80000e38 <strlen+0x26>
    80000e1e:	0505                	addi	a0,a0,1
    80000e20:	87aa                	mv	a5,a0
    80000e22:	86be                	mv	a3,a5
    80000e24:	0785                	addi	a5,a5,1
    80000e26:	fff7c703          	lbu	a4,-1(a5)
    80000e2a:	ff65                	bnez	a4,80000e22 <strlen+0x10>
    80000e2c:	40a6853b          	subw	a0,a3,a0
    80000e30:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e32:	6422                	ld	s0,8(sp)
    80000e34:	0141                	addi	sp,sp,16
    80000e36:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e38:	4501                	li	a0,0
    80000e3a:	bfe5                	j	80000e32 <strlen+0x20>

0000000080000e3c <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e3c:	1141                	addi	sp,sp,-16
    80000e3e:	e406                	sd	ra,8(sp)
    80000e40:	e022                	sd	s0,0(sp)
    80000e42:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000e44:	19d010ef          	jal	800027e0 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e48:	0000b717          	auipc	a4,0xb
    80000e4c:	dd870713          	addi	a4,a4,-552 # 8000bc20 <started>
  if(cpuid() == 0){
    80000e50:	c51d                	beqz	a0,80000e7e <main+0x42>
    while(started == 0)
    80000e52:	431c                	lw	a5,0(a4)
    80000e54:	2781                	sext.w	a5,a5
    80000e56:	dff5                	beqz	a5,80000e52 <main+0x16>
      ;
    __sync_synchronize();
    80000e58:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000e5c:	185010ef          	jal	800027e0 <cpuid>
    80000e60:	85aa                	mv	a1,a0
    80000e62:	00007517          	auipc	a0,0x7
    80000e66:	22e50513          	addi	a0,a0,558 # 80008090 <etext+0x90>
    80000e6a:	e90ff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000e6e:	080000ef          	jal	80000eee <kvminithart>
    trapinithart();   // install kernel trap vector
    80000e72:	636020ef          	jal	800034a8 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e76:	243050ef          	jal	800068b8 <plicinithart>
  }

  scheduler();        
    80000e7a:	701010ef          	jal	80002d7a <scheduler>
    consoleinit();
    80000e7e:	da6ff0ef          	jal	80000424 <consoleinit>
    printfinit();
    80000e82:	99bff0ef          	jal	8000081c <printfinit>
    printf("\n");
    80000e86:	00007517          	auipc	a0,0x7
    80000e8a:	41250513          	addi	a0,a0,1042 # 80008298 <etext+0x298>
    80000e8e:	e6cff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000e92:	00007517          	auipc	a0,0x7
    80000e96:	1e650513          	addi	a0,a0,486 # 80008078 <etext+0x78>
    80000e9a:	e60ff0ef          	jal	800004fa <printf>
    printf("\n");
    80000e9e:	00007517          	auipc	a0,0x7
    80000ea2:	3fa50513          	addi	a0,a0,1018 # 80008298 <etext+0x298>
    80000ea6:	e54ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000eaa:	c21ff0ef          	jal	80000aca <kinit>
    kvminit();       // create kernel page table
    80000eae:	2ca000ef          	jal	80001178 <kvminit>
    kvminithart();   // turn on paging
    80000eb2:	03c000ef          	jal	80000eee <kvminithart>
    procinit();      // process table
    80000eb6:	06d010ef          	jal	80002722 <procinit>
    trapinit();      // trap vectors
    80000eba:	5ca020ef          	jal	80003484 <trapinit>
    trapinithart();  // install kernel trap vector
    80000ebe:	5ea020ef          	jal	800034a8 <trapinithart>
    plicinit();      // set up interrupt controller
    80000ec2:	1dd050ef          	jal	8000689e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ec6:	1f3050ef          	jal	800068b8 <plicinithart>
    binit();         // buffer cache
    80000eca:	607020ef          	jal	80003cd0 <binit>
    iinit();         // inode table
    80000ece:	38c030ef          	jal	8000425a <iinit>
    fileinit();      // file table
    80000ed2:	27e040ef          	jal	80005150 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ed6:	2d3050ef          	jal	800069a8 <virtio_disk_init>
    userinit();      // first user process
    80000eda:	441010ef          	jal	80002b1a <userinit>
    __sync_synchronize();
    80000ede:	0330000f          	fence	rw,rw
    started = 1;
    80000ee2:	4785                	li	a5,1
    80000ee4:	0000b717          	auipc	a4,0xb
    80000ee8:	d2f72e23          	sw	a5,-708(a4) # 8000bc20 <started>
    80000eec:	b779                	j	80000e7a <main+0x3e>

0000000080000eee <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000eee:	1141                	addi	sp,sp,-16
    80000ef0:	e422                	sd	s0,8(sp)
    80000ef2:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ef4:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ef8:	0000b797          	auipc	a5,0xb
    80000efc:	d307b783          	ld	a5,-720(a5) # 8000bc28 <kernel_pagetable>
    80000f00:	83b1                	srli	a5,a5,0xc
    80000f02:	577d                	li	a4,-1
    80000f04:	177e                	slli	a4,a4,0x3f
    80000f06:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f08:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f0c:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f10:	6422                	ld	s0,8(sp)
    80000f12:	0141                	addi	sp,sp,16
    80000f14:	8082                	ret

0000000080000f16 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f16:	7139                	addi	sp,sp,-64
    80000f18:	fc06                	sd	ra,56(sp)
    80000f1a:	f822                	sd	s0,48(sp)
    80000f1c:	f426                	sd	s1,40(sp)
    80000f1e:	f04a                	sd	s2,32(sp)
    80000f20:	ec4e                	sd	s3,24(sp)
    80000f22:	e852                	sd	s4,16(sp)
    80000f24:	e456                	sd	s5,8(sp)
    80000f26:	e05a                	sd	s6,0(sp)
    80000f28:	0080                	addi	s0,sp,64
    80000f2a:	84aa                	mv	s1,a0
    80000f2c:	89ae                	mv	s3,a1
    80000f2e:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000f30:	57fd                	li	a5,-1
    80000f32:	83e9                	srli	a5,a5,0x1a
    80000f34:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000f36:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000f38:	02b7fc63          	bgeu	a5,a1,80000f70 <walk+0x5a>
    panic("walk");
    80000f3c:	00007517          	auipc	a0,0x7
    80000f40:	16c50513          	addi	a0,a0,364 # 800080a8 <etext+0xa8>
    80000f44:	89dff0ef          	jal	800007e0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000f48:	060a8263          	beqz	s5,80000fac <walk+0x96>
    80000f4c:	bb3ff0ef          	jal	80000afe <kalloc>
    80000f50:	84aa                	mv	s1,a0
    80000f52:	c139                	beqz	a0,80000f98 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f54:	6605                	lui	a2,0x1
    80000f56:	4581                	li	a1,0
    80000f58:	d4bff0ef          	jal	80000ca2 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f5c:	00c4d793          	srli	a5,s1,0xc
    80000f60:	07aa                	slli	a5,a5,0xa
    80000f62:	0017e793          	ori	a5,a5,1
    80000f66:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000f6a:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ff93caf>
    80000f6c:	036a0063          	beq	s4,s6,80000f8c <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f70:	0149d933          	srl	s2,s3,s4
    80000f74:	1ff97913          	andi	s2,s2,511
    80000f78:	090e                	slli	s2,s2,0x3
    80000f7a:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000f7c:	00093483          	ld	s1,0(s2)
    80000f80:	0014f793          	andi	a5,s1,1
    80000f84:	d3f1                	beqz	a5,80000f48 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f86:	80a9                	srli	s1,s1,0xa
    80000f88:	04b2                	slli	s1,s1,0xc
    80000f8a:	b7c5                	j	80000f6a <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f8c:	00c9d513          	srli	a0,s3,0xc
    80000f90:	1ff57513          	andi	a0,a0,511
    80000f94:	050e                	slli	a0,a0,0x3
    80000f96:	9526                	add	a0,a0,s1
}
    80000f98:	70e2                	ld	ra,56(sp)
    80000f9a:	7442                	ld	s0,48(sp)
    80000f9c:	74a2                	ld	s1,40(sp)
    80000f9e:	7902                	ld	s2,32(sp)
    80000fa0:	69e2                	ld	s3,24(sp)
    80000fa2:	6a42                	ld	s4,16(sp)
    80000fa4:	6aa2                	ld	s5,8(sp)
    80000fa6:	6b02                	ld	s6,0(sp)
    80000fa8:	6121                	addi	sp,sp,64
    80000faa:	8082                	ret
        return 0;
    80000fac:	4501                	li	a0,0
    80000fae:	b7ed                	j	80000f98 <walk+0x82>

0000000080000fb0 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000fb0:	57fd                	li	a5,-1
    80000fb2:	83e9                	srli	a5,a5,0x1a
    80000fb4:	00b7f463          	bgeu	a5,a1,80000fbc <walkaddr+0xc>
    return 0;
    80000fb8:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fba:	8082                	ret
{
    80000fbc:	1141                	addi	sp,sp,-16
    80000fbe:	e406                	sd	ra,8(sp)
    80000fc0:	e022                	sd	s0,0(sp)
    80000fc2:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fc4:	4601                	li	a2,0
    80000fc6:	f51ff0ef          	jal	80000f16 <walk>
  if(pte == 0)
    80000fca:	c105                	beqz	a0,80000fea <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000fcc:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80000fce:	0117f693          	andi	a3,a5,17
    80000fd2:	4745                	li	a4,17
    return 0;
    80000fd4:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000fd6:	00e68663          	beq	a3,a4,80000fe2 <walkaddr+0x32>
}
    80000fda:	60a2                	ld	ra,8(sp)
    80000fdc:	6402                	ld	s0,0(sp)
    80000fde:	0141                	addi	sp,sp,16
    80000fe0:	8082                	ret
  pa = PTE2PA(*pte);
    80000fe2:	83a9                	srli	a5,a5,0xa
    80000fe4:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000fe8:	bfcd                	j	80000fda <walkaddr+0x2a>
    return 0;
    80000fea:	4501                	li	a0,0
    80000fec:	b7fd                	j	80000fda <walkaddr+0x2a>

0000000080000fee <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fee:	715d                	addi	sp,sp,-80
    80000ff0:	e486                	sd	ra,72(sp)
    80000ff2:	e0a2                	sd	s0,64(sp)
    80000ff4:	fc26                	sd	s1,56(sp)
    80000ff6:	f84a                	sd	s2,48(sp)
    80000ff8:	f44e                	sd	s3,40(sp)
    80000ffa:	f052                	sd	s4,32(sp)
    80000ffc:	ec56                	sd	s5,24(sp)
    80000ffe:	e85a                	sd	s6,16(sp)
    80001000:	e45e                	sd	s7,8(sp)
    80001002:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001004:	03459793          	slli	a5,a1,0x34
    80001008:	e7a9                	bnez	a5,80001052 <mappages+0x64>
    8000100a:	8aaa                	mv	s5,a0
    8000100c:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    8000100e:	03461793          	slli	a5,a2,0x34
    80001012:	e7b1                	bnez	a5,8000105e <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80001014:	ca39                	beqz	a2,8000106a <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001016:	77fd                	lui	a5,0xfffff
    80001018:	963e                	add	a2,a2,a5
    8000101a:	00b609b3          	add	s3,a2,a1
  a = va;
    8000101e:	892e                	mv	s2,a1
    80001020:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001024:	6b85                	lui	s7,0x1
    80001026:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    8000102a:	4605                	li	a2,1
    8000102c:	85ca                	mv	a1,s2
    8000102e:	8556                	mv	a0,s5
    80001030:	ee7ff0ef          	jal	80000f16 <walk>
    80001034:	c539                	beqz	a0,80001082 <mappages+0x94>
    if(*pte & PTE_V)
    80001036:	611c                	ld	a5,0(a0)
    80001038:	8b85                	andi	a5,a5,1
    8000103a:	ef95                	bnez	a5,80001076 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    8000103c:	80b1                	srli	s1,s1,0xc
    8000103e:	04aa                	slli	s1,s1,0xa
    80001040:	0164e4b3          	or	s1,s1,s6
    80001044:	0014e493          	ori	s1,s1,1
    80001048:	e104                	sd	s1,0(a0)
    if(a == last)
    8000104a:	05390863          	beq	s2,s3,8000109a <mappages+0xac>
    a += PGSIZE;
    8000104e:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001050:	bfd9                	j	80001026 <mappages+0x38>
    panic("mappages: va not aligned");
    80001052:	00007517          	auipc	a0,0x7
    80001056:	05e50513          	addi	a0,a0,94 # 800080b0 <etext+0xb0>
    8000105a:	f86ff0ef          	jal	800007e0 <panic>
    panic("mappages: size not aligned");
    8000105e:	00007517          	auipc	a0,0x7
    80001062:	07250513          	addi	a0,a0,114 # 800080d0 <etext+0xd0>
    80001066:	f7aff0ef          	jal	800007e0 <panic>
    panic("mappages: size");
    8000106a:	00007517          	auipc	a0,0x7
    8000106e:	08650513          	addi	a0,a0,134 # 800080f0 <etext+0xf0>
    80001072:	f6eff0ef          	jal	800007e0 <panic>
      panic("mappages: remap");
    80001076:	00007517          	auipc	a0,0x7
    8000107a:	08a50513          	addi	a0,a0,138 # 80008100 <etext+0x100>
    8000107e:	f62ff0ef          	jal	800007e0 <panic>
      return -1;
    80001082:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001084:	60a6                	ld	ra,72(sp)
    80001086:	6406                	ld	s0,64(sp)
    80001088:	74e2                	ld	s1,56(sp)
    8000108a:	7942                	ld	s2,48(sp)
    8000108c:	79a2                	ld	s3,40(sp)
    8000108e:	7a02                	ld	s4,32(sp)
    80001090:	6ae2                	ld	s5,24(sp)
    80001092:	6b42                	ld	s6,16(sp)
    80001094:	6ba2                	ld	s7,8(sp)
    80001096:	6161                	addi	sp,sp,80
    80001098:	8082                	ret
  return 0;
    8000109a:	4501                	li	a0,0
    8000109c:	b7e5                	j	80001084 <mappages+0x96>

000000008000109e <kvmmap>:
{
    8000109e:	1141                	addi	sp,sp,-16
    800010a0:	e406                	sd	ra,8(sp)
    800010a2:	e022                	sd	s0,0(sp)
    800010a4:	0800                	addi	s0,sp,16
    800010a6:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800010a8:	86b2                	mv	a3,a2
    800010aa:	863e                	mv	a2,a5
    800010ac:	f43ff0ef          	jal	80000fee <mappages>
    800010b0:	e509                	bnez	a0,800010ba <kvmmap+0x1c>
}
    800010b2:	60a2                	ld	ra,8(sp)
    800010b4:	6402                	ld	s0,0(sp)
    800010b6:	0141                	addi	sp,sp,16
    800010b8:	8082                	ret
    panic("kvmmap");
    800010ba:	00007517          	auipc	a0,0x7
    800010be:	05650513          	addi	a0,a0,86 # 80008110 <etext+0x110>
    800010c2:	f1eff0ef          	jal	800007e0 <panic>

00000000800010c6 <kvmmake>:
{
    800010c6:	1101                	addi	sp,sp,-32
    800010c8:	ec06                	sd	ra,24(sp)
    800010ca:	e822                	sd	s0,16(sp)
    800010cc:	e426                	sd	s1,8(sp)
    800010ce:	e04a                	sd	s2,0(sp)
    800010d0:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800010d2:	a2dff0ef          	jal	80000afe <kalloc>
    800010d6:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010d8:	6605                	lui	a2,0x1
    800010da:	4581                	li	a1,0
    800010dc:	bc7ff0ef          	jal	80000ca2 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010e0:	4719                	li	a4,6
    800010e2:	6685                	lui	a3,0x1
    800010e4:	10000637          	lui	a2,0x10000
    800010e8:	100005b7          	lui	a1,0x10000
    800010ec:	8526                	mv	a0,s1
    800010ee:	fb1ff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010f2:	4719                	li	a4,6
    800010f4:	6685                	lui	a3,0x1
    800010f6:	10001637          	lui	a2,0x10001
    800010fa:	100015b7          	lui	a1,0x10001
    800010fe:	8526                	mv	a0,s1
    80001100:	f9fff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001104:	4719                	li	a4,6
    80001106:	040006b7          	lui	a3,0x4000
    8000110a:	0c000637          	lui	a2,0xc000
    8000110e:	0c0005b7          	lui	a1,0xc000
    80001112:	8526                	mv	a0,s1
    80001114:	f8bff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001118:	00007917          	auipc	s2,0x7
    8000111c:	ee890913          	addi	s2,s2,-280 # 80008000 <etext>
    80001120:	4729                	li	a4,10
    80001122:	80007697          	auipc	a3,0x80007
    80001126:	ede68693          	addi	a3,a3,-290 # 8000 <_entry-0x7fff8000>
    8000112a:	4605                	li	a2,1
    8000112c:	067e                	slli	a2,a2,0x1f
    8000112e:	85b2                	mv	a1,a2
    80001130:	8526                	mv	a0,s1
    80001132:	f6dff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001136:	46c5                	li	a3,17
    80001138:	06ee                	slli	a3,a3,0x1b
    8000113a:	4719                	li	a4,6
    8000113c:	412686b3          	sub	a3,a3,s2
    80001140:	864a                	mv	a2,s2
    80001142:	85ca                	mv	a1,s2
    80001144:	8526                	mv	a0,s1
    80001146:	f59ff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000114a:	4729                	li	a4,10
    8000114c:	6685                	lui	a3,0x1
    8000114e:	00006617          	auipc	a2,0x6
    80001152:	eb260613          	addi	a2,a2,-334 # 80007000 <_trampoline>
    80001156:	040005b7          	lui	a1,0x4000
    8000115a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000115c:	05b2                	slli	a1,a1,0xc
    8000115e:	8526                	mv	a0,s1
    80001160:	f3fff0ef          	jal	8000109e <kvmmap>
  proc_mapstacks(kpgtbl);
    80001164:	8526                	mv	a0,s1
    80001166:	51c010ef          	jal	80002682 <proc_mapstacks>
}
    8000116a:	8526                	mv	a0,s1
    8000116c:	60e2                	ld	ra,24(sp)
    8000116e:	6442                	ld	s0,16(sp)
    80001170:	64a2                	ld	s1,8(sp)
    80001172:	6902                	ld	s2,0(sp)
    80001174:	6105                	addi	sp,sp,32
    80001176:	8082                	ret

0000000080001178 <kvminit>:
{
    80001178:	1141                	addi	sp,sp,-16
    8000117a:	e406                	sd	ra,8(sp)
    8000117c:	e022                	sd	s0,0(sp)
    8000117e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001180:	f47ff0ef          	jal	800010c6 <kvmmake>
    80001184:	0000b797          	auipc	a5,0xb
    80001188:	aaa7b223          	sd	a0,-1372(a5) # 8000bc28 <kernel_pagetable>
}
    8000118c:	60a2                	ld	ra,8(sp)
    8000118e:	6402                	ld	s0,0(sp)
    80001190:	0141                	addi	sp,sp,16
    80001192:	8082                	ret

0000000080001194 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001194:	1101                	addi	sp,sp,-32
    80001196:	ec06                	sd	ra,24(sp)
    80001198:	e822                	sd	s0,16(sp)
    8000119a:	e426                	sd	s1,8(sp)
    8000119c:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000119e:	961ff0ef          	jal	80000afe <kalloc>
    800011a2:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800011a4:	c509                	beqz	a0,800011ae <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800011a6:	6605                	lui	a2,0x1
    800011a8:	4581                	li	a1,0
    800011aa:	af9ff0ef          	jal	80000ca2 <memset>
  return pagetable;
}
    800011ae:	8526                	mv	a0,s1
    800011b0:	60e2                	ld	ra,24(sp)
    800011b2:	6442                	ld	s0,16(sp)
    800011b4:	64a2                	ld	s1,8(sp)
    800011b6:	6105                	addi	sp,sp,32
    800011b8:	8082                	ret

00000000800011ba <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800011ba:	7179                	addi	sp,sp,-48
    800011bc:	f406                	sd	ra,40(sp)
    800011be:	f022                	sd	s0,32(sp)
    800011c0:	ec26                	sd	s1,24(sp)
    800011c2:	e84a                	sd	s2,16(sp)
    800011c4:	e44e                	sd	s3,8(sp)
    800011c6:	e052                	sd	s4,0(sp)
    800011c8:	1800                	addi	s0,sp,48
    800011ca:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800011cc:	84aa                	mv	s1,a0
    800011ce:	6905                	lui	s2,0x1
    800011d0:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800011d2:	4985                	li	s3,1
    800011d4:	a819                	j	800011ea <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800011d6:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800011d8:	00c79513          	slli	a0,a5,0xc
    800011dc:	fdfff0ef          	jal	800011ba <freewalk>
      pagetable[i] = 0;
    800011e0:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800011e4:	04a1                	addi	s1,s1,8
    800011e6:	01248f63          	beq	s1,s2,80001204 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    800011ea:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800011ec:	00f7f713          	andi	a4,a5,15
    800011f0:	ff3703e3          	beq	a4,s3,800011d6 <freewalk+0x1c>
    } else if(pte & PTE_V){
    800011f4:	8b85                	andi	a5,a5,1
    800011f6:	d7fd                	beqz	a5,800011e4 <freewalk+0x2a>
      panic("freewalk: leaf");
    800011f8:	00007517          	auipc	a0,0x7
    800011fc:	f2050513          	addi	a0,a0,-224 # 80008118 <etext+0x118>
    80001200:	de0ff0ef          	jal	800007e0 <panic>
    }
  }
  kfree((void*)pagetable);
    80001204:	8552                	mv	a0,s4
    80001206:	817ff0ef          	jal	80000a1c <kfree>
}
    8000120a:	70a2                	ld	ra,40(sp)
    8000120c:	7402                	ld	s0,32(sp)
    8000120e:	64e2                	ld	s1,24(sp)
    80001210:	6942                	ld	s2,16(sp)
    80001212:	69a2                	ld	s3,8(sp)
    80001214:	6a02                	ld	s4,0(sp)
    80001216:	6145                	addi	sp,sp,48
    80001218:	8082                	ret

000000008000121a <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000121a:	1141                	addi	sp,sp,-16
    8000121c:	e406                	sd	ra,8(sp)
    8000121e:	e022                	sd	s0,0(sp)
    80001220:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001222:	4601                	li	a2,0
    80001224:	cf3ff0ef          	jal	80000f16 <walk>
  if(pte == 0)
    80001228:	c901                	beqz	a0,80001238 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000122a:	611c                	ld	a5,0(a0)
    8000122c:	9bbd                	andi	a5,a5,-17
    8000122e:	e11c                	sd	a5,0(a0)
}
    80001230:	60a2                	ld	ra,8(sp)
    80001232:	6402                	ld	s0,0(sp)
    80001234:	0141                	addi	sp,sp,16
    80001236:	8082                	ret
    panic("uvmclear");
    80001238:	00007517          	auipc	a0,0x7
    8000123c:	ef050513          	addi	a0,a0,-272 # 80008128 <etext+0x128>
    80001240:	da0ff0ef          	jal	800007e0 <panic>

0000000080001244 <ismapped>:
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
  if (va >= MAXVA) {
    80001244:	57fd                	li	a5,-1
    80001246:	83e9                	srli	a5,a5,0x1a
    80001248:	00b7f463          	bgeu	a5,a1,80001250 <ismapped+0xc>
    return 0;
    8000124c:	4501                	li	a0,0
  // Consider a page "mapped" for user only if it's valid and user-accessible.
  if ((*pte & PTE_V) && (*pte & PTE_U)){
    return 1;
  }
  return 0;
}
    8000124e:	8082                	ret
{
    80001250:	1141                	addi	sp,sp,-16
    80001252:	e406                	sd	ra,8(sp)
    80001254:	e022                	sd	s0,0(sp)
    80001256:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001258:	4601                	li	a2,0
    8000125a:	cbdff0ef          	jal	80000f16 <walk>
  if (pte == 0) {
    8000125e:	c911                	beqz	a0,80001272 <ismapped+0x2e>
  if ((*pte & PTE_V) && (*pte & PTE_U)){
    80001260:	6108                	ld	a0,0(a0)
    80001262:	8945                	andi	a0,a0,17
    80001264:	153d                	addi	a0,a0,-17
    80001266:	00153513          	seqz	a0,a0
}
    8000126a:	60a2                	ld	ra,8(sp)
    8000126c:	6402                	ld	s0,0(sp)
    8000126e:	0141                	addi	sp,sp,16
    80001270:	8082                	ret
    return 0;
    80001272:	4501                	li	a0,0
    80001274:	bfdd                	j	8000126a <ismapped+0x26>

0000000080001276 <addpage_metadata>:

// Add page metadata for FIFO tracking. If metadata is full, reuse
// an old non-resident (unmapped) or swapped entry to avoid killing the process.
int
addpage_metadata(struct proc *p, uint64 va, int swapped, int dirty)
{
    80001276:	711d                	addi	sp,sp,-96
    80001278:	ec86                	sd	ra,88(sp)
    8000127a:	e8a2                	sd	s0,80(sp)
    8000127c:	f852                	sd	s4,48(sp)
    8000127e:	ec5e                	sd	s7,24(sp)
    80001280:	e862                	sd	s8,16(sp)
    80001282:	e466                	sd	s9,8(sp)
    80001284:	1080                	addi	s0,sp,96
    80001286:	8a2a                	mv	s4,a0
    80001288:	8bae                	mv	s7,a1
    8000128a:	8cb2                	mv	s9,a2
    8000128c:	8c36                	mv	s8,a3
  // Fast path: still have room
  if(p->num_pages < MAX_PAGES) {
    8000128e:	6785                	lui	a5,0x1
    80001290:	97aa                	add	a5,a5,a0
    80001292:	2187a783          	lw	a5,536(a5) # 1218 <_entry-0x7fffede8>
    80001296:	07f00713          	li	a4,127
    8000129a:	02f75063          	bge	a4,a5,800012ba <addpage_metadata+0x44>
    8000129e:	e4a6                	sd	s1,72(sp)
    800012a0:	e0ca                	sd	s2,64(sp)
    800012a2:	fc4e                	sd	s3,56(sp)
    800012a4:	f456                	sd	s5,40(sp)
    800012a6:	f05a                	sd	s6,32(sp)
    800012a8:	e06a                	sd	s10,0(sp)
  // Slow path: metadata full. Find a slot we can safely reuse.
  // Prefer an entry that is currently NOT mapped (i.e., evicted) or is swapped.
  int reuse_index = -1;
  uint64 oldest_seq = (uint64)-1;

  for(int i = 0; i < p->num_pages; i++) {
    800012aa:	21850493          	addi	s1,a0,536
    800012ae:	4901                	li	s2,0
  uint64 oldest_seq = (uint64)-1;
    800012b0:	5afd                	li	s5,-1
  int reuse_index = -1;
    800012b2:	59fd                	li	s3,-1
  for(int i = 0; i < p->num_pages; i++) {
    800012b4:	6b05                	lui	s6,0x1
    800012b6:	9b2a                	add	s6,s6,a0
    800012b8:	a0a5                	j	80001320 <addpage_metadata+0xaa>
    p->pages[p->num_pages].va = va;
    800012ba:	00579713          	slli	a4,a5,0x5
    800012be:	972a                	add	a4,a4,a0
    800012c0:	20b73c23          	sd	a1,536(a4)
    p->pages[p->num_pages].seq = p->next_seq++;
    800012c4:	6605                	lui	a2,0x1
    800012c6:	962a                	add	a2,a2,a0
    800012c8:	22063683          	ld	a3,544(a2) # 1220 <_entry-0x7fffede0>
    800012cc:	00168593          	addi	a1,a3,1 # 1001 <_entry-0x7fffefff>
    800012d0:	22b63023          	sd	a1,544(a2)
    800012d4:	22d73023          	sd	a3,544(a4)
    p->pages[p->num_pages].swapped = swapped;
    800012d8:	23972423          	sw	s9,552(a4)
    p->pages[p->num_pages].dirty = dirty;
    800012dc:	23872623          	sw	s8,556(a4)
    p->pages[p->num_pages].swap_slot = -1;
    800012e0:	55fd                	li	a1,-1
    800012e2:	22b72823          	sw	a1,560(a4)
    p->num_pages++;
    800012e6:	2785                	addiw	a5,a5,1
    800012e8:	20f62c23          	sw	a5,536(a2)
    printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va, p->pages[p->num_pages-1].seq);
    800012ec:	865e                	mv	a2,s7
    800012ee:	590c                	lw	a1,48(a0)
    800012f0:	00007517          	auipc	a0,0x7
    800012f4:	e4850513          	addi	a0,a0,-440 # 80008138 <etext+0x138>
    800012f8:	a02ff0ef          	jal	800004fa <printf>
    return 0;
    800012fc:	a059                	j	80001382 <addpage_metadata+0x10c>
    int can_reuse = 0;
    // Check if page is swapped or not mapped in the page table
    if(p->pages[i].swapped) {
      can_reuse = 1;
    } else {
      pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
    800012fe:	4601                	li	a2,0
    80001300:	608c                	ld	a1,0(s1)
    80001302:	050a3503          	ld	a0,80(s4)
    80001306:	c11ff0ef          	jal	80000f16 <walk>
      if(pte == 0 || ((*pte & PTE_V) == 0)) {
    8000130a:	cd11                	beqz	a0,80001326 <addpage_metadata+0xb0>
    8000130c:	611c                	ld	a5,0(a0)
    8000130e:	8b85                	andi	a5,a5,1
    80001310:	cb99                	beqz	a5,80001326 <addpage_metadata+0xb0>
  for(int i = 0; i < p->num_pages; i++) {
    80001312:	2905                	addiw	s2,s2,1 # 1001 <_entry-0x7fffefff>
    80001314:	218b2783          	lw	a5,536(s6) # 1218 <_entry-0x7fffede8>
    80001318:	02048493          	addi	s1,s1,32
    8000131c:	00f95c63          	bge	s2,a5,80001334 <addpage_metadata+0xbe>
    if(p->pages[i].swapped) {
    80001320:	8d26                	mv	s10,s1
    80001322:	489c                	lw	a5,16(s1)
    80001324:	dfe9                	beqz	a5,800012fe <addpage_metadata+0x88>
        can_reuse = 1;
      }
    }
    if(can_reuse && p->pages[i].seq < oldest_seq) {
    80001326:	008d3783          	ld	a5,8(s10)
    8000132a:	ff57f4e3          	bgeu	a5,s5,80001312 <addpage_metadata+0x9c>
      oldest_seq = p->pages[i].seq;
    8000132e:	8abe                	mv	s5,a5
      reuse_index = i;
    80001330:	89ca                	mv	s3,s2
    80001332:	b7c5                	j	80001312 <addpage_metadata+0x9c>
    }
  }

  if(reuse_index == -1) {
    80001334:	577d                	li	a4,-1
    80001336:	04e98f63          	beq	s3,a4,80001394 <addpage_metadata+0x11e>
      }
    }
  }

  // Overwrite the chosen slot with the new page's metadata.
  p->pages[reuse_index].va = va;
    8000133a:	0996                	slli	s3,s3,0x5
    8000133c:	99d2                	add	s3,s3,s4
    8000133e:	2179bc23          	sd	s7,536(s3) # 1218 <_entry-0x7fffede8>
  p->pages[reuse_index].seq = p->next_seq++;
    80001342:	6785                	lui	a5,0x1
    80001344:	97d2                	add	a5,a5,s4
    80001346:	2207b683          	ld	a3,544(a5) # 1220 <_entry-0x7fffede0>
    8000134a:	00168713          	addi	a4,a3,1
    8000134e:	22e7b023          	sd	a4,544(a5)
    80001352:	22d9b023          	sd	a3,544(s3)
  p->pages[reuse_index].swapped = swapped;
    80001356:	2399a423          	sw	s9,552(s3)
  p->pages[reuse_index].dirty = dirty;
    8000135a:	2389a623          	sw	s8,556(s3)
  p->pages[reuse_index].swap_slot = -1;
    8000135e:	57fd                	li	a5,-1
    80001360:	22f9a823          	sw	a5,560(s3)

  printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va, p->pages[reuse_index].seq);
    80001364:	865e                	mv	a2,s7
    80001366:	030a2583          	lw	a1,48(s4)
    8000136a:	00007517          	auipc	a0,0x7
    8000136e:	dce50513          	addi	a0,a0,-562 # 80008138 <etext+0x138>
    80001372:	988ff0ef          	jal	800004fa <printf>
    80001376:	64a6                	ld	s1,72(sp)
    80001378:	6906                	ld	s2,64(sp)
    8000137a:	79e2                	ld	s3,56(sp)
    8000137c:	7aa2                	ld	s5,40(sp)
    8000137e:	7b02                	ld	s6,32(sp)
    80001380:	6d02                	ld	s10,0(sp)
  return 0;
}
    80001382:	4501                	li	a0,0
    80001384:	60e6                	ld	ra,88(sp)
    80001386:	6446                	ld	s0,80(sp)
    80001388:	7a42                	ld	s4,48(sp)
    8000138a:	6be2                	ld	s7,24(sp)
    8000138c:	6c42                	ld	s8,16(sp)
    8000138e:	6ca2                	ld	s9,8(sp)
    80001390:	6125                	addi	sp,sp,96
    80001392:	8082                	ret
    for(int i = 0; i < p->num_pages; i++) {
    80001394:	faf053e3          	blez	a5,8000133a <addpage_metadata+0xc4>
    80001398:	220a0693          	addi	a3,s4,544
    8000139c:	4701                	li	a4,0
    oldest_seq = (uint64)-1;
    8000139e:	55fd                	li	a1,-1
    800013a0:	a031                	j	800013ac <addpage_metadata+0x136>
    for(int i = 0; i < p->num_pages; i++) {
    800013a2:	2705                	addiw	a4,a4,1
    800013a4:	02068693          	addi	a3,a3,32
    800013a8:	f8e789e3          	beq	a5,a4,8000133a <addpage_metadata+0xc4>
      if(p->pages[i].seq < oldest_seq) {
    800013ac:	6290                	ld	a2,0(a3)
    800013ae:	feb67ae3          	bgeu	a2,a1,800013a2 <addpage_metadata+0x12c>
        oldest_seq = p->pages[i].seq;
    800013b2:	85b2                	mv	a1,a2
        reuse_index = i;
    800013b4:	89ba                	mv	s3,a4
    800013b6:	b7f5                	j	800013a2 <addpage_metadata+0x12c>

00000000800013b8 <removepage_metadata>:

// Remove page metadata
void
removepage_metadata(struct proc *p, uint64 va)
{
    800013b8:	1141                	addi	sp,sp,-16
    800013ba:	e422                	sd	s0,8(sp)
    800013bc:	0800                	addi	s0,sp,16
  // Find the page in the array
  for(int i = 0; i < p->num_pages; i++) {
    800013be:	6785                	lui	a5,0x1
    800013c0:	97aa                	add	a5,a5,a0
    800013c2:	2187a683          	lw	a3,536(a5) # 1218 <_entry-0x7fffede8>
    800013c6:	06d05863          	blez	a3,80001436 <removepage_metadata+0x7e>
    800013ca:	21850793          	addi	a5,a0,536
    800013ce:	4701                	li	a4,0
    if(p->pages[i].va == va) {
    800013d0:	6390                	ld	a2,0(a5)
    800013d2:	00b60863          	beq	a2,a1,800013e2 <removepage_metadata+0x2a>
  for(int i = 0; i < p->num_pages; i++) {
    800013d6:	2705                	addiw	a4,a4,1
    800013d8:	02078793          	addi	a5,a5,32
    800013dc:	fed71ae3          	bne	a4,a3,800013d0 <removepage_metadata+0x18>
    800013e0:	a899                	j	80001436 <removepage_metadata+0x7e>
      // Found it - remove by shifting remaining entries
      for(int j = i; j < p->num_pages - 1; j++) {
    800013e2:	fff6889b          	addiw	a7,a3,-1
    800013e6:	0008879b          	sext.w	a5,a7
    800013ea:	04f75263          	bge	a4,a5,8000142e <removepage_metadata+0x76>
    800013ee:	00571793          	slli	a5,a4,0x5
    800013f2:	97aa                	add	a5,a5,a0
    800013f4:	36f9                	addiw	a3,a3,-2
    800013f6:	9e99                	subw	a3,a3,a4
    800013f8:	1682                	slli	a3,a3,0x20
    800013fa:	9281                	srli	a3,a3,0x20
    800013fc:	9736                	add	a4,a4,a3
    800013fe:	0716                	slli	a4,a4,0x5
    80001400:	02050693          	addi	a3,a0,32
    80001404:	9736                	add	a4,a4,a3
        p->pages[j] = p->pages[j + 1];
    80001406:	2387b803          	ld	a6,568(a5)
    8000140a:	2407b583          	ld	a1,576(a5)
    8000140e:	2487b603          	ld	a2,584(a5)
    80001412:	2507b683          	ld	a3,592(a5)
    80001416:	2107bc23          	sd	a6,536(a5)
    8000141a:	22b7b023          	sd	a1,544(a5)
    8000141e:	22c7b423          	sd	a2,552(a5)
    80001422:	22d7b823          	sd	a3,560(a5)
      for(int j = i; j < p->num_pages - 1; j++) {
    80001426:	02078793          	addi	a5,a5,32
    8000142a:	fce79ee3          	bne	a5,a4,80001406 <removepage_metadata+0x4e>
      }
      p->num_pages--;
    8000142e:	6785                	lui	a5,0x1
    80001430:	953e                	add	a0,a0,a5
    80001432:	21152c23          	sw	a7,536(a0)
      return;
    }
  }
}
    80001436:	6422                	ld	s0,8(sp)
    80001438:	0141                	addi	sp,sp,16
    8000143a:	8082                	ret

000000008000143c <uvmunmap>:
{
    8000143c:	715d                	addi	sp,sp,-80
    8000143e:	e486                	sd	ra,72(sp)
    80001440:	e0a2                	sd	s0,64(sp)
    80001442:	f84a                	sd	s2,48(sp)
    80001444:	f44e                	sd	s3,40(sp)
    80001446:	f052                	sd	s4,32(sp)
    80001448:	e85a                	sd	s6,16(sp)
    8000144a:	0880                	addi	s0,sp,80
    8000144c:	8a2a                	mv	s4,a0
    8000144e:	892e                	mv	s2,a1
    80001450:	89b2                	mv	s3,a2
    80001452:	8b36                	mv	s6,a3
  struct proc *p = myproc();
    80001454:	3b8010ef          	jal	8000280c <myproc>
  if((va % PGSIZE) != 0)
    80001458:	03491793          	slli	a5,s2,0x34
    8000145c:	eb99                	bnez	a5,80001472 <uvmunmap+0x36>
    8000145e:	ec56                	sd	s5,24(sp)
    80001460:	e45e                	sd	s7,8(sp)
    80001462:	8aaa                	mv	s5,a0
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001464:	09b2                	slli	s3,s3,0xc
    80001466:	99ca                	add	s3,s3,s2
    80001468:	6b85                	lui	s7,0x1
    8000146a:	05397d63          	bgeu	s2,s3,800014c4 <uvmunmap+0x88>
    8000146e:	fc26                	sd	s1,56(sp)
    80001470:	a01d                	j	80001496 <uvmunmap+0x5a>
    80001472:	fc26                	sd	s1,56(sp)
    80001474:	ec56                	sd	s5,24(sp)
    80001476:	e45e                	sd	s7,8(sp)
    panic("uvmunmap: not aligned");
    80001478:	00007517          	auipc	a0,0x7
    8000147c:	ce850513          	addi	a0,a0,-792 # 80008160 <etext+0x160>
    80001480:	b60ff0ef          	jal	800007e0 <panic>
      uint64 pa = PTE2PA(*pte);
    80001484:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    80001486:	00c79513          	slli	a0,a5,0xc
    8000148a:	d92ff0ef          	jal	80000a1c <kfree>
    8000148e:	a00d                	j	800014b0 <uvmunmap+0x74>
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001490:	995e                	add	s2,s2,s7
    80001492:	03397863          	bgeu	s2,s3,800014c2 <uvmunmap+0x86>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001496:	4601                	li	a2,0
    80001498:	85ca                	mv	a1,s2
    8000149a:	8552                	mv	a0,s4
    8000149c:	a7bff0ef          	jal	80000f16 <walk>
    800014a0:	84aa                	mv	s1,a0
    800014a2:	d57d                	beqz	a0,80001490 <uvmunmap+0x54>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    800014a4:	611c                	ld	a5,0(a0)
    800014a6:	0017f713          	andi	a4,a5,1
    800014aa:	d37d                	beqz	a4,80001490 <uvmunmap+0x54>
    if(do_free){
    800014ac:	fc0b1ce3          	bnez	s6,80001484 <uvmunmap+0x48>
    *pte = 0;
    800014b0:	0004b023          	sd	zero,0(s1)
    if(p) {
    800014b4:	fc0a8ee3          	beqz	s5,80001490 <uvmunmap+0x54>
      removepage_metadata(p, a);
    800014b8:	85ca                	mv	a1,s2
    800014ba:	8556                	mv	a0,s5
    800014bc:	efdff0ef          	jal	800013b8 <removepage_metadata>
    800014c0:	bfc1                	j	80001490 <uvmunmap+0x54>
    800014c2:	74e2                	ld	s1,56(sp)
    800014c4:	6ae2                	ld	s5,24(sp)
    800014c6:	6ba2                	ld	s7,8(sp)
}
    800014c8:	60a6                	ld	ra,72(sp)
    800014ca:	6406                	ld	s0,64(sp)
    800014cc:	7942                	ld	s2,48(sp)
    800014ce:	79a2                	ld	s3,40(sp)
    800014d0:	7a02                	ld	s4,32(sp)
    800014d2:	6b42                	ld	s6,16(sp)
    800014d4:	6161                	addi	sp,sp,80
    800014d6:	8082                	ret

00000000800014d8 <uvmdealloc>:
{
    800014d8:	1101                	addi	sp,sp,-32
    800014da:	ec06                	sd	ra,24(sp)
    800014dc:	e822                	sd	s0,16(sp)
    800014de:	e426                	sd	s1,8(sp)
    800014e0:	1000                	addi	s0,sp,32
    return oldsz;
    800014e2:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800014e4:	00b67d63          	bgeu	a2,a1,800014fe <uvmdealloc+0x26>
    800014e8:	84b2                	mv	s1,a2
  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800014ea:	6785                	lui	a5,0x1
    800014ec:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800014ee:	00f60733          	add	a4,a2,a5
    800014f2:	76fd                	lui	a3,0xfffff
    800014f4:	8f75                	and	a4,a4,a3
    800014f6:	97ae                	add	a5,a5,a1
    800014f8:	8ff5                	and	a5,a5,a3
    800014fa:	00f76863          	bltu	a4,a5,8000150a <uvmdealloc+0x32>
}
    800014fe:	8526                	mv	a0,s1
    80001500:	60e2                	ld	ra,24(sp)
    80001502:	6442                	ld	s0,16(sp)
    80001504:	64a2                	ld	s1,8(sp)
    80001506:	6105                	addi	sp,sp,32
    80001508:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000150a:	8f99                	sub	a5,a5,a4
    8000150c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000150e:	4685                	li	a3,1
    80001510:	0007861b          	sext.w	a2,a5
    80001514:	85ba                	mv	a1,a4
    80001516:	f27ff0ef          	jal	8000143c <uvmunmap>
    8000151a:	b7d5                	j	800014fe <uvmdealloc+0x26>

000000008000151c <uvmalloc>:
{
    8000151c:	7159                	addi	sp,sp,-112
    8000151e:	f486                	sd	ra,104(sp)
    80001520:	f0a2                	sd	s0,96(sp)
    80001522:	fc56                	sd	s5,56(sp)
    80001524:	f85a                	sd	s6,48(sp)
    80001526:	f45e                	sd	s7,40(sp)
    80001528:	f062                	sd	s8,32(sp)
    8000152a:	1880                	addi	s0,sp,112
    8000152c:	8aaa                	mv	s5,a0
    8000152e:	8c2e                	mv	s8,a1
    80001530:	8bb2                	mv	s7,a2
    80001532:	8b36                	mv	s6,a3
  struct proc *p = myproc();
    80001534:	2d8010ef          	jal	8000280c <myproc>
  if(newsz < oldsz)
    80001538:	158be663          	bltu	s7,s8,80001684 <uvmalloc+0x168>
    8000153c:	e0d2                	sd	s4,64(sp)
    8000153e:	8a2a                	mv	s4,a0
  oldsz = PGROUNDUP(oldsz);
    80001540:	6785                	lui	a5,0x1
    80001542:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001544:	9c3e                	add	s8,s8,a5
    80001546:	77fd                	lui	a5,0xfffff
    80001548:	00fc7c33          	and	s8,s8,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000154c:	157c7563          	bgeu	s8,s7,80001696 <uvmalloc+0x17a>
    80001550:	eca6                	sd	s1,88(sp)
    80001552:	e8ca                	sd	s2,80(sp)
    80001554:	e4ce                	sd	s3,72(sp)
    80001556:	ec66                	sd	s9,24(sp)
    80001558:	e86a                	sd	s10,16(sp)
    8000155a:	e46e                	sd	s11,8(sp)
    8000155c:	8962                	mv	s2,s8
    if(p && p->num_pages >= MAX_PAGES) {
    8000155e:	6985                	lui	s3,0x1
    80001560:	01350db3          	add	s11,a0,s3
    80001564:	07f00d13          	li	s10,127
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001568:	012b6c93          	ori	s9,s6,18
    if(xperm & PTE_W) {
    8000156c:	004b7b13          	andi	s6,s6,4
    80001570:	a061                	j	800015f8 <uvmalloc+0xdc>
      printf("[PID %d] KILL: Memory limit exceeded in uvmalloc\n", p->pid);
    80001572:	030a2583          	lw	a1,48(s4)
    80001576:	00007517          	auipc	a0,0x7
    8000157a:	c0250513          	addi	a0,a0,-1022 # 80008178 <etext+0x178>
    8000157e:	f7dfe0ef          	jal	800004fa <printf>
      uvmdealloc(pagetable, a, oldsz);
    80001582:	8662                	mv	a2,s8
    80001584:	85ca                	mv	a1,s2
    80001586:	8556                	mv	a0,s5
    80001588:	f51ff0ef          	jal	800014d8 <uvmdealloc>
      return 0;
    8000158c:	4501                	li	a0,0
    8000158e:	64e6                	ld	s1,88(sp)
    80001590:	6946                	ld	s2,80(sp)
    80001592:	69a6                	ld	s3,72(sp)
    80001594:	6a06                	ld	s4,64(sp)
    80001596:	6ce2                	ld	s9,24(sp)
    80001598:	6d42                	ld	s10,16(sp)
    8000159a:	6da2                	ld	s11,8(sp)
    8000159c:	a0ed                	j	80001686 <uvmalloc+0x16a>
      uvmdealloc(pagetable, a, oldsz);
    8000159e:	8662                	mv	a2,s8
    800015a0:	85ca                	mv	a1,s2
    800015a2:	8556                	mv	a0,s5
    800015a4:	f35ff0ef          	jal	800014d8 <uvmdealloc>
      return 0;
    800015a8:	4501                	li	a0,0
    800015aa:	64e6                	ld	s1,88(sp)
    800015ac:	6946                	ld	s2,80(sp)
    800015ae:	69a6                	ld	s3,72(sp)
    800015b0:	6a06                	ld	s4,64(sp)
    800015b2:	6ce2                	ld	s9,24(sp)
    800015b4:	6d42                	ld	s10,16(sp)
    800015b6:	6da2                	ld	s11,8(sp)
    800015b8:	a0f9                	j	80001686 <uvmalloc+0x16a>
      kfree(mem);
    800015ba:	8526                	mv	a0,s1
    800015bc:	c60ff0ef          	jal	80000a1c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800015c0:	8662                	mv	a2,s8
    800015c2:	85ca                	mv	a1,s2
    800015c4:	8556                	mv	a0,s5
    800015c6:	f13ff0ef          	jal	800014d8 <uvmdealloc>
      return 0;
    800015ca:	4501                	li	a0,0
    800015cc:	64e6                	ld	s1,88(sp)
    800015ce:	6946                	ld	s2,80(sp)
    800015d0:	69a6                	ld	s3,72(sp)
    800015d2:	6a06                	ld	s4,64(sp)
    800015d4:	6ce2                	ld	s9,24(sp)
    800015d6:	6d42                	ld	s10,16(sp)
    800015d8:	6da2                	ld	s11,8(sp)
    800015da:	a075                	j	80001686 <uvmalloc+0x16a>
      pte_t *pte = walk(pagetable, a, 0);
    800015dc:	4601                	li	a2,0
    800015de:	85ca                	mv	a1,s2
    800015e0:	8556                	mv	a0,s5
    800015e2:	935ff0ef          	jal	80000f16 <walk>
      if(pte) *pte |= PTE_D;
    800015e6:	c129                	beqz	a0,80001628 <uvmalloc+0x10c>
    800015e8:	611c                	ld	a5,0(a0)
    800015ea:	0807e793          	ori	a5,a5,128
    800015ee:	e11c                	sd	a5,0(a0)
    800015f0:	a825                	j	80001628 <uvmalloc+0x10c>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800015f2:	994e                	add	s2,s2,s3
    800015f4:	07797f63          	bgeu	s2,s7,80001672 <uvmalloc+0x156>
    if(p && p->num_pages >= MAX_PAGES) {
    800015f8:	000a0663          	beqz	s4,80001604 <uvmalloc+0xe8>
    800015fc:	218da783          	lw	a5,536(s11)
    80001600:	f6fd49e3          	blt	s10,a5,80001572 <uvmalloc+0x56>
    mem = kalloc();
    80001604:	cfaff0ef          	jal	80000afe <kalloc>
    80001608:	84aa                	mv	s1,a0
    if(mem == 0){
    8000160a:	d951                	beqz	a0,8000159e <uvmalloc+0x82>
    memset(mem, 0, PGSIZE);
    8000160c:	864e                	mv	a2,s3
    8000160e:	4581                	li	a1,0
    80001610:	e92ff0ef          	jal	80000ca2 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001614:	8766                	mv	a4,s9
    80001616:	86a6                	mv	a3,s1
    80001618:	864e                	mv	a2,s3
    8000161a:	85ca                	mv	a1,s2
    8000161c:	8556                	mv	a0,s5
    8000161e:	9d1ff0ef          	jal	80000fee <mappages>
    80001622:	fd41                	bnez	a0,800015ba <uvmalloc+0x9e>
    if(xperm & PTE_W) {
    80001624:	fa0b1ce3          	bnez	s6,800015dc <uvmalloc+0xc0>
    if(p) {
    80001628:	fc0a05e3          	beqz	s4,800015f2 <uvmalloc+0xd6>
      if(addpage_metadata(p, a, 0, 0) != 0) {
    8000162c:	4681                	li	a3,0
    8000162e:	4601                	li	a2,0
    80001630:	85ca                	mv	a1,s2
    80001632:	8552                	mv	a0,s4
    80001634:	c43ff0ef          	jal	80001276 <addpage_metadata>
    80001638:	dd4d                	beqz	a0,800015f2 <uvmalloc+0xd6>
        uvmunmap(pagetable, a, 1, 1);
    8000163a:	4685                	li	a3,1
    8000163c:	4605                	li	a2,1
    8000163e:	85ca                	mv	a1,s2
    80001640:	8556                	mv	a0,s5
    80001642:	dfbff0ef          	jal	8000143c <uvmunmap>
        uvmdealloc(pagetable, a, oldsz);
    80001646:	8662                	mv	a2,s8
    80001648:	85ca                	mv	a1,s2
    8000164a:	8556                	mv	a0,s5
    8000164c:	e8dff0ef          	jal	800014d8 <uvmdealloc>
        printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
    80001650:	030a2583          	lw	a1,48(s4)
    80001654:	00007517          	auipc	a0,0x7
    80001658:	b5c50513          	addi	a0,a0,-1188 # 800081b0 <etext+0x1b0>
    8000165c:	e9ffe0ef          	jal	800004fa <printf>
        return 0;
    80001660:	4501                	li	a0,0
    80001662:	64e6                	ld	s1,88(sp)
    80001664:	6946                	ld	s2,80(sp)
    80001666:	69a6                	ld	s3,72(sp)
    80001668:	6a06                	ld	s4,64(sp)
    8000166a:	6ce2                	ld	s9,24(sp)
    8000166c:	6d42                	ld	s10,16(sp)
    8000166e:	6da2                	ld	s11,8(sp)
    80001670:	a819                	j	80001686 <uvmalloc+0x16a>
  return newsz;
    80001672:	855e                	mv	a0,s7
    80001674:	64e6                	ld	s1,88(sp)
    80001676:	6946                	ld	s2,80(sp)
    80001678:	69a6                	ld	s3,72(sp)
    8000167a:	6a06                	ld	s4,64(sp)
    8000167c:	6ce2                	ld	s9,24(sp)
    8000167e:	6d42                	ld	s10,16(sp)
    80001680:	6da2                	ld	s11,8(sp)
    80001682:	a011                	j	80001686 <uvmalloc+0x16a>
    return oldsz;
    80001684:	8562                	mv	a0,s8
}
    80001686:	70a6                	ld	ra,104(sp)
    80001688:	7406                	ld	s0,96(sp)
    8000168a:	7ae2                	ld	s5,56(sp)
    8000168c:	7b42                	ld	s6,48(sp)
    8000168e:	7ba2                	ld	s7,40(sp)
    80001690:	7c02                	ld	s8,32(sp)
    80001692:	6165                	addi	sp,sp,112
    80001694:	8082                	ret
  return newsz;
    80001696:	855e                	mv	a0,s7
    80001698:	6a06                	ld	s4,64(sp)
    8000169a:	b7f5                	j	80001686 <uvmalloc+0x16a>

000000008000169c <uvmfree>:
{
    8000169c:	1101                	addi	sp,sp,-32
    8000169e:	ec06                	sd	ra,24(sp)
    800016a0:	e822                	sd	s0,16(sp)
    800016a2:	e426                	sd	s1,8(sp)
    800016a4:	1000                	addi	s0,sp,32
    800016a6:	84aa                	mv	s1,a0
  if(sz > 0)
    800016a8:	e989                	bnez	a1,800016ba <uvmfree+0x1e>
  freewalk(pagetable);
    800016aa:	8526                	mv	a0,s1
    800016ac:	b0fff0ef          	jal	800011ba <freewalk>
}
    800016b0:	60e2                	ld	ra,24(sp)
    800016b2:	6442                	ld	s0,16(sp)
    800016b4:	64a2                	ld	s1,8(sp)
    800016b6:	6105                	addi	sp,sp,32
    800016b8:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800016ba:	6785                	lui	a5,0x1
    800016bc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800016be:	95be                	add	a1,a1,a5
    800016c0:	4685                	li	a3,1
    800016c2:	00c5d613          	srli	a2,a1,0xc
    800016c6:	4581                	li	a1,0
    800016c8:	d75ff0ef          	jal	8000143c <uvmunmap>
    800016cc:	bff9                	j	800016aa <uvmfree+0xe>

00000000800016ce <uvmcopy>:
  for(i = 0; i < sz; i += PGSIZE){
    800016ce:	ce49                	beqz	a2,80001768 <uvmcopy+0x9a>
{
    800016d0:	715d                	addi	sp,sp,-80
    800016d2:	e486                	sd	ra,72(sp)
    800016d4:	e0a2                	sd	s0,64(sp)
    800016d6:	fc26                	sd	s1,56(sp)
    800016d8:	f84a                	sd	s2,48(sp)
    800016da:	f44e                	sd	s3,40(sp)
    800016dc:	f052                	sd	s4,32(sp)
    800016de:	ec56                	sd	s5,24(sp)
    800016e0:	e85a                	sd	s6,16(sp)
    800016e2:	e45e                	sd	s7,8(sp)
    800016e4:	0880                	addi	s0,sp,80
    800016e6:	8aaa                	mv	s5,a0
    800016e8:	8b2e                	mv	s6,a1
    800016ea:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800016ec:	4481                	li	s1,0
    800016ee:	a029                	j	800016f8 <uvmcopy+0x2a>
    800016f0:	6785                	lui	a5,0x1
    800016f2:	94be                	add	s1,s1,a5
    800016f4:	0544fe63          	bgeu	s1,s4,80001750 <uvmcopy+0x82>
    if((pte = walk(old, i, 0)) == 0)
    800016f8:	4601                	li	a2,0
    800016fa:	85a6                	mv	a1,s1
    800016fc:	8556                	mv	a0,s5
    800016fe:	819ff0ef          	jal	80000f16 <walk>
    80001702:	d57d                	beqz	a0,800016f0 <uvmcopy+0x22>
    if((*pte & PTE_V) == 0)
    80001704:	6118                	ld	a4,0(a0)
    80001706:	00177793          	andi	a5,a4,1
    8000170a:	d3fd                	beqz	a5,800016f0 <uvmcopy+0x22>
    pa = PTE2PA(*pte);
    8000170c:	00a75593          	srli	a1,a4,0xa
    80001710:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    80001714:	3ff77913          	andi	s2,a4,1023
    if((mem = kalloc()) == 0)
    80001718:	be6ff0ef          	jal	80000afe <kalloc>
    8000171c:	89aa                	mv	s3,a0
    8000171e:	c105                	beqz	a0,8000173e <uvmcopy+0x70>
    memmove(mem, (char*)pa, PGSIZE);
    80001720:	6605                	lui	a2,0x1
    80001722:	85de                	mv	a1,s7
    80001724:	ddaff0ef          	jal	80000cfe <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001728:	874a                	mv	a4,s2
    8000172a:	86ce                	mv	a3,s3
    8000172c:	6605                	lui	a2,0x1
    8000172e:	85a6                	mv	a1,s1
    80001730:	855a                	mv	a0,s6
    80001732:	8bdff0ef          	jal	80000fee <mappages>
    80001736:	dd4d                	beqz	a0,800016f0 <uvmcopy+0x22>
      kfree(mem);
    80001738:	854e                	mv	a0,s3
    8000173a:	ae2ff0ef          	jal	80000a1c <kfree>
  uvmunmap(new, 0, i / PGSIZE, 1);
    8000173e:	4685                	li	a3,1
    80001740:	00c4d613          	srli	a2,s1,0xc
    80001744:	4581                	li	a1,0
    80001746:	855a                	mv	a0,s6
    80001748:	cf5ff0ef          	jal	8000143c <uvmunmap>
  return -1;
    8000174c:	557d                	li	a0,-1
    8000174e:	a011                	j	80001752 <uvmcopy+0x84>
  return 0;
    80001750:	4501                	li	a0,0
}
    80001752:	60a6                	ld	ra,72(sp)
    80001754:	6406                	ld	s0,64(sp)
    80001756:	74e2                	ld	s1,56(sp)
    80001758:	7942                	ld	s2,48(sp)
    8000175a:	79a2                	ld	s3,40(sp)
    8000175c:	7a02                	ld	s4,32(sp)
    8000175e:	6ae2                	ld	s5,24(sp)
    80001760:	6b42                	ld	s6,16(sp)
    80001762:	6ba2                	ld	s7,8(sp)
    80001764:	6161                	addi	sp,sp,80
    80001766:	8082                	ret
  return 0;
    80001768:	4501                	li	a0,0
}
    8000176a:	8082                	ret

000000008000176c <findpage_metadata>:

// Find page metadata
struct pageinfo*
findpage_metadata(struct proc *p, uint64 va)
{
    8000176c:	1141                	addi	sp,sp,-16
    8000176e:	e422                	sd	s0,8(sp)
    80001770:	0800                	addi	s0,sp,16
  for(int i = 0; i < p->num_pages; i++) {
    80001772:	6785                	lui	a5,0x1
    80001774:	97aa                	add	a5,a5,a0
    80001776:	2187a603          	lw	a2,536(a5) # 1218 <_entry-0x7fffede8>
    8000177a:	02c05663          	blez	a2,800017a6 <findpage_metadata+0x3a>
    8000177e:	21850713          	addi	a4,a0,536
    80001782:	4781                	li	a5,0
    if(p->pages[i].va == va) {
    80001784:	6314                	ld	a3,0(a4)
    80001786:	00b68963          	beq	a3,a1,80001798 <findpage_metadata+0x2c>
  for(int i = 0; i < p->num_pages; i++) {
    8000178a:	2785                	addiw	a5,a5,1
    8000178c:	02070713          	addi	a4,a4,32
    80001790:	fec79ae3          	bne	a5,a2,80001784 <findpage_metadata+0x18>
      return &p->pages[i];
    }
  }
  return 0;
    80001794:	4501                	li	a0,0
    80001796:	a029                	j	800017a0 <findpage_metadata+0x34>
      return &p->pages[i];
    80001798:	0796                	slli	a5,a5,0x5
    8000179a:	21878793          	addi	a5,a5,536
    8000179e:	953e                	add	a0,a0,a5
}
    800017a0:	6422                	ld	s0,8(sp)
    800017a2:	0141                	addi	sp,sp,16
    800017a4:	8082                	ret
  return 0;
    800017a6:	4501                	li	a0,0
    800017a8:	bfe5                	j	800017a0 <findpage_metadata+0x34>

00000000800017aa <find_segment>:

// Find segment containing given virtual address
struct progseg*
find_segment(struct proc *p, uint64 va)
{
    800017aa:	1141                	addi	sp,sp,-16
    800017ac:	e422                	sd	s0,8(sp)
    800017ae:	0800                	addi	s0,sp,16
  for(int i = 0; i < p->num_segments; i++) {
    800017b0:	21052603          	lw	a2,528(a0)
    800017b4:	02c05f63          	blez	a2,800017f2 <find_segment+0x48>
    800017b8:	17050793          	addi	a5,a0,368
    800017bc:	4681                	li	a3,0
    800017be:	a031                	j	800017ca <find_segment+0x20>
    800017c0:	2685                	addiw	a3,a3,1 # fffffffffffff001 <end+0xffffffff7ff93cb9>
    800017c2:	02878793          	addi	a5,a5,40
    800017c6:	02c68263          	beq	a3,a2,800017ea <find_segment+0x40>
    uint64 seg_start = p->segments[i].vaddr;
    800017ca:	6398                	ld	a4,0(a5)
    uint64 seg_end = seg_start + p->segments[i].memsz;
    if(va >= seg_start && va < seg_end) {
    800017cc:	fee5eae3          	bltu	a1,a4,800017c0 <find_segment+0x16>
    uint64 seg_end = seg_start + p->segments[i].memsz;
    800017d0:	0107b803          	ld	a6,16(a5)
    800017d4:	9742                	add	a4,a4,a6
    if(va >= seg_start && va < seg_end) {
    800017d6:	fee5f5e3          	bgeu	a1,a4,800017c0 <find_segment+0x16>
      return &p->segments[i];
    800017da:	00269793          	slli	a5,a3,0x2
    800017de:	97b6                	add	a5,a5,a3
    800017e0:	078e                	slli	a5,a5,0x3
    800017e2:	17078793          	addi	a5,a5,368
    800017e6:	953e                	add	a0,a0,a5
    800017e8:	a011                	j	800017ec <find_segment+0x42>
    }
  }
  return 0;
    800017ea:	4501                	li	a0,0
}
    800017ec:	6422                	ld	s0,8(sp)
    800017ee:	0141                	addi	sp,sp,16
    800017f0:	8082                	ret
  return 0;
    800017f2:	4501                	li	a0,0
    800017f4:	bfe5                	j	800017ec <find_segment+0x42>

00000000800017f6 <find_fifo_victim>:
}

// Find the FIFO victim page (oldest currently resident/mapped page)
struct pageinfo*
find_fifo_victim(struct proc *p)
{
    800017f6:	715d                	addi	sp,sp,-80
    800017f8:	e486                	sd	ra,72(sp)
    800017fa:	e0a2                	sd	s0,64(sp)
    800017fc:	e85a                	sd	s6,16(sp)
    800017fe:	0880                	addi	s0,sp,80
  if(p->num_pages == 0) {
    80001800:	6785                	lui	a5,0x1
    80001802:	97aa                	add	a5,a5,a0
    80001804:	2187a783          	lw	a5,536(a5) # 1218 <_entry-0x7fffede8>
    80001808:	06f05663          	blez	a5,80001874 <find_fifo_victim+0x7e>
    8000180c:	fc26                	sd	s1,56(sp)
    8000180e:	f84a                	sd	s2,48(sp)
    80001810:	f44e                	sd	s3,40(sp)
    80001812:	f052                	sd	s4,32(sp)
    80001814:	ec56                	sd	s5,24(sp)
    80001816:	e45e                	sd	s7,8(sp)
    80001818:	8a2a                	mv	s4,a0
    8000181a:	21850493          	addi	s1,a0,536

  struct pageinfo *victim = 0;
  uint64 min_seq = (uint64)-1;

  // Candidate must be mapped in the page table (resident) and not swapped
  for(int i = 0; i < p->num_pages; i++) {
    8000181e:	4901                	li	s2,0
  uint64 min_seq = (uint64)-1;
    80001820:	5afd                	li	s5,-1
  struct pageinfo *victim = 0;
    80001822:	4b01                	li	s6,0
  for(int i = 0; i < p->num_pages; i++) {
    80001824:	6985                	lui	s3,0x1
    80001826:	99aa                	add	s3,s3,a0
    80001828:	a801                	j	80001838 <find_fifo_victim+0x42>
    8000182a:	2905                	addiw	s2,s2,1
    8000182c:	02048493          	addi	s1,s1,32
    80001830:	2189a783          	lw	a5,536(s3) # 1218 <_entry-0x7fffede8>
    80001834:	02f95463          	bge	s2,a5,8000185c <find_fifo_victim+0x66>
    if(p->pages[i].swapped)
    80001838:	489c                	lw	a5,16(s1)
    8000183a:	fbe5                	bnez	a5,8000182a <find_fifo_victim+0x34>
      continue;
    pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
    8000183c:	4601                	li	a2,0
    8000183e:	608c                	ld	a1,0(s1)
    80001840:	050a3503          	ld	a0,80(s4)
    80001844:	ed2ff0ef          	jal	80000f16 <walk>
    if(pte == 0 || ((*pte & PTE_V) == 0))
    80001848:	d16d                	beqz	a0,8000182a <find_fifo_victim+0x34>
    8000184a:	611c                	ld	a5,0(a0)
    8000184c:	8b85                	andi	a5,a5,1
    8000184e:	dff1                	beqz	a5,8000182a <find_fifo_victim+0x34>
      continue; // not currently mapped
    if(p->pages[i].seq < min_seq) {
    80001850:	649c                	ld	a5,8(s1)
    80001852:	fd57fce3          	bgeu	a5,s5,8000182a <find_fifo_victim+0x34>
      min_seq = p->pages[i].seq;
    80001856:	8abe                	mv	s5,a5
      victim = &p->pages[i];
    80001858:	8b26                	mv	s6,s1
    8000185a:	bfc1                	j	8000182a <find_fifo_victim+0x34>
    8000185c:	74e2                	ld	s1,56(sp)
    8000185e:	7942                	ld	s2,48(sp)
    80001860:	79a2                	ld	s3,40(sp)
    80001862:	7a02                	ld	s4,32(sp)
    80001864:	6ae2                	ld	s5,24(sp)
    80001866:	6ba2                	ld	s7,8(sp)
    }
  }

  return victim;
}
    80001868:	855a                	mv	a0,s6
    8000186a:	60a6                	ld	ra,72(sp)
    8000186c:	6406                	ld	s0,64(sp)
    8000186e:	6b42                	ld	s6,16(sp)
    80001870:	6161                	addi	sp,sp,80
    80001872:	8082                	ret
    return 0;
    80001874:	4b01                	li	s6,0
    80001876:	bfcd                	j	80001868 <find_fifo_victim+0x72>

0000000080001878 <is_page_dirty>:

// Check if a page is dirty (has been written to)
int
is_page_dirty(pagetable_t pagetable, uint64 va)
{
    80001878:	1141                	addi	sp,sp,-16
    8000187a:	e406                	sd	ra,8(sp)
    8000187c:	e022                	sd	s0,0(sp)
    8000187e:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001880:	4601                	li	a2,0
    80001882:	e94ff0ef          	jal	80000f16 <walk>
  if(pte == 0 || (*pte & PTE_V) == 0) {
    80001886:	cd09                	beqz	a0,800018a0 <is_page_dirty+0x28>
    80001888:	611c                	ld	a5,0(a0)
    8000188a:	0017f713          	andi	a4,a5,1
    return 0;
    8000188e:	4501                	li	a0,0
  if(pte == 0 || (*pte & PTE_V) == 0) {
    80001890:	c701                	beqz	a4,80001898 <is_page_dirty+0x20>
  }
  
  // Check software-maintained dirty bit (PTE_D)
  // Set by trap handler on write access
  return (*pte & PTE_D) != 0;
    80001892:	839d                	srli	a5,a5,0x7
    80001894:	0017f513          	andi	a0,a5,1
}
    80001898:	60a2                	ld	ra,8(sp)
    8000189a:	6402                	ld	s0,0(sp)
    8000189c:	0141                	addi	sp,sp,16
    8000189e:	8082                	ret
    return 0;
    800018a0:	4501                	li	a0,0
    800018a2:	bfdd                	j	80001898 <is_page_dirty+0x20>

00000000800018a4 <find_free_swap_slot>:
// Swap slot management functions

// Find a free swap slot
int
find_free_swap_slot(struct proc *p)
{
    800018a4:	1141                	addi	sp,sp,-16
    800018a6:	e422                	sd	s0,8(sp)
    800018a8:	0800                	addi	s0,sp,16
  for(int i = 0; i < MAX_SWAP_SLOTS; i++) {
    int byte = i / 8;
    int bit = i % 8;
    if((p->swap_bitmap[byte] & (1 << bit)) == 0) {
    800018aa:	6785                	lui	a5,0x1
    800018ac:	97aa                	add	a5,a5,a0
    800018ae:	2507c783          	lbu	a5,592(a5) # 1250 <_entry-0x7fffedb0>
    800018b2:	8b85                	andi	a5,a5,1
    800018b4:	c3b1                	beqz	a5,800018f8 <find_free_swap_slot+0x54>
    800018b6:	86aa                	mv	a3,a0
  for(int i = 0; i < MAX_SWAP_SLOTS; i++) {
    800018b8:	4501                	li	a0,0
    800018ba:	40000613          	li	a2,1024
    if((p->swap_bitmap[byte] & (1 << bit)) == 0) {
    800018be:	6585                	lui	a1,0x1
  for(int i = 0; i < MAX_SWAP_SLOTS; i++) {
    800018c0:	0015071b          	addiw	a4,a0,1
    800018c4:	0007051b          	sext.w	a0,a4
    800018c8:	02c50663          	beq	a0,a2,800018f4 <find_free_swap_slot+0x50>
    int byte = i / 8;
    800018cc:	41f7579b          	sraiw	a5,a4,0x1f
    800018d0:	01d7d79b          	srliw	a5,a5,0x1d
    800018d4:	9fb9                	addw	a5,a5,a4
    if((p->swap_bitmap[byte] & (1 << bit)) == 0) {
    800018d6:	4037d79b          	sraiw	a5,a5,0x3
    800018da:	97b6                	add	a5,a5,a3
    800018dc:	97ae                	add	a5,a5,a1
    800018de:	2507c783          	lbu	a5,592(a5)
    800018e2:	00757713          	andi	a4,a0,7
    800018e6:	40e7d7bb          	sraw	a5,a5,a4
    800018ea:	8b85                	andi	a5,a5,1
    800018ec:	fbf1                	bnez	a5,800018c0 <find_free_swap_slot+0x1c>
      return i;
    }
  }
  return -1;  // No free slot
}
    800018ee:	6422                	ld	s0,8(sp)
    800018f0:	0141                	addi	sp,sp,16
    800018f2:	8082                	ret
  return -1;  // No free slot
    800018f4:	557d                	li	a0,-1
    800018f6:	bfe5                	j	800018ee <find_free_swap_slot+0x4a>
      return i;
    800018f8:	4501                	li	a0,0
    800018fa:	bfd5                	j	800018ee <find_free_swap_slot+0x4a>

00000000800018fc <mark_swap_slot_used>:

// Mark swap slot as used
void
mark_swap_slot_used(struct proc *p, int slot)
{
    800018fc:	1141                	addi	sp,sp,-16
    800018fe:	e422                	sd	s0,8(sp)
    80001900:	0800                	addi	s0,sp,16
  int byte = slot / 8;
    80001902:	41f5d79b          	sraiw	a5,a1,0x1f
    80001906:	01d7d79b          	srliw	a5,a5,0x1d
    8000190a:	9fad                	addw	a5,a5,a1
    8000190c:	4037d79b          	sraiw	a5,a5,0x3
  int bit = slot % 8;
  p->swap_bitmap[byte] |= (1 << bit);
    80001910:	97aa                	add	a5,a5,a0
    80001912:	6605                	lui	a2,0x1
    80001914:	97b2                	add	a5,a5,a2
    80001916:	899d                	andi	a1,a1,7
    80001918:	4685                	li	a3,1
    8000191a:	00b696bb          	sllw	a3,a3,a1
    8000191e:	2507c703          	lbu	a4,592(a5)
    80001922:	8f55                	or	a4,a4,a3
    80001924:	24e78823          	sb	a4,592(a5)
  p->swap_used++;
    80001928:	9532                	add	a0,a0,a2
    8000192a:	2d052783          	lw	a5,720(a0)
    8000192e:	2785                	addiw	a5,a5,1
    80001930:	2cf52823          	sw	a5,720(a0)
}
    80001934:	6422                	ld	s0,8(sp)
    80001936:	0141                	addi	sp,sp,16
    80001938:	8082                	ret

000000008000193a <free_swap_slot>:

// Free a swap slot
void
free_swap_slot(struct proc *p, int slot)
{
    8000193a:	1141                	addi	sp,sp,-16
    8000193c:	e422                	sd	s0,8(sp)
    8000193e:	0800                	addi	s0,sp,16
  if(slot < 0 || slot >= MAX_SWAP_SLOTS)
    80001940:	3ff00793          	li	a5,1023
    80001944:	02b7ee63          	bltu	a5,a1,80001980 <free_swap_slot+0x46>
    return;
  int byte = slot / 8;
    80001948:	41f5d79b          	sraiw	a5,a1,0x1f
    8000194c:	01d7d79b          	srliw	a5,a5,0x1d
    80001950:	9fad                	addw	a5,a5,a1
    80001952:	4037d79b          	sraiw	a5,a5,0x3
  int bit = slot % 8;
  p->swap_bitmap[byte] &= ~(1 << bit);
    80001956:	97aa                	add	a5,a5,a0
    80001958:	6605                	lui	a2,0x1
    8000195a:	97b2                	add	a5,a5,a2
    8000195c:	0075f693          	andi	a3,a1,7
    80001960:	4705                	li	a4,1
    80001962:	00d7173b          	sllw	a4,a4,a3
    80001966:	fff74713          	not	a4,a4
    8000196a:	2507c683          	lbu	a3,592(a5)
    8000196e:	8f75                	and	a4,a4,a3
    80001970:	24e78823          	sb	a4,592(a5)
  p->swap_used--;
    80001974:	9532                	add	a0,a0,a2
    80001976:	2d052783          	lw	a5,720(a0)
    8000197a:	37fd                	addiw	a5,a5,-1
    8000197c:	2cf52823          	sw	a5,720(a0)
}
    80001980:	6422                	ld	s0,8(sp)
    80001982:	0141                	addi	sp,sp,16
    80001984:	8082                	ret

0000000080001986 <swap_out_page>:

// Write page to swap file
int
swap_out_page(struct proc *p, uint64 va, char *page_data)
{
    80001986:	7139                	addi	sp,sp,-64
    80001988:	fc06                	sd	ra,56(sp)
    8000198a:	f822                	sd	s0,48(sp)
    8000198c:	f426                	sd	s1,40(sp)
    8000198e:	e852                	sd	s4,16(sp)
    80001990:	0080                	addi	s0,sp,64
  if(p->swapfile == 0)
    80001992:	6785                	lui	a5,0x1
    80001994:	97aa                	add	a5,a5,a0
    80001996:	2287ba03          	ld	s4,552(a5) # 1228 <_entry-0x7fffedd8>
    8000199a:	080a0163          	beqz	s4,80001a1c <swap_out_page+0x96>
    8000199e:	f04a                	sd	s2,32(sp)
    800019a0:	ec4e                	sd	s3,24(sp)
    800019a2:	e456                	sd	s5,8(sp)
    800019a4:	892a                	mv	s2,a0
    800019a6:	8aae                	mv	s5,a1
    800019a8:	89b2                	mv	s3,a2
    return -1;
  
  // Find free swap slot
  int slot = find_free_swap_slot(p);
    800019aa:	efbff0ef          	jal	800018a4 <find_free_swap_slot>
    800019ae:	84aa                	mv	s1,a0
  if(slot < 0) {
    800019b0:	04054963          	bltz	a0,80001a02 <swap_out_page+0x7c>
    printf("[PID %d] SWAPFULL\n", p->pid);
    return -1;
  }
  
  // Write page to swap file at slot position
  p->swapfile->off = slot * PGSIZE;
    800019b4:	00c5179b          	slliw	a5,a0,0xc
    800019b8:	02fa2023          	sw	a5,32(s4)
  int wn = filewrite(p->swapfile, (uint64)page_data, PGSIZE);
    800019bc:	6a05                	lui	s4,0x1
    800019be:	014907b3          	add	a5,s2,s4
    800019c2:	6605                	lui	a2,0x1
    800019c4:	85ce                	mv	a1,s3
    800019c6:	2287b503          	ld	a0,552(a5)
    800019ca:	22d030ef          	jal	800053f6 <filewrite>
  if(wn != PGSIZE) {
    800019ce:	05451963          	bne	a0,s4,80001a20 <swap_out_page+0x9a>
    return -1;
  }
  
  // Mark slot as used
  mark_swap_slot_used(p, slot);
    800019d2:	85a6                	mv	a1,s1
    800019d4:	854a                	mv	a0,s2
    800019d6:	f27ff0ef          	jal	800018fc <mark_swap_slot_used>
  
  // Log swap out
  printf("[PID %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, va, slot);
    800019da:	86a6                	mv	a3,s1
    800019dc:	8656                	mv	a2,s5
    800019de:	03092583          	lw	a1,48(s2)
    800019e2:	00007517          	auipc	a0,0x7
    800019e6:	80e50513          	addi	a0,a0,-2034 # 800081f0 <etext+0x1f0>
    800019ea:	b11fe0ef          	jal	800004fa <printf>
  
  return slot;
    800019ee:	7902                	ld	s2,32(sp)
    800019f0:	69e2                	ld	s3,24(sp)
    800019f2:	6aa2                	ld	s5,8(sp)
}
    800019f4:	8526                	mv	a0,s1
    800019f6:	70e2                	ld	ra,56(sp)
    800019f8:	7442                	ld	s0,48(sp)
    800019fa:	74a2                	ld	s1,40(sp)
    800019fc:	6a42                	ld	s4,16(sp)
    800019fe:	6121                	addi	sp,sp,64
    80001a00:	8082                	ret
    printf("[PID %d] SWAPFULL\n", p->pid);
    80001a02:	03092583          	lw	a1,48(s2)
    80001a06:	00006517          	auipc	a0,0x6
    80001a0a:	7d250513          	addi	a0,a0,2002 # 800081d8 <etext+0x1d8>
    80001a0e:	aedfe0ef          	jal	800004fa <printf>
    return -1;
    80001a12:	54fd                	li	s1,-1
    80001a14:	7902                	ld	s2,32(sp)
    80001a16:	69e2                	ld	s3,24(sp)
    80001a18:	6aa2                	ld	s5,8(sp)
    80001a1a:	bfe9                	j	800019f4 <swap_out_page+0x6e>
    return -1;
    80001a1c:	54fd                	li	s1,-1
    80001a1e:	bfd9                	j	800019f4 <swap_out_page+0x6e>
    return -1;
    80001a20:	54fd                	li	s1,-1
    80001a22:	7902                	ld	s2,32(sp)
    80001a24:	69e2                	ld	s3,24(sp)
    80001a26:	6aa2                	ld	s5,8(sp)
    80001a28:	b7f1                	j	800019f4 <swap_out_page+0x6e>

0000000080001a2a <evict_page>:
{
    80001a2a:	7139                	addi	sp,sp,-64
    80001a2c:	fc06                	sd	ra,56(sp)
    80001a2e:	f822                	sd	s0,48(sp)
    80001a30:	f426                	sd	s1,40(sp)
    80001a32:	f04a                	sd	s2,32(sp)
    80001a34:	0080                	addi	s0,sp,64
    80001a36:	84aa                	mv	s1,a0
    80001a38:	892e                	mv	s2,a1
  pte_t *pte = walk(p->pagetable, va, 0);
    80001a3a:	4601                	li	a2,0
    80001a3c:	6928                	ld	a0,80(a0)
    80001a3e:	cd8ff0ef          	jal	80000f16 <walk>
  if(pte == 0 || (*pte & PTE_V) == 0) {
    80001a42:	0c050e63          	beqz	a0,80001b1e <evict_page+0xf4>
    80001a46:	e852                	sd	s4,16(sp)
    80001a48:	8a2a                	mv	s4,a0
    80001a4a:	6110                	ld	a2,0(a0)
    80001a4c:	00167793          	andi	a5,a2,1
    80001a50:	cbe9                	beqz	a5,80001b22 <evict_page+0xf8>
    80001a52:	ec4e                	sd	s3,24(sp)
    80001a54:	e456                	sd	s5,8(sp)
  uint64 pa = PTE2PA(*pte);
    80001a56:	8229                	srli	a2,a2,0xa
    80001a58:	00c61993          	slli	s3,a2,0xc
  int dirty = is_page_dirty(p->pagetable, va);
    80001a5c:	85ca                	mv	a1,s2
    80001a5e:	68a8                	ld	a0,80(s1)
    80001a60:	e19ff0ef          	jal	80001878 <is_page_dirty>
    80001a64:	8aaa                	mv	s5,a0
  struct progseg *seg = find_segment(p, va);
    80001a66:	85ca                	mv	a1,s2
    80001a68:	8526                	mv	a0,s1
    80001a6a:	d41ff0ef          	jal	800017aa <find_segment>
  if(seg && va < seg->vaddr + seg->filesz) {
    80001a6e:	c901                	beqz	a0,80001a7e <evict_page+0x54>
  if(dirty || !has_backing) {
    80001a70:	000a9763          	bnez	s5,80001a7e <evict_page+0x54>
  if(seg && va < seg->vaddr + seg->filesz) {
    80001a74:	611c                	ld	a5,0(a0)
    80001a76:	6518                	ld	a4,8(a0)
    80001a78:	97ba                	add	a5,a5,a4
  if(dirty || !has_backing) {
    80001a7a:	06f96663          	bltu	s2,a5,80001ae6 <evict_page+0xbc>
    80001a7e:	e05a                	sd	s6,0(sp)
    int slot = swap_out_page(p, va, page_data);
    80001a80:	864e                	mv	a2,s3
    80001a82:	85ca                	mv	a1,s2
    80001a84:	8526                	mv	a0,s1
    80001a86:	f01ff0ef          	jal	80001986 <swap_out_page>
    80001a8a:	8b2a                	mv	s6,a0
    if(slot < 0) {
    80001a8c:	04054563          	bltz	a0,80001ad6 <evict_page+0xac>
    struct pageinfo *pg = findpage_metadata(p, va);
    80001a90:	85ca                	mv	a1,s2
    80001a92:	8526                	mv	a0,s1
    80001a94:	cd9ff0ef          	jal	8000176c <findpage_metadata>
    if(pg) {
    80001a98:	c519                	beqz	a0,80001aa6 <evict_page+0x7c>
      pg->swapped = 1;
    80001a9a:	4705                	li	a4,1
    80001a9c:	c918                	sw	a4,16(a0)
      pg->swap_slot = slot;
    80001a9e:	01652c23          	sw	s6,24(a0)
      pg->dirty = dirty;
    80001aa2:	01552a23          	sw	s5,20(a0)
    printf("[PID %d] EVICT va=0x%lx state=dirty\n", p->pid, va);
    80001aa6:	864a                	mv	a2,s2
    80001aa8:	588c                	lw	a1,48(s1)
    80001aaa:	00006517          	auipc	a0,0x6
    80001aae:	76e50513          	addi	a0,a0,1902 # 80008218 <etext+0x218>
    80001ab2:	a49fe0ef          	jal	800004fa <printf>
  if(dirty || !has_backing) {
    80001ab6:	6b02                	ld	s6,0(sp)
  kfree((void*)pa);
    80001ab8:	854e                	mv	a0,s3
    80001aba:	f63fe0ef          	jal	80000a1c <kfree>
  *pte = 0;
    80001abe:	000a3023          	sd	zero,0(s4) # 1000 <_entry-0x7ffff000>
  return 0;
    80001ac2:	4501                	li	a0,0
    80001ac4:	69e2                	ld	s3,24(sp)
    80001ac6:	6a42                	ld	s4,16(sp)
    80001ac8:	6aa2                	ld	s5,8(sp)
}
    80001aca:	70e2                	ld	ra,56(sp)
    80001acc:	7442                	ld	s0,48(sp)
    80001ace:	74a2                	ld	s1,40(sp)
    80001ad0:	7902                	ld	s2,32(sp)
    80001ad2:	6121                	addi	sp,sp,64
    80001ad4:	8082                	ret
      p->killed = 1;
    80001ad6:	4785                	li	a5,1
    80001ad8:	d49c                	sw	a5,40(s1)
      return -1;
    80001ada:	557d                	li	a0,-1
    80001adc:	69e2                	ld	s3,24(sp)
    80001ade:	6a42                	ld	s4,16(sp)
    80001ae0:	6aa2                	ld	s5,8(sp)
    80001ae2:	6b02                	ld	s6,0(sp)
    80001ae4:	b7dd                	j	80001aca <evict_page+0xa0>
    printf("[PID %d] EVICT va=0x%lx state=clean\n", p->pid, va);
    80001ae6:	864a                	mv	a2,s2
    80001ae8:	588c                	lw	a1,48(s1)
    80001aea:	00006517          	auipc	a0,0x6
    80001aee:	75650513          	addi	a0,a0,1878 # 80008240 <etext+0x240>
    80001af2:	a09fe0ef          	jal	800004fa <printf>
    printf("[PID %d] DISCARD va=0x%lx\n", p->pid, va);
    80001af6:	864a                	mv	a2,s2
    80001af8:	588c                	lw	a1,48(s1)
    80001afa:	00006517          	auipc	a0,0x6
    80001afe:	76e50513          	addi	a0,a0,1902 # 80008268 <etext+0x268>
    80001b02:	9f9fe0ef          	jal	800004fa <printf>
    struct pageinfo *pg = findpage_metadata(p, va);
    80001b06:	85ca                	mv	a1,s2
    80001b08:	8526                	mv	a0,s1
    80001b0a:	c63ff0ef          	jal	8000176c <findpage_metadata>
    if(pg) {
    80001b0e:	d54d                	beqz	a0,80001ab8 <evict_page+0x8e>
      pg->swapped = 0;
    80001b10:	00052823          	sw	zero,16(a0)
      pg->swap_slot = -1;
    80001b14:	57fd                	li	a5,-1
    80001b16:	cd1c                	sw	a5,24(a0)
      pg->dirty = 0;
    80001b18:	00052a23          	sw	zero,20(a0)
    80001b1c:	bf71                	j	80001ab8 <evict_page+0x8e>
    return -1; // Page not mapped
    80001b1e:	557d                	li	a0,-1
    80001b20:	b76d                	j	80001aca <evict_page+0xa0>
    80001b22:	557d                	li	a0,-1
    80001b24:	6a42                	ld	s4,16(sp)
    80001b26:	b755                	j	80001aca <evict_page+0xa0>

0000000080001b28 <try_evict_page>:
{
    80001b28:	1101                	addi	sp,sp,-32
    80001b2a:	ec06                	sd	ra,24(sp)
    80001b2c:	e822                	sd	s0,16(sp)
    80001b2e:	e426                	sd	s1,8(sp)
    80001b30:	1000                	addi	s0,sp,32
    80001b32:	84aa                	mv	s1,a0
  printf("[PID %d] MEMFULL\n", p->pid);
    80001b34:	590c                	lw	a1,48(a0)
    80001b36:	00006517          	auipc	a0,0x6
    80001b3a:	75250513          	addi	a0,a0,1874 # 80008288 <etext+0x288>
    80001b3e:	9bdfe0ef          	jal	800004fa <printf>
  struct pageinfo *victim = find_fifo_victim(p);
    80001b42:	8526                	mv	a0,s1
    80001b44:	cb3ff0ef          	jal	800017f6 <find_fifo_victim>
  if(victim == 0) {
    80001b48:	c905                	beqz	a0,80001b78 <try_evict_page+0x50>
    80001b4a:	e04a                	sd	s2,0(sp)
    80001b4c:	892a                	mv	s2,a0
  printf("[PID %d] VICTIM va=0x%lx seq=%ld algo=FIFO\n", p->pid, victim->va, victim->seq);
    80001b4e:	6514                	ld	a3,8(a0)
    80001b50:	6110                	ld	a2,0(a0)
    80001b52:	588c                	lw	a1,48(s1)
    80001b54:	00006517          	auipc	a0,0x6
    80001b58:	76c50513          	addi	a0,a0,1900 # 800082c0 <etext+0x2c0>
    80001b5c:	99ffe0ef          	jal	800004fa <printf>
  if(evict_page(p, victim->va) != 0) {
    80001b60:	00093583          	ld	a1,0(s2)
    80001b64:	8526                	mv	a0,s1
    80001b66:	ec5ff0ef          	jal	80001a2a <evict_page>
    80001b6a:	e105                	bnez	a0,80001b8a <try_evict_page+0x62>
    80001b6c:	6902                	ld	s2,0(sp)
}
    80001b6e:	60e2                	ld	ra,24(sp)
    80001b70:	6442                	ld	s0,16(sp)
    80001b72:	64a2                	ld	s1,8(sp)
    80001b74:	6105                	addi	sp,sp,32
    80001b76:	8082                	ret
    printf("[PID %d] No victim page found\n", p->pid);
    80001b78:	588c                	lw	a1,48(s1)
    80001b7a:	00006517          	auipc	a0,0x6
    80001b7e:	72650513          	addi	a0,a0,1830 # 800082a0 <etext+0x2a0>
    80001b82:	979fe0ef          	jal	800004fa <printf>
    return -1;
    80001b86:	557d                	li	a0,-1
    80001b88:	b7dd                	j	80001b6e <try_evict_page+0x46>
    printf("[PID %d] Failed to evict victim va=0x%lx\n", p->pid, victim->va);
    80001b8a:	00093603          	ld	a2,0(s2)
    80001b8e:	588c                	lw	a1,48(s1)
    80001b90:	00006517          	auipc	a0,0x6
    80001b94:	76050513          	addi	a0,a0,1888 # 800082f0 <etext+0x2f0>
    80001b98:	963fe0ef          	jal	800004fa <printf>
    return -1;
    80001b9c:	557d                	li	a0,-1
    80001b9e:	6902                	ld	s2,0(sp)
    80001ba0:	b7f9                	j	80001b6e <try_evict_page+0x46>

0000000080001ba2 <load_page_from_exec>:
  if(p->exec_inode == 0) {
    80001ba2:	16853783          	ld	a5,360(a0)
    80001ba6:	18078563          	beqz	a5,80001d30 <load_page_from_exec+0x18e>
{
    80001baa:	715d                	addi	sp,sp,-80
    80001bac:	e486                	sd	ra,72(sp)
    80001bae:	e0a2                	sd	s0,64(sp)
    80001bb0:	fc26                	sd	s1,56(sp)
    80001bb2:	f44e                	sd	s3,40(sp)
    80001bb4:	0880                	addi	s0,sp,80
    80001bb6:	89aa                	mv	s3,a0
    80001bb8:	84ae                	mv	s1,a1
  for(int i = 0; i < p->num_segments; i++) {
    80001bba:	21052603          	lw	a2,528(a0)
    80001bbe:	16c05b63          	blez	a2,80001d34 <load_page_from_exec+0x192>
    80001bc2:	f84a                	sd	s2,48(sp)
    80001bc4:	f052                	sd	s4,32(sp)
    80001bc6:	ec56                	sd	s5,24(sp)
    80001bc8:	e45e                	sd	s7,8(sp)
    80001bca:	17050793          	addi	a5,a0,368
    80001bce:	4681                	li	a3,0
    80001bd0:	a031                	j	80001bdc <load_page_from_exec+0x3a>
    80001bd2:	2685                	addiw	a3,a3,1
    80001bd4:	02878793          	addi	a5,a5,40
    80001bd8:	0cc68963          	beq	a3,a2,80001caa <load_page_from_exec+0x108>
    if(va >= p->segments[i].vaddr && 
    80001bdc:	6398                	ld	a4,0(a5)
    80001bde:	fee4eae3          	bltu	s1,a4,80001bd2 <load_page_from_exec+0x30>
       va < p->segments[i].vaddr + p->segments[i].memsz) {
    80001be2:	6b8c                	ld	a1,16(a5)
    80001be4:	972e                	add	a4,a4,a1
    if(va >= p->segments[i].vaddr && 
    80001be6:	fee4f6e3          	bgeu	s1,a4,80001bd2 <load_page_from_exec+0x30>
      seg = &p->segments[i];
    80001bea:	00269913          	slli	s2,a3,0x2
    80001bee:	9936                	add	s2,s2,a3
    80001bf0:	090e                	slli	s2,s2,0x3
    80001bf2:	17090913          	addi	s2,s2,368
    80001bf6:	994e                	add	s2,s2,s3
  if(seg == 0) {
    80001bf8:	14090063          	beqz	s2,80001d38 <load_page_from_exec+0x196>
  char *mem = kalloc();
    80001bfc:	f03fe0ef          	jal	80000afe <kalloc>
    80001c00:	8a2a                	mv	s4,a0
  if(mem == 0) {
    80001c02:	c955                	beqz	a0,80001cb6 <load_page_from_exec+0x114>
  memset(mem, 0, PGSIZE);
    80001c04:	6605                	lui	a2,0x1
    80001c06:	4581                	li	a1,0
    80001c08:	8552                	mv	a0,s4
    80001c0a:	898ff0ef          	jal	80000ca2 <memset>
  uint64 seg_offset = va - seg->vaddr;
    80001c0e:	00093a83          	ld	s5,0(s2)
    80001c12:	41548ab3          	sub	s5,s1,s5
  uint64 file_offset = seg->offset + seg_offset;
    80001c16:	01893b83          	ld	s7,24(s2)
  if(seg_offset < seg->filesz) {
    80001c1a:	00893783          	ld	a5,8(s2)
    80001c1e:	04faf063          	bgeu	s5,a5,80001c5e <load_page_from_exec+0xbc>
    80001c22:	e85a                	sd	s6,16(sp)
    if(seg_offset + PGSIZE > seg->filesz) {
    80001c24:	6705                	lui	a4,0x1
    80001c26:	9756                	add	a4,a4,s5
    uint read_size = PGSIZE;
    80001c28:	6b05                	lui	s6,0x1
    if(seg_offset + PGSIZE > seg->filesz) {
    80001c2a:	00e7f463          	bgeu	a5,a4,80001c32 <load_page_from_exec+0x90>
      read_size = seg->filesz - seg_offset;
    80001c2e:	41578b3b          	subw	s6,a5,s5
    ilock(p->exec_inode);
    80001c32:	1689b503          	ld	a0,360(s3)
    80001c36:	7ec020ef          	jal	80004422 <ilock>
    int n = readi(p->exec_inode, 0, (uint64)mem, file_offset, read_size);
    80001c3a:	875a                	mv	a4,s6
    80001c3c:	015b86bb          	addw	a3,s7,s5
    80001c40:	8652                	mv	a2,s4
    80001c42:	4581                	li	a1,0
    80001c44:	1689b503          	ld	a0,360(s3)
    80001c48:	36b020ef          	jal	800047b2 <readi>
    80001c4c:	8aaa                	mv	s5,a0
    iunlock(p->exec_inode);
    80001c4e:	1689b503          	ld	a0,360(s3)
    80001c52:	07f020ef          	jal	800044d0 <iunlock>
    if(n != read_size) {
    80001c56:	2a81                	sext.w	s5,s5
    80001c58:	096a9463          	bne	s5,s6,80001ce0 <load_page_from_exec+0x13e>
    80001c5c:	6b42                	ld	s6,16(sp)
  int perm = PTE_U | PTE_R | seg->perm;
    80001c5e:	02092703          	lw	a4,32(s2)
  if(mappages(p->pagetable, va, PGSIZE, (uint64)mem, perm) != 0) {
    80001c62:	01276713          	ori	a4,a4,18
    80001c66:	86d2                	mv	a3,s4
    80001c68:	6605                	lui	a2,0x1
    80001c6a:	85a6                	mv	a1,s1
    80001c6c:	0509b503          	ld	a0,80(s3)
    80001c70:	b7eff0ef          	jal	80000fee <mappages>
    80001c74:	e141                	bnez	a0,80001cf4 <load_page_from_exec+0x152>
  printf("[PID %d] LOADEXEC va=0x%lx\n", p->pid, va);
    80001c76:	8626                	mv	a2,s1
    80001c78:	0309a583          	lw	a1,48(s3)
    80001c7c:	00006517          	auipc	a0,0x6
    80001c80:	6a450513          	addi	a0,a0,1700 # 80008320 <etext+0x320>
    80001c84:	877fe0ef          	jal	800004fa <printf>
  if(addpage_metadata(p, va, 0, 0) != 0) {
    80001c88:	4681                	li	a3,0
    80001c8a:	4601                	li	a2,0
    80001c8c:	85a6                	mv	a1,s1
    80001c8e:	854e                	mv	a0,s3
    80001c90:	de6ff0ef          	jal	80001276 <addpage_metadata>
    80001c94:	e92d                	bnez	a0,80001d06 <load_page_from_exec+0x164>
    80001c96:	7942                	ld	s2,48(sp)
    80001c98:	7a02                	ld	s4,32(sp)
    80001c9a:	6ae2                	ld	s5,24(sp)
    80001c9c:	6ba2                	ld	s7,8(sp)
}
    80001c9e:	60a6                	ld	ra,72(sp)
    80001ca0:	6406                	ld	s0,64(sp)
    80001ca2:	74e2                	ld	s1,56(sp)
    80001ca4:	79a2                	ld	s3,40(sp)
    80001ca6:	6161                	addi	sp,sp,80
    80001ca8:	8082                	ret
    return -1;
    80001caa:	557d                	li	a0,-1
    80001cac:	7942                	ld	s2,48(sp)
    80001cae:	7a02                	ld	s4,32(sp)
    80001cb0:	6ae2                	ld	s5,24(sp)
    80001cb2:	6ba2                	ld	s7,8(sp)
    80001cb4:	b7ed                	j	80001c9e <load_page_from_exec+0xfc>
    if(try_evict_page(p) == 0) {
    80001cb6:	854e                	mv	a0,s3
    80001cb8:	e71ff0ef          	jal	80001b28 <try_evict_page>
    80001cbc:	87aa                	mv	a5,a0
      return -1;
    80001cbe:	557d                	li	a0,-1
    if(try_evict_page(p) == 0) {
    80001cc0:	c791                	beqz	a5,80001ccc <load_page_from_exec+0x12a>
    80001cc2:	7942                	ld	s2,48(sp)
    80001cc4:	7a02                	ld	s4,32(sp)
    80001cc6:	6ae2                	ld	s5,24(sp)
    80001cc8:	6ba2                	ld	s7,8(sp)
    80001cca:	bfd1                	j	80001c9e <load_page_from_exec+0xfc>
      mem = kalloc();
    80001ccc:	e33fe0ef          	jal	80000afe <kalloc>
    80001cd0:	8a2a                	mv	s4,a0
    if(mem == 0) {
    80001cd2:	f90d                	bnez	a0,80001c04 <load_page_from_exec+0x62>
      return -1;
    80001cd4:	557d                	li	a0,-1
    80001cd6:	7942                	ld	s2,48(sp)
    80001cd8:	7a02                	ld	s4,32(sp)
    80001cda:	6ae2                	ld	s5,24(sp)
    80001cdc:	6ba2                	ld	s7,8(sp)
    80001cde:	b7c1                	j	80001c9e <load_page_from_exec+0xfc>
      kfree(mem);
    80001ce0:	8552                	mv	a0,s4
    80001ce2:	d3bfe0ef          	jal	80000a1c <kfree>
      return -1;
    80001ce6:	557d                	li	a0,-1
    80001ce8:	7942                	ld	s2,48(sp)
    80001cea:	7a02                	ld	s4,32(sp)
    80001cec:	6ae2                	ld	s5,24(sp)
    80001cee:	6b42                	ld	s6,16(sp)
    80001cf0:	6ba2                	ld	s7,8(sp)
    80001cf2:	b775                	j	80001c9e <load_page_from_exec+0xfc>
    kfree(mem);
    80001cf4:	8552                	mv	a0,s4
    80001cf6:	d27fe0ef          	jal	80000a1c <kfree>
    return -1;
    80001cfa:	557d                	li	a0,-1
    80001cfc:	7942                	ld	s2,48(sp)
    80001cfe:	7a02                	ld	s4,32(sp)
    80001d00:	6ae2                	ld	s5,24(sp)
    80001d02:	6ba2                	ld	s7,8(sp)
    80001d04:	bf69                	j	80001c9e <load_page_from_exec+0xfc>
    uvmunmap(p->pagetable, va, 1, 1);
    80001d06:	4685                	li	a3,1
    80001d08:	4605                	li	a2,1
    80001d0a:	85a6                	mv	a1,s1
    80001d0c:	0509b503          	ld	a0,80(s3)
    80001d10:	f2cff0ef          	jal	8000143c <uvmunmap>
    printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
    80001d14:	0309a583          	lw	a1,48(s3)
    80001d18:	00006517          	auipc	a0,0x6
    80001d1c:	49850513          	addi	a0,a0,1176 # 800081b0 <etext+0x1b0>
    80001d20:	fdafe0ef          	jal	800004fa <printf>
    return -1;
    80001d24:	557d                	li	a0,-1
    80001d26:	7942                	ld	s2,48(sp)
    80001d28:	7a02                	ld	s4,32(sp)
    80001d2a:	6ae2                	ld	s5,24(sp)
    80001d2c:	6ba2                	ld	s7,8(sp)
    80001d2e:	bf85                	j	80001c9e <load_page_from_exec+0xfc>
    return -1;
    80001d30:	557d                	li	a0,-1
}
    80001d32:	8082                	ret
    return -1;
    80001d34:	557d                	li	a0,-1
    80001d36:	b7a5                	j	80001c9e <load_page_from_exec+0xfc>
    80001d38:	557d                	li	a0,-1
    80001d3a:	7942                	ld	s2,48(sp)
    80001d3c:	7a02                	ld	s4,32(sp)
    80001d3e:	6ae2                	ld	s5,24(sp)
    80001d40:	6ba2                	ld	s7,8(sp)
    80001d42:	bfb1                	j	80001c9e <load_page_from_exec+0xfc>

0000000080001d44 <allocate_zero_page>:
{
    80001d44:	7179                	addi	sp,sp,-48
    80001d46:	f406                	sd	ra,40(sp)
    80001d48:	f022                	sd	s0,32(sp)
    80001d4a:	ec26                	sd	s1,24(sp)
    80001d4c:	e84a                	sd	s2,16(sp)
    80001d4e:	e052                	sd	s4,0(sp)
    80001d50:	1800                	addi	s0,sp,48
    80001d52:	84aa                	mv	s1,a0
    80001d54:	892e                	mv	s2,a1
    80001d56:	8a32                	mv	s4,a2
  pte_t *existing = walk(p->pagetable, va, 0);
    80001d58:	4601                	li	a2,0
    80001d5a:	6928                	ld	a0,80(a0)
    80001d5c:	9baff0ef          	jal	80000f16 <walk>
  if(existing && (*existing & PTE_V)){
    80001d60:	cd09                	beqz	a0,80001d7a <allocate_zero_page+0x36>
    80001d62:	611c                	ld	a5,0(a0)
    80001d64:	0017f713          	andi	a4,a5,1
    80001d68:	cb09                	beqz	a4,80001d7a <allocate_zero_page+0x36>
    if((*existing & PTE_U) == 0){
    80001d6a:	0047d513          	srli	a0,a5,0x4
    80001d6e:	00154513          	xori	a0,a0,1
    80001d72:	8905                	andi	a0,a0,1
    80001d74:	40a00533          	neg	a0,a0
    80001d78:	a0a1                	j	80001dc0 <allocate_zero_page+0x7c>
    80001d7a:	e44e                	sd	s3,8(sp)
  char *mem = kalloc();
    80001d7c:	d83fe0ef          	jal	80000afe <kalloc>
    80001d80:	89aa                	mv	s3,a0
  if(mem == 0) {
    80001d82:	c531                	beqz	a0,80001dce <allocate_zero_page+0x8a>
  memset(mem, 0, PGSIZE);
    80001d84:	6605                	lui	a2,0x1
    80001d86:	4581                	li	a1,0
    80001d88:	854e                	mv	a0,s3
    80001d8a:	f19fe0ef          	jal	80000ca2 <memset>
  if(mappages(p->pagetable, va, PGSIZE, (uint64)mem, PTE_U | perm) != 0) {
    80001d8e:	010a6713          	ori	a4,s4,16
    80001d92:	86ce                	mv	a3,s3
    80001d94:	6605                	lui	a2,0x1
    80001d96:	85ca                	mv	a1,s2
    80001d98:	68a8                	ld	a0,80(s1)
    80001d9a:	a54ff0ef          	jal	80000fee <mappages>
    80001d9e:	e539                	bnez	a0,80001dec <allocate_zero_page+0xa8>
  printf("[PID %d] ALLOC va=0x%lx\n", p->pid, va);
    80001da0:	864a                	mv	a2,s2
    80001da2:	588c                	lw	a1,48(s1)
    80001da4:	00006517          	auipc	a0,0x6
    80001da8:	59c50513          	addi	a0,a0,1436 # 80008340 <etext+0x340>
    80001dac:	f4efe0ef          	jal	800004fa <printf>
  if(addpage_metadata(p, va, 0, 0) != 0) {
    80001db0:	4681                	li	a3,0
    80001db2:	4601                	li	a2,0
    80001db4:	85ca                	mv	a1,s2
    80001db6:	8526                	mv	a0,s1
    80001db8:	cbeff0ef          	jal	80001276 <addpage_metadata>
    80001dbc:	ed15                	bnez	a0,80001df8 <allocate_zero_page+0xb4>
    80001dbe:	69a2                	ld	s3,8(sp)
}
    80001dc0:	70a2                	ld	ra,40(sp)
    80001dc2:	7402                	ld	s0,32(sp)
    80001dc4:	64e2                	ld	s1,24(sp)
    80001dc6:	6942                	ld	s2,16(sp)
    80001dc8:	6a02                	ld	s4,0(sp)
    80001dca:	6145                	addi	sp,sp,48
    80001dcc:	8082                	ret
    if(try_evict_page(p) == 0) {
    80001dce:	8526                	mv	a0,s1
    80001dd0:	d59ff0ef          	jal	80001b28 <try_evict_page>
    80001dd4:	87aa                	mv	a5,a0
      return -1;
    80001dd6:	557d                	li	a0,-1
    if(try_evict_page(p) == 0) {
    80001dd8:	c399                	beqz	a5,80001dde <allocate_zero_page+0x9a>
    80001dda:	69a2                	ld	s3,8(sp)
    80001ddc:	b7d5                	j	80001dc0 <allocate_zero_page+0x7c>
      mem = kalloc();
    80001dde:	d21fe0ef          	jal	80000afe <kalloc>
    80001de2:	89aa                	mv	s3,a0
    if(mem == 0) {
    80001de4:	f145                	bnez	a0,80001d84 <allocate_zero_page+0x40>
      return -1;
    80001de6:	557d                	li	a0,-1
    80001de8:	69a2                	ld	s3,8(sp)
    80001dea:	bfd9                	j	80001dc0 <allocate_zero_page+0x7c>
    kfree(mem);
    80001dec:	854e                	mv	a0,s3
    80001dee:	c2ffe0ef          	jal	80000a1c <kfree>
    return -1;
    80001df2:	557d                	li	a0,-1
    80001df4:	69a2                	ld	s3,8(sp)
    80001df6:	b7e9                	j	80001dc0 <allocate_zero_page+0x7c>
    uvmunmap(p->pagetable, va, 1, 1);
    80001df8:	4685                	li	a3,1
    80001dfa:	4605                	li	a2,1
    80001dfc:	85ca                	mv	a1,s2
    80001dfe:	68a8                	ld	a0,80(s1)
    80001e00:	e3cff0ef          	jal	8000143c <uvmunmap>
    printf("[PID %d] KILL: Memory limit exceeded\n", p->pid);
    80001e04:	588c                	lw	a1,48(s1)
    80001e06:	00006517          	auipc	a0,0x6
    80001e0a:	3aa50513          	addi	a0,a0,938 # 800081b0 <etext+0x1b0>
    80001e0e:	eecfe0ef          	jal	800004fa <printf>
    return -1;
    80001e12:	557d                	li	a0,-1
    80001e14:	69a2                	ld	s3,8(sp)
    80001e16:	b76d                	j	80001dc0 <allocate_zero_page+0x7c>

0000000080001e18 <swap_in_page>:

// Read page from swap file
int
swap_in_page(struct proc *p, int slot, char *page_data)
{
  if(p->swapfile == 0 || slot < 0 || slot >= MAX_SWAP_SLOTS)
    80001e18:	6705                	lui	a4,0x1
    80001e1a:	972a                	add	a4,a4,a0
    80001e1c:	22873683          	ld	a3,552(a4) # 1228 <_entry-0x7fffedd8>
    80001e20:	c2b1                	beqz	a3,80001e64 <swap_in_page+0x4c>
    80001e22:	87ae                	mv	a5,a1
    80001e24:	85b2                	mv	a1,a2
    80001e26:	0007871b          	sext.w	a4,a5
    80001e2a:	3ff00613          	li	a2,1023
    80001e2e:	02e66d63          	bltu	a2,a4,80001e68 <swap_in_page+0x50>
{
    80001e32:	1101                	addi	sp,sp,-32
    80001e34:	ec06                	sd	ra,24(sp)
    80001e36:	e822                	sd	s0,16(sp)
    80001e38:	e426                	sd	s1,8(sp)
    80001e3a:	1000                	addi	s0,sp,32
    return -1;
  
  // Read page from swap file at slot position
  p->swapfile->off = slot * PGSIZE;
    80001e3c:	00c7979b          	slliw	a5,a5,0xc
    80001e40:	d29c                	sw	a5,32(a3)
  int rn = fileread(p->swapfile, (uint64)page_data, PGSIZE);
    80001e42:	6485                	lui	s1,0x1
    80001e44:	9526                	add	a0,a0,s1
    80001e46:	6605                	lui	a2,0x1
    80001e48:	22853503          	ld	a0,552(a0)
    80001e4c:	4ec030ef          	jal	80005338 <fileread>
  if(rn != PGSIZE) {
    80001e50:	8d05                	sub	a0,a0,s1
    80001e52:	00a03533          	snez	a0,a0
    80001e56:	40a00533          	neg	a0,a0
    return -1;
  }
  
  return 0;
}
    80001e5a:	60e2                	ld	ra,24(sp)
    80001e5c:	6442                	ld	s0,16(sp)
    80001e5e:	64a2                	ld	s1,8(sp)
    80001e60:	6105                	addi	sp,sp,32
    80001e62:	8082                	ret
    return -1;
    80001e64:	557d                	li	a0,-1
    80001e66:	8082                	ret
    80001e68:	557d                	li	a0,-1
}
    80001e6a:	8082                	ret

0000000080001e6c <vmfault>:
{
    80001e6c:	715d                	addi	sp,sp,-80
    80001e6e:	e486                	sd	ra,72(sp)
    80001e70:	e0a2                	sd	s0,64(sp)
    80001e72:	fc26                	sd	s1,56(sp)
    80001e74:	f84a                	sd	s2,48(sp)
    80001e76:	f44e                	sd	s3,40(sp)
    80001e78:	f052                	sd	s4,32(sp)
    80001e7a:	e85a                	sd	s6,16(sp)
    80001e7c:	0880                	addi	s0,sp,80
    80001e7e:	8a2a                	mv	s4,a0
    80001e80:	84ae                	mv	s1,a1
    80001e82:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80001e84:	189000ef          	jal	8000280c <myproc>
    80001e88:	892a                	mv	s2,a0
  uint64 va_page = PGROUNDDOWN(va);
    80001e8a:	77fd                	lui	a5,0xfffff
    80001e8c:	8cfd                	and	s1,s1,a5
  if (va_page >= MAXVA) {
    80001e8e:	57fd                	li	a5,-1
    80001e90:	83e9                	srli	a5,a5,0x1a
    80001e92:	0e97e063          	bltu	a5,s1,80001f72 <vmfault+0x106>
  char *access_type = is_write ? "write" : "read";
    80001e96:	00007b17          	auipc	s6,0x7
    80001e9a:	aa2b0b13          	addi	s6,s6,-1374 # 80008938 <etext+0x938>
    80001e9e:	00098663          	beqz	s3,80001eaa <vmfault+0x3e>
    80001ea2:	00006b17          	auipc	s6,0x6
    80001ea6:	4beb0b13          	addi	s6,s6,1214 # 80008360 <etext+0x360>
  pte_t *mpte = walk(pagetable, va_page, 0);
    80001eaa:	4601                	li	a2,0
    80001eac:	85a6                	mv	a1,s1
    80001eae:	8552                	mv	a0,s4
    80001eb0:	866ff0ef          	jal	80000f16 <walk>
  if(mpte && (*mpte & PTE_V) && (*mpte & PTE_U)){
    80001eb4:	c519                	beqz	a0,80001ec2 <vmfault+0x56>
    80001eb6:	611c                	ld	a5,0(a0)
    80001eb8:	0117f693          	andi	a3,a5,17
    80001ebc:	4745                	li	a4,17
    80001ebe:	0ee68a63          	beq	a3,a4,80001fb2 <vmfault+0x146>
    80001ec2:	ec56                	sd	s5,24(sp)
  struct pageinfo *pg = findpage_metadata(p, va_page);
    80001ec4:	85a6                	mv	a1,s1
    80001ec6:	854a                	mv	a0,s2
    80001ec8:	8a5ff0ef          	jal	8000176c <findpage_metadata>
    80001ecc:	8aaa                	mv	s5,a0
  if(pg && pg->swapped && pg->swap_slot >= 0) {
    80001ece:	c511                	beqz	a0,80001eda <vmfault+0x6e>
    80001ed0:	491c                	lw	a5,16(a0)
    80001ed2:	c781                	beqz	a5,80001eda <vmfault+0x6e>
    80001ed4:	4d1c                	lw	a5,24(a0)
    80001ed6:	1007d463          	bgez	a5,80001fde <vmfault+0x172>
  if(va_page >= p->text_start && va_page < PGROUNDUP(p->data_end) && va_page < p->sz) {
    80001eda:	6785                	lui	a5,0x1
    80001edc:	97ca                	add	a5,a5,s2
    80001ede:	2d87b603          	ld	a2,728(a5) # 12d8 <_entry-0x7fffed28>
    80001ee2:	24c4e863          	bltu	s1,a2,80002132 <vmfault+0x2c6>
    80001ee6:	6705                	lui	a4,0x1
    80001ee8:	2e87b783          	ld	a5,744(a5)
    80001eec:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    80001eee:	97ba                	add	a5,a5,a4
    80001ef0:	777d                	lui	a4,0xfffff
    80001ef2:	8ff9                	and	a5,a5,a4
    80001ef4:	32f4fa63          	bgeu	s1,a5,80002228 <vmfault+0x3bc>
    80001ef8:	04893783          	ld	a5,72(s2)
    80001efc:	30f4e063          	bltu	s1,a5,800021fc <vmfault+0x390>
  else if(p->stack_bottom > 0) {
    80001f00:	6785                	lui	a5,0x1
    80001f02:	97ca                	add	a5,a5,s2
    80001f04:	2f07b783          	ld	a5,752(a5) # 12f0 <_entry-0x7fffed10>
    80001f08:	24079663          	bnez	a5,80002154 <vmfault+0x2e8>
  else if(va_page >= PGROUNDUP(p->data_end) && va_page < p->sz) {
    80001f0c:	6705                	lui	a4,0x1
    80001f0e:	00e907b3          	add	a5,s2,a4
    80001f12:	2e87b783          	ld	a5,744(a5)
    80001f16:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    80001f18:	97ba                	add	a5,a5,a4
    80001f1a:	777d                	lui	a4,0xfffff
    80001f1c:	8ff9                	and	a5,a5,a4
    80001f1e:	24f4e163          	bltu	s1,a5,80002160 <vmfault+0x2f4>
    80001f22:	04893783          	ld	a5,72(s2)
    80001f26:	22f4fd63          	bgeu	s1,a5,80002160 <vmfault+0x2f4>
  if(p->stack_bottom > 0 && va_page > p->stack_bottom && va_page < p->sz) {
    80001f2a:	6785                	lui	a5,0x1
    80001f2c:	97ca                	add	a5,a5,s2
    80001f2e:	2f07b783          	ld	a5,752(a5) # 12f0 <_entry-0x7fffed10>
    cause = "heap";
    80001f32:	00006717          	auipc	a4,0x6
    80001f36:	43e70713          	addi	a4,a4,1086 # 80008370 <etext+0x370>
  if(p->stack_bottom > 0 && va_page > p->stack_bottom && va_page < p->sz) {
    80001f3a:	30079963          	bnez	a5,8000224c <vmfault+0x3e0>
  printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=%s\n", p->pid, va_page, access_type, cause);
    80001f3e:	86da                	mv	a3,s6
    80001f40:	8626                	mv	a2,s1
    80001f42:	03092583          	lw	a1,48(s2)
    80001f46:	00006517          	auipc	a0,0x6
    80001f4a:	5fa50513          	addi	a0,a0,1530 # 80008540 <etext+0x540>
    80001f4e:	dacfe0ef          	jal	800004fa <printf>
  if(allocate_zero_page(p, va_page, perm) == 0) {
    80001f52:	4619                	li	a2,6
    80001f54:	85a6                	mv	a1,s1
    80001f56:	854a                	mv	a0,s2
    80001f58:	dedff0ef          	jal	80001d44 <allocate_zero_page>
    80001f5c:	26051063          	bnez	a0,800021bc <vmfault+0x350>
    if(is_write) {
    80001f60:	24099263          	bnez	s3,800021a4 <vmfault+0x338>
    return walkaddr(pagetable, va_page);
    80001f64:	85a6                	mv	a1,s1
    80001f66:	8552                	mv	a0,s4
    80001f68:	848ff0ef          	jal	80000fb0 <walkaddr>
    80001f6c:	8b2a                	mv	s6,a0
    80001f6e:	6ae2                	ld	s5,24(sp)
    80001f70:	a03d                	j	80001f9e <vmfault+0x132>
    printf("[PID %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va_page, is_write ? "write" : "read");
    80001f72:	590c                	lw	a1,48(a0)
    80001f74:	00007697          	auipc	a3,0x7
    80001f78:	9c468693          	addi	a3,a3,-1596 # 80008938 <etext+0x938>
    80001f7c:	00098663          	beqz	s3,80001f88 <vmfault+0x11c>
    80001f80:	00006697          	auipc	a3,0x6
    80001f84:	3e068693          	addi	a3,a3,992 # 80008360 <etext+0x360>
    80001f88:	8626                	mv	a2,s1
    80001f8a:	00006517          	auipc	a0,0x6
    80001f8e:	3ee50513          	addi	a0,a0,1006 # 80008378 <etext+0x378>
    80001f92:	d68fe0ef          	jal	800004fa <printf>
    setkilled(p);
    80001f96:	854a                	mv	a0,s2
    80001f98:	1f8010ef          	jal	80003190 <setkilled>
    return 0;
    80001f9c:	4b01                	li	s6,0
}
    80001f9e:	855a                	mv	a0,s6
    80001fa0:	60a6                	ld	ra,72(sp)
    80001fa2:	6406                	ld	s0,64(sp)
    80001fa4:	74e2                	ld	s1,56(sp)
    80001fa6:	7942                	ld	s2,48(sp)
    80001fa8:	79a2                	ld	s3,40(sp)
    80001faa:	7a02                	ld	s4,32(sp)
    80001fac:	6b42                	ld	s6,16(sp)
    80001fae:	6161                	addi	sp,sp,80
    80001fb0:	8082                	ret
    return 0;
    80001fb2:	4b01                	li	s6,0
    if(is_write && ((*mpte & PTE_W) == 0)){
    80001fb4:	fe0985e3          	beqz	s3,80001f9e <vmfault+0x132>
    80001fb8:	0047fb13          	andi	s6,a5,4
    80001fbc:	000b0463          	beqz	s6,80001fc4 <vmfault+0x158>
    return 0;
    80001fc0:	4b01                	li	s6,0
    80001fc2:	bff1                	j	80001f9e <vmfault+0x132>
      printf("[PID %d] KILL write-protect va=0x%lx\n", p->pid, va_page);
    80001fc4:	8626                	mv	a2,s1
    80001fc6:	03092583          	lw	a1,48(s2)
    80001fca:	00006517          	auipc	a0,0x6
    80001fce:	3e650513          	addi	a0,a0,998 # 800083b0 <etext+0x3b0>
    80001fd2:	d28fe0ef          	jal	800004fa <printf>
      setkilled(p);
    80001fd6:	854a                	mv	a0,s2
    80001fd8:	1b8010ef          	jal	80003190 <setkilled>
      return 0;
    80001fdc:	b7c9                	j	80001f9e <vmfault+0x132>
    80001fde:	e45e                	sd	s7,8(sp)
    printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=swap\n", p->pid, va_page, access_type);
    80001fe0:	86da                	mv	a3,s6
    80001fe2:	8626                	mv	a2,s1
    80001fe4:	03092583          	lw	a1,48(s2)
    80001fe8:	00006517          	auipc	a0,0x6
    80001fec:	3f050513          	addi	a0,a0,1008 # 800083d8 <etext+0x3d8>
    80001ff0:	d0afe0ef          	jal	800004fa <printf>
    char *mem = kalloc();
    80001ff4:	b0bfe0ef          	jal	80000afe <kalloc>
    80001ff8:	8baa                	mv	s7,a0
    if(mem == 0) {
    80001ffa:	c145                	beqz	a0,8000209a <vmfault+0x22e>
    if(swap_in_page(p, pg->swap_slot, mem) != 0) {
    80001ffc:	865e                	mv	a2,s7
    80001ffe:	018aa583          	lw	a1,24(s5)
    80002002:	854a                	mv	a0,s2
    80002004:	e15ff0ef          	jal	80001e18 <swap_in_page>
    80002008:	e171                	bnez	a0,800020cc <vmfault+0x260>
    8000200a:	e062                	sd	s8,0(sp)
    printf("[PID %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va_page, pg->swap_slot);
    8000200c:	018aa683          	lw	a3,24(s5)
    80002010:	8626                	mv	a2,s1
    80002012:	03092583          	lw	a1,48(s2)
    80002016:	00006517          	auipc	a0,0x6
    8000201a:	45a50513          	addi	a0,a0,1114 # 80008470 <etext+0x470>
    8000201e:	cdcfe0ef          	jal	800004fa <printf>
    free_swap_slot(p, old_slot);
    80002022:	018aa583          	lw	a1,24(s5)
    80002026:	854a                	mv	a0,s2
    80002028:	913ff0ef          	jal	8000193a <free_swap_slot>
    struct progseg *seg = find_segment(p, va_page);
    8000202c:	85a6                	mv	a1,s1
    8000202e:	854a                	mv	a0,s2
    80002030:	f7aff0ef          	jal	800017aa <find_segment>
      perm |= PTE_R | PTE_W;  // Default for heap/stack
    80002034:	4c59                	li	s8,22
    if(seg) {
    80002036:	c509                	beqz	a0,80002040 <vmfault+0x1d4>
      perm |= seg->perm;
    80002038:	02052c03          	lw	s8,32(a0)
    8000203c:	010c6c13          	ori	s8,s8,16
    if(mappages(pagetable, va_page, PGSIZE, (uint64)mem, perm) != 0) {
    80002040:	8b5e                	mv	s6,s7
    80002042:	8762                	mv	a4,s8
    80002044:	86de                	mv	a3,s7
    80002046:	6605                	lui	a2,0x1
    80002048:	85a6                	mv	a1,s1
    8000204a:	8552                	mv	a0,s4
    8000204c:	fa3fe0ef          	jal	80000fee <mappages>
    80002050:	e155                	bnez	a0,800020f4 <vmfault+0x288>
    if(is_write && (perm & PTE_W)) {
    80002052:	00098663          	beqz	s3,8000205e <vmfault+0x1f2>
    80002056:	004c7c13          	andi	s8,s8,4
    8000205a:	0c0c1163          	bnez	s8,8000211c <vmfault+0x2b0>
    pg->swapped = 0;
    8000205e:	000aa823          	sw	zero,16(s5)
    pg->swap_slot = -1;
    80002062:	57fd                	li	a5,-1
    80002064:	00faac23          	sw	a5,24(s5)
    pg->seq = p->next_seq++;
    80002068:	6785                	lui	a5,0x1
    8000206a:	97ca                	add	a5,a5,s2
    8000206c:	2207b683          	ld	a3,544(a5) # 1220 <_entry-0x7fffede0>
    80002070:	00168713          	addi	a4,a3,1
    80002074:	22e7b023          	sd	a4,544(a5)
    80002078:	00dab423          	sd	a3,8(s5)
    pg->dirty = 0;
    8000207c:	000aaa23          	sw	zero,20(s5)
    printf("[PID %d] RESIDENT va=0x%lx seq=%ld\n", p->pid, va_page, pg->seq);
    80002080:	8626                	mv	a2,s1
    80002082:	03092583          	lw	a1,48(s2)
    80002086:	00006517          	auipc	a0,0x6
    8000208a:	0b250513          	addi	a0,a0,178 # 80008138 <etext+0x138>
    8000208e:	c6cfe0ef          	jal	800004fa <printf>
    return (uint64)mem;
    80002092:	6ae2                	ld	s5,24(sp)
    80002094:	6ba2                	ld	s7,8(sp)
    80002096:	6c02                	ld	s8,0(sp)
    80002098:	b719                	j	80001f9e <vmfault+0x132>
      if(try_evict_page(p) == 0) {
    8000209a:	854a                	mv	a0,s2
    8000209c:	a8dff0ef          	jal	80001b28 <try_evict_page>
    800020a0:	c10d                	beqz	a0,800020c2 <vmfault+0x256>
        printf("[PID %d] Out of memory for SWAPIN va=0x%lx\n", p->pid, va_page);
    800020a2:	8626                	mv	a2,s1
    800020a4:	03092583          	lw	a1,48(s2)
    800020a8:	00006517          	auipc	a0,0x6
    800020ac:	36850513          	addi	a0,a0,872 # 80008410 <etext+0x410>
    800020b0:	c4afe0ef          	jal	800004fa <printf>
        setkilled(p);
    800020b4:	854a                	mv	a0,s2
    800020b6:	0da010ef          	jal	80003190 <setkilled>
        return 0;
    800020ba:	4b01                	li	s6,0
    800020bc:	6ae2                	ld	s5,24(sp)
    800020be:	6ba2                	ld	s7,8(sp)
    800020c0:	bdf9                	j	80001f9e <vmfault+0x132>
        mem = kalloc();
    800020c2:	a3dfe0ef          	jal	80000afe <kalloc>
    800020c6:	8baa                	mv	s7,a0
      if(mem == 0) {
    800020c8:	f915                	bnez	a0,80001ffc <vmfault+0x190>
    800020ca:	bfe1                	j	800020a2 <vmfault+0x236>
      kfree(mem);
    800020cc:	855e                	mv	a0,s7
    800020ce:	94ffe0ef          	jal	80000a1c <kfree>
      printf("[PID %d] Failed to read from swap slot %d\n", p->pid, pg->swap_slot);
    800020d2:	018aa603          	lw	a2,24(s5)
    800020d6:	03092583          	lw	a1,48(s2)
    800020da:	00006517          	auipc	a0,0x6
    800020de:	36650513          	addi	a0,a0,870 # 80008440 <etext+0x440>
    800020e2:	c18fe0ef          	jal	800004fa <printf>
      setkilled(p);
    800020e6:	854a                	mv	a0,s2
    800020e8:	0a8010ef          	jal	80003190 <setkilled>
      return 0;
    800020ec:	4b01                	li	s6,0
    800020ee:	6ae2                	ld	s5,24(sp)
    800020f0:	6ba2                	ld	s7,8(sp)
    800020f2:	b575                	j	80001f9e <vmfault+0x132>
      kfree(mem);
    800020f4:	855e                	mv	a0,s7
    800020f6:	927fe0ef          	jal	80000a1c <kfree>
      printf("[PID %d] Failed to map swapped-in page va=0x%lx\n", p->pid, va_page);
    800020fa:	8626                	mv	a2,s1
    800020fc:	03092583          	lw	a1,48(s2)
    80002100:	00006517          	auipc	a0,0x6
    80002104:	39850513          	addi	a0,a0,920 # 80008498 <etext+0x498>
    80002108:	bf2fe0ef          	jal	800004fa <printf>
      setkilled(p);
    8000210c:	854a                	mv	a0,s2
    8000210e:	082010ef          	jal	80003190 <setkilled>
      return 0;
    80002112:	4b01                	li	s6,0
    80002114:	6ae2                	ld	s5,24(sp)
    80002116:	6ba2                	ld	s7,8(sp)
    80002118:	6c02                	ld	s8,0(sp)
    8000211a:	b551                	j	80001f9e <vmfault+0x132>
      pte_t *pte = walk(pagetable, va_page, 0);
    8000211c:	4601                	li	a2,0
    8000211e:	85a6                	mv	a1,s1
    80002120:	8552                	mv	a0,s4
    80002122:	df5fe0ef          	jal	80000f16 <walk>
      if(pte) *pte |= PTE_D;
    80002126:	dd05                	beqz	a0,8000205e <vmfault+0x1f2>
    80002128:	611c                	ld	a5,0(a0)
    8000212a:	0807e793          	ori	a5,a5,128
    8000212e:	e11c                	sd	a5,0(a0)
    80002130:	b73d                	j	8000205e <vmfault+0x1f2>
  else if(p->stack_bottom > 0) {
    80002132:	6785                	lui	a5,0x1
    80002134:	97ca                	add	a5,a5,s2
    80002136:	2f07b783          	ld	a5,752(a5) # 12f0 <_entry-0x7fffed10>
    8000213a:	dc0789e3          	beqz	a5,80001f0c <vmfault+0xa0>
    if(va_page >= PGROUNDUP(p->data_end) && va_page < p->stack_bottom && va_page != guard){
    8000213e:	6685                	lui	a3,0x1
    80002140:	00d90733          	add	a4,s2,a3
    80002144:	2e873703          	ld	a4,744(a4)
    80002148:	16fd                	addi	a3,a3,-1 # fff <_entry-0x7ffff001>
    8000214a:	9736                	add	a4,a4,a3
    8000214c:	76fd                	lui	a3,0xfffff
    8000214e:	8f75                	and	a4,a4,a3
    80002150:	02e4f863          	bgeu	s1,a4,80002180 <vmfault+0x314>
    if(va_page > p->stack_bottom && va_page < p->sz) {
    80002154:	0097f663          	bgeu	a5,s1,80002160 <vmfault+0x2f4>
    80002158:	04893783          	ld	a5,72(s2)
    8000215c:	06f4ef63          	bltu	s1,a5,800021da <vmfault+0x36e>
    printf("[PID %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va_page, access_type);
    80002160:	86da                	mv	a3,s6
    80002162:	8626                	mv	a2,s1
    80002164:	03092583          	lw	a1,48(s2)
    80002168:	00006517          	auipc	a0,0x6
    8000216c:	21050513          	addi	a0,a0,528 # 80008378 <etext+0x378>
    80002170:	b8afe0ef          	jal	800004fa <printf>
    setkilled(p);
    80002174:	854a                	mv	a0,s2
    80002176:	01a010ef          	jal	80003190 <setkilled>
    return 0;
    8000217a:	4b01                	li	s6,0
    8000217c:	6ae2                	ld	s5,24(sp)
    8000217e:	b505                	j	80001f9e <vmfault+0x132>
    uint64 guard = p->stack_bottom - PGSIZE;
    80002180:	777d                	lui	a4,0xfffff
    80002182:	973e                	add	a4,a4,a5
    80002184:	a855                	j	80002238 <vmfault+0x3cc>
    printf("[PID %d] Failed to load page from exec at va=0x%lx\n", p->pid, va_page);
    80002186:	8626                	mv	a2,s1
    80002188:	03092583          	lw	a1,48(s2)
    8000218c:	00006517          	auipc	a0,0x6
    80002190:	37c50513          	addi	a0,a0,892 # 80008508 <etext+0x508>
    80002194:	b66fe0ef          	jal	800004fa <printf>
    setkilled(p);
    80002198:	854a                	mv	a0,s2
    8000219a:	7f7000ef          	jal	80003190 <setkilled>
    return 0;
    8000219e:	4b01                	li	s6,0
    800021a0:	6ae2                	ld	s5,24(sp)
    800021a2:	bbf5                	j	80001f9e <vmfault+0x132>
      pte_t *pte = walk(pagetable, va_page, 0);
    800021a4:	4601                	li	a2,0
    800021a6:	85a6                	mv	a1,s1
    800021a8:	8552                	mv	a0,s4
    800021aa:	d6dfe0ef          	jal	80000f16 <walk>
      if(pte) *pte |= PTE_D;
    800021ae:	da050be3          	beqz	a0,80001f64 <vmfault+0xf8>
    800021b2:	611c                	ld	a5,0(a0)
    800021b4:	0807e793          	ori	a5,a5,128
    800021b8:	e11c                	sd	a5,0(a0)
    800021ba:	b36d                	j	80001f64 <vmfault+0xf8>
  printf("[PID %d] Out of memory for va=0x%lx\n", p->pid, va_page);
    800021bc:	8626                	mv	a2,s1
    800021be:	03092583          	lw	a1,48(s2)
    800021c2:	00006517          	auipc	a0,0x6
    800021c6:	3ae50513          	addi	a0,a0,942 # 80008570 <etext+0x570>
    800021ca:	b30fe0ef          	jal	800004fa <printf>
  setkilled(p);
    800021ce:	854a                	mv	a0,s2
    800021d0:	7c1000ef          	jal	80003190 <setkilled>
  return 0;
    800021d4:	4b01                	li	s6,0
    800021d6:	6ae2                	ld	s5,24(sp)
    800021d8:	b3d9                	j	80001f9e <vmfault+0x132>
    cause = "stack";
    800021da:	00006717          	auipc	a4,0x6
    800021de:	18e70713          	addi	a4,a4,398 # 80008368 <etext+0x368>
  if(va_page >= p->text_start && va_page < PGROUNDUP(p->data_end)) {
    800021e2:	d4c4eee3          	bltu	s1,a2,80001f3e <vmfault+0xd2>
    800021e6:	6705                	lui	a4,0x1
    800021e8:	00e907b3          	add	a5,s2,a4
    800021ec:	2e87b783          	ld	a5,744(a5)
    800021f0:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    800021f2:	97ba                	add	a5,a5,a4
    800021f4:	777d                	lui	a4,0xfffff
    800021f6:	8ff9                	and	a5,a5,a4
    800021f8:	d2f4f9e3          	bgeu	s1,a5,80001f2a <vmfault+0xbe>
    printf("[PID %d] PAGEFAULT va=0x%lx access=%s cause=exec\n", p->pid, va_page, access_type);
    800021fc:	86da                	mv	a3,s6
    800021fe:	8626                	mv	a2,s1
    80002200:	03092583          	lw	a1,48(s2)
    80002204:	00006517          	auipc	a0,0x6
    80002208:	2cc50513          	addi	a0,a0,716 # 800084d0 <etext+0x4d0>
    8000220c:	aeefe0ef          	jal	800004fa <printf>
    if(load_page_from_exec(p, va_page) == 0) {
    80002210:	85a6                	mv	a1,s1
    80002212:	854a                	mv	a0,s2
    80002214:	98fff0ef          	jal	80001ba2 <load_page_from_exec>
    80002218:	f53d                	bnez	a0,80002186 <vmfault+0x31a>
      return walkaddr(pagetable, va_page);
    8000221a:	85a6                	mv	a1,s1
    8000221c:	8552                	mv	a0,s4
    8000221e:	d93fe0ef          	jal	80000fb0 <walkaddr>
    80002222:	8b2a                	mv	s6,a0
    80002224:	6ae2                	ld	s5,24(sp)
    80002226:	bba5                	j	80001f9e <vmfault+0x132>
  else if(p->stack_bottom > 0) {
    80002228:	6785                	lui	a5,0x1
    8000222a:	97ca                	add	a5,a5,s2
    8000222c:	2f07b783          	ld	a5,752(a5) # 12f0 <_entry-0x7fffed10>
    80002230:	ce0789e3          	beqz	a5,80001f22 <vmfault+0xb6>
    uint64 guard = p->stack_bottom - PGSIZE;
    80002234:	777d                	lui	a4,0xfffff
    80002236:	973e                	add	a4,a4,a5
    if(va_page >= PGROUNDUP(p->data_end) && va_page < p->stack_bottom && va_page != guard){
    80002238:	f0f4fee3          	bgeu	s1,a5,80002154 <vmfault+0x2e8>
  if(!is_valid) {
    8000223c:	f2e482e3          	beq	s1,a4,80002160 <vmfault+0x2f4>
  if(va_page >= p->text_start && va_page < PGROUNDUP(p->data_end)) {
    80002240:	fac4f3e3          	bgeu	s1,a2,800021e6 <vmfault+0x37a>
  if(p->stack_bottom > 0 && va_page > p->stack_bottom && va_page < p->sz) {
    80002244:	6785                	lui	a5,0x1
    80002246:	97ca                	add	a5,a5,s2
    80002248:	2f07b783          	ld	a5,752(a5) # 12f0 <_entry-0x7fffed10>
    cause = "heap";
    8000224c:	00006717          	auipc	a4,0x6
    80002250:	12470713          	addi	a4,a4,292 # 80008370 <etext+0x370>
  if(p->stack_bottom > 0 && va_page > p->stack_bottom && va_page < p->sz) {
    80002254:	ce97f5e3          	bgeu	a5,s1,80001f3e <vmfault+0xd2>
    80002258:	04893783          	ld	a5,72(s2)
    8000225c:	cef4f1e3          	bgeu	s1,a5,80001f3e <vmfault+0xd2>
    cause = "stack";
    80002260:	00006717          	auipc	a4,0x6
    80002264:	10870713          	addi	a4,a4,264 # 80008368 <etext+0x368>
    80002268:	b9d9                	j	80001f3e <vmfault+0xd2>

000000008000226a <copyout>:
  while(len > 0){
    8000226a:	14068c63          	beqz	a3,800023c2 <copyout+0x158>
{
    8000226e:	7159                	addi	sp,sp,-112
    80002270:	f486                	sd	ra,104(sp)
    80002272:	f0a2                	sd	s0,96(sp)
    80002274:	eca6                	sd	s1,88(sp)
    80002276:	e0d2                	sd	s4,64(sp)
    80002278:	f85a                	sd	s6,48(sp)
    8000227a:	f45e                	sd	s7,40(sp)
    8000227c:	f062                	sd	s8,32(sp)
    8000227e:	1880                	addi	s0,sp,112
    80002280:	8b2a                	mv	s6,a0
    80002282:	8bae                	mv	s7,a1
    80002284:	8c32                	mv	s8,a2
    80002286:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    80002288:	74fd                	lui	s1,0xfffff
    8000228a:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    8000228c:	57fd                	li	a5,-1
    8000228e:	83e9                	srli	a5,a5,0x1a
    80002290:	1297eb63          	bltu	a5,s1,800023c6 <copyout+0x15c>
    80002294:	e8ca                	sd	s2,80(sp)
    80002296:	e4ce                	sd	s3,72(sp)
    80002298:	fc56                	sd	s5,56(sp)
    8000229a:	ec66                	sd	s9,24(sp)
    8000229c:	e86a                	sd	s10,16(sp)
    8000229e:	e46e                	sd	s11,8(sp)
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
    800022a0:	6c85                	lui	s9,0x1
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
    800022a2:	fffc8d93          	addi	s11,s9,-1 # fff <_entry-0x7ffff001>
    if(va0 >= MAXVA)
    800022a6:	8d3e                	mv	s10,a5
    800022a8:	a85d                	j	8000235e <copyout+0xf4>
      else if(p->stack_bottom > 0) {
    800022aa:	019507b3          	add	a5,a0,s9
    800022ae:	2f07b783          	ld	a5,752(a5)
    800022b2:	c79d                	beqz	a5,800022e0 <copyout+0x76>
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
    800022b4:	01950733          	add	a4,a0,s9
    800022b8:	2e873703          	ld	a4,744(a4)
    800022bc:	976e                	add	a4,a4,s11
    800022be:	76fd                	lui	a3,0xfffff
    800022c0:	8f75                	and	a4,a4,a3
    800022c2:	18e4f263          	bgeu	s1,a4,80002446 <copyout+0x1dc>
        else if(va0 > p->stack_bottom && va0 < p->sz)
    800022c6:	1097fa63          	bgeu	a5,s1,800023da <copyout+0x170>
    800022ca:	653c                	ld	a5,72(a0)
    800022cc:	02f4e663          	bltu	s1,a5,800022f8 <copyout+0x8e>
        return -1;
    800022d0:	557d                	li	a0,-1
    800022d2:	6946                	ld	s2,80(sp)
    800022d4:	69a6                	ld	s3,72(sp)
    800022d6:	7ae2                	ld	s5,56(sp)
    800022d8:	6ce2                	ld	s9,24(sp)
    800022da:	6d42                	ld	s10,16(sp)
    800022dc:	6da2                	ld	s11,8(sp)
    800022de:	a0c9                	j	800023a0 <copyout+0x136>
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
    800022e0:	019507b3          	add	a5,a0,s9
    800022e4:	2e87b783          	ld	a5,744(a5)
    800022e8:	97ee                	add	a5,a5,s11
    800022ea:	777d                	lui	a4,0xfffff
    800022ec:	8ff9                	and	a5,a5,a4
    800022ee:	0ef4ee63          	bltu	s1,a5,800023ea <copyout+0x180>
    800022f2:	653c                	ld	a5,72(a0)
    800022f4:	10f4f363          	bgeu	s1,a5,800023fa <copyout+0x190>
        if(vmfault(pagetable, va0, 1) == 0)
    800022f8:	4605                	li	a2,1
    800022fa:	85a6                	mv	a1,s1
    800022fc:	855a                	mv	a0,s6
    800022fe:	b6fff0ef          	jal	80001e6c <vmfault>
    80002302:	10050463          	beqz	a0,8000240a <copyout+0x1a0>
        pa0 = walkaddr(pagetable, va0);
    80002306:	85a6                	mv	a1,s1
    80002308:	855a                	mv	a0,s6
    8000230a:	ca7fe0ef          	jal	80000fb0 <walkaddr>
    8000230e:	892a                	mv	s2,a0
        if(pa0 == 0)
    80002310:	10050563          	beqz	a0,8000241a <copyout+0x1b0>
    pte = walk(pagetable, va0, 0);
    80002314:	4601                	li	a2,0
    80002316:	85a6                	mv	a1,s1
    80002318:	855a                	mv	a0,s6
    8000231a:	bfdfe0ef          	jal	80000f16 <walk>
    if((*pte & PTE_W) == 0)
    8000231e:	611c                	ld	a5,0(a0)
    80002320:	0047f713          	andi	a4,a5,4
    80002324:	10070363          	beqz	a4,8000242a <copyout+0x1c0>
    *pte |= PTE_D;
    80002328:	0807e793          	ori	a5,a5,128
    8000232c:	e11c                	sd	a5,0(a0)
    n = PGSIZE - (dstva - va0);
    8000232e:	01948ab3          	add	s5,s1,s9
    80002332:	417a89b3          	sub	s3,s5,s7
    if(n > len)
    80002336:	013a7363          	bgeu	s4,s3,8000233c <copyout+0xd2>
    8000233a:	89d2                	mv	s3,s4
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000233c:	409b8533          	sub	a0,s7,s1
    80002340:	0009861b          	sext.w	a2,s3
    80002344:	85e2                	mv	a1,s8
    80002346:	954a                	add	a0,a0,s2
    80002348:	9b7fe0ef          	jal	80000cfe <memmove>
    len -= n;
    8000234c:	413a0a33          	sub	s4,s4,s3
    src += n;
    80002350:	9c4e                	add	s8,s8,s3
  while(len > 0){
    80002352:	060a0063          	beqz	s4,800023b2 <copyout+0x148>
    if(va0 >= MAXVA)
    80002356:	075d6a63          	bltu	s10,s5,800023ca <copyout+0x160>
    8000235a:	84d6                	mv	s1,s5
    8000235c:	8bd6                	mv	s7,s5
    pa0 = walkaddr(pagetable, va0);
    8000235e:	85a6                	mv	a1,s1
    80002360:	855a                	mv	a0,s6
    80002362:	c4ffe0ef          	jal	80000fb0 <walkaddr>
    80002366:	892a                	mv	s2,a0
    if(pa0 == 0){
    80002368:	f555                	bnez	a0,80002314 <copyout+0xaa>
      struct proc *p = myproc();
    8000236a:	4a2000ef          	jal	8000280c <myproc>
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
    8000236e:	019507b3          	add	a5,a0,s9
    80002372:	2d87b783          	ld	a5,728(a5)
    80002376:	f2f4eae3          	bltu	s1,a5,800022aa <copyout+0x40>
    8000237a:	019507b3          	add	a5,a0,s9
    8000237e:	2e87b783          	ld	a5,744(a5)
    80002382:	97ee                	add	a5,a5,s11
    80002384:	777d                	lui	a4,0xfffff
    80002386:	8ff9                	and	a5,a5,a4
    80002388:	0af4f963          	bgeu	s1,a5,8000243a <copyout+0x1d0>
    8000238c:	653c                	ld	a5,72(a0)
    8000238e:	f6f4e5e3          	bltu	s1,a5,800022f8 <copyout+0x8e>
        return -1;
    80002392:	557d                	li	a0,-1
    80002394:	6946                	ld	s2,80(sp)
    80002396:	69a6                	ld	s3,72(sp)
    80002398:	7ae2                	ld	s5,56(sp)
    8000239a:	6ce2                	ld	s9,24(sp)
    8000239c:	6d42                	ld	s10,16(sp)
    8000239e:	6da2                	ld	s11,8(sp)
}
    800023a0:	70a6                	ld	ra,104(sp)
    800023a2:	7406                	ld	s0,96(sp)
    800023a4:	64e6                	ld	s1,88(sp)
    800023a6:	6a06                	ld	s4,64(sp)
    800023a8:	7b42                	ld	s6,48(sp)
    800023aa:	7ba2                	ld	s7,40(sp)
    800023ac:	7c02                	ld	s8,32(sp)
    800023ae:	6165                	addi	sp,sp,112
    800023b0:	8082                	ret
  return 0;
    800023b2:	4501                	li	a0,0
    800023b4:	6946                	ld	s2,80(sp)
    800023b6:	69a6                	ld	s3,72(sp)
    800023b8:	7ae2                	ld	s5,56(sp)
    800023ba:	6ce2                	ld	s9,24(sp)
    800023bc:	6d42                	ld	s10,16(sp)
    800023be:	6da2                	ld	s11,8(sp)
    800023c0:	b7c5                	j	800023a0 <copyout+0x136>
    800023c2:	4501                	li	a0,0
}
    800023c4:	8082                	ret
      return -1;
    800023c6:	557d                	li	a0,-1
    800023c8:	bfe1                	j	800023a0 <copyout+0x136>
    800023ca:	557d                	li	a0,-1
    800023cc:	6946                	ld	s2,80(sp)
    800023ce:	69a6                	ld	s3,72(sp)
    800023d0:	7ae2                	ld	s5,56(sp)
    800023d2:	6ce2                	ld	s9,24(sp)
    800023d4:	6d42                	ld	s10,16(sp)
    800023d6:	6da2                	ld	s11,8(sp)
    800023d8:	b7e1                	j	800023a0 <copyout+0x136>
        return -1;
    800023da:	557d                	li	a0,-1
    800023dc:	6946                	ld	s2,80(sp)
    800023de:	69a6                	ld	s3,72(sp)
    800023e0:	7ae2                	ld	s5,56(sp)
    800023e2:	6ce2                	ld	s9,24(sp)
    800023e4:	6d42                	ld	s10,16(sp)
    800023e6:	6da2                	ld	s11,8(sp)
    800023e8:	bf65                	j	800023a0 <copyout+0x136>
    800023ea:	557d                	li	a0,-1
    800023ec:	6946                	ld	s2,80(sp)
    800023ee:	69a6                	ld	s3,72(sp)
    800023f0:	7ae2                	ld	s5,56(sp)
    800023f2:	6ce2                	ld	s9,24(sp)
    800023f4:	6d42                	ld	s10,16(sp)
    800023f6:	6da2                	ld	s11,8(sp)
    800023f8:	b765                	j	800023a0 <copyout+0x136>
    800023fa:	557d                	li	a0,-1
    800023fc:	6946                	ld	s2,80(sp)
    800023fe:	69a6                	ld	s3,72(sp)
    80002400:	7ae2                	ld	s5,56(sp)
    80002402:	6ce2                	ld	s9,24(sp)
    80002404:	6d42                	ld	s10,16(sp)
    80002406:	6da2                	ld	s11,8(sp)
    80002408:	bf61                	j	800023a0 <copyout+0x136>
          return -1;
    8000240a:	557d                	li	a0,-1
    8000240c:	6946                	ld	s2,80(sp)
    8000240e:	69a6                	ld	s3,72(sp)
    80002410:	7ae2                	ld	s5,56(sp)
    80002412:	6ce2                	ld	s9,24(sp)
    80002414:	6d42                	ld	s10,16(sp)
    80002416:	6da2                	ld	s11,8(sp)
    80002418:	b761                	j	800023a0 <copyout+0x136>
          return -1;
    8000241a:	557d                	li	a0,-1
    8000241c:	6946                	ld	s2,80(sp)
    8000241e:	69a6                	ld	s3,72(sp)
    80002420:	7ae2                	ld	s5,56(sp)
    80002422:	6ce2                	ld	s9,24(sp)
    80002424:	6d42                	ld	s10,16(sp)
    80002426:	6da2                	ld	s11,8(sp)
    80002428:	bfa5                	j	800023a0 <copyout+0x136>
      return -1;
    8000242a:	557d                	li	a0,-1
    8000242c:	6946                	ld	s2,80(sp)
    8000242e:	69a6                	ld	s3,72(sp)
    80002430:	7ae2                	ld	s5,56(sp)
    80002432:	6ce2                	ld	s9,24(sp)
    80002434:	6d42                	ld	s10,16(sp)
    80002436:	6da2                	ld	s11,8(sp)
    80002438:	b7a5                	j	800023a0 <copyout+0x136>
      else if(p->stack_bottom > 0) {
    8000243a:	019507b3          	add	a5,a0,s9
    8000243e:	2f07b783          	ld	a5,752(a5)
    80002442:	ea0788e3          	beqz	a5,800022f2 <copyout+0x88>
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
    80002446:	eaf4e9e3          	bltu	s1,a5,800022f8 <copyout+0x8e>
    8000244a:	bdb5                	j	800022c6 <copyout+0x5c>

000000008000244c <copyin>:
  while(len > 0){
    8000244c:	10068463          	beqz	a3,80002554 <copyin+0x108>
{
    80002450:	711d                	addi	sp,sp,-96
    80002452:	ec86                	sd	ra,88(sp)
    80002454:	e8a2                	sd	s0,80(sp)
    80002456:	e4a6                	sd	s1,72(sp)
    80002458:	e0ca                	sd	s2,64(sp)
    8000245a:	fc4e                	sd	s3,56(sp)
    8000245c:	f852                	sd	s4,48(sp)
    8000245e:	f456                	sd	s5,40(sp)
    80002460:	f05a                	sd	s6,32(sp)
    80002462:	ec5e                	sd	s7,24(sp)
    80002464:	e862                	sd	s8,16(sp)
    80002466:	e466                	sd	s9,8(sp)
    80002468:	1080                	addi	s0,sp,96
    8000246a:	8baa                	mv	s7,a0
    8000246c:	8b2e                	mv	s6,a1
    8000246e:	89b2                	mv	s3,a2
    80002470:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    80002472:	7c7d                	lui	s8,0xfffff
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
    80002474:	6a85                	lui	s5,0x1
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
    80002476:	fffa8c93          	addi	s9,s5,-1 # fff <_entry-0x7ffff001>
    8000247a:	a051                	j	800024fe <copyin+0xb2>
      else if(p->stack_bottom > 0) {
    8000247c:	015507b3          	add	a5,a0,s5
    80002480:	2f07b783          	ld	a5,752(a5)
    80002484:	c38d                	beqz	a5,800024a6 <copyin+0x5a>
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
    80002486:	01550733          	add	a4,a0,s5
    8000248a:	2e873703          	ld	a4,744(a4) # fffffffffffff2e8 <end+0xffffffff7ff93fa0>
    8000248e:	9766                	add	a4,a4,s9
    80002490:	01877733          	and	a4,a4,s8
    80002494:	0ee4f163          	bgeu	s1,a4,80002576 <copyin+0x12a>
        else if(va0 > p->stack_bottom && va0 < p->sz)
    80002498:	0c97f063          	bgeu	a5,s1,80002558 <copyin+0x10c>
    8000249c:	653c                	ld	a5,72(a0)
    8000249e:	02f4e063          	bltu	s1,a5,800024be <copyin+0x72>
        return -1;
    800024a2:	557d                	li	a0,-1
    800024a4:	a849                	j	80002536 <copyin+0xea>
      else if(va0 >= PGROUNDUP(p->data_end) && va0 < p->sz)
    800024a6:	015507b3          	add	a5,a0,s5
    800024aa:	2e87b783          	ld	a5,744(a5)
    800024ae:	97e6                	add	a5,a5,s9
    800024b0:	0187f7b3          	and	a5,a5,s8
    800024b4:	0af4e463          	bltu	s1,a5,8000255c <copyin+0x110>
    800024b8:	653c                	ld	a5,72(a0)
    800024ba:	0af4f363          	bgeu	s1,a5,80002560 <copyin+0x114>
        if(vmfault(pagetable, va0, 0) == 0)
    800024be:	4601                	li	a2,0
    800024c0:	85a6                	mv	a1,s1
    800024c2:	855e                	mv	a0,s7
    800024c4:	9a9ff0ef          	jal	80001e6c <vmfault>
    800024c8:	cd51                	beqz	a0,80002564 <copyin+0x118>
        pa0 = walkaddr(pagetable, va0);
    800024ca:	85a6                	mv	a1,s1
    800024cc:	855e                	mv	a0,s7
    800024ce:	ae3fe0ef          	jal	80000fb0 <walkaddr>
        if(pa0 == 0)
    800024d2:	c959                	beqz	a0,80002568 <copyin+0x11c>
    n = PGSIZE - (srcva - va0);
    800024d4:	41348933          	sub	s2,s1,s3
    800024d8:	9956                	add	s2,s2,s5
    if(n > len)
    800024da:	012a7363          	bgeu	s4,s2,800024e0 <copyin+0x94>
    800024de:	8952                	mv	s2,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800024e0:	409985b3          	sub	a1,s3,s1
    800024e4:	0009061b          	sext.w	a2,s2
    800024e8:	95aa                	add	a1,a1,a0
    800024ea:	855a                	mv	a0,s6
    800024ec:	813fe0ef          	jal	80000cfe <memmove>
    len -= n;
    800024f0:	412a0a33          	sub	s4,s4,s2
    dst += n;
    800024f4:	9b4a                	add	s6,s6,s2
    srcva = va0 + PGSIZE;
    800024f6:	015489b3          	add	s3,s1,s5
  while(len > 0){
    800024fa:	040a0b63          	beqz	s4,80002550 <copyin+0x104>
    va0 = PGROUNDDOWN(srcva);
    800024fe:	0189f4b3          	and	s1,s3,s8
    pa0 = walkaddr(pagetable, va0);
    80002502:	85a6                	mv	a1,s1
    80002504:	855e                	mv	a0,s7
    80002506:	aabfe0ef          	jal	80000fb0 <walkaddr>
    if(pa0 == 0){
    8000250a:	f569                	bnez	a0,800024d4 <copyin+0x88>
      struct proc *p = myproc();
    8000250c:	300000ef          	jal	8000280c <myproc>
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end) && va0 < p->sz)
    80002510:	015507b3          	add	a5,a0,s5
    80002514:	2d87b783          	ld	a5,728(a5)
    80002518:	f6f4e2e3          	bltu	s1,a5,8000247c <copyin+0x30>
    8000251c:	015507b3          	add	a5,a0,s5
    80002520:	2e87b783          	ld	a5,744(a5)
    80002524:	97e6                	add	a5,a5,s9
    80002526:	0187f7b3          	and	a5,a5,s8
    8000252a:	04f4f163          	bgeu	s1,a5,8000256c <copyin+0x120>
    8000252e:	653c                	ld	a5,72(a0)
    80002530:	f8f4e7e3          	bltu	s1,a5,800024be <copyin+0x72>
        return -1;
    80002534:	557d                	li	a0,-1
}
    80002536:	60e6                	ld	ra,88(sp)
    80002538:	6446                	ld	s0,80(sp)
    8000253a:	64a6                	ld	s1,72(sp)
    8000253c:	6906                	ld	s2,64(sp)
    8000253e:	79e2                	ld	s3,56(sp)
    80002540:	7a42                	ld	s4,48(sp)
    80002542:	7aa2                	ld	s5,40(sp)
    80002544:	7b02                	ld	s6,32(sp)
    80002546:	6be2                	ld	s7,24(sp)
    80002548:	6c42                	ld	s8,16(sp)
    8000254a:	6ca2                	ld	s9,8(sp)
    8000254c:	6125                	addi	sp,sp,96
    8000254e:	8082                	ret
  return 0;
    80002550:	4501                	li	a0,0
    80002552:	b7d5                	j	80002536 <copyin+0xea>
    80002554:	4501                	li	a0,0
}
    80002556:	8082                	ret
        return -1;
    80002558:	557d                	li	a0,-1
    8000255a:	bff1                	j	80002536 <copyin+0xea>
    8000255c:	557d                	li	a0,-1
    8000255e:	bfe1                	j	80002536 <copyin+0xea>
    80002560:	557d                	li	a0,-1
    80002562:	bfd1                	j	80002536 <copyin+0xea>
          return -1;
    80002564:	557d                	li	a0,-1
    80002566:	bfc1                	j	80002536 <copyin+0xea>
          return -1;
    80002568:	557d                	li	a0,-1
    8000256a:	b7f1                	j	80002536 <copyin+0xea>
      else if(p->stack_bottom > 0) {
    8000256c:	015507b3          	add	a5,a0,s5
    80002570:	2f07b783          	ld	a5,752(a5)
    80002574:	d3b1                	beqz	a5,800024b8 <copyin+0x6c>
        if(va0 >= PGROUNDUP(p->data_end) && va0 < p->stack_bottom)
    80002576:	f4f4e4e3          	bltu	s1,a5,800024be <copyin+0x72>
    8000257a:	bf39                	j	80002498 <copyin+0x4c>

000000008000257c <copyinstr>:
  while(got_null == 0 && max > 0){
    8000257c:	0e068e63          	beqz	a3,80002678 <copyinstr+0xfc>
{
    80002580:	715d                	addi	sp,sp,-80
    80002582:	e486                	sd	ra,72(sp)
    80002584:	e0a2                	sd	s0,64(sp)
    80002586:	fc26                	sd	s1,56(sp)
    80002588:	f84a                	sd	s2,48(sp)
    8000258a:	f44e                	sd	s3,40(sp)
    8000258c:	f052                	sd	s4,32(sp)
    8000258e:	ec56                	sd	s5,24(sp)
    80002590:	e85a                	sd	s6,16(sp)
    80002592:	e45e                	sd	s7,8(sp)
    80002594:	e062                	sd	s8,0(sp)
    80002596:	0880                	addi	s0,sp,80
    80002598:	8a2a                	mv	s4,a0
    8000259a:	8bae                	mv	s7,a1
    8000259c:	8c32                	mv	s8,a2
    8000259e:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    800025a0:	7afd                	lui	s5,0xfffff
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end)){
    800025a2:	6985                	lui	s3,0x1
    800025a4:	fff98b13          	addi	s6,s3,-1 # fff <_entry-0x7ffff001>
    800025a8:	a895                	j	8000261c <copyinstr+0xa0>
      struct proc *p = myproc();
    800025aa:	262000ef          	jal	8000280c <myproc>
      if(va0 >= p->text_start && va0 < PGROUNDUP(p->data_end)){
    800025ae:	013507b3          	add	a5,a0,s3
    800025b2:	2d87b783          	ld	a5,728(a5)
    800025b6:	0af4e763          	bltu	s1,a5,80002664 <copyinstr+0xe8>
    800025ba:	954e                	add	a0,a0,s3
    800025bc:	2e853783          	ld	a5,744(a0)
    800025c0:	97da                	add	a5,a5,s6
    800025c2:	0157f7b3          	and	a5,a5,s5
    800025c6:	0af4f163          	bgeu	s1,a5,80002668 <copyinstr+0xec>
        if(vmfault(pagetable, va0, 0) == 0)
    800025ca:	4601                	li	a2,0
    800025cc:	85a6                	mv	a1,s1
    800025ce:	8552                	mv	a0,s4
    800025d0:	89dff0ef          	jal	80001e6c <vmfault>
    800025d4:	cd41                	beqz	a0,8000266c <copyinstr+0xf0>
        pa0 = walkaddr(pagetable, va0);
    800025d6:	85a6                	mv	a1,s1
    800025d8:	8552                	mv	a0,s4
    800025da:	9d7fe0ef          	jal	80000fb0 <walkaddr>
        if(pa0 == 0)
    800025de:	e531                	bnez	a0,8000262a <copyinstr+0xae>
          return -1;
    800025e0:	557d                	li	a0,-1
    800025e2:	a039                	j	800025f0 <copyinstr+0x74>
        *dst = '\0';
    800025e4:	00078023          	sb	zero,0(a5)
    800025e8:	4785                	li	a5,1
  if(got_null){
    800025ea:	37fd                	addiw	a5,a5,-1
    800025ec:	0007851b          	sext.w	a0,a5
}
    800025f0:	60a6                	ld	ra,72(sp)
    800025f2:	6406                	ld	s0,64(sp)
    800025f4:	74e2                	ld	s1,56(sp)
    800025f6:	7942                	ld	s2,48(sp)
    800025f8:	79a2                	ld	s3,40(sp)
    800025fa:	7a02                	ld	s4,32(sp)
    800025fc:	6ae2                	ld	s5,24(sp)
    800025fe:	6b42                	ld	s6,16(sp)
    80002600:	6ba2                	ld	s7,8(sp)
    80002602:	6c02                	ld	s8,0(sp)
    80002604:	6161                	addi	sp,sp,80
    80002606:	8082                	ret
    80002608:	fff90713          	addi	a4,s2,-1
    8000260c:	972a                	add	a4,a4,a0
      --max;
    8000260e:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    80002612:	01348c33          	add	s8,s1,s3
  while(got_null == 0 && max > 0){
    80002616:	04e58563          	beq	a1,a4,80002660 <copyinstr+0xe4>
{
    8000261a:	8bbe                	mv	s7,a5
    va0 = PGROUNDDOWN(srcva);
    8000261c:	015c74b3          	and	s1,s8,s5
    pa0 = walkaddr(pagetable, va0);
    80002620:	85a6                	mv	a1,s1
    80002622:	8552                	mv	a0,s4
    80002624:	98dfe0ef          	jal	80000fb0 <walkaddr>
    if(pa0 == 0){
    80002628:	d149                	beqz	a0,800025aa <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    8000262a:	41848633          	sub	a2,s1,s8
    8000262e:	964e                	add	a2,a2,s3
    if(n > max)
    80002630:	00c97363          	bgeu	s2,a2,80002636 <copyinstr+0xba>
    80002634:	864a                	mv	a2,s2
    char *p = (char *) (pa0 + (srcva - va0));
    80002636:	409c0c33          	sub	s8,s8,s1
    8000263a:	9c2a                	add	s8,s8,a0
    while(n > 0){
    8000263c:	ca15                	beqz	a2,80002670 <copyinstr+0xf4>
    8000263e:	87de                	mv	a5,s7
    80002640:	855e                	mv	a0,s7
      if(*p == '\0'){
    80002642:	417c06b3          	sub	a3,s8,s7
    while(n > 0){
    80002646:	965e                	add	a2,a2,s7
    80002648:	85be                	mv	a1,a5
      if(*p == '\0'){
    8000264a:	00f68733          	add	a4,a3,a5
    8000264e:	00074703          	lbu	a4,0(a4)
    80002652:	db49                	beqz	a4,800025e4 <copyinstr+0x68>
        *dst = *p;
    80002654:	00e78023          	sb	a4,0(a5)
      dst++;
    80002658:	0785                	addi	a5,a5,1
    while(n > 0){
    8000265a:	fec797e3          	bne	a5,a2,80002648 <copyinstr+0xcc>
    8000265e:	b76d                	j	80002608 <copyinstr+0x8c>
    80002660:	4781                	li	a5,0
    80002662:	b761                	j	800025ea <copyinstr+0x6e>
        return -1;
    80002664:	557d                	li	a0,-1
    80002666:	b769                	j	800025f0 <copyinstr+0x74>
    80002668:	557d                	li	a0,-1
    8000266a:	b759                	j	800025f0 <copyinstr+0x74>
          return -1;
    8000266c:	557d                	li	a0,-1
    8000266e:	b749                	j	800025f0 <copyinstr+0x74>
    srcva = va0 + PGSIZE;
    80002670:	6c05                	lui	s8,0x1
    80002672:	9c26                	add	s8,s8,s1
    80002674:	87de                	mv	a5,s7
    80002676:	b755                	j	8000261a <copyinstr+0x9e>
  int got_null = 0;
    80002678:	4781                	li	a5,0
  if(got_null){
    8000267a:	37fd                	addiw	a5,a5,-1
    8000267c:	0007851b          	sext.w	a0,a5
}
    80002680:	8082                	ret

0000000080002682 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80002682:	715d                	addi	sp,sp,-80
    80002684:	e486                	sd	ra,72(sp)
    80002686:	e0a2                	sd	s0,64(sp)
    80002688:	fc26                	sd	s1,56(sp)
    8000268a:	f84a                	sd	s2,48(sp)
    8000268c:	f44e                	sd	s3,40(sp)
    8000268e:	f052                	sd	s4,32(sp)
    80002690:	ec56                	sd	s5,24(sp)
    80002692:	e85a                	sd	s6,16(sp)
    80002694:	e45e                	sd	s7,8(sp)
    80002696:	0880                	addi	s0,sp,80
    80002698:	8aaa                	mv	s5,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    8000269a:	00012497          	auipc	s1,0x12
    8000269e:	ace48493          	addi	s1,s1,-1330 # 80014168 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800026a2:	8ba6                	mv	s7,s1
    800026a4:	01b19937          	lui	s2,0x1b19
    800026a8:	e2190913          	addi	s2,s2,-479 # 1b18e21 <_entry-0x7e4e71df>
    800026ac:	0932                	slli	s2,s2,0xc
    800026ae:	e5790913          	addi	s2,s2,-425
    800026b2:	0936                	slli	s2,s2,0xd
    800026b4:	c2790913          	addi	s2,s2,-985
    800026b8:	0936                	slli	s2,s2,0xd
    800026ba:	99f90913          	addi	s2,s2,-1633
    800026be:	040009b7          	lui	s3,0x4000
    800026c2:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800026c4:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800026c6:	6a05                	lui	s4,0x1
    800026c8:	2f8a0a13          	addi	s4,s4,760 # 12f8 <_entry-0x7fffed08>
    800026cc:	0005eb17          	auipc	s6,0x5e
    800026d0:	89cb0b13          	addi	s6,s6,-1892 # 8005ff68 <tickslock>
    char *pa = kalloc();
    800026d4:	c2afe0ef          	jal	80000afe <kalloc>
    800026d8:	862a                	mv	a2,a0
    if(pa == 0)
    800026da:	cd15                	beqz	a0,80002716 <proc_mapstacks+0x94>
    uint64 va = KSTACK((int) (p - proc));
    800026dc:	417485b3          	sub	a1,s1,s7
    800026e0:	858d                	srai	a1,a1,0x3
    800026e2:	032585b3          	mul	a1,a1,s2
    800026e6:	2585                	addiw	a1,a1,1 # 1001 <_entry-0x7fffefff>
    800026e8:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800026ec:	4719                	li	a4,6
    800026ee:	6685                	lui	a3,0x1
    800026f0:	40b985b3          	sub	a1,s3,a1
    800026f4:	8556                	mv	a0,s5
    800026f6:	9a9fe0ef          	jal	8000109e <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    800026fa:	94d2                	add	s1,s1,s4
    800026fc:	fd649ce3          	bne	s1,s6,800026d4 <proc_mapstacks+0x52>
  }
}
    80002700:	60a6                	ld	ra,72(sp)
    80002702:	6406                	ld	s0,64(sp)
    80002704:	74e2                	ld	s1,56(sp)
    80002706:	7942                	ld	s2,48(sp)
    80002708:	79a2                	ld	s3,40(sp)
    8000270a:	7a02                	ld	s4,32(sp)
    8000270c:	6ae2                	ld	s5,24(sp)
    8000270e:	6b42                	ld	s6,16(sp)
    80002710:	6ba2                	ld	s7,8(sp)
    80002712:	6161                	addi	sp,sp,80
    80002714:	8082                	ret
      panic("kalloc");
    80002716:	00006517          	auipc	a0,0x6
    8000271a:	e8250513          	addi	a0,a0,-382 # 80008598 <etext+0x598>
    8000271e:	8c2fe0ef          	jal	800007e0 <panic>

0000000080002722 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80002722:	715d                	addi	sp,sp,-80
    80002724:	e486                	sd	ra,72(sp)
    80002726:	e0a2                	sd	s0,64(sp)
    80002728:	fc26                	sd	s1,56(sp)
    8000272a:	f84a                	sd	s2,48(sp)
    8000272c:	f44e                	sd	s3,40(sp)
    8000272e:	f052                	sd	s4,32(sp)
    80002730:	ec56                	sd	s5,24(sp)
    80002732:	e85a                	sd	s6,16(sp)
    80002734:	e45e                	sd	s7,8(sp)
    80002736:	0880                	addi	s0,sp,80
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80002738:	00006597          	auipc	a1,0x6
    8000273c:	e6858593          	addi	a1,a1,-408 # 800085a0 <etext+0x5a0>
    80002740:	00011517          	auipc	a0,0x11
    80002744:	5f850513          	addi	a0,a0,1528 # 80013d38 <pid_lock>
    80002748:	c06fe0ef          	jal	80000b4e <initlock>
  initlock(&wait_lock, "wait_lock");
    8000274c:	00006597          	auipc	a1,0x6
    80002750:	e5c58593          	addi	a1,a1,-420 # 800085a8 <etext+0x5a8>
    80002754:	00011517          	auipc	a0,0x11
    80002758:	5fc50513          	addi	a0,a0,1532 # 80013d50 <wait_lock>
    8000275c:	bf2fe0ef          	jal	80000b4e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002760:	00012497          	auipc	s1,0x12
    80002764:	a0848493          	addi	s1,s1,-1528 # 80014168 <proc>
      initlock(&p->lock, "proc");
    80002768:	00006b97          	auipc	s7,0x6
    8000276c:	e50b8b93          	addi	s7,s7,-432 # 800085b8 <etext+0x5b8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80002770:	8b26                	mv	s6,s1
    80002772:	01b19937          	lui	s2,0x1b19
    80002776:	e2190913          	addi	s2,s2,-479 # 1b18e21 <_entry-0x7e4e71df>
    8000277a:	0932                	slli	s2,s2,0xc
    8000277c:	e5790913          	addi	s2,s2,-425
    80002780:	0936                	slli	s2,s2,0xd
    80002782:	c2790913          	addi	s2,s2,-985
    80002786:	0936                	slli	s2,s2,0xd
    80002788:	99f90913          	addi	s2,s2,-1633
    8000278c:	040009b7          	lui	s3,0x4000
    80002790:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80002792:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80002794:	6a05                	lui	s4,0x1
    80002796:	2f8a0a13          	addi	s4,s4,760 # 12f8 <_entry-0x7fffed08>
    8000279a:	0005da97          	auipc	s5,0x5d
    8000279e:	7cea8a93          	addi	s5,s5,1998 # 8005ff68 <tickslock>
      initlock(&p->lock, "proc");
    800027a2:	85de                	mv	a1,s7
    800027a4:	8526                	mv	a0,s1
    800027a6:	ba8fe0ef          	jal	80000b4e <initlock>
      p->state = UNUSED;
    800027aa:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800027ae:	416487b3          	sub	a5,s1,s6
    800027b2:	878d                	srai	a5,a5,0x3
    800027b4:	032787b3          	mul	a5,a5,s2
    800027b8:	2785                	addiw	a5,a5,1
    800027ba:	00d7979b          	slliw	a5,a5,0xd
    800027be:	40f987b3          	sub	a5,s3,a5
    800027c2:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    800027c4:	94d2                	add	s1,s1,s4
    800027c6:	fd549ee3          	bne	s1,s5,800027a2 <procinit+0x80>
  }
}
    800027ca:	60a6                	ld	ra,72(sp)
    800027cc:	6406                	ld	s0,64(sp)
    800027ce:	74e2                	ld	s1,56(sp)
    800027d0:	7942                	ld	s2,48(sp)
    800027d2:	79a2                	ld	s3,40(sp)
    800027d4:	7a02                	ld	s4,32(sp)
    800027d6:	6ae2                	ld	s5,24(sp)
    800027d8:	6b42                	ld	s6,16(sp)
    800027da:	6ba2                	ld	s7,8(sp)
    800027dc:	6161                	addi	sp,sp,80
    800027de:	8082                	ret

00000000800027e0 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800027e0:	1141                	addi	sp,sp,-16
    800027e2:	e422                	sd	s0,8(sp)
    800027e4:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    800027e6:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800027e8:	2501                	sext.w	a0,a0
    800027ea:	6422                	ld	s0,8(sp)
    800027ec:	0141                	addi	sp,sp,16
    800027ee:	8082                	ret

00000000800027f0 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    800027f0:	1141                	addi	sp,sp,-16
    800027f2:	e422                	sd	s0,8(sp)
    800027f4:	0800                	addi	s0,sp,16
    800027f6:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800027f8:	2781                	sext.w	a5,a5
    800027fa:	079e                	slli	a5,a5,0x7
  return c;
}
    800027fc:	00011517          	auipc	a0,0x11
    80002800:	56c50513          	addi	a0,a0,1388 # 80013d68 <cpus>
    80002804:	953e                	add	a0,a0,a5
    80002806:	6422                	ld	s0,8(sp)
    80002808:	0141                	addi	sp,sp,16
    8000280a:	8082                	ret

000000008000280c <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    8000280c:	1101                	addi	sp,sp,-32
    8000280e:	ec06                	sd	ra,24(sp)
    80002810:	e822                	sd	s0,16(sp)
    80002812:	e426                	sd	s1,8(sp)
    80002814:	1000                	addi	s0,sp,32
  push_off();
    80002816:	b78fe0ef          	jal	80000b8e <push_off>
    8000281a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000281c:	2781                	sext.w	a5,a5
    8000281e:	079e                	slli	a5,a5,0x7
    80002820:	00011717          	auipc	a4,0x11
    80002824:	51870713          	addi	a4,a4,1304 # 80013d38 <pid_lock>
    80002828:	97ba                	add	a5,a5,a4
    8000282a:	7b84                	ld	s1,48(a5)
  pop_off();
    8000282c:	be6fe0ef          	jal	80000c12 <pop_off>
  return p;
}
    80002830:	8526                	mv	a0,s1
    80002832:	60e2                	ld	ra,24(sp)
    80002834:	6442                	ld	s0,16(sp)
    80002836:	64a2                	ld	s1,8(sp)
    80002838:	6105                	addi	sp,sp,32
    8000283a:	8082                	ret

000000008000283c <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000283c:	7179                	addi	sp,sp,-48
    8000283e:	f406                	sd	ra,40(sp)
    80002840:	f022                	sd	s0,32(sp)
    80002842:	ec26                	sd	s1,24(sp)
    80002844:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80002846:	fc7ff0ef          	jal	8000280c <myproc>
    8000284a:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000284c:	c1afe0ef          	jal	80000c66 <release>

  if (first) {
    80002850:	00009797          	auipc	a5,0x9
    80002854:	3907a783          	lw	a5,912(a5) # 8000bbe0 <first.1>
    80002858:	cf8d                	beqz	a5,80002892 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    8000285a:	4505                	li	a0,1
    8000285c:	6bb010ef          	jal	80004716 <fsinit>

    first = 0;
    80002860:	00009797          	auipc	a5,0x9
    80002864:	3807a023          	sw	zero,896(a5) # 8000bbe0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80002868:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    8000286c:	00006517          	auipc	a0,0x6
    80002870:	d5450513          	addi	a0,a0,-684 # 800085c0 <etext+0x5c0>
    80002874:	fca43823          	sd	a0,-48(s0)
    80002878:	fc043c23          	sd	zero,-40(s0)
    8000287c:	fd040593          	addi	a1,s0,-48
    80002880:	7a1020ef          	jal	80005820 <kexec>
    80002884:	6cbc                	ld	a5,88(s1)
    80002886:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80002888:	6cbc                	ld	a5,88(s1)
    8000288a:	7bb8                	ld	a4,112(a5)
    8000288c:	57fd                	li	a5,-1
    8000288e:	02f70d63          	beq	a4,a5,800028c8 <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80002892:	42f000ef          	jal	800034c0 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002896:	68a8                	ld	a0,80(s1)
    80002898:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    8000289a:	04000737          	lui	a4,0x4000
    8000289e:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800028a0:	0732                	slli	a4,a4,0xc
    800028a2:	00004797          	auipc	a5,0x4
    800028a6:	7fa78793          	addi	a5,a5,2042 # 8000709c <userret>
    800028aa:	00004697          	auipc	a3,0x4
    800028ae:	75668693          	addi	a3,a3,1878 # 80007000 <_trampoline>
    800028b2:	8f95                	sub	a5,a5,a3
    800028b4:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800028b6:	577d                	li	a4,-1
    800028b8:	177e                	slli	a4,a4,0x3f
    800028ba:	8d59                	or	a0,a0,a4
    800028bc:	9782                	jalr	a5
}
    800028be:	70a2                	ld	ra,40(sp)
    800028c0:	7402                	ld	s0,32(sp)
    800028c2:	64e2                	ld	s1,24(sp)
    800028c4:	6145                	addi	sp,sp,48
    800028c6:	8082                	ret
      panic("exec");
    800028c8:	00006517          	auipc	a0,0x6
    800028cc:	d0050513          	addi	a0,a0,-768 # 800085c8 <etext+0x5c8>
    800028d0:	f11fd0ef          	jal	800007e0 <panic>

00000000800028d4 <allocpid>:
{
    800028d4:	1101                	addi	sp,sp,-32
    800028d6:	ec06                	sd	ra,24(sp)
    800028d8:	e822                	sd	s0,16(sp)
    800028da:	e426                	sd	s1,8(sp)
    800028dc:	e04a                	sd	s2,0(sp)
    800028de:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800028e0:	00011917          	auipc	s2,0x11
    800028e4:	45890913          	addi	s2,s2,1112 # 80013d38 <pid_lock>
    800028e8:	854a                	mv	a0,s2
    800028ea:	ae4fe0ef          	jal	80000bce <acquire>
  pid = nextpid;
    800028ee:	00009797          	auipc	a5,0x9
    800028f2:	2f678793          	addi	a5,a5,758 # 8000bbe4 <nextpid>
    800028f6:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800028f8:	0014871b          	addiw	a4,s1,1
    800028fc:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800028fe:	854a                	mv	a0,s2
    80002900:	b66fe0ef          	jal	80000c66 <release>
}
    80002904:	8526                	mv	a0,s1
    80002906:	60e2                	ld	ra,24(sp)
    80002908:	6442                	ld	s0,16(sp)
    8000290a:	64a2                	ld	s1,8(sp)
    8000290c:	6902                	ld	s2,0(sp)
    8000290e:	6105                	addi	sp,sp,32
    80002910:	8082                	ret

0000000080002912 <proc_pagetable>:
{
    80002912:	1101                	addi	sp,sp,-32
    80002914:	ec06                	sd	ra,24(sp)
    80002916:	e822                	sd	s0,16(sp)
    80002918:	e426                	sd	s1,8(sp)
    8000291a:	e04a                	sd	s2,0(sp)
    8000291c:	1000                	addi	s0,sp,32
    8000291e:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80002920:	875fe0ef          	jal	80001194 <uvmcreate>
    80002924:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80002926:	cd05                	beqz	a0,8000295e <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80002928:	4729                	li	a4,10
    8000292a:	00004697          	auipc	a3,0x4
    8000292e:	6d668693          	addi	a3,a3,1750 # 80007000 <_trampoline>
    80002932:	6605                	lui	a2,0x1
    80002934:	040005b7          	lui	a1,0x4000
    80002938:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000293a:	05b2                	slli	a1,a1,0xc
    8000293c:	eb2fe0ef          	jal	80000fee <mappages>
    80002940:	02054663          	bltz	a0,8000296c <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80002944:	4719                	li	a4,6
    80002946:	05893683          	ld	a3,88(s2)
    8000294a:	6605                	lui	a2,0x1
    8000294c:	020005b7          	lui	a1,0x2000
    80002950:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80002952:	05b6                	slli	a1,a1,0xd
    80002954:	8526                	mv	a0,s1
    80002956:	e98fe0ef          	jal	80000fee <mappages>
    8000295a:	00054f63          	bltz	a0,80002978 <proc_pagetable+0x66>
}
    8000295e:	8526                	mv	a0,s1
    80002960:	60e2                	ld	ra,24(sp)
    80002962:	6442                	ld	s0,16(sp)
    80002964:	64a2                	ld	s1,8(sp)
    80002966:	6902                	ld	s2,0(sp)
    80002968:	6105                	addi	sp,sp,32
    8000296a:	8082                	ret
    uvmfree(pagetable, 0);
    8000296c:	4581                	li	a1,0
    8000296e:	8526                	mv	a0,s1
    80002970:	d2dfe0ef          	jal	8000169c <uvmfree>
    return 0;
    80002974:	4481                	li	s1,0
    80002976:	b7e5                	j	8000295e <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80002978:	4681                	li	a3,0
    8000297a:	4605                	li	a2,1
    8000297c:	040005b7          	lui	a1,0x4000
    80002980:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80002982:	05b2                	slli	a1,a1,0xc
    80002984:	8526                	mv	a0,s1
    80002986:	ab7fe0ef          	jal	8000143c <uvmunmap>
    uvmfree(pagetable, 0);
    8000298a:	4581                	li	a1,0
    8000298c:	8526                	mv	a0,s1
    8000298e:	d0ffe0ef          	jal	8000169c <uvmfree>
    return 0;
    80002992:	4481                	li	s1,0
    80002994:	b7e9                	j	8000295e <proc_pagetable+0x4c>

0000000080002996 <proc_freepagetable>:
{
    80002996:	1101                	addi	sp,sp,-32
    80002998:	ec06                	sd	ra,24(sp)
    8000299a:	e822                	sd	s0,16(sp)
    8000299c:	e426                	sd	s1,8(sp)
    8000299e:	e04a                	sd	s2,0(sp)
    800029a0:	1000                	addi	s0,sp,32
    800029a2:	84aa                	mv	s1,a0
    800029a4:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    800029a6:	4681                	li	a3,0
    800029a8:	4605                	li	a2,1
    800029aa:	040005b7          	lui	a1,0x4000
    800029ae:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800029b0:	05b2                	slli	a1,a1,0xc
    800029b2:	a8bfe0ef          	jal	8000143c <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    800029b6:	4681                	li	a3,0
    800029b8:	4605                	li	a2,1
    800029ba:	020005b7          	lui	a1,0x2000
    800029be:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    800029c0:	05b6                	slli	a1,a1,0xd
    800029c2:	8526                	mv	a0,s1
    800029c4:	a79fe0ef          	jal	8000143c <uvmunmap>
  uvmfree(pagetable, sz);
    800029c8:	85ca                	mv	a1,s2
    800029ca:	8526                	mv	a0,s1
    800029cc:	cd1fe0ef          	jal	8000169c <uvmfree>
}
    800029d0:	60e2                	ld	ra,24(sp)
    800029d2:	6442                	ld	s0,16(sp)
    800029d4:	64a2                	ld	s1,8(sp)
    800029d6:	6902                	ld	s2,0(sp)
    800029d8:	6105                	addi	sp,sp,32
    800029da:	8082                	ret

00000000800029dc <freeproc>:
{
    800029dc:	1101                	addi	sp,sp,-32
    800029de:	ec06                	sd	ra,24(sp)
    800029e0:	e822                	sd	s0,16(sp)
    800029e2:	e426                	sd	s1,8(sp)
    800029e4:	1000                	addi	s0,sp,32
    800029e6:	84aa                	mv	s1,a0
  if(p->trapframe)
    800029e8:	6d28                	ld	a0,88(a0)
    800029ea:	c119                	beqz	a0,800029f0 <freeproc+0x14>
    kfree((void*)p->trapframe);
    800029ec:	830fe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    800029f0:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    800029f4:	68a8                	ld	a0,80(s1)
    800029f6:	c501                	beqz	a0,800029fe <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    800029f8:	64ac                	ld	a1,72(s1)
    800029fa:	f9dff0ef          	jal	80002996 <proc_freepagetable>
  p->pagetable = 0;
    800029fe:	0404b823          	sd	zero,80(s1)
  p->num_segments = 0;
    80002a02:	2004a823          	sw	zero,528(s1)
  p->num_pages = 0;
    80002a06:	6785                	lui	a5,0x1
    80002a08:	97a6                	add	a5,a5,s1
    80002a0a:	2007ac23          	sw	zero,536(a5) # 1218 <_entry-0x7fffede8>
  p->next_seq = 1;
    80002a0e:	4705                	li	a4,1
    80002a10:	22e7b023          	sd	a4,544(a5)
  p->sz = 0;
    80002a14:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80002a18:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80002a1c:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80002a20:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80002a24:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80002a28:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80002a2c:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80002a30:	0004ac23          	sw	zero,24(s1)
}
    80002a34:	60e2                	ld	ra,24(sp)
    80002a36:	6442                	ld	s0,16(sp)
    80002a38:	64a2                	ld	s1,8(sp)
    80002a3a:	6105                	addi	sp,sp,32
    80002a3c:	8082                	ret

0000000080002a3e <allocproc>:
{
    80002a3e:	7179                	addi	sp,sp,-48
    80002a40:	f406                	sd	ra,40(sp)
    80002a42:	f022                	sd	s0,32(sp)
    80002a44:	ec26                	sd	s1,24(sp)
    80002a46:	e84a                	sd	s2,16(sp)
    80002a48:	e44e                	sd	s3,8(sp)
    80002a4a:	1800                	addi	s0,sp,48
  for(p = proc; p < &proc[NPROC]; p++) {
    80002a4c:	00011497          	auipc	s1,0x11
    80002a50:	71c48493          	addi	s1,s1,1820 # 80014168 <proc>
    80002a54:	6905                	lui	s2,0x1
    80002a56:	2f890913          	addi	s2,s2,760 # 12f8 <_entry-0x7fffed08>
    80002a5a:	0005d997          	auipc	s3,0x5d
    80002a5e:	50e98993          	addi	s3,s3,1294 # 8005ff68 <tickslock>
    acquire(&p->lock);
    80002a62:	8526                	mv	a0,s1
    80002a64:	96afe0ef          	jal	80000bce <acquire>
    if(p->state == UNUSED) {
    80002a68:	4c9c                	lw	a5,24(s1)
    80002a6a:	cb89                	beqz	a5,80002a7c <allocproc+0x3e>
      release(&p->lock);
    80002a6c:	8526                	mv	a0,s1
    80002a6e:	9f8fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002a72:	94ca                	add	s1,s1,s2
    80002a74:	ff3497e3          	bne	s1,s3,80002a62 <allocproc+0x24>
  return 0;
    80002a78:	4481                	li	s1,0
    80002a7a:	a885                	j	80002aea <allocproc+0xac>
  p->pid = allocpid();
    80002a7c:	e59ff0ef          	jal	800028d4 <allocpid>
    80002a80:	d888                	sw	a0,48(s1)
  p->state = USED;
    80002a82:	4785                	li	a5,1
    80002a84:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80002a86:	878fe0ef          	jal	80000afe <kalloc>
    80002a8a:	892a                	mv	s2,a0
    80002a8c:	eca8                	sd	a0,88(s1)
    80002a8e:	c535                	beqz	a0,80002afa <allocproc+0xbc>
  p->pagetable = proc_pagetable(p);
    80002a90:	8526                	mv	a0,s1
    80002a92:	e81ff0ef          	jal	80002912 <proc_pagetable>
    80002a96:	892a                	mv	s2,a0
    80002a98:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80002a9a:	c925                	beqz	a0,80002b0a <allocproc+0xcc>
  p->exec_inode = 0;
    80002a9c:	1604b423          	sd	zero,360(s1)
  p->num_segments = 0;
    80002aa0:	2004a823          	sw	zero,528(s1)
  p->num_pages = 0;
    80002aa4:	6905                	lui	s2,0x1
    80002aa6:	012487b3          	add	a5,s1,s2
    80002aaa:	2007ac23          	sw	zero,536(a5)
  p->next_seq = 1;
    80002aae:	4705                	li	a4,1
    80002ab0:	22e7b023          	sd	a4,544(a5)
  p->swapfile = 0;
    80002ab4:	2207b423          	sd	zero,552(a5)
  p->swappath[0] = '\0';
    80002ab8:	22078823          	sb	zero,560(a5)
  p->text_start = 0;
    80002abc:	2c07bc23          	sd	zero,728(a5)
  p->text_end = 0;
    80002ac0:	2e07b023          	sd	zero,736(a5)
  p->data_end = 0;
    80002ac4:	2e07b423          	sd	zero,744(a5)
  p->stack_bottom = 0;
    80002ac8:	2e07b823          	sd	zero,752(a5)
  memset(&p->context, 0, sizeof(p->context));
    80002acc:	07000613          	li	a2,112
    80002ad0:	4581                	li	a1,0
    80002ad2:	06048513          	addi	a0,s1,96
    80002ad6:	9ccfe0ef          	jal	80000ca2 <memset>
  p->context.ra = (uint64)forkret;
    80002ada:	00000797          	auipc	a5,0x0
    80002ade:	d6278793          	addi	a5,a5,-670 # 8000283c <forkret>
    80002ae2:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80002ae4:	60bc                	ld	a5,64(s1)
    80002ae6:	97ca                	add	a5,a5,s2
    80002ae8:	f4bc                	sd	a5,104(s1)
}
    80002aea:	8526                	mv	a0,s1
    80002aec:	70a2                	ld	ra,40(sp)
    80002aee:	7402                	ld	s0,32(sp)
    80002af0:	64e2                	ld	s1,24(sp)
    80002af2:	6942                	ld	s2,16(sp)
    80002af4:	69a2                	ld	s3,8(sp)
    80002af6:	6145                	addi	sp,sp,48
    80002af8:	8082                	ret
    freeproc(p);
    80002afa:	8526                	mv	a0,s1
    80002afc:	ee1ff0ef          	jal	800029dc <freeproc>
    release(&p->lock);
    80002b00:	8526                	mv	a0,s1
    80002b02:	964fe0ef          	jal	80000c66 <release>
    return 0;
    80002b06:	84ca                	mv	s1,s2
    80002b08:	b7cd                	j	80002aea <allocproc+0xac>
    freeproc(p);
    80002b0a:	8526                	mv	a0,s1
    80002b0c:	ed1ff0ef          	jal	800029dc <freeproc>
    release(&p->lock);
    80002b10:	8526                	mv	a0,s1
    80002b12:	954fe0ef          	jal	80000c66 <release>
    return 0;
    80002b16:	84ca                	mv	s1,s2
    80002b18:	bfc9                	j	80002aea <allocproc+0xac>

0000000080002b1a <userinit>:
{
    80002b1a:	1101                	addi	sp,sp,-32
    80002b1c:	ec06                	sd	ra,24(sp)
    80002b1e:	e822                	sd	s0,16(sp)
    80002b20:	e426                	sd	s1,8(sp)
    80002b22:	1000                	addi	s0,sp,32
  p = allocproc();
    80002b24:	f1bff0ef          	jal	80002a3e <allocproc>
    80002b28:	84aa                	mv	s1,a0
  initproc = p;
    80002b2a:	00009797          	auipc	a5,0x9
    80002b2e:	10a7b323          	sd	a0,262(a5) # 8000bc30 <initproc>
  p->cwd = namei("/");
    80002b32:	00006517          	auipc	a0,0x6
    80002b36:	a9e50513          	addi	a0,a0,-1378 # 800085d0 <etext+0x5d0>
    80002b3a:	0fe020ef          	jal	80004c38 <namei>
    80002b3e:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80002b42:	478d                	li	a5,3
    80002b44:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80002b46:	8526                	mv	a0,s1
    80002b48:	91efe0ef          	jal	80000c66 <release>
}
    80002b4c:	60e2                	ld	ra,24(sp)
    80002b4e:	6442                	ld	s0,16(sp)
    80002b50:	64a2                	ld	s1,8(sp)
    80002b52:	6105                	addi	sp,sp,32
    80002b54:	8082                	ret

0000000080002b56 <growproc>:
{
    80002b56:	1101                	addi	sp,sp,-32
    80002b58:	ec06                	sd	ra,24(sp)
    80002b5a:	e822                	sd	s0,16(sp)
    80002b5c:	e426                	sd	s1,8(sp)
    80002b5e:	e04a                	sd	s2,0(sp)
    80002b60:	1000                	addi	s0,sp,32
    80002b62:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002b64:	ca9ff0ef          	jal	8000280c <myproc>
    80002b68:	892a                	mv	s2,a0
  sz = p->sz;
    80002b6a:	652c                	ld	a1,72(a0)
  if(n > 0){
    80002b6c:	02905963          	blez	s1,80002b9e <growproc+0x48>
    if(sz + n > TRAPFRAME) {
    80002b70:	00b48633          	add	a2,s1,a1
    80002b74:	020007b7          	lui	a5,0x2000
    80002b78:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80002b7a:	07b6                	slli	a5,a5,0xd
    80002b7c:	02c7ea63          	bltu	a5,a2,80002bb0 <growproc+0x5a>
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80002b80:	4691                	li	a3,4
    80002b82:	6928                	ld	a0,80(a0)
    80002b84:	999fe0ef          	jal	8000151c <uvmalloc>
    80002b88:	85aa                	mv	a1,a0
    80002b8a:	c50d                	beqz	a0,80002bb4 <growproc+0x5e>
  p->sz = sz;
    80002b8c:	04b93423          	sd	a1,72(s2) # 1048 <_entry-0x7fffefb8>
  return 0;
    80002b90:	4501                	li	a0,0
}
    80002b92:	60e2                	ld	ra,24(sp)
    80002b94:	6442                	ld	s0,16(sp)
    80002b96:	64a2                	ld	s1,8(sp)
    80002b98:	6902                	ld	s2,0(sp)
    80002b9a:	6105                	addi	sp,sp,32
    80002b9c:	8082                	ret
  } else if(n < 0){
    80002b9e:	fe04d7e3          	bgez	s1,80002b8c <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80002ba2:	00b48633          	add	a2,s1,a1
    80002ba6:	6928                	ld	a0,80(a0)
    80002ba8:	931fe0ef          	jal	800014d8 <uvmdealloc>
    80002bac:	85aa                	mv	a1,a0
    80002bae:	bff9                	j	80002b8c <growproc+0x36>
      return -1;
    80002bb0:	557d                	li	a0,-1
    80002bb2:	b7c5                	j	80002b92 <growproc+0x3c>
      return -1;
    80002bb4:	557d                	li	a0,-1
    80002bb6:	bff1                	j	80002b92 <growproc+0x3c>

0000000080002bb8 <kfork>:
{
    80002bb8:	7139                	addi	sp,sp,-64
    80002bba:	fc06                	sd	ra,56(sp)
    80002bbc:	f822                	sd	s0,48(sp)
    80002bbe:	f04a                	sd	s2,32(sp)
    80002bc0:	e852                	sd	s4,16(sp)
    80002bc2:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80002bc4:	c49ff0ef          	jal	8000280c <myproc>
    80002bc8:	8a2a                	mv	s4,a0
  if((np = allocproc()) == 0){
    80002bca:	e75ff0ef          	jal	80002a3e <allocproc>
    80002bce:	1a050463          	beqz	a0,80002d76 <kfork+0x1be>
    80002bd2:	ec4e                	sd	s3,24(sp)
    80002bd4:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80002bd6:	048a3603          	ld	a2,72(s4)
    80002bda:	692c                	ld	a1,80(a0)
    80002bdc:	050a3503          	ld	a0,80(s4)
    80002be0:	aeffe0ef          	jal	800016ce <uvmcopy>
    80002be4:	04054a63          	bltz	a0,80002c38 <kfork+0x80>
    80002be8:	f426                	sd	s1,40(sp)
    80002bea:	e456                	sd	s5,8(sp)
  np->sz = p->sz;
    80002bec:	048a3783          	ld	a5,72(s4)
    80002bf0:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80002bf4:	058a3683          	ld	a3,88(s4)
    80002bf8:	87b6                	mv	a5,a3
    80002bfa:	0589b703          	ld	a4,88(s3)
    80002bfe:	12068693          	addi	a3,a3,288
    80002c02:	0007b803          	ld	a6,0(a5)
    80002c06:	6788                	ld	a0,8(a5)
    80002c08:	6b8c                	ld	a1,16(a5)
    80002c0a:	6f90                	ld	a2,24(a5)
    80002c0c:	01073023          	sd	a6,0(a4)
    80002c10:	e708                	sd	a0,8(a4)
    80002c12:	eb0c                	sd	a1,16(a4)
    80002c14:	ef10                	sd	a2,24(a4)
    80002c16:	02078793          	addi	a5,a5,32
    80002c1a:	02070713          	addi	a4,a4,32
    80002c1e:	fed792e3          	bne	a5,a3,80002c02 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80002c22:	0589b783          	ld	a5,88(s3)
    80002c26:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80002c2a:	0d0a0493          	addi	s1,s4,208
    80002c2e:	0d098913          	addi	s2,s3,208
    80002c32:	150a0a93          	addi	s5,s4,336
    80002c36:	a831                	j	80002c52 <kfork+0x9a>
    freeproc(np);
    80002c38:	854e                	mv	a0,s3
    80002c3a:	da3ff0ef          	jal	800029dc <freeproc>
    release(&np->lock);
    80002c3e:	854e                	mv	a0,s3
    80002c40:	826fe0ef          	jal	80000c66 <release>
    return -1;
    80002c44:	597d                	li	s2,-1
    80002c46:	69e2                	ld	s3,24(sp)
    80002c48:	a205                	j	80002d68 <kfork+0x1b0>
  for(i = 0; i < NOFILE; i++)
    80002c4a:	04a1                	addi	s1,s1,8
    80002c4c:	0921                	addi	s2,s2,8
    80002c4e:	01548963          	beq	s1,s5,80002c60 <kfork+0xa8>
    if(p->ofile[i])
    80002c52:	6088                	ld	a0,0(s1)
    80002c54:	d97d                	beqz	a0,80002c4a <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80002c56:	57c020ef          	jal	800051d2 <filedup>
    80002c5a:	00a93023          	sd	a0,0(s2)
    80002c5e:	b7f5                	j	80002c4a <kfork+0x92>
  np->cwd = idup(p->cwd);
    80002c60:	150a3503          	ld	a0,336(s4)
    80002c64:	788010ef          	jal	800043ec <idup>
    80002c68:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80002c6c:	4641                	li	a2,16
    80002c6e:	158a0593          	addi	a1,s4,344
    80002c72:	15898513          	addi	a0,s3,344
    80002c76:	96afe0ef          	jal	80000de0 <safestrcpy>
  np->num_segments = p->num_segments;
    80002c7a:	210a2783          	lw	a5,528(s4)
    80002c7e:	20f9a823          	sw	a5,528(s3)
  for(int si = 0; si < p->num_segments; si++)
    80002c82:	210a2783          	lw	a5,528(s4)
    80002c86:	02f05e63          	blez	a5,80002cc2 <kfork+0x10a>
    80002c8a:	170a0713          	addi	a4,s4,368
    80002c8e:	17098793          	addi	a5,s3,368
    80002c92:	4681                	li	a3,0
    np->segments[si] = p->segments[si];
    80002c94:	00073883          	ld	a7,0(a4)
    80002c98:	00873803          	ld	a6,8(a4)
    80002c9c:	6b08                	ld	a0,16(a4)
    80002c9e:	6f0c                	ld	a1,24(a4)
    80002ca0:	7310                	ld	a2,32(a4)
    80002ca2:	0117b023          	sd	a7,0(a5)
    80002ca6:	0107b423          	sd	a6,8(a5)
    80002caa:	eb88                	sd	a0,16(a5)
    80002cac:	ef8c                	sd	a1,24(a5)
    80002cae:	f390                	sd	a2,32(a5)
  for(int si = 0; si < p->num_segments; si++)
    80002cb0:	2685                	addiw	a3,a3,1
    80002cb2:	02870713          	addi	a4,a4,40
    80002cb6:	02878793          	addi	a5,a5,40
    80002cba:	210a2603          	lw	a2,528(s4)
    80002cbe:	fcc6cbe3          	blt	a3,a2,80002c94 <kfork+0xdc>
  np->text_start = p->text_start;
    80002cc2:	6785                	lui	a5,0x1
    80002cc4:	00fa0733          	add	a4,s4,a5
    80002cc8:	2d873683          	ld	a3,728(a4)
    80002ccc:	97ce                	add	a5,a5,s3
    80002cce:	2cd7bc23          	sd	a3,728(a5) # 12d8 <_entry-0x7fffed28>
  np->text_end = p->text_end;
    80002cd2:	2e073683          	ld	a3,736(a4)
    80002cd6:	2ed7b023          	sd	a3,736(a5)
  np->data_end = p->data_end;
    80002cda:	2e873683          	ld	a3,744(a4)
    80002cde:	2ed7b423          	sd	a3,744(a5)
  np->stack_bottom = p->stack_bottom;
    80002ce2:	2f073683          	ld	a3,752(a4)
    80002ce6:	2ed7b823          	sd	a3,752(a5)
  np->next_seq = p->next_seq;
    80002cea:	22073703          	ld	a4,544(a4)
    80002cee:	22e7b023          	sd	a4,544(a5)
  np->num_pages = 0;
    80002cf2:	2007ac23          	sw	zero,536(a5)
  if(p->exec_inode)
    80002cf6:	168a3503          	ld	a0,360(s4)
    80002cfa:	c119                	beqz	a0,80002d00 <kfork+0x148>
    np->exec_inode = idup(p->exec_inode);
    80002cfc:	6f0010ef          	jal	800043ec <idup>
    80002d00:	16a9b423          	sd	a0,360(s3)
  np->swapfile = 0;
    80002d04:	6785                	lui	a5,0x1
    80002d06:	97ce                	add	a5,a5,s3
    80002d08:	2207b423          	sd	zero,552(a5) # 1228 <_entry-0x7fffedd8>
  np->swappath[0] = '\0';
    80002d0c:	22078823          	sb	zero,560(a5)
  np->swap_used = 0;
    80002d10:	2c07a823          	sw	zero,720(a5)
  for(int bi = 0; bi < MAX_SWAP_SLOTS/8; bi++)
    80002d14:	6785                	lui	a5,0x1
    80002d16:	25078793          	addi	a5,a5,592 # 1250 <_entry-0x7fffedb0>
    80002d1a:	97ce                	add	a5,a5,s3
    80002d1c:	6705                	lui	a4,0x1
    80002d1e:	2d070713          	addi	a4,a4,720 # 12d0 <_entry-0x7fffed30>
    80002d22:	974e                	add	a4,a4,s3
    np->swap_bitmap[bi] = 0;
    80002d24:	00078023          	sb	zero,0(a5)
  for(int bi = 0; bi < MAX_SWAP_SLOTS/8; bi++)
    80002d28:	0785                	addi	a5,a5,1
    80002d2a:	fef71de3          	bne	a4,a5,80002d24 <kfork+0x16c>
  pid = np->pid;
    80002d2e:	0309a903          	lw	s2,48(s3)
  release(&np->lock);
    80002d32:	854e                	mv	a0,s3
    80002d34:	f33fd0ef          	jal	80000c66 <release>
  acquire(&wait_lock);
    80002d38:	00011497          	auipc	s1,0x11
    80002d3c:	01848493          	addi	s1,s1,24 # 80013d50 <wait_lock>
    80002d40:	8526                	mv	a0,s1
    80002d42:	e8dfd0ef          	jal	80000bce <acquire>
  np->parent = p;
    80002d46:	0349bc23          	sd	s4,56(s3)
  release(&wait_lock);
    80002d4a:	8526                	mv	a0,s1
    80002d4c:	f1bfd0ef          	jal	80000c66 <release>
  acquire(&np->lock);
    80002d50:	854e                	mv	a0,s3
    80002d52:	e7dfd0ef          	jal	80000bce <acquire>
  np->state = RUNNABLE;
    80002d56:	478d                	li	a5,3
    80002d58:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80002d5c:	854e                	mv	a0,s3
    80002d5e:	f09fd0ef          	jal	80000c66 <release>
  return pid;
    80002d62:	74a2                	ld	s1,40(sp)
    80002d64:	69e2                	ld	s3,24(sp)
    80002d66:	6aa2                	ld	s5,8(sp)
}
    80002d68:	854a                	mv	a0,s2
    80002d6a:	70e2                	ld	ra,56(sp)
    80002d6c:	7442                	ld	s0,48(sp)
    80002d6e:	7902                	ld	s2,32(sp)
    80002d70:	6a42                	ld	s4,16(sp)
    80002d72:	6121                	addi	sp,sp,64
    80002d74:	8082                	ret
    return -1;
    80002d76:	597d                	li	s2,-1
    80002d78:	bfc5                	j	80002d68 <kfork+0x1b0>

0000000080002d7a <scheduler>:
{
    80002d7a:	711d                	addi	sp,sp,-96
    80002d7c:	ec86                	sd	ra,88(sp)
    80002d7e:	e8a2                	sd	s0,80(sp)
    80002d80:	e4a6                	sd	s1,72(sp)
    80002d82:	e0ca                	sd	s2,64(sp)
    80002d84:	fc4e                	sd	s3,56(sp)
    80002d86:	f852                	sd	s4,48(sp)
    80002d88:	f456                	sd	s5,40(sp)
    80002d8a:	f05a                	sd	s6,32(sp)
    80002d8c:	ec5e                	sd	s7,24(sp)
    80002d8e:	e862                	sd	s8,16(sp)
    80002d90:	e466                	sd	s9,8(sp)
    80002d92:	1080                	addi	s0,sp,96
    80002d94:	8792                	mv	a5,tp
  int id = r_tp();
    80002d96:	2781                	sext.w	a5,a5
  c->proc = 0;
    80002d98:	00779c13          	slli	s8,a5,0x7
    80002d9c:	00011717          	auipc	a4,0x11
    80002da0:	f9c70713          	addi	a4,a4,-100 # 80013d38 <pid_lock>
    80002da4:	9762                	add	a4,a4,s8
    80002da6:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80002daa:	00011717          	auipc	a4,0x11
    80002dae:	fc670713          	addi	a4,a4,-58 # 80013d70 <cpus+0x8>
    80002db2:	9c3a                	add	s8,s8,a4
        p->state = RUNNING;
    80002db4:	4c91                	li	s9,4
        c->proc = p;
    80002db6:	079e                	slli	a5,a5,0x7
    80002db8:	00011a97          	auipc	s5,0x11
    80002dbc:	f80a8a93          	addi	s5,s5,-128 # 80013d38 <pid_lock>
    80002dc0:	9abe                	add	s5,s5,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    80002dc2:	6985                	lui	s3,0x1
    80002dc4:	2f898993          	addi	s3,s3,760 # 12f8 <_entry-0x7fffed08>
    80002dc8:	0005da17          	auipc	s4,0x5d
    80002dcc:	1a0a0a13          	addi	s4,s4,416 # 8005ff68 <tickslock>
    80002dd0:	a835                	j	80002e0c <scheduler+0x92>
      release(&p->lock);
    80002dd2:	8526                	mv	a0,s1
    80002dd4:	e93fd0ef          	jal	80000c66 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80002dd8:	94ce                	add	s1,s1,s3
    80002dda:	03448563          	beq	s1,s4,80002e04 <scheduler+0x8a>
      acquire(&p->lock);
    80002dde:	8526                	mv	a0,s1
    80002de0:	deffd0ef          	jal	80000bce <acquire>
      if(p->state == RUNNABLE) {
    80002de4:	4c9c                	lw	a5,24(s1)
    80002de6:	ff2796e3          	bne	a5,s2,80002dd2 <scheduler+0x58>
        p->state = RUNNING;
    80002dea:	0194ac23          	sw	s9,24(s1)
        c->proc = p;
    80002dee:	029ab823          	sd	s1,48(s5)
        swtch(&c->context, &p->context);
    80002df2:	06048593          	addi	a1,s1,96
    80002df6:	8562                	mv	a0,s8
    80002df8:	622000ef          	jal	8000341a <swtch>
        c->proc = 0;
    80002dfc:	020ab823          	sd	zero,48(s5)
        found = 1;
    80002e00:	8b5e                	mv	s6,s7
    80002e02:	bfc1                	j	80002dd2 <scheduler+0x58>
    if(found == 0) {
    80002e04:	000b1463          	bnez	s6,80002e0c <scheduler+0x92>
      asm volatile("wfi");
    80002e08:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002e0c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002e10:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002e14:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002e18:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002e1c:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002e1e:	10079073          	csrw	sstatus,a5
    int found = 0;
    80002e22:	4b01                	li	s6,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80002e24:	00011497          	auipc	s1,0x11
    80002e28:	34448493          	addi	s1,s1,836 # 80014168 <proc>
      if(p->state == RUNNABLE) {
    80002e2c:	490d                	li	s2,3
        found = 1;
    80002e2e:	4b85                	li	s7,1
    80002e30:	b77d                	j	80002dde <scheduler+0x64>

0000000080002e32 <sched>:
{
    80002e32:	7179                	addi	sp,sp,-48
    80002e34:	f406                	sd	ra,40(sp)
    80002e36:	f022                	sd	s0,32(sp)
    80002e38:	ec26                	sd	s1,24(sp)
    80002e3a:	e84a                	sd	s2,16(sp)
    80002e3c:	e44e                	sd	s3,8(sp)
    80002e3e:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80002e40:	9cdff0ef          	jal	8000280c <myproc>
    80002e44:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80002e46:	d1ffd0ef          	jal	80000b64 <holding>
    80002e4a:	c92d                	beqz	a0,80002ebc <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002e4c:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002e4e:	2781                	sext.w	a5,a5
    80002e50:	079e                	slli	a5,a5,0x7
    80002e52:	00011717          	auipc	a4,0x11
    80002e56:	ee670713          	addi	a4,a4,-282 # 80013d38 <pid_lock>
    80002e5a:	97ba                	add	a5,a5,a4
    80002e5c:	0a87a703          	lw	a4,168(a5)
    80002e60:	4785                	li	a5,1
    80002e62:	06f71363          	bne	a4,a5,80002ec8 <sched+0x96>
  if(p->state == RUNNING)
    80002e66:	4c98                	lw	a4,24(s1)
    80002e68:	4791                	li	a5,4
    80002e6a:	06f70563          	beq	a4,a5,80002ed4 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002e6e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002e72:	8b89                	andi	a5,a5,2
  if(intr_get())
    80002e74:	e7b5                	bnez	a5,80002ee0 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002e76:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002e78:	00011917          	auipc	s2,0x11
    80002e7c:	ec090913          	addi	s2,s2,-320 # 80013d38 <pid_lock>
    80002e80:	2781                	sext.w	a5,a5
    80002e82:	079e                	slli	a5,a5,0x7
    80002e84:	97ca                	add	a5,a5,s2
    80002e86:	0ac7a983          	lw	s3,172(a5)
    80002e8a:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002e8c:	2781                	sext.w	a5,a5
    80002e8e:	079e                	slli	a5,a5,0x7
    80002e90:	00011597          	auipc	a1,0x11
    80002e94:	ee058593          	addi	a1,a1,-288 # 80013d70 <cpus+0x8>
    80002e98:	95be                	add	a1,a1,a5
    80002e9a:	06048513          	addi	a0,s1,96
    80002e9e:	57c000ef          	jal	8000341a <swtch>
    80002ea2:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002ea4:	2781                	sext.w	a5,a5
    80002ea6:	079e                	slli	a5,a5,0x7
    80002ea8:	993e                	add	s2,s2,a5
    80002eaa:	0b392623          	sw	s3,172(s2)
}
    80002eae:	70a2                	ld	ra,40(sp)
    80002eb0:	7402                	ld	s0,32(sp)
    80002eb2:	64e2                	ld	s1,24(sp)
    80002eb4:	6942                	ld	s2,16(sp)
    80002eb6:	69a2                	ld	s3,8(sp)
    80002eb8:	6145                	addi	sp,sp,48
    80002eba:	8082                	ret
    panic("sched p->lock");
    80002ebc:	00005517          	auipc	a0,0x5
    80002ec0:	71c50513          	addi	a0,a0,1820 # 800085d8 <etext+0x5d8>
    80002ec4:	91dfd0ef          	jal	800007e0 <panic>
    panic("sched locks");
    80002ec8:	00005517          	auipc	a0,0x5
    80002ecc:	72050513          	addi	a0,a0,1824 # 800085e8 <etext+0x5e8>
    80002ed0:	911fd0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    80002ed4:	00005517          	auipc	a0,0x5
    80002ed8:	72450513          	addi	a0,a0,1828 # 800085f8 <etext+0x5f8>
    80002edc:	905fd0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    80002ee0:	00005517          	auipc	a0,0x5
    80002ee4:	72850513          	addi	a0,a0,1832 # 80008608 <etext+0x608>
    80002ee8:	8f9fd0ef          	jal	800007e0 <panic>

0000000080002eec <yield>:
{
    80002eec:	1101                	addi	sp,sp,-32
    80002eee:	ec06                	sd	ra,24(sp)
    80002ef0:	e822                	sd	s0,16(sp)
    80002ef2:	e426                	sd	s1,8(sp)
    80002ef4:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002ef6:	917ff0ef          	jal	8000280c <myproc>
    80002efa:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002efc:	cd3fd0ef          	jal	80000bce <acquire>
  p->state = RUNNABLE;
    80002f00:	478d                	li	a5,3
    80002f02:	cc9c                	sw	a5,24(s1)
  sched();
    80002f04:	f2fff0ef          	jal	80002e32 <sched>
  release(&p->lock);
    80002f08:	8526                	mv	a0,s1
    80002f0a:	d5dfd0ef          	jal	80000c66 <release>
}
    80002f0e:	60e2                	ld	ra,24(sp)
    80002f10:	6442                	ld	s0,16(sp)
    80002f12:	64a2                	ld	s1,8(sp)
    80002f14:	6105                	addi	sp,sp,32
    80002f16:	8082                	ret

0000000080002f18 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80002f18:	7179                	addi	sp,sp,-48
    80002f1a:	f406                	sd	ra,40(sp)
    80002f1c:	f022                	sd	s0,32(sp)
    80002f1e:	ec26                	sd	s1,24(sp)
    80002f20:	e84a                	sd	s2,16(sp)
    80002f22:	e44e                	sd	s3,8(sp)
    80002f24:	1800                	addi	s0,sp,48
    80002f26:	89aa                	mv	s3,a0
    80002f28:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002f2a:	8e3ff0ef          	jal	8000280c <myproc>
    80002f2e:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80002f30:	c9ffd0ef          	jal	80000bce <acquire>
  release(lk);
    80002f34:	854a                	mv	a0,s2
    80002f36:	d31fd0ef          	jal	80000c66 <release>

  // Go to sleep.
  p->chan = chan;
    80002f3a:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002f3e:	4789                	li	a5,2
    80002f40:	cc9c                	sw	a5,24(s1)

  sched();
    80002f42:	ef1ff0ef          	jal	80002e32 <sched>

  // Tidy up.
  p->chan = 0;
    80002f46:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002f4a:	8526                	mv	a0,s1
    80002f4c:	d1bfd0ef          	jal	80000c66 <release>
  acquire(lk);
    80002f50:	854a                	mv	a0,s2
    80002f52:	c7dfd0ef          	jal	80000bce <acquire>
}
    80002f56:	70a2                	ld	ra,40(sp)
    80002f58:	7402                	ld	s0,32(sp)
    80002f5a:	64e2                	ld	s1,24(sp)
    80002f5c:	6942                	ld	s2,16(sp)
    80002f5e:	69a2                	ld	s3,8(sp)
    80002f60:	6145                	addi	sp,sp,48
    80002f62:	8082                	ret

0000000080002f64 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80002f64:	7139                	addi	sp,sp,-64
    80002f66:	fc06                	sd	ra,56(sp)
    80002f68:	f822                	sd	s0,48(sp)
    80002f6a:	f426                	sd	s1,40(sp)
    80002f6c:	f04a                	sd	s2,32(sp)
    80002f6e:	ec4e                	sd	s3,24(sp)
    80002f70:	e852                	sd	s4,16(sp)
    80002f72:	e456                	sd	s5,8(sp)
    80002f74:	e05a                	sd	s6,0(sp)
    80002f76:	0080                	addi	s0,sp,64
    80002f78:	8aaa                	mv	s5,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80002f7a:	00011497          	auipc	s1,0x11
    80002f7e:	1ee48493          	addi	s1,s1,494 # 80014168 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80002f82:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002f84:	4b0d                	li	s6,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80002f86:	6905                	lui	s2,0x1
    80002f88:	2f890913          	addi	s2,s2,760 # 12f8 <_entry-0x7fffed08>
    80002f8c:	0005d997          	auipc	s3,0x5d
    80002f90:	fdc98993          	addi	s3,s3,-36 # 8005ff68 <tickslock>
    80002f94:	a039                	j	80002fa2 <wakeup+0x3e>
      }
      release(&p->lock);
    80002f96:	8526                	mv	a0,s1
    80002f98:	ccffd0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002f9c:	94ca                	add	s1,s1,s2
    80002f9e:	03348263          	beq	s1,s3,80002fc2 <wakeup+0x5e>
    if(p != myproc()){
    80002fa2:	86bff0ef          	jal	8000280c <myproc>
    80002fa6:	fea48be3          	beq	s1,a0,80002f9c <wakeup+0x38>
      acquire(&p->lock);
    80002faa:	8526                	mv	a0,s1
    80002fac:	c23fd0ef          	jal	80000bce <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80002fb0:	4c9c                	lw	a5,24(s1)
    80002fb2:	ff4792e3          	bne	a5,s4,80002f96 <wakeup+0x32>
    80002fb6:	709c                	ld	a5,32(s1)
    80002fb8:	fd579fe3          	bne	a5,s5,80002f96 <wakeup+0x32>
        p->state = RUNNABLE;
    80002fbc:	0164ac23          	sw	s6,24(s1)
    80002fc0:	bfd9                	j	80002f96 <wakeup+0x32>
    }
  }
}
    80002fc2:	70e2                	ld	ra,56(sp)
    80002fc4:	7442                	ld	s0,48(sp)
    80002fc6:	74a2                	ld	s1,40(sp)
    80002fc8:	7902                	ld	s2,32(sp)
    80002fca:	69e2                	ld	s3,24(sp)
    80002fcc:	6a42                	ld	s4,16(sp)
    80002fce:	6aa2                	ld	s5,8(sp)
    80002fd0:	6b02                	ld	s6,0(sp)
    80002fd2:	6121                	addi	sp,sp,64
    80002fd4:	8082                	ret

0000000080002fd6 <reparent>:
{
    80002fd6:	7139                	addi	sp,sp,-64
    80002fd8:	fc06                	sd	ra,56(sp)
    80002fda:	f822                	sd	s0,48(sp)
    80002fdc:	f426                	sd	s1,40(sp)
    80002fde:	f04a                	sd	s2,32(sp)
    80002fe0:	ec4e                	sd	s3,24(sp)
    80002fe2:	e852                	sd	s4,16(sp)
    80002fe4:	e456                	sd	s5,8(sp)
    80002fe6:	0080                	addi	s0,sp,64
    80002fe8:	89aa                	mv	s3,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002fea:	00011497          	auipc	s1,0x11
    80002fee:	17e48493          	addi	s1,s1,382 # 80014168 <proc>
      pp->parent = initproc;
    80002ff2:	00009a97          	auipc	s5,0x9
    80002ff6:	c3ea8a93          	addi	s5,s5,-962 # 8000bc30 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002ffa:	6905                	lui	s2,0x1
    80002ffc:	2f890913          	addi	s2,s2,760 # 12f8 <_entry-0x7fffed08>
    80003000:	0005da17          	auipc	s4,0x5d
    80003004:	f68a0a13          	addi	s4,s4,-152 # 8005ff68 <tickslock>
    80003008:	a021                	j	80003010 <reparent+0x3a>
    8000300a:	94ca                	add	s1,s1,s2
    8000300c:	01448b63          	beq	s1,s4,80003022 <reparent+0x4c>
    if(pp->parent == p){
    80003010:	7c9c                	ld	a5,56(s1)
    80003012:	ff379ce3          	bne	a5,s3,8000300a <reparent+0x34>
      pp->parent = initproc;
    80003016:	000ab503          	ld	a0,0(s5)
    8000301a:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000301c:	f49ff0ef          	jal	80002f64 <wakeup>
    80003020:	b7ed                	j	8000300a <reparent+0x34>
}
    80003022:	70e2                	ld	ra,56(sp)
    80003024:	7442                	ld	s0,48(sp)
    80003026:	74a2                	ld	s1,40(sp)
    80003028:	7902                	ld	s2,32(sp)
    8000302a:	69e2                	ld	s3,24(sp)
    8000302c:	6a42                	ld	s4,16(sp)
    8000302e:	6aa2                	ld	s5,8(sp)
    80003030:	6121                	addi	sp,sp,64
    80003032:	8082                	ret

0000000080003034 <kexit>:
{
    80003034:	7179                	addi	sp,sp,-48
    80003036:	f406                	sd	ra,40(sp)
    80003038:	f022                	sd	s0,32(sp)
    8000303a:	ec26                	sd	s1,24(sp)
    8000303c:	e84a                	sd	s2,16(sp)
    8000303e:	e44e                	sd	s3,8(sp)
    80003040:	e052                	sd	s4,0(sp)
    80003042:	1800                	addi	s0,sp,48
    80003044:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80003046:	fc6ff0ef          	jal	8000280c <myproc>
    8000304a:	892a                	mv	s2,a0
  if(p == initproc)
    8000304c:	00009797          	auipc	a5,0x9
    80003050:	be47b783          	ld	a5,-1052(a5) # 8000bc30 <initproc>
    80003054:	0d050493          	addi	s1,a0,208
    80003058:	15050993          	addi	s3,a0,336
    8000305c:	00a79f63          	bne	a5,a0,8000307a <kexit+0x46>
    panic("init exiting");
    80003060:	00005517          	auipc	a0,0x5
    80003064:	5c050513          	addi	a0,a0,1472 # 80008620 <etext+0x620>
    80003068:	f78fd0ef          	jal	800007e0 <panic>
      fileclose(f);
    8000306c:	1ac020ef          	jal	80005218 <fileclose>
      p->ofile[fd] = 0;
    80003070:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80003074:	04a1                	addi	s1,s1,8
    80003076:	01348563          	beq	s1,s3,80003080 <kexit+0x4c>
    if(p->ofile[fd]){
    8000307a:	6088                	ld	a0,0(s1)
    8000307c:	f965                	bnez	a0,8000306c <kexit+0x38>
    8000307e:	bfdd                	j	80003074 <kexit+0x40>
  begin_op();
    80003080:	58d010ef          	jal	80004e0c <begin_op>
  iput(p->cwd);
    80003084:	15093503          	ld	a0,336(s2)
    80003088:	51c010ef          	jal	800045a4 <iput>
  end_op();
    8000308c:	5eb010ef          	jal	80004e76 <end_op>
  p->cwd = 0;
    80003090:	14093823          	sd	zero,336(s2)
  if(p->swapfile) {
    80003094:	6785                	lui	a5,0x1
    80003096:	97ca                	add	a5,a5,s2
    80003098:	2287b783          	ld	a5,552(a5) # 1228 <_entry-0x7fffedd8>
    8000309c:	c78d                	beqz	a5,800030c6 <kexit+0x92>
    printf("[PID %d] SWAPCLEANUP freed_slots=%d\n", p->pid, p->swap_used);
    8000309e:	6485                	lui	s1,0x1
    800030a0:	94ca                	add	s1,s1,s2
    800030a2:	2d04a603          	lw	a2,720(s1) # 12d0 <_entry-0x7fffed30>
    800030a6:	03092583          	lw	a1,48(s2)
    800030aa:	00005517          	auipc	a0,0x5
    800030ae:	58650513          	addi	a0,a0,1414 # 80008630 <etext+0x630>
    800030b2:	c48fd0ef          	jal	800004fa <printf>
    fileclose(p->swapfile);
    800030b6:	2284b503          	ld	a0,552(s1)
    800030ba:	15e020ef          	jal	80005218 <fileclose>
    p->swapfile = 0;
    800030be:	2204b423          	sd	zero,552(s1)
    p->swappath[0] = '\0';
    800030c2:	22048823          	sb	zero,560(s1)
  if(p->exec_inode) {
    800030c6:	16893783          	ld	a5,360(s2)
    800030ca:	cb99                	beqz	a5,800030e0 <kexit+0xac>
    begin_op();
    800030cc:	541010ef          	jal	80004e0c <begin_op>
    iput(p->exec_inode);
    800030d0:	16893503          	ld	a0,360(s2)
    800030d4:	4d0010ef          	jal	800045a4 <iput>
    end_op();
    800030d8:	59f010ef          	jal	80004e76 <end_op>
    p->exec_inode = 0;
    800030dc:	16093423          	sd	zero,360(s2)
  acquire(&wait_lock);
    800030e0:	00011497          	auipc	s1,0x11
    800030e4:	c7048493          	addi	s1,s1,-912 # 80013d50 <wait_lock>
    800030e8:	8526                	mv	a0,s1
    800030ea:	ae5fd0ef          	jal	80000bce <acquire>
  reparent(p);
    800030ee:	854a                	mv	a0,s2
    800030f0:	ee7ff0ef          	jal	80002fd6 <reparent>
  wakeup(p->parent);
    800030f4:	03893503          	ld	a0,56(s2)
    800030f8:	e6dff0ef          	jal	80002f64 <wakeup>
  acquire(&p->lock);
    800030fc:	854a                	mv	a0,s2
    800030fe:	ad1fd0ef          	jal	80000bce <acquire>
  p->xstate = status;
    80003102:	03492623          	sw	s4,44(s2)
  p->state = ZOMBIE;
    80003106:	4795                	li	a5,5
    80003108:	00f92c23          	sw	a5,24(s2)
  release(&wait_lock);
    8000310c:	8526                	mv	a0,s1
    8000310e:	b59fd0ef          	jal	80000c66 <release>
  sched();
    80003112:	d21ff0ef          	jal	80002e32 <sched>
  panic("zombie exit");
    80003116:	00005517          	auipc	a0,0x5
    8000311a:	54250513          	addi	a0,a0,1346 # 80008658 <etext+0x658>
    8000311e:	ec2fd0ef          	jal	800007e0 <panic>

0000000080003122 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    80003122:	7179                	addi	sp,sp,-48
    80003124:	f406                	sd	ra,40(sp)
    80003126:	f022                	sd	s0,32(sp)
    80003128:	ec26                	sd	s1,24(sp)
    8000312a:	e84a                	sd	s2,16(sp)
    8000312c:	e44e                	sd	s3,8(sp)
    8000312e:	e052                	sd	s4,0(sp)
    80003130:	1800                	addi	s0,sp,48
    80003132:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80003134:	00011497          	auipc	s1,0x11
    80003138:	03448493          	addi	s1,s1,52 # 80014168 <proc>
    8000313c:	6985                	lui	s3,0x1
    8000313e:	2f898993          	addi	s3,s3,760 # 12f8 <_entry-0x7fffed08>
    80003142:	0005da17          	auipc	s4,0x5d
    80003146:	e26a0a13          	addi	s4,s4,-474 # 8005ff68 <tickslock>
    acquire(&p->lock);
    8000314a:	8526                	mv	a0,s1
    8000314c:	a83fd0ef          	jal	80000bce <acquire>
    if(p->pid == pid){
    80003150:	589c                	lw	a5,48(s1)
    80003152:	01278a63          	beq	a5,s2,80003166 <kkill+0x44>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80003156:	8526                	mv	a0,s1
    80003158:	b0ffd0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000315c:	94ce                	add	s1,s1,s3
    8000315e:	ff4496e3          	bne	s1,s4,8000314a <kkill+0x28>
  }
  return -1;
    80003162:	557d                	li	a0,-1
    80003164:	a819                	j	8000317a <kkill+0x58>
      p->killed = 1;
    80003166:	4785                	li	a5,1
    80003168:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    8000316a:	4c98                	lw	a4,24(s1)
    8000316c:	4789                	li	a5,2
    8000316e:	00f70e63          	beq	a4,a5,8000318a <kkill+0x68>
      release(&p->lock);
    80003172:	8526                	mv	a0,s1
    80003174:	af3fd0ef          	jal	80000c66 <release>
      return 0;
    80003178:	4501                	li	a0,0
}
    8000317a:	70a2                	ld	ra,40(sp)
    8000317c:	7402                	ld	s0,32(sp)
    8000317e:	64e2                	ld	s1,24(sp)
    80003180:	6942                	ld	s2,16(sp)
    80003182:	69a2                	ld	s3,8(sp)
    80003184:	6a02                	ld	s4,0(sp)
    80003186:	6145                	addi	sp,sp,48
    80003188:	8082                	ret
        p->state = RUNNABLE;
    8000318a:	478d                	li	a5,3
    8000318c:	cc9c                	sw	a5,24(s1)
    8000318e:	b7d5                	j	80003172 <kkill+0x50>

0000000080003190 <setkilled>:

void
setkilled(struct proc *p)
{
    80003190:	1101                	addi	sp,sp,-32
    80003192:	ec06                	sd	ra,24(sp)
    80003194:	e822                	sd	s0,16(sp)
    80003196:	e426                	sd	s1,8(sp)
    80003198:	1000                	addi	s0,sp,32
    8000319a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000319c:	a33fd0ef          	jal	80000bce <acquire>
  p->killed = 1;
    800031a0:	4785                	li	a5,1
    800031a2:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800031a4:	8526                	mv	a0,s1
    800031a6:	ac1fd0ef          	jal	80000c66 <release>
}
    800031aa:	60e2                	ld	ra,24(sp)
    800031ac:	6442                	ld	s0,16(sp)
    800031ae:	64a2                	ld	s1,8(sp)
    800031b0:	6105                	addi	sp,sp,32
    800031b2:	8082                	ret

00000000800031b4 <killed>:

int
killed(struct proc *p)
{
    800031b4:	1101                	addi	sp,sp,-32
    800031b6:	ec06                	sd	ra,24(sp)
    800031b8:	e822                	sd	s0,16(sp)
    800031ba:	e426                	sd	s1,8(sp)
    800031bc:	e04a                	sd	s2,0(sp)
    800031be:	1000                	addi	s0,sp,32
    800031c0:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800031c2:	a0dfd0ef          	jal	80000bce <acquire>
  k = p->killed;
    800031c6:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800031ca:	8526                	mv	a0,s1
    800031cc:	a9bfd0ef          	jal	80000c66 <release>
  return k;
}
    800031d0:	854a                	mv	a0,s2
    800031d2:	60e2                	ld	ra,24(sp)
    800031d4:	6442                	ld	s0,16(sp)
    800031d6:	64a2                	ld	s1,8(sp)
    800031d8:	6902                	ld	s2,0(sp)
    800031da:	6105                	addi	sp,sp,32
    800031dc:	8082                	ret

00000000800031de <kwait>:
{
    800031de:	715d                	addi	sp,sp,-80
    800031e0:	e486                	sd	ra,72(sp)
    800031e2:	e0a2                	sd	s0,64(sp)
    800031e4:	fc26                	sd	s1,56(sp)
    800031e6:	f84a                	sd	s2,48(sp)
    800031e8:	f44e                	sd	s3,40(sp)
    800031ea:	f052                	sd	s4,32(sp)
    800031ec:	ec56                	sd	s5,24(sp)
    800031ee:	e85a                	sd	s6,16(sp)
    800031f0:	e45e                	sd	s7,8(sp)
    800031f2:	e062                	sd	s8,0(sp)
    800031f4:	0880                	addi	s0,sp,80
    800031f6:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    800031f8:	e14ff0ef          	jal	8000280c <myproc>
    800031fc:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800031fe:	00011517          	auipc	a0,0x11
    80003202:	b5250513          	addi	a0,a0,-1198 # 80013d50 <wait_lock>
    80003206:	9c9fd0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    8000320a:	4a95                	li	s5,5
        havekids = 1;
    8000320c:	4b05                	li	s6,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000320e:	6985                	lui	s3,0x1
    80003210:	2f898993          	addi	s3,s3,760 # 12f8 <_entry-0x7fffed08>
    80003214:	0005da17          	auipc	s4,0x5d
    80003218:	d54a0a13          	addi	s4,s4,-684 # 8005ff68 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000321c:	00011c17          	auipc	s8,0x11
    80003220:	b34c0c13          	addi	s8,s8,-1228 # 80013d50 <wait_lock>
    80003224:	a869                	j	800032be <kwait+0xe0>
          pid = pp->pid;
    80003226:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    8000322a:	000b8c63          	beqz	s7,80003242 <kwait+0x64>
    8000322e:	4691                	li	a3,4
    80003230:	02c48613          	addi	a2,s1,44
    80003234:	85de                	mv	a1,s7
    80003236:	05093503          	ld	a0,80(s2)
    8000323a:	830ff0ef          	jal	8000226a <copyout>
    8000323e:	02054b63          	bltz	a0,80003274 <kwait+0x96>
          freeproc(pp);
    80003242:	8526                	mv	a0,s1
    80003244:	f98ff0ef          	jal	800029dc <freeproc>
          release(&pp->lock);
    80003248:	8526                	mv	a0,s1
    8000324a:	a1dfd0ef          	jal	80000c66 <release>
          release(&wait_lock);
    8000324e:	00011517          	auipc	a0,0x11
    80003252:	b0250513          	addi	a0,a0,-1278 # 80013d50 <wait_lock>
    80003256:	a11fd0ef          	jal	80000c66 <release>
}
    8000325a:	854e                	mv	a0,s3
    8000325c:	60a6                	ld	ra,72(sp)
    8000325e:	6406                	ld	s0,64(sp)
    80003260:	74e2                	ld	s1,56(sp)
    80003262:	7942                	ld	s2,48(sp)
    80003264:	79a2                	ld	s3,40(sp)
    80003266:	7a02                	ld	s4,32(sp)
    80003268:	6ae2                	ld	s5,24(sp)
    8000326a:	6b42                	ld	s6,16(sp)
    8000326c:	6ba2                	ld	s7,8(sp)
    8000326e:	6c02                	ld	s8,0(sp)
    80003270:	6161                	addi	sp,sp,80
    80003272:	8082                	ret
            release(&pp->lock);
    80003274:	8526                	mv	a0,s1
    80003276:	9f1fd0ef          	jal	80000c66 <release>
            release(&wait_lock);
    8000327a:	00011517          	auipc	a0,0x11
    8000327e:	ad650513          	addi	a0,a0,-1322 # 80013d50 <wait_lock>
    80003282:	9e5fd0ef          	jal	80000c66 <release>
            return -1;
    80003286:	59fd                	li	s3,-1
    80003288:	bfc9                	j	8000325a <kwait+0x7c>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000328a:	94ce                	add	s1,s1,s3
    8000328c:	03448063          	beq	s1,s4,800032ac <kwait+0xce>
      if(pp->parent == p){
    80003290:	7c9c                	ld	a5,56(s1)
    80003292:	ff279ce3          	bne	a5,s2,8000328a <kwait+0xac>
        acquire(&pp->lock);
    80003296:	8526                	mv	a0,s1
    80003298:	937fd0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    8000329c:	4c9c                	lw	a5,24(s1)
    8000329e:	f95784e3          	beq	a5,s5,80003226 <kwait+0x48>
        release(&pp->lock);
    800032a2:	8526                	mv	a0,s1
    800032a4:	9c3fd0ef          	jal	80000c66 <release>
        havekids = 1;
    800032a8:	875a                	mv	a4,s6
    800032aa:	b7c5                	j	8000328a <kwait+0xac>
    if(!havekids || killed(p)){
    800032ac:	cf19                	beqz	a4,800032ca <kwait+0xec>
    800032ae:	854a                	mv	a0,s2
    800032b0:	f05ff0ef          	jal	800031b4 <killed>
    800032b4:	e919                	bnez	a0,800032ca <kwait+0xec>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800032b6:	85e2                	mv	a1,s8
    800032b8:	854a                	mv	a0,s2
    800032ba:	c5fff0ef          	jal	80002f18 <sleep>
    havekids = 0;
    800032be:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800032c0:	00011497          	auipc	s1,0x11
    800032c4:	ea848493          	addi	s1,s1,-344 # 80014168 <proc>
    800032c8:	b7e1                	j	80003290 <kwait+0xb2>
      release(&wait_lock);
    800032ca:	00011517          	auipc	a0,0x11
    800032ce:	a8650513          	addi	a0,a0,-1402 # 80013d50 <wait_lock>
    800032d2:	995fd0ef          	jal	80000c66 <release>
      return -1;
    800032d6:	59fd                	li	s3,-1
    800032d8:	b749                	j	8000325a <kwait+0x7c>

00000000800032da <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800032da:	7179                	addi	sp,sp,-48
    800032dc:	f406                	sd	ra,40(sp)
    800032de:	f022                	sd	s0,32(sp)
    800032e0:	ec26                	sd	s1,24(sp)
    800032e2:	e84a                	sd	s2,16(sp)
    800032e4:	e44e                	sd	s3,8(sp)
    800032e6:	e052                	sd	s4,0(sp)
    800032e8:	1800                	addi	s0,sp,48
    800032ea:	84aa                	mv	s1,a0
    800032ec:	892e                	mv	s2,a1
    800032ee:	89b2                	mv	s3,a2
    800032f0:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800032f2:	d1aff0ef          	jal	8000280c <myproc>
  if(user_dst){
    800032f6:	cc99                	beqz	s1,80003314 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800032f8:	86d2                	mv	a3,s4
    800032fa:	864e                	mv	a2,s3
    800032fc:	85ca                	mv	a1,s2
    800032fe:	6928                	ld	a0,80(a0)
    80003300:	f6bfe0ef          	jal	8000226a <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80003304:	70a2                	ld	ra,40(sp)
    80003306:	7402                	ld	s0,32(sp)
    80003308:	64e2                	ld	s1,24(sp)
    8000330a:	6942                	ld	s2,16(sp)
    8000330c:	69a2                	ld	s3,8(sp)
    8000330e:	6a02                	ld	s4,0(sp)
    80003310:	6145                	addi	sp,sp,48
    80003312:	8082                	ret
    memmove((char *)dst, src, len);
    80003314:	000a061b          	sext.w	a2,s4
    80003318:	85ce                	mv	a1,s3
    8000331a:	854a                	mv	a0,s2
    8000331c:	9e3fd0ef          	jal	80000cfe <memmove>
    return 0;
    80003320:	8526                	mv	a0,s1
    80003322:	b7cd                	j	80003304 <either_copyout+0x2a>

0000000080003324 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80003324:	7179                	addi	sp,sp,-48
    80003326:	f406                	sd	ra,40(sp)
    80003328:	f022                	sd	s0,32(sp)
    8000332a:	ec26                	sd	s1,24(sp)
    8000332c:	e84a                	sd	s2,16(sp)
    8000332e:	e44e                	sd	s3,8(sp)
    80003330:	e052                	sd	s4,0(sp)
    80003332:	1800                	addi	s0,sp,48
    80003334:	892a                	mv	s2,a0
    80003336:	84ae                	mv	s1,a1
    80003338:	89b2                	mv	s3,a2
    8000333a:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000333c:	cd0ff0ef          	jal	8000280c <myproc>
  if(user_src){
    80003340:	cc99                	beqz	s1,8000335e <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80003342:	86d2                	mv	a3,s4
    80003344:	864e                	mv	a2,s3
    80003346:	85ca                	mv	a1,s2
    80003348:	6928                	ld	a0,80(a0)
    8000334a:	902ff0ef          	jal	8000244c <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000334e:	70a2                	ld	ra,40(sp)
    80003350:	7402                	ld	s0,32(sp)
    80003352:	64e2                	ld	s1,24(sp)
    80003354:	6942                	ld	s2,16(sp)
    80003356:	69a2                	ld	s3,8(sp)
    80003358:	6a02                	ld	s4,0(sp)
    8000335a:	6145                	addi	sp,sp,48
    8000335c:	8082                	ret
    memmove(dst, (char*)src, len);
    8000335e:	000a061b          	sext.w	a2,s4
    80003362:	85ce                	mv	a1,s3
    80003364:	854a                	mv	a0,s2
    80003366:	999fd0ef          	jal	80000cfe <memmove>
    return 0;
    8000336a:	8526                	mv	a0,s1
    8000336c:	b7cd                	j	8000334e <either_copyin+0x2a>

000000008000336e <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000336e:	715d                	addi	sp,sp,-80
    80003370:	e486                	sd	ra,72(sp)
    80003372:	e0a2                	sd	s0,64(sp)
    80003374:	fc26                	sd	s1,56(sp)
    80003376:	f84a                	sd	s2,48(sp)
    80003378:	f44e                	sd	s3,40(sp)
    8000337a:	f052                	sd	s4,32(sp)
    8000337c:	ec56                	sd	s5,24(sp)
    8000337e:	e85a                	sd	s6,16(sp)
    80003380:	e45e                	sd	s7,8(sp)
    80003382:	e062                	sd	s8,0(sp)
    80003384:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80003386:	00005517          	auipc	a0,0x5
    8000338a:	f1250513          	addi	a0,a0,-238 # 80008298 <etext+0x298>
    8000338e:	96cfd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80003392:	00011497          	auipc	s1,0x11
    80003396:	f2e48493          	addi	s1,s1,-210 # 800142c0 <proc+0x158>
    8000339a:	0005d997          	auipc	s3,0x5d
    8000339e:	d2698993          	addi	s3,s3,-730 # 800600c0 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800033a2:	4b95                	li	s7,5
      state = states[p->state];
    else
      state = "???";
    800033a4:	00005a17          	auipc	s4,0x5
    800033a8:	2c4a0a13          	addi	s4,s4,708 # 80008668 <etext+0x668>
    printf("%d %s %s", p->pid, state, p->name);
    800033ac:	00005b17          	auipc	s6,0x5
    800033b0:	2c4b0b13          	addi	s6,s6,708 # 80008670 <etext+0x670>
    printf("\n");
    800033b4:	00005a97          	auipc	s5,0x5
    800033b8:	ee4a8a93          	addi	s5,s5,-284 # 80008298 <etext+0x298>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800033bc:	00006c17          	auipc	s8,0x6
    800033c0:	81cc0c13          	addi	s8,s8,-2020 # 80008bd8 <states.0>
  for(p = proc; p < &proc[NPROC]; p++){
    800033c4:	6905                	lui	s2,0x1
    800033c6:	2f890913          	addi	s2,s2,760 # 12f8 <_entry-0x7fffed08>
    800033ca:	a821                	j	800033e2 <procdump+0x74>
    printf("%d %s %s", p->pid, state, p->name);
    800033cc:	ed86a583          	lw	a1,-296(a3)
    800033d0:	855a                	mv	a0,s6
    800033d2:	928fd0ef          	jal	800004fa <printf>
    printf("\n");
    800033d6:	8556                	mv	a0,s5
    800033d8:	922fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800033dc:	94ca                	add	s1,s1,s2
    800033de:	03348263          	beq	s1,s3,80003402 <procdump+0x94>
    if(p->state == UNUSED)
    800033e2:	86a6                	mv	a3,s1
    800033e4:	ec04a783          	lw	a5,-320(s1)
    800033e8:	dbf5                	beqz	a5,800033dc <procdump+0x6e>
      state = "???";
    800033ea:	8652                	mv	a2,s4
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800033ec:	fefbe0e3          	bltu	s7,a5,800033cc <procdump+0x5e>
    800033f0:	02079713          	slli	a4,a5,0x20
    800033f4:	01d75793          	srli	a5,a4,0x1d
    800033f8:	97e2                	add	a5,a5,s8
    800033fa:	6390                	ld	a2,0(a5)
    800033fc:	fa61                	bnez	a2,800033cc <procdump+0x5e>
      state = "???";
    800033fe:	8652                	mv	a2,s4
    80003400:	b7f1                	j	800033cc <procdump+0x5e>
  }
}
    80003402:	60a6                	ld	ra,72(sp)
    80003404:	6406                	ld	s0,64(sp)
    80003406:	74e2                	ld	s1,56(sp)
    80003408:	7942                	ld	s2,48(sp)
    8000340a:	79a2                	ld	s3,40(sp)
    8000340c:	7a02                	ld	s4,32(sp)
    8000340e:	6ae2                	ld	s5,24(sp)
    80003410:	6b42                	ld	s6,16(sp)
    80003412:	6ba2                	ld	s7,8(sp)
    80003414:	6c02                	ld	s8,0(sp)
    80003416:	6161                	addi	sp,sp,80
    80003418:	8082                	ret

000000008000341a <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    8000341a:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    8000341e:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80003422:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80003424:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80003426:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    8000342a:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    8000342e:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80003432:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80003436:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    8000343a:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    8000343e:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80003442:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80003446:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    8000344a:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    8000344e:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80003452:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80003456:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80003458:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    8000345a:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    8000345e:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80003462:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80003466:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    8000346a:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    8000346e:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80003472:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80003476:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    8000347a:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    8000347e:	0685bd83          	ld	s11,104(a1)
        
        ret
    80003482:	8082                	ret

0000000080003484 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80003484:	1141                	addi	sp,sp,-16
    80003486:	e406                	sd	ra,8(sp)
    80003488:	e022                	sd	s0,0(sp)
    8000348a:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000348c:	00005597          	auipc	a1,0x5
    80003490:	22458593          	addi	a1,a1,548 # 800086b0 <etext+0x6b0>
    80003494:	0005d517          	auipc	a0,0x5d
    80003498:	ad450513          	addi	a0,a0,-1324 # 8005ff68 <tickslock>
    8000349c:	eb2fd0ef          	jal	80000b4e <initlock>
}
    800034a0:	60a2                	ld	ra,8(sp)
    800034a2:	6402                	ld	s0,0(sp)
    800034a4:	0141                	addi	sp,sp,16
    800034a6:	8082                	ret

00000000800034a8 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800034a8:	1141                	addi	sp,sp,-16
    800034aa:	e422                	sd	s0,8(sp)
    800034ac:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800034ae:	00003797          	auipc	a5,0x3
    800034b2:	39278793          	addi	a5,a5,914 # 80006840 <kernelvec>
    800034b6:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800034ba:	6422                	ld	s0,8(sp)
    800034bc:	0141                	addi	sp,sp,16
    800034be:	8082                	ret

00000000800034c0 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800034c0:	1141                	addi	sp,sp,-16
    800034c2:	e406                	sd	ra,8(sp)
    800034c4:	e022                	sd	s0,0(sp)
    800034c6:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800034c8:	b44ff0ef          	jal	8000280c <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800034cc:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800034d0:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800034d2:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800034d6:	04000737          	lui	a4,0x4000
    800034da:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800034dc:	0732                	slli	a4,a4,0xc
    800034de:	00004797          	auipc	a5,0x4
    800034e2:	b2278793          	addi	a5,a5,-1246 # 80007000 <_trampoline>
    800034e6:	00004697          	auipc	a3,0x4
    800034ea:	b1a68693          	addi	a3,a3,-1254 # 80007000 <_trampoline>
    800034ee:	8f95                	sub	a5,a5,a3
    800034f0:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800034f2:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800034f6:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800034f8:	18002773          	csrr	a4,satp
    800034fc:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800034fe:	6d38                	ld	a4,88(a0)
    80003500:	613c                	ld	a5,64(a0)
    80003502:	6685                	lui	a3,0x1
    80003504:	97b6                	add	a5,a5,a3
    80003506:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80003508:	6d3c                	ld	a5,88(a0)
    8000350a:	00000717          	auipc	a4,0x0
    8000350e:	0f870713          	addi	a4,a4,248 # 80003602 <usertrap>
    80003512:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80003514:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80003516:	8712                	mv	a4,tp
    80003518:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000351a:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000351e:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80003522:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80003526:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    8000352a:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000352c:	6f9c                	ld	a5,24(a5)
    8000352e:	14179073          	csrw	sepc,a5
}
    80003532:	60a2                	ld	ra,8(sp)
    80003534:	6402                	ld	s0,0(sp)
    80003536:	0141                	addi	sp,sp,16
    80003538:	8082                	ret

000000008000353a <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    8000353a:	1101                	addi	sp,sp,-32
    8000353c:	ec06                	sd	ra,24(sp)
    8000353e:	e822                	sd	s0,16(sp)
    80003540:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80003542:	a9eff0ef          	jal	800027e0 <cpuid>
    80003546:	cd11                	beqz	a0,80003562 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80003548:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000354c:	000f4737          	lui	a4,0xf4
    80003550:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80003554:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80003556:	14d79073          	csrw	stimecmp,a5
}
    8000355a:	60e2                	ld	ra,24(sp)
    8000355c:	6442                	ld	s0,16(sp)
    8000355e:	6105                	addi	sp,sp,32
    80003560:	8082                	ret
    80003562:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80003564:	0005d497          	auipc	s1,0x5d
    80003568:	a0448493          	addi	s1,s1,-1532 # 8005ff68 <tickslock>
    8000356c:	8526                	mv	a0,s1
    8000356e:	e60fd0ef          	jal	80000bce <acquire>
    ticks++;
    80003572:	00008517          	auipc	a0,0x8
    80003576:	6c650513          	addi	a0,a0,1734 # 8000bc38 <ticks>
    8000357a:	411c                	lw	a5,0(a0)
    8000357c:	2785                	addiw	a5,a5,1
    8000357e:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80003580:	9e5ff0ef          	jal	80002f64 <wakeup>
    release(&tickslock);
    80003584:	8526                	mv	a0,s1
    80003586:	ee0fd0ef          	jal	80000c66 <release>
    8000358a:	64a2                	ld	s1,8(sp)
    8000358c:	bf75                	j	80003548 <clockintr+0xe>

000000008000358e <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000358e:	1101                	addi	sp,sp,-32
    80003590:	ec06                	sd	ra,24(sp)
    80003592:	e822                	sd	s0,16(sp)
    80003594:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003596:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000359a:	57fd                	li	a5,-1
    8000359c:	17fe                	slli	a5,a5,0x3f
    8000359e:	07a5                	addi	a5,a5,9
    800035a0:	00f70c63          	beq	a4,a5,800035b8 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    800035a4:	57fd                	li	a5,-1
    800035a6:	17fe                	slli	a5,a5,0x3f
    800035a8:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800035aa:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    800035ac:	04f70763          	beq	a4,a5,800035fa <devintr+0x6c>
  }
}
    800035b0:	60e2                	ld	ra,24(sp)
    800035b2:	6442                	ld	s0,16(sp)
    800035b4:	6105                	addi	sp,sp,32
    800035b6:	8082                	ret
    800035b8:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800035ba:	332030ef          	jal	800068ec <plic_claim>
    800035be:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800035c0:	47a9                	li	a5,10
    800035c2:	00f50963          	beq	a0,a5,800035d4 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    800035c6:	4785                	li	a5,1
    800035c8:	00f50963          	beq	a0,a5,800035da <devintr+0x4c>
    return 1;
    800035cc:	4505                	li	a0,1
    } else if(irq){
    800035ce:	e889                	bnez	s1,800035e0 <devintr+0x52>
    800035d0:	64a2                	ld	s1,8(sp)
    800035d2:	bff9                	j	800035b0 <devintr+0x22>
      uartintr();
    800035d4:	bdcfd0ef          	jal	800009b0 <uartintr>
    if(irq)
    800035d8:	a819                	j	800035ee <devintr+0x60>
      virtio_disk_intr();
    800035da:	7d8030ef          	jal	80006db2 <virtio_disk_intr>
    if(irq)
    800035de:	a801                	j	800035ee <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800035e0:	85a6                	mv	a1,s1
    800035e2:	00005517          	auipc	a0,0x5
    800035e6:	0d650513          	addi	a0,a0,214 # 800086b8 <etext+0x6b8>
    800035ea:	f11fc0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800035ee:	8526                	mv	a0,s1
    800035f0:	31c030ef          	jal	8000690c <plic_complete>
    return 1;
    800035f4:	4505                	li	a0,1
    800035f6:	64a2                	ld	s1,8(sp)
    800035f8:	bf65                	j	800035b0 <devintr+0x22>
    clockintr();
    800035fa:	f41ff0ef          	jal	8000353a <clockintr>
    return 2;
    800035fe:	4509                	li	a0,2
    80003600:	bf45                	j	800035b0 <devintr+0x22>

0000000080003602 <usertrap>:
{
    80003602:	1101                	addi	sp,sp,-32
    80003604:	ec06                	sd	ra,24(sp)
    80003606:	e822                	sd	s0,16(sp)
    80003608:	e426                	sd	s1,8(sp)
    8000360a:	e04a                	sd	s2,0(sp)
    8000360c:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000360e:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80003612:	1007f793          	andi	a5,a5,256
    80003616:	e3ad                	bnez	a5,80003678 <usertrap+0x76>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80003618:	00003797          	auipc	a5,0x3
    8000361c:	22878793          	addi	a5,a5,552 # 80006840 <kernelvec>
    80003620:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80003624:	9e8ff0ef          	jal	8000280c <myproc>
    80003628:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000362a:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000362c:	14102773          	csrr	a4,sepc
    80003630:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003632:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80003636:	47a1                	li	a5,8
    80003638:	04f70663          	beq	a4,a5,80003684 <usertrap+0x82>
  } else if((which_dev = devintr()) != 0){
    8000363c:	f53ff0ef          	jal	8000358e <devintr>
    80003640:	892a                	mv	s2,a0
    80003642:	ed45                	bnez	a0,800036fa <usertrap+0xf8>
    80003644:	14202773          	csrr	a4,scause
  } else if(r_scause() == 12 || r_scause() == 13 || r_scause() == 15) {
    80003648:	47b1                	li	a5,12
    8000364a:	00f70c63          	beq	a4,a5,80003662 <usertrap+0x60>
    8000364e:	14202773          	csrr	a4,scause
    80003652:	47b5                	li	a5,13
    80003654:	00f70763          	beq	a4,a5,80003662 <usertrap+0x60>
    80003658:	14202773          	csrr	a4,scause
    8000365c:	47bd                	li	a5,15
    8000365e:	06f71763          	bne	a4,a5,800036cc <usertrap+0xca>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80003662:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003666:	14202673          	csrr	a2,scause
    vmfault(p->pagetable, r_stval(), (r_scause() == 15)? 1 : 0);
    8000366a:	1645                	addi	a2,a2,-15 # ff1 <_entry-0x7ffff00f>
    8000366c:	00163613          	seqz	a2,a2
    80003670:	68a8                	ld	a0,80(s1)
    80003672:	ffafe0ef          	jal	80001e6c <vmfault>
    80003676:	a035                	j	800036a2 <usertrap+0xa0>
    panic("usertrap: not from user mode");
    80003678:	00005517          	auipc	a0,0x5
    8000367c:	06050513          	addi	a0,a0,96 # 800086d8 <etext+0x6d8>
    80003680:	960fd0ef          	jal	800007e0 <panic>
    if(killed(p))
    80003684:	b31ff0ef          	jal	800031b4 <killed>
    80003688:	ed15                	bnez	a0,800036c4 <usertrap+0xc2>
    p->trapframe->epc += 4;
    8000368a:	6cb8                	ld	a4,88(s1)
    8000368c:	6f1c                	ld	a5,24(a4)
    8000368e:	0791                	addi	a5,a5,4
    80003690:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80003692:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80003696:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000369a:	10079073          	csrw	sstatus,a5
    syscall();
    8000369e:	25c000ef          	jal	800038fa <syscall>
  if(killed(p))
    800036a2:	8526                	mv	a0,s1
    800036a4:	b11ff0ef          	jal	800031b4 <killed>
    800036a8:	ed31                	bnez	a0,80003704 <usertrap+0x102>
  prepare_return();
    800036aa:	e17ff0ef          	jal	800034c0 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800036ae:	68a8                	ld	a0,80(s1)
    800036b0:	8131                	srli	a0,a0,0xc
    800036b2:	57fd                	li	a5,-1
    800036b4:	17fe                	slli	a5,a5,0x3f
    800036b6:	8d5d                	or	a0,a0,a5
}
    800036b8:	60e2                	ld	ra,24(sp)
    800036ba:	6442                	ld	s0,16(sp)
    800036bc:	64a2                	ld	s1,8(sp)
    800036be:	6902                	ld	s2,0(sp)
    800036c0:	6105                	addi	sp,sp,32
    800036c2:	8082                	ret
      kexit(-1);
    800036c4:	557d                	li	a0,-1
    800036c6:	96fff0ef          	jal	80003034 <kexit>
    800036ca:	b7c1                	j	8000368a <usertrap+0x88>
  asm volatile("csrr %0, scause" : "=r" (x) );
    800036cc:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800036d0:	5890                	lw	a2,48(s1)
    800036d2:	00005517          	auipc	a0,0x5
    800036d6:	02650513          	addi	a0,a0,38 # 800086f8 <etext+0x6f8>
    800036da:	e21fc0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800036de:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800036e2:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800036e6:	00005517          	auipc	a0,0x5
    800036ea:	04250513          	addi	a0,a0,66 # 80008728 <etext+0x728>
    800036ee:	e0dfc0ef          	jal	800004fa <printf>
    setkilled(p);
    800036f2:	8526                	mv	a0,s1
    800036f4:	a9dff0ef          	jal	80003190 <setkilled>
    800036f8:	b76d                	j	800036a2 <usertrap+0xa0>
  if(killed(p))
    800036fa:	8526                	mv	a0,s1
    800036fc:	ab9ff0ef          	jal	800031b4 <killed>
    80003700:	c511                	beqz	a0,8000370c <usertrap+0x10a>
    80003702:	a011                	j	80003706 <usertrap+0x104>
    80003704:	4901                	li	s2,0
    kexit(-1);
    80003706:	557d                	li	a0,-1
    80003708:	92dff0ef          	jal	80003034 <kexit>
  if(which_dev == 2)
    8000370c:	4789                	li	a5,2
    8000370e:	f8f91ee3          	bne	s2,a5,800036aa <usertrap+0xa8>
    yield();
    80003712:	fdaff0ef          	jal	80002eec <yield>
    80003716:	bf51                	j	800036aa <usertrap+0xa8>

0000000080003718 <kerneltrap>:
{
    80003718:	7179                	addi	sp,sp,-48
    8000371a:	f406                	sd	ra,40(sp)
    8000371c:	f022                	sd	s0,32(sp)
    8000371e:	ec26                	sd	s1,24(sp)
    80003720:	e84a                	sd	s2,16(sp)
    80003722:	e44e                	sd	s3,8(sp)
    80003724:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80003726:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000372a:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000372e:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80003732:	1004f793          	andi	a5,s1,256
    80003736:	c795                	beqz	a5,80003762 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80003738:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000373c:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    8000373e:	eb85                	bnez	a5,8000376e <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    80003740:	e4fff0ef          	jal	8000358e <devintr>
    80003744:	c91d                	beqz	a0,8000377a <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    80003746:	4789                	li	a5,2
    80003748:	04f50a63          	beq	a0,a5,8000379c <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000374c:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80003750:	10049073          	csrw	sstatus,s1
}
    80003754:	70a2                	ld	ra,40(sp)
    80003756:	7402                	ld	s0,32(sp)
    80003758:	64e2                	ld	s1,24(sp)
    8000375a:	6942                	ld	s2,16(sp)
    8000375c:	69a2                	ld	s3,8(sp)
    8000375e:	6145                	addi	sp,sp,48
    80003760:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80003762:	00005517          	auipc	a0,0x5
    80003766:	fee50513          	addi	a0,a0,-18 # 80008750 <etext+0x750>
    8000376a:	876fd0ef          	jal	800007e0 <panic>
    panic("kerneltrap: interrupts enabled");
    8000376e:	00005517          	auipc	a0,0x5
    80003772:	00a50513          	addi	a0,a0,10 # 80008778 <etext+0x778>
    80003776:	86afd0ef          	jal	800007e0 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000377a:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000377e:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80003782:	85ce                	mv	a1,s3
    80003784:	00005517          	auipc	a0,0x5
    80003788:	01450513          	addi	a0,a0,20 # 80008798 <etext+0x798>
    8000378c:	d6ffc0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    80003790:	00005517          	auipc	a0,0x5
    80003794:	03050513          	addi	a0,a0,48 # 800087c0 <etext+0x7c0>
    80003798:	848fd0ef          	jal	800007e0 <panic>
  if(which_dev == 2 && myproc() != 0)
    8000379c:	870ff0ef          	jal	8000280c <myproc>
    800037a0:	d555                	beqz	a0,8000374c <kerneltrap+0x34>
    yield();
    800037a2:	f4aff0ef          	jal	80002eec <yield>
    800037a6:	b75d                	j	8000374c <kerneltrap+0x34>

00000000800037a8 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    800037a8:	1101                	addi	sp,sp,-32
    800037aa:	ec06                	sd	ra,24(sp)
    800037ac:	e822                	sd	s0,16(sp)
    800037ae:	e426                	sd	s1,8(sp)
    800037b0:	1000                	addi	s0,sp,32
    800037b2:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800037b4:	858ff0ef          	jal	8000280c <myproc>
  switch (n) {
    800037b8:	4795                	li	a5,5
    800037ba:	0497e163          	bltu	a5,s1,800037fc <argraw+0x54>
    800037be:	048a                	slli	s1,s1,0x2
    800037c0:	00005717          	auipc	a4,0x5
    800037c4:	44870713          	addi	a4,a4,1096 # 80008c08 <states.0+0x30>
    800037c8:	94ba                	add	s1,s1,a4
    800037ca:	409c                	lw	a5,0(s1)
    800037cc:	97ba                	add	a5,a5,a4
    800037ce:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    800037d0:	6d3c                	ld	a5,88(a0)
    800037d2:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    800037d4:	60e2                	ld	ra,24(sp)
    800037d6:	6442                	ld	s0,16(sp)
    800037d8:	64a2                	ld	s1,8(sp)
    800037da:	6105                	addi	sp,sp,32
    800037dc:	8082                	ret
    return p->trapframe->a1;
    800037de:	6d3c                	ld	a5,88(a0)
    800037e0:	7fa8                	ld	a0,120(a5)
    800037e2:	bfcd                	j	800037d4 <argraw+0x2c>
    return p->trapframe->a2;
    800037e4:	6d3c                	ld	a5,88(a0)
    800037e6:	63c8                	ld	a0,128(a5)
    800037e8:	b7f5                	j	800037d4 <argraw+0x2c>
    return p->trapframe->a3;
    800037ea:	6d3c                	ld	a5,88(a0)
    800037ec:	67c8                	ld	a0,136(a5)
    800037ee:	b7dd                	j	800037d4 <argraw+0x2c>
    return p->trapframe->a4;
    800037f0:	6d3c                	ld	a5,88(a0)
    800037f2:	6bc8                	ld	a0,144(a5)
    800037f4:	b7c5                	j	800037d4 <argraw+0x2c>
    return p->trapframe->a5;
    800037f6:	6d3c                	ld	a5,88(a0)
    800037f8:	6fc8                	ld	a0,152(a5)
    800037fa:	bfe9                	j	800037d4 <argraw+0x2c>
  panic("argraw");
    800037fc:	00005517          	auipc	a0,0x5
    80003800:	fd450513          	addi	a0,a0,-44 # 800087d0 <etext+0x7d0>
    80003804:	fddfc0ef          	jal	800007e0 <panic>

0000000080003808 <fetchaddr>:
{
    80003808:	1101                	addi	sp,sp,-32
    8000380a:	ec06                	sd	ra,24(sp)
    8000380c:	e822                	sd	s0,16(sp)
    8000380e:	e426                	sd	s1,8(sp)
    80003810:	e04a                	sd	s2,0(sp)
    80003812:	1000                	addi	s0,sp,32
    80003814:	84aa                	mv	s1,a0
    80003816:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80003818:	ff5fe0ef          	jal	8000280c <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    8000381c:	653c                	ld	a5,72(a0)
    8000381e:	02f4f663          	bgeu	s1,a5,8000384a <fetchaddr+0x42>
    80003822:	00848713          	addi	a4,s1,8
    80003826:	02e7e463          	bltu	a5,a4,8000384e <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    8000382a:	46a1                	li	a3,8
    8000382c:	8626                	mv	a2,s1
    8000382e:	85ca                	mv	a1,s2
    80003830:	6928                	ld	a0,80(a0)
    80003832:	c1bfe0ef          	jal	8000244c <copyin>
    80003836:	00a03533          	snez	a0,a0
    8000383a:	40a00533          	neg	a0,a0
}
    8000383e:	60e2                	ld	ra,24(sp)
    80003840:	6442                	ld	s0,16(sp)
    80003842:	64a2                	ld	s1,8(sp)
    80003844:	6902                	ld	s2,0(sp)
    80003846:	6105                	addi	sp,sp,32
    80003848:	8082                	ret
    return -1;
    8000384a:	557d                	li	a0,-1
    8000384c:	bfcd                	j	8000383e <fetchaddr+0x36>
    8000384e:	557d                	li	a0,-1
    80003850:	b7fd                	j	8000383e <fetchaddr+0x36>

0000000080003852 <fetchstr>:
{
    80003852:	7179                	addi	sp,sp,-48
    80003854:	f406                	sd	ra,40(sp)
    80003856:	f022                	sd	s0,32(sp)
    80003858:	ec26                	sd	s1,24(sp)
    8000385a:	e84a                	sd	s2,16(sp)
    8000385c:	e44e                	sd	s3,8(sp)
    8000385e:	1800                	addi	s0,sp,48
    80003860:	892a                	mv	s2,a0
    80003862:	84ae                	mv	s1,a1
    80003864:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80003866:	fa7fe0ef          	jal	8000280c <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    8000386a:	86ce                	mv	a3,s3
    8000386c:	864a                	mv	a2,s2
    8000386e:	85a6                	mv	a1,s1
    80003870:	6928                	ld	a0,80(a0)
    80003872:	d0bfe0ef          	jal	8000257c <copyinstr>
    80003876:	00054c63          	bltz	a0,8000388e <fetchstr+0x3c>
  return strlen(buf);
    8000387a:	8526                	mv	a0,s1
    8000387c:	d96fd0ef          	jal	80000e12 <strlen>
}
    80003880:	70a2                	ld	ra,40(sp)
    80003882:	7402                	ld	s0,32(sp)
    80003884:	64e2                	ld	s1,24(sp)
    80003886:	6942                	ld	s2,16(sp)
    80003888:	69a2                	ld	s3,8(sp)
    8000388a:	6145                	addi	sp,sp,48
    8000388c:	8082                	ret
    return -1;
    8000388e:	557d                	li	a0,-1
    80003890:	bfc5                	j	80003880 <fetchstr+0x2e>

0000000080003892 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80003892:	1101                	addi	sp,sp,-32
    80003894:	ec06                	sd	ra,24(sp)
    80003896:	e822                	sd	s0,16(sp)
    80003898:	e426                	sd	s1,8(sp)
    8000389a:	1000                	addi	s0,sp,32
    8000389c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000389e:	f0bff0ef          	jal	800037a8 <argraw>
    800038a2:	c088                	sw	a0,0(s1)
}
    800038a4:	60e2                	ld	ra,24(sp)
    800038a6:	6442                	ld	s0,16(sp)
    800038a8:	64a2                	ld	s1,8(sp)
    800038aa:	6105                	addi	sp,sp,32
    800038ac:	8082                	ret

00000000800038ae <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    800038ae:	1101                	addi	sp,sp,-32
    800038b0:	ec06                	sd	ra,24(sp)
    800038b2:	e822                	sd	s0,16(sp)
    800038b4:	e426                	sd	s1,8(sp)
    800038b6:	1000                	addi	s0,sp,32
    800038b8:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800038ba:	eefff0ef          	jal	800037a8 <argraw>
    800038be:	e088                	sd	a0,0(s1)
}
    800038c0:	60e2                	ld	ra,24(sp)
    800038c2:	6442                	ld	s0,16(sp)
    800038c4:	64a2                	ld	s1,8(sp)
    800038c6:	6105                	addi	sp,sp,32
    800038c8:	8082                	ret

00000000800038ca <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    800038ca:	7179                	addi	sp,sp,-48
    800038cc:	f406                	sd	ra,40(sp)
    800038ce:	f022                	sd	s0,32(sp)
    800038d0:	ec26                	sd	s1,24(sp)
    800038d2:	e84a                	sd	s2,16(sp)
    800038d4:	1800                	addi	s0,sp,48
    800038d6:	84ae                	mv	s1,a1
    800038d8:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    800038da:	fd840593          	addi	a1,s0,-40
    800038de:	fd1ff0ef          	jal	800038ae <argaddr>
  return fetchstr(addr, buf, max);
    800038e2:	864a                	mv	a2,s2
    800038e4:	85a6                	mv	a1,s1
    800038e6:	fd843503          	ld	a0,-40(s0)
    800038ea:	f69ff0ef          	jal	80003852 <fetchstr>
}
    800038ee:	70a2                	ld	ra,40(sp)
    800038f0:	7402                	ld	s0,32(sp)
    800038f2:	64e2                	ld	s1,24(sp)
    800038f4:	6942                	ld	s2,16(sp)
    800038f6:	6145                	addi	sp,sp,48
    800038f8:	8082                	ret

00000000800038fa <syscall>:
[SYS_memstat] sys_memstat,
};

void
syscall(void)
{
    800038fa:	1101                	addi	sp,sp,-32
    800038fc:	ec06                	sd	ra,24(sp)
    800038fe:	e822                	sd	s0,16(sp)
    80003900:	e426                	sd	s1,8(sp)
    80003902:	e04a                	sd	s2,0(sp)
    80003904:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80003906:	f07fe0ef          	jal	8000280c <myproc>
    8000390a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    8000390c:	05853903          	ld	s2,88(a0)
    80003910:	0a893783          	ld	a5,168(s2)
    80003914:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80003918:	37fd                	addiw	a5,a5,-1
    8000391a:	4755                	li	a4,21
    8000391c:	00f76f63          	bltu	a4,a5,8000393a <syscall+0x40>
    80003920:	00369713          	slli	a4,a3,0x3
    80003924:	00005797          	auipc	a5,0x5
    80003928:	2fc78793          	addi	a5,a5,764 # 80008c20 <syscalls>
    8000392c:	97ba                	add	a5,a5,a4
    8000392e:	639c                	ld	a5,0(a5)
    80003930:	c789                	beqz	a5,8000393a <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80003932:	9782                	jalr	a5
    80003934:	06a93823          	sd	a0,112(s2)
    80003938:	a829                	j	80003952 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    8000393a:	15848613          	addi	a2,s1,344
    8000393e:	588c                	lw	a1,48(s1)
    80003940:	00005517          	auipc	a0,0x5
    80003944:	e9850513          	addi	a0,a0,-360 # 800087d8 <etext+0x7d8>
    80003948:	bb3fc0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    8000394c:	6cbc                	ld	a5,88(s1)
    8000394e:	577d                	li	a4,-1
    80003950:	fbb8                	sd	a4,112(a5)
  }
}
    80003952:	60e2                	ld	ra,24(sp)
    80003954:	6442                	ld	s0,16(sp)
    80003956:	64a2                	ld	s1,8(sp)
    80003958:	6902                	ld	s2,0(sp)
    8000395a:	6105                	addi	sp,sp,32
    8000395c:	8082                	ret

000000008000395e <sys_exit>:
#include "memstat.h"
#include "vm.h"

uint64
sys_exit(void)
{
    8000395e:	1101                	addi	sp,sp,-32
    80003960:	ec06                	sd	ra,24(sp)
    80003962:	e822                	sd	s0,16(sp)
    80003964:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80003966:	fec40593          	addi	a1,s0,-20
    8000396a:	4501                	li	a0,0
    8000396c:	f27ff0ef          	jal	80003892 <argint>
  kexit(n);
    80003970:	fec42503          	lw	a0,-20(s0)
    80003974:	ec0ff0ef          	jal	80003034 <kexit>
  return 0;  // not reached
}
    80003978:	4501                	li	a0,0
    8000397a:	60e2                	ld	ra,24(sp)
    8000397c:	6442                	ld	s0,16(sp)
    8000397e:	6105                	addi	sp,sp,32
    80003980:	8082                	ret

0000000080003982 <sys_getpid>:

uint64
sys_getpid(void)
{
    80003982:	1141                	addi	sp,sp,-16
    80003984:	e406                	sd	ra,8(sp)
    80003986:	e022                	sd	s0,0(sp)
    80003988:	0800                	addi	s0,sp,16
  return myproc()->pid;
    8000398a:	e83fe0ef          	jal	8000280c <myproc>
}
    8000398e:	5908                	lw	a0,48(a0)
    80003990:	60a2                	ld	ra,8(sp)
    80003992:	6402                	ld	s0,0(sp)
    80003994:	0141                	addi	sp,sp,16
    80003996:	8082                	ret

0000000080003998 <sys_fork>:

uint64
sys_fork(void)
{
    80003998:	1141                	addi	sp,sp,-16
    8000399a:	e406                	sd	ra,8(sp)
    8000399c:	e022                	sd	s0,0(sp)
    8000399e:	0800                	addi	s0,sp,16
  return kfork();
    800039a0:	a18ff0ef          	jal	80002bb8 <kfork>
}
    800039a4:	60a2                	ld	ra,8(sp)
    800039a6:	6402                	ld	s0,0(sp)
    800039a8:	0141                	addi	sp,sp,16
    800039aa:	8082                	ret

00000000800039ac <sys_wait>:

uint64
sys_wait(void)
{
    800039ac:	1101                	addi	sp,sp,-32
    800039ae:	ec06                	sd	ra,24(sp)
    800039b0:	e822                	sd	s0,16(sp)
    800039b2:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    800039b4:	fe840593          	addi	a1,s0,-24
    800039b8:	4501                	li	a0,0
    800039ba:	ef5ff0ef          	jal	800038ae <argaddr>
  return kwait(p);
    800039be:	fe843503          	ld	a0,-24(s0)
    800039c2:	81dff0ef          	jal	800031de <kwait>
}
    800039c6:	60e2                	ld	ra,24(sp)
    800039c8:	6442                	ld	s0,16(sp)
    800039ca:	6105                	addi	sp,sp,32
    800039cc:	8082                	ret

00000000800039ce <sys_sbrk>:

uint64
sys_sbrk(void)
{
    800039ce:	7179                	addi	sp,sp,-48
    800039d0:	f406                	sd	ra,40(sp)
    800039d2:	f022                	sd	s0,32(sp)
    800039d4:	ec26                	sd	s1,24(sp)
    800039d6:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    800039d8:	fd840593          	addi	a1,s0,-40
    800039dc:	4501                	li	a0,0
    800039de:	eb5ff0ef          	jal	80003892 <argint>
  argint(1, &t);
    800039e2:	fdc40593          	addi	a1,s0,-36
    800039e6:	4505                	li	a0,1
    800039e8:	eabff0ef          	jal	80003892 <argint>
  addr = myproc()->sz;
    800039ec:	e21fe0ef          	jal	8000280c <myproc>
    800039f0:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    800039f2:	fdc42703          	lw	a4,-36(s0)
    800039f6:	4785                	li	a5,1
    800039f8:	02f70763          	beq	a4,a5,80003a26 <sys_sbrk+0x58>
    800039fc:	fd842783          	lw	a5,-40(s0)
    80003a00:	0207c363          	bltz	a5,80003a26 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80003a04:	97a6                	add	a5,a5,s1
    80003a06:	0297ee63          	bltu	a5,s1,80003a42 <sys_sbrk+0x74>
      return -1;
    if(addr + n > TRAPFRAME)
    80003a0a:	02000737          	lui	a4,0x2000
    80003a0e:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80003a10:	0736                	slli	a4,a4,0xd
    80003a12:	02f76a63          	bltu	a4,a5,80003a46 <sys_sbrk+0x78>
      return -1;
    myproc()->sz += n;
    80003a16:	df7fe0ef          	jal	8000280c <myproc>
    80003a1a:	fd842703          	lw	a4,-40(s0)
    80003a1e:	653c                	ld	a5,72(a0)
    80003a20:	97ba                	add	a5,a5,a4
    80003a22:	e53c                	sd	a5,72(a0)
    80003a24:	a039                	j	80003a32 <sys_sbrk+0x64>
    if(growproc(n) < 0) {
    80003a26:	fd842503          	lw	a0,-40(s0)
    80003a2a:	92cff0ef          	jal	80002b56 <growproc>
    80003a2e:	00054863          	bltz	a0,80003a3e <sys_sbrk+0x70>
  }
  return addr;
}
    80003a32:	8526                	mv	a0,s1
    80003a34:	70a2                	ld	ra,40(sp)
    80003a36:	7402                	ld	s0,32(sp)
    80003a38:	64e2                	ld	s1,24(sp)
    80003a3a:	6145                	addi	sp,sp,48
    80003a3c:	8082                	ret
      return -1;
    80003a3e:	54fd                	li	s1,-1
    80003a40:	bfcd                	j	80003a32 <sys_sbrk+0x64>
      return -1;
    80003a42:	54fd                	li	s1,-1
    80003a44:	b7fd                	j	80003a32 <sys_sbrk+0x64>
      return -1;
    80003a46:	54fd                	li	s1,-1
    80003a48:	b7ed                	j	80003a32 <sys_sbrk+0x64>

0000000080003a4a <sys_pause>:

uint64
sys_pause(void)
{
    80003a4a:	7139                	addi	sp,sp,-64
    80003a4c:	fc06                	sd	ra,56(sp)
    80003a4e:	f822                	sd	s0,48(sp)
    80003a50:	f04a                	sd	s2,32(sp)
    80003a52:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80003a54:	fcc40593          	addi	a1,s0,-52
    80003a58:	4501                	li	a0,0
    80003a5a:	e39ff0ef          	jal	80003892 <argint>
  if(n < 0)
    80003a5e:	fcc42783          	lw	a5,-52(s0)
    80003a62:	0607c763          	bltz	a5,80003ad0 <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80003a66:	0005c517          	auipc	a0,0x5c
    80003a6a:	50250513          	addi	a0,a0,1282 # 8005ff68 <tickslock>
    80003a6e:	960fd0ef          	jal	80000bce <acquire>
  ticks0 = ticks;
    80003a72:	00008917          	auipc	s2,0x8
    80003a76:	1c692903          	lw	s2,454(s2) # 8000bc38 <ticks>
  while(ticks - ticks0 < n){
    80003a7a:	fcc42783          	lw	a5,-52(s0)
    80003a7e:	cf8d                	beqz	a5,80003ab8 <sys_pause+0x6e>
    80003a80:	f426                	sd	s1,40(sp)
    80003a82:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80003a84:	0005c997          	auipc	s3,0x5c
    80003a88:	4e498993          	addi	s3,s3,1252 # 8005ff68 <tickslock>
    80003a8c:	00008497          	auipc	s1,0x8
    80003a90:	1ac48493          	addi	s1,s1,428 # 8000bc38 <ticks>
    if(killed(myproc())){
    80003a94:	d79fe0ef          	jal	8000280c <myproc>
    80003a98:	f1cff0ef          	jal	800031b4 <killed>
    80003a9c:	ed0d                	bnez	a0,80003ad6 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80003a9e:	85ce                	mv	a1,s3
    80003aa0:	8526                	mv	a0,s1
    80003aa2:	c76ff0ef          	jal	80002f18 <sleep>
  while(ticks - ticks0 < n){
    80003aa6:	409c                	lw	a5,0(s1)
    80003aa8:	412787bb          	subw	a5,a5,s2
    80003aac:	fcc42703          	lw	a4,-52(s0)
    80003ab0:	fee7e2e3          	bltu	a5,a4,80003a94 <sys_pause+0x4a>
    80003ab4:	74a2                	ld	s1,40(sp)
    80003ab6:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80003ab8:	0005c517          	auipc	a0,0x5c
    80003abc:	4b050513          	addi	a0,a0,1200 # 8005ff68 <tickslock>
    80003ac0:	9a6fd0ef          	jal	80000c66 <release>
  return 0;
    80003ac4:	4501                	li	a0,0
}
    80003ac6:	70e2                	ld	ra,56(sp)
    80003ac8:	7442                	ld	s0,48(sp)
    80003aca:	7902                	ld	s2,32(sp)
    80003acc:	6121                	addi	sp,sp,64
    80003ace:	8082                	ret
    n = 0;
    80003ad0:	fc042623          	sw	zero,-52(s0)
    80003ad4:	bf49                	j	80003a66 <sys_pause+0x1c>
      release(&tickslock);
    80003ad6:	0005c517          	auipc	a0,0x5c
    80003ada:	49250513          	addi	a0,a0,1170 # 8005ff68 <tickslock>
    80003ade:	988fd0ef          	jal	80000c66 <release>
      return -1;
    80003ae2:	557d                	li	a0,-1
    80003ae4:	74a2                	ld	s1,40(sp)
    80003ae6:	69e2                	ld	s3,24(sp)
    80003ae8:	bff9                	j	80003ac6 <sys_pause+0x7c>

0000000080003aea <sys_kill>:

uint64
sys_kill(void)
{
    80003aea:	1101                	addi	sp,sp,-32
    80003aec:	ec06                	sd	ra,24(sp)
    80003aee:	e822                	sd	s0,16(sp)
    80003af0:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80003af2:	fec40593          	addi	a1,s0,-20
    80003af6:	4501                	li	a0,0
    80003af8:	d9bff0ef          	jal	80003892 <argint>
  return kkill(pid);
    80003afc:	fec42503          	lw	a0,-20(s0)
    80003b00:	e22ff0ef          	jal	80003122 <kkill>
}
    80003b04:	60e2                	ld	ra,24(sp)
    80003b06:	6442                	ld	s0,16(sp)
    80003b08:	6105                	addi	sp,sp,32
    80003b0a:	8082                	ret

0000000080003b0c <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80003b0c:	1101                	addi	sp,sp,-32
    80003b0e:	ec06                	sd	ra,24(sp)
    80003b10:	e822                	sd	s0,16(sp)
    80003b12:	e426                	sd	s1,8(sp)
    80003b14:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80003b16:	0005c517          	auipc	a0,0x5c
    80003b1a:	45250513          	addi	a0,a0,1106 # 8005ff68 <tickslock>
    80003b1e:	8b0fd0ef          	jal	80000bce <acquire>
  xticks = ticks;
    80003b22:	00008497          	auipc	s1,0x8
    80003b26:	1164a483          	lw	s1,278(s1) # 8000bc38 <ticks>
  release(&tickslock);
    80003b2a:	0005c517          	auipc	a0,0x5c
    80003b2e:	43e50513          	addi	a0,a0,1086 # 8005ff68 <tickslock>
    80003b32:	934fd0ef          	jal	80000c66 <release>
  return xticks;
}
    80003b36:	02049513          	slli	a0,s1,0x20
    80003b3a:	9101                	srli	a0,a0,0x20
    80003b3c:	60e2                	ld	ra,24(sp)
    80003b3e:	6442                	ld	s0,16(sp)
    80003b40:	64a2                	ld	s1,8(sp)
    80003b42:	6105                	addi	sp,sp,32
    80003b44:	8082                	ret

0000000080003b46 <sys_memstat>:

uint64
sys_memstat(void)
{
    80003b46:	81010113          	addi	sp,sp,-2032
    80003b4a:	7e113423          	sd	ra,2024(sp)
    80003b4e:	7e813023          	sd	s0,2016(sp)
    80003b52:	7c913c23          	sd	s1,2008(sp)
    80003b56:	7d213823          	sd	s2,2000(sp)
    80003b5a:	7d313423          	sd	s3,1992(sp)
    80003b5e:	7d413023          	sd	s4,1984(sp)
    80003b62:	7b513c23          	sd	s5,1976(sp)
    80003b66:	7b613823          	sd	s6,1968(sp)
    80003b6a:	7b713423          	sd	s7,1960(sp)
    80003b6e:	7b813023          	sd	s8,1952(sp)
    80003b72:	79913c23          	sd	s9,1944(sp)
    80003b76:	79a13823          	sd	s10,1936(sp)
    80003b7a:	79b13423          	sd	s11,1928(sp)
    80003b7e:	7f010413          	addi	s0,sp,2032
    80003b82:	d6010113          	addi	sp,sp,-672
  uint64 addr;
  struct proc *p = myproc();
    80003b86:	c87fe0ef          	jal	8000280c <myproc>
    80003b8a:	8caa                	mv	s9,a0
  
  // Get user address
  argaddr(0, &addr);
    80003b8c:	f8840593          	addi	a1,s0,-120
    80003b90:	4501                	li	a0,0
    80003b92:	d1dff0ef          	jal	800038ae <argaddr>
  
  // Create kernel structure
  struct proc_mem_stat stat;
  
  // Fill basic info
  stat.pid = p->pid;
    80003b96:	77fd                	lui	a5,0xfffff
    80003b98:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ff93c48>
    80003b9c:	97a2                	add	a5,a5,s0
    80003b9e:	030ca703          	lw	a4,48(s9)
    80003ba2:	5ee7a023          	sw	a4,1504(a5)
  stat.next_fifo_seq = p->next_seq;
    80003ba6:	6705                	lui	a4,0x1
    80003ba8:	9766                	add	a4,a4,s9
    80003baa:	22073683          	ld	a3,544(a4) # 1220 <_entry-0x7fffede0>
    80003bae:	5ed7a823          	sw	a3,1520(a5)
  
  // Count pages and fill page info
  stat.num_pages_total = 0;
    80003bb2:	5e07a223          	sw	zero,1508(a5)
  stat.num_resident_pages = 0;
    80003bb6:	5e07a423          	sw	zero,1512(a5)
  stat.num_swapped_pages = 0;
    80003bba:	5e07a623          	sw	zero,1516(a5)
  
  // Report tracked pages (up to MAX_PAGES_INFO)
  int reported = 0;
  for(int i = 0; i < p->num_pages && reported < MAX_PAGES_INFO; i++) {
    80003bbe:	21872783          	lw	a5,536(a4)
    80003bc2:	0af05363          	blez	a5,80003c68 <sys_memstat+0x122>
    80003bc6:	218c8493          	addi	s1,s9,536
    80003bca:	797d                	lui	s2,0xfffff
    80003bcc:	58490793          	addi	a5,s2,1412 # fffffffffffff584 <end+0xffffffff7ff9423c>
    80003bd0:	00878933          	add	s2,a5,s0
  int reported = 0;
    80003bd4:	4981                	li	s3,0
    
    if(p->pages[i].swapped) {
      stat.pages[reported].state = SWAPPED;
      stat.num_swapped_pages++;
    } else {
      stat.pages[reported].state = RESIDENT;
    80003bd6:	4d85                	li	s11,1
      stat.num_resident_pages++;
    80003bd8:	7b7d                	lui	s6,0xfffff
    80003bda:	f90b0793          	addi	a5,s6,-112 # ffffffffffffef90 <end+0xffffffff7ff93c48>
    80003bde:	00878b33          	add	s6,a5,s0
      stat.pages[reported].state = SWAPPED;
    80003be2:	4d09                	li	s10,2
  for(int i = 0; i < p->num_pages && reported < MAX_PAGES_INFO; i++) {
    80003be4:	8bba                	mv	s7,a4
    80003be6:	08000c13          	li	s8,128
    80003bea:	a099                	j	80003c30 <sys_memstat+0xea>
      pte_t *pte = walk(p->pagetable, p->pages[i].va, 0);
    80003bec:	4601                	li	a2,0
    80003bee:	608c                	ld	a1,0(s1)
    80003bf0:	050cb503          	ld	a0,80(s9)
    80003bf4:	b22fd0ef          	jal	80000f16 <walk>
      if(pte && (*pte & PTE_V)) {
    80003bf8:	c901                	beqz	a0,80003c08 <sys_memstat+0xc2>
    80003bfa:	611c                	ld	a5,0(a0)
    80003bfc:	0017f713          	andi	a4,a5,1
    80003c00:	c701                	beqz	a4,80003c08 <sys_memstat+0xc2>
        stat.pages[reported].is_dirty = (*pte & PTE_D) ? 1 : 0;
    80003c02:	839d                	srli	a5,a5,0x7
    80003c04:	8b85                	andi	a5,a5,1
    80003c06:	a081                	j	80003c46 <sys_memstat+0x100>
        stat.pages[reported].is_dirty = p->pages[i].dirty;
    80003c08:	014aa783          	lw	a5,20(s5)
    80003c0c:	a82d                	j	80003c46 <sys_memstat+0x100>
      stat.pages[reported].state = RESIDENT;
    80003c0e:	01ba2223          	sw	s11,4(s4)
      stat.num_resident_pages++;
    80003c12:	5e8b2783          	lw	a5,1512(s6)
    80003c16:	2785                	addiw	a5,a5,1
    80003c18:	5efb2423          	sw	a5,1512(s6)
    }
    
    reported++;
    80003c1c:	2985                	addiw	s3,s3,1
  for(int i = 0; i < p->num_pages && reported < MAX_PAGES_INFO; i++) {
    80003c1e:	218ba783          	lw	a5,536(s7)
    80003c22:	04f9d363          	bge	s3,a5,80003c68 <sys_memstat+0x122>
    80003c26:	02048493          	addi	s1,s1,32
    80003c2a:	0951                	addi	s2,s2,20
    80003c2c:	03898e63          	beq	s3,s8,80003c68 <sys_memstat+0x122>
    stat.pages[reported].va = p->pages[i].va;
    80003c30:	8aa6                	mv	s5,s1
    80003c32:	8a4a                	mv	s4,s2
    80003c34:	609c                	ld	a5,0(s1)
    80003c36:	00f92023          	sw	a5,0(s2)
    stat.pages[reported].seq = p->pages[i].seq;
    80003c3a:	649c                	ld	a5,8(s1)
    80003c3c:	00f92623          	sw	a5,12(s2)
    if(!p->pages[i].swapped) {
    80003c40:	489c                	lw	a5,16(s1)
    80003c42:	d7cd                	beqz	a5,80003bec <sys_memstat+0xa6>
      stat.pages[reported].is_dirty = p->pages[i].dirty;
    80003c44:	48dc                	lw	a5,20(s1)
        stat.pages[reported].is_dirty = p->pages[i].dirty;
    80003c46:	00fa2423          	sw	a5,8(s4)
    stat.pages[reported].swap_slot = p->pages[i].swap_slot;
    80003c4a:	018aa783          	lw	a5,24(s5)
    80003c4e:	00fa2823          	sw	a5,16(s4)
    if(p->pages[i].swapped) {
    80003c52:	010aa783          	lw	a5,16(s5)
    80003c56:	dfc5                	beqz	a5,80003c0e <sys_memstat+0xc8>
      stat.pages[reported].state = SWAPPED;
    80003c58:	01aa2223          	sw	s10,4(s4)
      stat.num_swapped_pages++;
    80003c5c:	5ecb2783          	lw	a5,1516(s6)
    80003c60:	2785                	addiw	a5,a5,1
    80003c62:	5efb2623          	sw	a5,1516(s6)
    80003c66:	bf5d                	j	80003c1c <sys_memstat+0xd6>
  }
  
  stat.num_pages_total = p->num_pages;
    80003c68:	777d                	lui	a4,0xfffff
    80003c6a:	f9070713          	addi	a4,a4,-112 # ffffffffffffef90 <end+0xffffffff7ff93c48>
    80003c6e:	9722                	add	a4,a4,s0
    80003c70:	5ef72223          	sw	a5,1508(a4)
  
  // Copy to user space
  if(copyout(p->pagetable, addr, (char*)&stat, sizeof(stat)) < 0)
    80003c74:	767d                	lui	a2,0xfffff
    80003c76:	6685                	lui	a3,0x1
    80003c78:	a1468693          	addi	a3,a3,-1516 # a14 <_entry-0x7ffff5ec>
    80003c7c:	57060793          	addi	a5,a2,1392 # fffffffffffff570 <end+0xffffffff7ff94228>
    80003c80:	00878633          	add	a2,a5,s0
    80003c84:	f8843583          	ld	a1,-120(s0)
    80003c88:	050cb503          	ld	a0,80(s9)
    80003c8c:	ddefe0ef          	jal	8000226a <copyout>
    return -1;
    
  return 0;
}
    80003c90:	957d                	srai	a0,a0,0x3f
    80003c92:	2a010113          	addi	sp,sp,672
    80003c96:	7e813083          	ld	ra,2024(sp)
    80003c9a:	7e013403          	ld	s0,2016(sp)
    80003c9e:	7d813483          	ld	s1,2008(sp)
    80003ca2:	7d013903          	ld	s2,2000(sp)
    80003ca6:	7c813983          	ld	s3,1992(sp)
    80003caa:	7c013a03          	ld	s4,1984(sp)
    80003cae:	7b813a83          	ld	s5,1976(sp)
    80003cb2:	7b013b03          	ld	s6,1968(sp)
    80003cb6:	7a813b83          	ld	s7,1960(sp)
    80003cba:	7a013c03          	ld	s8,1952(sp)
    80003cbe:	79813c83          	ld	s9,1944(sp)
    80003cc2:	79013d03          	ld	s10,1936(sp)
    80003cc6:	78813d83          	ld	s11,1928(sp)
    80003cca:	7f010113          	addi	sp,sp,2032
    80003cce:	8082                	ret

0000000080003cd0 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003cd0:	7179                	addi	sp,sp,-48
    80003cd2:	f406                	sd	ra,40(sp)
    80003cd4:	f022                	sd	s0,32(sp)
    80003cd6:	ec26                	sd	s1,24(sp)
    80003cd8:	e84a                	sd	s2,16(sp)
    80003cda:	e44e                	sd	s3,8(sp)
    80003cdc:	e052                	sd	s4,0(sp)
    80003cde:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80003ce0:	00005597          	auipc	a1,0x5
    80003ce4:	b1858593          	addi	a1,a1,-1256 # 800087f8 <etext+0x7f8>
    80003ce8:	0005c517          	auipc	a0,0x5c
    80003cec:	29850513          	addi	a0,a0,664 # 8005ff80 <bcache>
    80003cf0:	e5ffc0ef          	jal	80000b4e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80003cf4:	00064797          	auipc	a5,0x64
    80003cf8:	28c78793          	addi	a5,a5,652 # 80067f80 <bcache+0x8000>
    80003cfc:	00064717          	auipc	a4,0x64
    80003d00:	4ec70713          	addi	a4,a4,1260 # 800681e8 <bcache+0x8268>
    80003d04:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80003d08:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003d0c:	0005c497          	auipc	s1,0x5c
    80003d10:	28c48493          	addi	s1,s1,652 # 8005ff98 <bcache+0x18>
    b->next = bcache.head.next;
    80003d14:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80003d16:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80003d18:	00005a17          	auipc	s4,0x5
    80003d1c:	ae8a0a13          	addi	s4,s4,-1304 # 80008800 <etext+0x800>
    b->next = bcache.head.next;
    80003d20:	2b893783          	ld	a5,696(s2)
    80003d24:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80003d26:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80003d2a:	85d2                	mv	a1,s4
    80003d2c:	01048513          	addi	a0,s1,16
    80003d30:	322010ef          	jal	80005052 <initsleeplock>
    bcache.head.next->prev = b;
    80003d34:	2b893783          	ld	a5,696(s2)
    80003d38:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80003d3a:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003d3e:	45848493          	addi	s1,s1,1112
    80003d42:	fd349fe3          	bne	s1,s3,80003d20 <binit+0x50>
  }
}
    80003d46:	70a2                	ld	ra,40(sp)
    80003d48:	7402                	ld	s0,32(sp)
    80003d4a:	64e2                	ld	s1,24(sp)
    80003d4c:	6942                	ld	s2,16(sp)
    80003d4e:	69a2                	ld	s3,8(sp)
    80003d50:	6a02                	ld	s4,0(sp)
    80003d52:	6145                	addi	sp,sp,48
    80003d54:	8082                	ret

0000000080003d56 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80003d56:	7179                	addi	sp,sp,-48
    80003d58:	f406                	sd	ra,40(sp)
    80003d5a:	f022                	sd	s0,32(sp)
    80003d5c:	ec26                	sd	s1,24(sp)
    80003d5e:	e84a                	sd	s2,16(sp)
    80003d60:	e44e                	sd	s3,8(sp)
    80003d62:	1800                	addi	s0,sp,48
    80003d64:	892a                	mv	s2,a0
    80003d66:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80003d68:	0005c517          	auipc	a0,0x5c
    80003d6c:	21850513          	addi	a0,a0,536 # 8005ff80 <bcache>
    80003d70:	e5ffc0ef          	jal	80000bce <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80003d74:	00064497          	auipc	s1,0x64
    80003d78:	4c44b483          	ld	s1,1220(s1) # 80068238 <bcache+0x82b8>
    80003d7c:	00064797          	auipc	a5,0x64
    80003d80:	46c78793          	addi	a5,a5,1132 # 800681e8 <bcache+0x8268>
    80003d84:	02f48b63          	beq	s1,a5,80003dba <bread+0x64>
    80003d88:	873e                	mv	a4,a5
    80003d8a:	a021                	j	80003d92 <bread+0x3c>
    80003d8c:	68a4                	ld	s1,80(s1)
    80003d8e:	02e48663          	beq	s1,a4,80003dba <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80003d92:	449c                	lw	a5,8(s1)
    80003d94:	ff279ce3          	bne	a5,s2,80003d8c <bread+0x36>
    80003d98:	44dc                	lw	a5,12(s1)
    80003d9a:	ff3799e3          	bne	a5,s3,80003d8c <bread+0x36>
      b->refcnt++;
    80003d9e:	40bc                	lw	a5,64(s1)
    80003da0:	2785                	addiw	a5,a5,1
    80003da2:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003da4:	0005c517          	auipc	a0,0x5c
    80003da8:	1dc50513          	addi	a0,a0,476 # 8005ff80 <bcache>
    80003dac:	ebbfc0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80003db0:	01048513          	addi	a0,s1,16
    80003db4:	2d4010ef          	jal	80005088 <acquiresleep>
      return b;
    80003db8:	a889                	j	80003e0a <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003dba:	00064497          	auipc	s1,0x64
    80003dbe:	4764b483          	ld	s1,1142(s1) # 80068230 <bcache+0x82b0>
    80003dc2:	00064797          	auipc	a5,0x64
    80003dc6:	42678793          	addi	a5,a5,1062 # 800681e8 <bcache+0x8268>
    80003dca:	00f48863          	beq	s1,a5,80003dda <bread+0x84>
    80003dce:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80003dd0:	40bc                	lw	a5,64(s1)
    80003dd2:	cb91                	beqz	a5,80003de6 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003dd4:	64a4                	ld	s1,72(s1)
    80003dd6:	fee49de3          	bne	s1,a4,80003dd0 <bread+0x7a>
  panic("bget: no buffers");
    80003dda:	00005517          	auipc	a0,0x5
    80003dde:	a2e50513          	addi	a0,a0,-1490 # 80008808 <etext+0x808>
    80003de2:	9fffc0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80003de6:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80003dea:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80003dee:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003df2:	4785                	li	a5,1
    80003df4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003df6:	0005c517          	auipc	a0,0x5c
    80003dfa:	18a50513          	addi	a0,a0,394 # 8005ff80 <bcache>
    80003dfe:	e69fc0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80003e02:	01048513          	addi	a0,s1,16
    80003e06:	282010ef          	jal	80005088 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80003e0a:	409c                	lw	a5,0(s1)
    80003e0c:	cb89                	beqz	a5,80003e1e <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80003e0e:	8526                	mv	a0,s1
    80003e10:	70a2                	ld	ra,40(sp)
    80003e12:	7402                	ld	s0,32(sp)
    80003e14:	64e2                	ld	s1,24(sp)
    80003e16:	6942                	ld	s2,16(sp)
    80003e18:	69a2                	ld	s3,8(sp)
    80003e1a:	6145                	addi	sp,sp,48
    80003e1c:	8082                	ret
    virtio_disk_rw(b, 0);
    80003e1e:	4581                	li	a1,0
    80003e20:	8526                	mv	a0,s1
    80003e22:	57f020ef          	jal	80006ba0 <virtio_disk_rw>
    b->valid = 1;
    80003e26:	4785                	li	a5,1
    80003e28:	c09c                	sw	a5,0(s1)
  return b;
    80003e2a:	b7d5                	j	80003e0e <bread+0xb8>

0000000080003e2c <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80003e2c:	1101                	addi	sp,sp,-32
    80003e2e:	ec06                	sd	ra,24(sp)
    80003e30:	e822                	sd	s0,16(sp)
    80003e32:	e426                	sd	s1,8(sp)
    80003e34:	1000                	addi	s0,sp,32
    80003e36:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003e38:	0541                	addi	a0,a0,16
    80003e3a:	2cc010ef          	jal	80005106 <holdingsleep>
    80003e3e:	c911                	beqz	a0,80003e52 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003e40:	4585                	li	a1,1
    80003e42:	8526                	mv	a0,s1
    80003e44:	55d020ef          	jal	80006ba0 <virtio_disk_rw>
}
    80003e48:	60e2                	ld	ra,24(sp)
    80003e4a:	6442                	ld	s0,16(sp)
    80003e4c:	64a2                	ld	s1,8(sp)
    80003e4e:	6105                	addi	sp,sp,32
    80003e50:	8082                	ret
    panic("bwrite");
    80003e52:	00005517          	auipc	a0,0x5
    80003e56:	9ce50513          	addi	a0,a0,-1586 # 80008820 <etext+0x820>
    80003e5a:	987fc0ef          	jal	800007e0 <panic>

0000000080003e5e <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003e5e:	1101                	addi	sp,sp,-32
    80003e60:	ec06                	sd	ra,24(sp)
    80003e62:	e822                	sd	s0,16(sp)
    80003e64:	e426                	sd	s1,8(sp)
    80003e66:	e04a                	sd	s2,0(sp)
    80003e68:	1000                	addi	s0,sp,32
    80003e6a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003e6c:	01050913          	addi	s2,a0,16
    80003e70:	854a                	mv	a0,s2
    80003e72:	294010ef          	jal	80005106 <holdingsleep>
    80003e76:	c135                	beqz	a0,80003eda <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80003e78:	854a                	mv	a0,s2
    80003e7a:	254010ef          	jal	800050ce <releasesleep>

  acquire(&bcache.lock);
    80003e7e:	0005c517          	auipc	a0,0x5c
    80003e82:	10250513          	addi	a0,a0,258 # 8005ff80 <bcache>
    80003e86:	d49fc0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80003e8a:	40bc                	lw	a5,64(s1)
    80003e8c:	37fd                	addiw	a5,a5,-1
    80003e8e:	0007871b          	sext.w	a4,a5
    80003e92:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003e94:	e71d                	bnez	a4,80003ec2 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003e96:	68b8                	ld	a4,80(s1)
    80003e98:	64bc                	ld	a5,72(s1)
    80003e9a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80003e9c:	68b8                	ld	a4,80(s1)
    80003e9e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003ea0:	00064797          	auipc	a5,0x64
    80003ea4:	0e078793          	addi	a5,a5,224 # 80067f80 <bcache+0x8000>
    80003ea8:	2b87b703          	ld	a4,696(a5)
    80003eac:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003eae:	00064717          	auipc	a4,0x64
    80003eb2:	33a70713          	addi	a4,a4,826 # 800681e8 <bcache+0x8268>
    80003eb6:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003eb8:	2b87b703          	ld	a4,696(a5)
    80003ebc:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003ebe:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80003ec2:	0005c517          	auipc	a0,0x5c
    80003ec6:	0be50513          	addi	a0,a0,190 # 8005ff80 <bcache>
    80003eca:	d9dfc0ef          	jal	80000c66 <release>
}
    80003ece:	60e2                	ld	ra,24(sp)
    80003ed0:	6442                	ld	s0,16(sp)
    80003ed2:	64a2                	ld	s1,8(sp)
    80003ed4:	6902                	ld	s2,0(sp)
    80003ed6:	6105                	addi	sp,sp,32
    80003ed8:	8082                	ret
    panic("brelse");
    80003eda:	00005517          	auipc	a0,0x5
    80003ede:	94e50513          	addi	a0,a0,-1714 # 80008828 <etext+0x828>
    80003ee2:	8fffc0ef          	jal	800007e0 <panic>

0000000080003ee6 <bpin>:

void
bpin(struct buf *b) {
    80003ee6:	1101                	addi	sp,sp,-32
    80003ee8:	ec06                	sd	ra,24(sp)
    80003eea:	e822                	sd	s0,16(sp)
    80003eec:	e426                	sd	s1,8(sp)
    80003eee:	1000                	addi	s0,sp,32
    80003ef0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003ef2:	0005c517          	auipc	a0,0x5c
    80003ef6:	08e50513          	addi	a0,a0,142 # 8005ff80 <bcache>
    80003efa:	cd5fc0ef          	jal	80000bce <acquire>
  b->refcnt++;
    80003efe:	40bc                	lw	a5,64(s1)
    80003f00:	2785                	addiw	a5,a5,1
    80003f02:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003f04:	0005c517          	auipc	a0,0x5c
    80003f08:	07c50513          	addi	a0,a0,124 # 8005ff80 <bcache>
    80003f0c:	d5bfc0ef          	jal	80000c66 <release>
}
    80003f10:	60e2                	ld	ra,24(sp)
    80003f12:	6442                	ld	s0,16(sp)
    80003f14:	64a2                	ld	s1,8(sp)
    80003f16:	6105                	addi	sp,sp,32
    80003f18:	8082                	ret

0000000080003f1a <bunpin>:

void
bunpin(struct buf *b) {
    80003f1a:	1101                	addi	sp,sp,-32
    80003f1c:	ec06                	sd	ra,24(sp)
    80003f1e:	e822                	sd	s0,16(sp)
    80003f20:	e426                	sd	s1,8(sp)
    80003f22:	1000                	addi	s0,sp,32
    80003f24:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003f26:	0005c517          	auipc	a0,0x5c
    80003f2a:	05a50513          	addi	a0,a0,90 # 8005ff80 <bcache>
    80003f2e:	ca1fc0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80003f32:	40bc                	lw	a5,64(s1)
    80003f34:	37fd                	addiw	a5,a5,-1
    80003f36:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003f38:	0005c517          	auipc	a0,0x5c
    80003f3c:	04850513          	addi	a0,a0,72 # 8005ff80 <bcache>
    80003f40:	d27fc0ef          	jal	80000c66 <release>
}
    80003f44:	60e2                	ld	ra,24(sp)
    80003f46:	6442                	ld	s0,16(sp)
    80003f48:	64a2                	ld	s1,8(sp)
    80003f4a:	6105                	addi	sp,sp,32
    80003f4c:	8082                	ret

0000000080003f4e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003f4e:	1101                	addi	sp,sp,-32
    80003f50:	ec06                	sd	ra,24(sp)
    80003f52:	e822                	sd	s0,16(sp)
    80003f54:	e426                	sd	s1,8(sp)
    80003f56:	e04a                	sd	s2,0(sp)
    80003f58:	1000                	addi	s0,sp,32
    80003f5a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003f5c:	00d5d59b          	srliw	a1,a1,0xd
    80003f60:	00064797          	auipc	a5,0x64
    80003f64:	6fc7a783          	lw	a5,1788(a5) # 8006865c <sb+0x1c>
    80003f68:	9dbd                	addw	a1,a1,a5
    80003f6a:	dedff0ef          	jal	80003d56 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003f6e:	0074f713          	andi	a4,s1,7
    80003f72:	4785                	li	a5,1
    80003f74:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003f78:	14ce                	slli	s1,s1,0x33
    80003f7a:	90d9                	srli	s1,s1,0x36
    80003f7c:	00950733          	add	a4,a0,s1
    80003f80:	05874703          	lbu	a4,88(a4)
    80003f84:	00e7f6b3          	and	a3,a5,a4
    80003f88:	c29d                	beqz	a3,80003fae <bfree+0x60>
    80003f8a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003f8c:	94aa                	add	s1,s1,a0
    80003f8e:	fff7c793          	not	a5,a5
    80003f92:	8f7d                	and	a4,a4,a5
    80003f94:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003f98:	7f9000ef          	jal	80004f90 <log_write>
  brelse(bp);
    80003f9c:	854a                	mv	a0,s2
    80003f9e:	ec1ff0ef          	jal	80003e5e <brelse>
}
    80003fa2:	60e2                	ld	ra,24(sp)
    80003fa4:	6442                	ld	s0,16(sp)
    80003fa6:	64a2                	ld	s1,8(sp)
    80003fa8:	6902                	ld	s2,0(sp)
    80003faa:	6105                	addi	sp,sp,32
    80003fac:	8082                	ret
    panic("freeing free block");
    80003fae:	00005517          	auipc	a0,0x5
    80003fb2:	88250513          	addi	a0,a0,-1918 # 80008830 <etext+0x830>
    80003fb6:	82bfc0ef          	jal	800007e0 <panic>

0000000080003fba <balloc>:
{
    80003fba:	711d                	addi	sp,sp,-96
    80003fbc:	ec86                	sd	ra,88(sp)
    80003fbe:	e8a2                	sd	s0,80(sp)
    80003fc0:	e4a6                	sd	s1,72(sp)
    80003fc2:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003fc4:	00064797          	auipc	a5,0x64
    80003fc8:	6807a783          	lw	a5,1664(a5) # 80068644 <sb+0x4>
    80003fcc:	0e078f63          	beqz	a5,800040ca <balloc+0x110>
    80003fd0:	e0ca                	sd	s2,64(sp)
    80003fd2:	fc4e                	sd	s3,56(sp)
    80003fd4:	f852                	sd	s4,48(sp)
    80003fd6:	f456                	sd	s5,40(sp)
    80003fd8:	f05a                	sd	s6,32(sp)
    80003fda:	ec5e                	sd	s7,24(sp)
    80003fdc:	e862                	sd	s8,16(sp)
    80003fde:	e466                	sd	s9,8(sp)
    80003fe0:	8baa                	mv	s7,a0
    80003fe2:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003fe4:	00064b17          	auipc	s6,0x64
    80003fe8:	65cb0b13          	addi	s6,s6,1628 # 80068640 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003fec:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80003fee:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003ff0:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003ff2:	6c89                	lui	s9,0x2
    80003ff4:	a0b5                	j	80004060 <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003ff6:	97ca                	add	a5,a5,s2
    80003ff8:	8e55                	or	a2,a2,a3
    80003ffa:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003ffe:	854a                	mv	a0,s2
    80004000:	791000ef          	jal	80004f90 <log_write>
        brelse(bp);
    80004004:	854a                	mv	a0,s2
    80004006:	e59ff0ef          	jal	80003e5e <brelse>
  bp = bread(dev, bno);
    8000400a:	85a6                	mv	a1,s1
    8000400c:	855e                	mv	a0,s7
    8000400e:	d49ff0ef          	jal	80003d56 <bread>
    80004012:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80004014:	40000613          	li	a2,1024
    80004018:	4581                	li	a1,0
    8000401a:	05850513          	addi	a0,a0,88
    8000401e:	c85fc0ef          	jal	80000ca2 <memset>
  log_write(bp);
    80004022:	854a                	mv	a0,s2
    80004024:	76d000ef          	jal	80004f90 <log_write>
  brelse(bp);
    80004028:	854a                	mv	a0,s2
    8000402a:	e35ff0ef          	jal	80003e5e <brelse>
}
    8000402e:	6906                	ld	s2,64(sp)
    80004030:	79e2                	ld	s3,56(sp)
    80004032:	7a42                	ld	s4,48(sp)
    80004034:	7aa2                	ld	s5,40(sp)
    80004036:	7b02                	ld	s6,32(sp)
    80004038:	6be2                	ld	s7,24(sp)
    8000403a:	6c42                	ld	s8,16(sp)
    8000403c:	6ca2                	ld	s9,8(sp)
}
    8000403e:	8526                	mv	a0,s1
    80004040:	60e6                	ld	ra,88(sp)
    80004042:	6446                	ld	s0,80(sp)
    80004044:	64a6                	ld	s1,72(sp)
    80004046:	6125                	addi	sp,sp,96
    80004048:	8082                	ret
    brelse(bp);
    8000404a:	854a                	mv	a0,s2
    8000404c:	e13ff0ef          	jal	80003e5e <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80004050:	015c87bb          	addw	a5,s9,s5
    80004054:	00078a9b          	sext.w	s5,a5
    80004058:	004b2703          	lw	a4,4(s6)
    8000405c:	04eaff63          	bgeu	s5,a4,800040ba <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80004060:	41fad79b          	sraiw	a5,s5,0x1f
    80004064:	0137d79b          	srliw	a5,a5,0x13
    80004068:	015787bb          	addw	a5,a5,s5
    8000406c:	40d7d79b          	sraiw	a5,a5,0xd
    80004070:	01cb2583          	lw	a1,28(s6)
    80004074:	9dbd                	addw	a1,a1,a5
    80004076:	855e                	mv	a0,s7
    80004078:	cdfff0ef          	jal	80003d56 <bread>
    8000407c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000407e:	004b2503          	lw	a0,4(s6)
    80004082:	000a849b          	sext.w	s1,s5
    80004086:	8762                	mv	a4,s8
    80004088:	fca4f1e3          	bgeu	s1,a0,8000404a <balloc+0x90>
      m = 1 << (bi % 8);
    8000408c:	00777693          	andi	a3,a4,7
    80004090:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80004094:	41f7579b          	sraiw	a5,a4,0x1f
    80004098:	01d7d79b          	srliw	a5,a5,0x1d
    8000409c:	9fb9                	addw	a5,a5,a4
    8000409e:	4037d79b          	sraiw	a5,a5,0x3
    800040a2:	00f90633          	add	a2,s2,a5
    800040a6:	05864603          	lbu	a2,88(a2)
    800040aa:	00c6f5b3          	and	a1,a3,a2
    800040ae:	d5a1                	beqz	a1,80003ff6 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800040b0:	2705                	addiw	a4,a4,1
    800040b2:	2485                	addiw	s1,s1,1
    800040b4:	fd471ae3          	bne	a4,s4,80004088 <balloc+0xce>
    800040b8:	bf49                	j	8000404a <balloc+0x90>
    800040ba:	6906                	ld	s2,64(sp)
    800040bc:	79e2                	ld	s3,56(sp)
    800040be:	7a42                	ld	s4,48(sp)
    800040c0:	7aa2                	ld	s5,40(sp)
    800040c2:	7b02                	ld	s6,32(sp)
    800040c4:	6be2                	ld	s7,24(sp)
    800040c6:	6c42                	ld	s8,16(sp)
    800040c8:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    800040ca:	00004517          	auipc	a0,0x4
    800040ce:	77e50513          	addi	a0,a0,1918 # 80008848 <etext+0x848>
    800040d2:	c28fc0ef          	jal	800004fa <printf>
  return 0;
    800040d6:	4481                	li	s1,0
    800040d8:	b79d                	j	8000403e <balloc+0x84>

00000000800040da <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800040da:	7179                	addi	sp,sp,-48
    800040dc:	f406                	sd	ra,40(sp)
    800040de:	f022                	sd	s0,32(sp)
    800040e0:	ec26                	sd	s1,24(sp)
    800040e2:	e84a                	sd	s2,16(sp)
    800040e4:	e44e                	sd	s3,8(sp)
    800040e6:	1800                	addi	s0,sp,48
    800040e8:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800040ea:	47ad                	li	a5,11
    800040ec:	02b7e663          	bltu	a5,a1,80004118 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    800040f0:	02059793          	slli	a5,a1,0x20
    800040f4:	01e7d593          	srli	a1,a5,0x1e
    800040f8:	00b504b3          	add	s1,a0,a1
    800040fc:	0504a903          	lw	s2,80(s1)
    80004100:	06091a63          	bnez	s2,80004174 <bmap+0x9a>
      addr = balloc(ip->dev);
    80004104:	4108                	lw	a0,0(a0)
    80004106:	eb5ff0ef          	jal	80003fba <balloc>
    8000410a:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    8000410e:	06090363          	beqz	s2,80004174 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80004112:	0524a823          	sw	s2,80(s1)
    80004116:	a8b9                	j	80004174 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80004118:	ff45849b          	addiw	s1,a1,-12
    8000411c:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80004120:	0ff00793          	li	a5,255
    80004124:	06e7ee63          	bltu	a5,a4,800041a0 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80004128:	08052903          	lw	s2,128(a0)
    8000412c:	00091d63          	bnez	s2,80004146 <bmap+0x6c>
      addr = balloc(ip->dev);
    80004130:	4108                	lw	a0,0(a0)
    80004132:	e89ff0ef          	jal	80003fba <balloc>
    80004136:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    8000413a:	02090d63          	beqz	s2,80004174 <bmap+0x9a>
    8000413e:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80004140:	0929a023          	sw	s2,128(s3)
    80004144:	a011                	j	80004148 <bmap+0x6e>
    80004146:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80004148:	85ca                	mv	a1,s2
    8000414a:	0009a503          	lw	a0,0(s3)
    8000414e:	c09ff0ef          	jal	80003d56 <bread>
    80004152:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80004154:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80004158:	02049713          	slli	a4,s1,0x20
    8000415c:	01e75593          	srli	a1,a4,0x1e
    80004160:	00b784b3          	add	s1,a5,a1
    80004164:	0004a903          	lw	s2,0(s1)
    80004168:	00090e63          	beqz	s2,80004184 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000416c:	8552                	mv	a0,s4
    8000416e:	cf1ff0ef          	jal	80003e5e <brelse>
    return addr;
    80004172:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80004174:	854a                	mv	a0,s2
    80004176:	70a2                	ld	ra,40(sp)
    80004178:	7402                	ld	s0,32(sp)
    8000417a:	64e2                	ld	s1,24(sp)
    8000417c:	6942                	ld	s2,16(sp)
    8000417e:	69a2                	ld	s3,8(sp)
    80004180:	6145                	addi	sp,sp,48
    80004182:	8082                	ret
      addr = balloc(ip->dev);
    80004184:	0009a503          	lw	a0,0(s3)
    80004188:	e33ff0ef          	jal	80003fba <balloc>
    8000418c:	0005091b          	sext.w	s2,a0
      if(addr){
    80004190:	fc090ee3          	beqz	s2,8000416c <bmap+0x92>
        a[bn] = addr;
    80004194:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80004198:	8552                	mv	a0,s4
    8000419a:	5f7000ef          	jal	80004f90 <log_write>
    8000419e:	b7f9                	j	8000416c <bmap+0x92>
    800041a0:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800041a2:	00004517          	auipc	a0,0x4
    800041a6:	6be50513          	addi	a0,a0,1726 # 80008860 <etext+0x860>
    800041aa:	e36fc0ef          	jal	800007e0 <panic>

00000000800041ae <iget>:
{
    800041ae:	7179                	addi	sp,sp,-48
    800041b0:	f406                	sd	ra,40(sp)
    800041b2:	f022                	sd	s0,32(sp)
    800041b4:	ec26                	sd	s1,24(sp)
    800041b6:	e84a                	sd	s2,16(sp)
    800041b8:	e44e                	sd	s3,8(sp)
    800041ba:	e052                	sd	s4,0(sp)
    800041bc:	1800                	addi	s0,sp,48
    800041be:	89aa                	mv	s3,a0
    800041c0:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800041c2:	00064517          	auipc	a0,0x64
    800041c6:	49e50513          	addi	a0,a0,1182 # 80068660 <itable>
    800041ca:	a05fc0ef          	jal	80000bce <acquire>
  empty = 0;
    800041ce:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800041d0:	00064497          	auipc	s1,0x64
    800041d4:	4a848493          	addi	s1,s1,1192 # 80068678 <itable+0x18>
    800041d8:	00066697          	auipc	a3,0x66
    800041dc:	f3068693          	addi	a3,a3,-208 # 8006a108 <log>
    800041e0:	a039                	j	800041ee <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800041e2:	02090963          	beqz	s2,80004214 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800041e6:	08848493          	addi	s1,s1,136
    800041ea:	02d48863          	beq	s1,a3,8000421a <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800041ee:	449c                	lw	a5,8(s1)
    800041f0:	fef059e3          	blez	a5,800041e2 <iget+0x34>
    800041f4:	4098                	lw	a4,0(s1)
    800041f6:	ff3716e3          	bne	a4,s3,800041e2 <iget+0x34>
    800041fa:	40d8                	lw	a4,4(s1)
    800041fc:	ff4713e3          	bne	a4,s4,800041e2 <iget+0x34>
      ip->ref++;
    80004200:	2785                	addiw	a5,a5,1
    80004202:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80004204:	00064517          	auipc	a0,0x64
    80004208:	45c50513          	addi	a0,a0,1116 # 80068660 <itable>
    8000420c:	a5bfc0ef          	jal	80000c66 <release>
      return ip;
    80004210:	8926                	mv	s2,s1
    80004212:	a02d                	j	8000423c <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80004214:	fbe9                	bnez	a5,800041e6 <iget+0x38>
      empty = ip;
    80004216:	8926                	mv	s2,s1
    80004218:	b7f9                	j	800041e6 <iget+0x38>
  if(empty == 0)
    8000421a:	02090a63          	beqz	s2,8000424e <iget+0xa0>
  ip->dev = dev;
    8000421e:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80004222:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80004226:	4785                	li	a5,1
    80004228:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000422c:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80004230:	00064517          	auipc	a0,0x64
    80004234:	43050513          	addi	a0,a0,1072 # 80068660 <itable>
    80004238:	a2ffc0ef          	jal	80000c66 <release>
}
    8000423c:	854a                	mv	a0,s2
    8000423e:	70a2                	ld	ra,40(sp)
    80004240:	7402                	ld	s0,32(sp)
    80004242:	64e2                	ld	s1,24(sp)
    80004244:	6942                	ld	s2,16(sp)
    80004246:	69a2                	ld	s3,8(sp)
    80004248:	6a02                	ld	s4,0(sp)
    8000424a:	6145                	addi	sp,sp,48
    8000424c:	8082                	ret
    panic("iget: no inodes");
    8000424e:	00004517          	auipc	a0,0x4
    80004252:	62a50513          	addi	a0,a0,1578 # 80008878 <etext+0x878>
    80004256:	d8afc0ef          	jal	800007e0 <panic>

000000008000425a <iinit>:
{
    8000425a:	7179                	addi	sp,sp,-48
    8000425c:	f406                	sd	ra,40(sp)
    8000425e:	f022                	sd	s0,32(sp)
    80004260:	ec26                	sd	s1,24(sp)
    80004262:	e84a                	sd	s2,16(sp)
    80004264:	e44e                	sd	s3,8(sp)
    80004266:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80004268:	00004597          	auipc	a1,0x4
    8000426c:	62058593          	addi	a1,a1,1568 # 80008888 <etext+0x888>
    80004270:	00064517          	auipc	a0,0x64
    80004274:	3f050513          	addi	a0,a0,1008 # 80068660 <itable>
    80004278:	8d7fc0ef          	jal	80000b4e <initlock>
  for(i = 0; i < NINODE; i++) {
    8000427c:	00064497          	auipc	s1,0x64
    80004280:	40c48493          	addi	s1,s1,1036 # 80068688 <itable+0x28>
    80004284:	00066997          	auipc	s3,0x66
    80004288:	e9498993          	addi	s3,s3,-364 # 8006a118 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000428c:	00004917          	auipc	s2,0x4
    80004290:	60490913          	addi	s2,s2,1540 # 80008890 <etext+0x890>
    80004294:	85ca                	mv	a1,s2
    80004296:	8526                	mv	a0,s1
    80004298:	5bb000ef          	jal	80005052 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000429c:	08848493          	addi	s1,s1,136
    800042a0:	ff349ae3          	bne	s1,s3,80004294 <iinit+0x3a>
}
    800042a4:	70a2                	ld	ra,40(sp)
    800042a6:	7402                	ld	s0,32(sp)
    800042a8:	64e2                	ld	s1,24(sp)
    800042aa:	6942                	ld	s2,16(sp)
    800042ac:	69a2                	ld	s3,8(sp)
    800042ae:	6145                	addi	sp,sp,48
    800042b0:	8082                	ret

00000000800042b2 <ialloc>:
{
    800042b2:	7139                	addi	sp,sp,-64
    800042b4:	fc06                	sd	ra,56(sp)
    800042b6:	f822                	sd	s0,48(sp)
    800042b8:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800042ba:	00064717          	auipc	a4,0x64
    800042be:	39272703          	lw	a4,914(a4) # 8006864c <sb+0xc>
    800042c2:	4785                	li	a5,1
    800042c4:	06e7f063          	bgeu	a5,a4,80004324 <ialloc+0x72>
    800042c8:	f426                	sd	s1,40(sp)
    800042ca:	f04a                	sd	s2,32(sp)
    800042cc:	ec4e                	sd	s3,24(sp)
    800042ce:	e852                	sd	s4,16(sp)
    800042d0:	e456                	sd	s5,8(sp)
    800042d2:	e05a                	sd	s6,0(sp)
    800042d4:	8aaa                	mv	s5,a0
    800042d6:	8b2e                	mv	s6,a1
    800042d8:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800042da:	00064a17          	auipc	s4,0x64
    800042de:	366a0a13          	addi	s4,s4,870 # 80068640 <sb>
    800042e2:	00495593          	srli	a1,s2,0x4
    800042e6:	018a2783          	lw	a5,24(s4)
    800042ea:	9dbd                	addw	a1,a1,a5
    800042ec:	8556                	mv	a0,s5
    800042ee:	a69ff0ef          	jal	80003d56 <bread>
    800042f2:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800042f4:	05850993          	addi	s3,a0,88
    800042f8:	00f97793          	andi	a5,s2,15
    800042fc:	079a                	slli	a5,a5,0x6
    800042fe:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80004300:	00099783          	lh	a5,0(s3)
    80004304:	cb9d                	beqz	a5,8000433a <ialloc+0x88>
    brelse(bp);
    80004306:	b59ff0ef          	jal	80003e5e <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000430a:	0905                	addi	s2,s2,1
    8000430c:	00ca2703          	lw	a4,12(s4)
    80004310:	0009079b          	sext.w	a5,s2
    80004314:	fce7e7e3          	bltu	a5,a4,800042e2 <ialloc+0x30>
    80004318:	74a2                	ld	s1,40(sp)
    8000431a:	7902                	ld	s2,32(sp)
    8000431c:	69e2                	ld	s3,24(sp)
    8000431e:	6a42                	ld	s4,16(sp)
    80004320:	6aa2                	ld	s5,8(sp)
    80004322:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80004324:	00004517          	auipc	a0,0x4
    80004328:	57450513          	addi	a0,a0,1396 # 80008898 <etext+0x898>
    8000432c:	9cefc0ef          	jal	800004fa <printf>
  return 0;
    80004330:	4501                	li	a0,0
}
    80004332:	70e2                	ld	ra,56(sp)
    80004334:	7442                	ld	s0,48(sp)
    80004336:	6121                	addi	sp,sp,64
    80004338:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000433a:	04000613          	li	a2,64
    8000433e:	4581                	li	a1,0
    80004340:	854e                	mv	a0,s3
    80004342:	961fc0ef          	jal	80000ca2 <memset>
      dip->type = type;
    80004346:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000434a:	8526                	mv	a0,s1
    8000434c:	445000ef          	jal	80004f90 <log_write>
      brelse(bp);
    80004350:	8526                	mv	a0,s1
    80004352:	b0dff0ef          	jal	80003e5e <brelse>
      return iget(dev, inum);
    80004356:	0009059b          	sext.w	a1,s2
    8000435a:	8556                	mv	a0,s5
    8000435c:	e53ff0ef          	jal	800041ae <iget>
    80004360:	74a2                	ld	s1,40(sp)
    80004362:	7902                	ld	s2,32(sp)
    80004364:	69e2                	ld	s3,24(sp)
    80004366:	6a42                	ld	s4,16(sp)
    80004368:	6aa2                	ld	s5,8(sp)
    8000436a:	6b02                	ld	s6,0(sp)
    8000436c:	b7d9                	j	80004332 <ialloc+0x80>

000000008000436e <iupdate>:
{
    8000436e:	1101                	addi	sp,sp,-32
    80004370:	ec06                	sd	ra,24(sp)
    80004372:	e822                	sd	s0,16(sp)
    80004374:	e426                	sd	s1,8(sp)
    80004376:	e04a                	sd	s2,0(sp)
    80004378:	1000                	addi	s0,sp,32
    8000437a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000437c:	415c                	lw	a5,4(a0)
    8000437e:	0047d79b          	srliw	a5,a5,0x4
    80004382:	00064597          	auipc	a1,0x64
    80004386:	2d65a583          	lw	a1,726(a1) # 80068658 <sb+0x18>
    8000438a:	9dbd                	addw	a1,a1,a5
    8000438c:	4108                	lw	a0,0(a0)
    8000438e:	9c9ff0ef          	jal	80003d56 <bread>
    80004392:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80004394:	05850793          	addi	a5,a0,88
    80004398:	40d8                	lw	a4,4(s1)
    8000439a:	8b3d                	andi	a4,a4,15
    8000439c:	071a                	slli	a4,a4,0x6
    8000439e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800043a0:	04449703          	lh	a4,68(s1)
    800043a4:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800043a8:	04649703          	lh	a4,70(s1)
    800043ac:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800043b0:	04849703          	lh	a4,72(s1)
    800043b4:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800043b8:	04a49703          	lh	a4,74(s1)
    800043bc:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800043c0:	44f8                	lw	a4,76(s1)
    800043c2:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800043c4:	03400613          	li	a2,52
    800043c8:	05048593          	addi	a1,s1,80
    800043cc:	00c78513          	addi	a0,a5,12
    800043d0:	92ffc0ef          	jal	80000cfe <memmove>
  log_write(bp);
    800043d4:	854a                	mv	a0,s2
    800043d6:	3bb000ef          	jal	80004f90 <log_write>
  brelse(bp);
    800043da:	854a                	mv	a0,s2
    800043dc:	a83ff0ef          	jal	80003e5e <brelse>
}
    800043e0:	60e2                	ld	ra,24(sp)
    800043e2:	6442                	ld	s0,16(sp)
    800043e4:	64a2                	ld	s1,8(sp)
    800043e6:	6902                	ld	s2,0(sp)
    800043e8:	6105                	addi	sp,sp,32
    800043ea:	8082                	ret

00000000800043ec <idup>:
{
    800043ec:	1101                	addi	sp,sp,-32
    800043ee:	ec06                	sd	ra,24(sp)
    800043f0:	e822                	sd	s0,16(sp)
    800043f2:	e426                	sd	s1,8(sp)
    800043f4:	1000                	addi	s0,sp,32
    800043f6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800043f8:	00064517          	auipc	a0,0x64
    800043fc:	26850513          	addi	a0,a0,616 # 80068660 <itable>
    80004400:	fcefc0ef          	jal	80000bce <acquire>
  ip->ref++;
    80004404:	449c                	lw	a5,8(s1)
    80004406:	2785                	addiw	a5,a5,1
    80004408:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000440a:	00064517          	auipc	a0,0x64
    8000440e:	25650513          	addi	a0,a0,598 # 80068660 <itable>
    80004412:	855fc0ef          	jal	80000c66 <release>
}
    80004416:	8526                	mv	a0,s1
    80004418:	60e2                	ld	ra,24(sp)
    8000441a:	6442                	ld	s0,16(sp)
    8000441c:	64a2                	ld	s1,8(sp)
    8000441e:	6105                	addi	sp,sp,32
    80004420:	8082                	ret

0000000080004422 <ilock>:
{
    80004422:	1101                	addi	sp,sp,-32
    80004424:	ec06                	sd	ra,24(sp)
    80004426:	e822                	sd	s0,16(sp)
    80004428:	e426                	sd	s1,8(sp)
    8000442a:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000442c:	cd19                	beqz	a0,8000444a <ilock+0x28>
    8000442e:	84aa                	mv	s1,a0
    80004430:	451c                	lw	a5,8(a0)
    80004432:	00f05c63          	blez	a5,8000444a <ilock+0x28>
  acquiresleep(&ip->lock);
    80004436:	0541                	addi	a0,a0,16
    80004438:	451000ef          	jal	80005088 <acquiresleep>
  if(ip->valid == 0){
    8000443c:	40bc                	lw	a5,64(s1)
    8000443e:	cf89                	beqz	a5,80004458 <ilock+0x36>
}
    80004440:	60e2                	ld	ra,24(sp)
    80004442:	6442                	ld	s0,16(sp)
    80004444:	64a2                	ld	s1,8(sp)
    80004446:	6105                	addi	sp,sp,32
    80004448:	8082                	ret
    8000444a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000444c:	00004517          	auipc	a0,0x4
    80004450:	46450513          	addi	a0,a0,1124 # 800088b0 <etext+0x8b0>
    80004454:	b8cfc0ef          	jal	800007e0 <panic>
    80004458:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000445a:	40dc                	lw	a5,4(s1)
    8000445c:	0047d79b          	srliw	a5,a5,0x4
    80004460:	00064597          	auipc	a1,0x64
    80004464:	1f85a583          	lw	a1,504(a1) # 80068658 <sb+0x18>
    80004468:	9dbd                	addw	a1,a1,a5
    8000446a:	4088                	lw	a0,0(s1)
    8000446c:	8ebff0ef          	jal	80003d56 <bread>
    80004470:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80004472:	05850593          	addi	a1,a0,88
    80004476:	40dc                	lw	a5,4(s1)
    80004478:	8bbd                	andi	a5,a5,15
    8000447a:	079a                	slli	a5,a5,0x6
    8000447c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000447e:	00059783          	lh	a5,0(a1)
    80004482:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80004486:	00259783          	lh	a5,2(a1)
    8000448a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000448e:	00459783          	lh	a5,4(a1)
    80004492:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80004496:	00659783          	lh	a5,6(a1)
    8000449a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000449e:	459c                	lw	a5,8(a1)
    800044a0:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800044a2:	03400613          	li	a2,52
    800044a6:	05b1                	addi	a1,a1,12
    800044a8:	05048513          	addi	a0,s1,80
    800044ac:	853fc0ef          	jal	80000cfe <memmove>
    brelse(bp);
    800044b0:	854a                	mv	a0,s2
    800044b2:	9adff0ef          	jal	80003e5e <brelse>
    ip->valid = 1;
    800044b6:	4785                	li	a5,1
    800044b8:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800044ba:	04449783          	lh	a5,68(s1)
    800044be:	c399                	beqz	a5,800044c4 <ilock+0xa2>
    800044c0:	6902                	ld	s2,0(sp)
    800044c2:	bfbd                	j	80004440 <ilock+0x1e>
      panic("ilock: no type");
    800044c4:	00004517          	auipc	a0,0x4
    800044c8:	3f450513          	addi	a0,a0,1012 # 800088b8 <etext+0x8b8>
    800044cc:	b14fc0ef          	jal	800007e0 <panic>

00000000800044d0 <iunlock>:
{
    800044d0:	1101                	addi	sp,sp,-32
    800044d2:	ec06                	sd	ra,24(sp)
    800044d4:	e822                	sd	s0,16(sp)
    800044d6:	e426                	sd	s1,8(sp)
    800044d8:	e04a                	sd	s2,0(sp)
    800044da:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800044dc:	c505                	beqz	a0,80004504 <iunlock+0x34>
    800044de:	84aa                	mv	s1,a0
    800044e0:	01050913          	addi	s2,a0,16
    800044e4:	854a                	mv	a0,s2
    800044e6:	421000ef          	jal	80005106 <holdingsleep>
    800044ea:	cd09                	beqz	a0,80004504 <iunlock+0x34>
    800044ec:	449c                	lw	a5,8(s1)
    800044ee:	00f05b63          	blez	a5,80004504 <iunlock+0x34>
  releasesleep(&ip->lock);
    800044f2:	854a                	mv	a0,s2
    800044f4:	3db000ef          	jal	800050ce <releasesleep>
}
    800044f8:	60e2                	ld	ra,24(sp)
    800044fa:	6442                	ld	s0,16(sp)
    800044fc:	64a2                	ld	s1,8(sp)
    800044fe:	6902                	ld	s2,0(sp)
    80004500:	6105                	addi	sp,sp,32
    80004502:	8082                	ret
    panic("iunlock");
    80004504:	00004517          	auipc	a0,0x4
    80004508:	3c450513          	addi	a0,a0,964 # 800088c8 <etext+0x8c8>
    8000450c:	ad4fc0ef          	jal	800007e0 <panic>

0000000080004510 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80004510:	7179                	addi	sp,sp,-48
    80004512:	f406                	sd	ra,40(sp)
    80004514:	f022                	sd	s0,32(sp)
    80004516:	ec26                	sd	s1,24(sp)
    80004518:	e84a                	sd	s2,16(sp)
    8000451a:	e44e                	sd	s3,8(sp)
    8000451c:	1800                	addi	s0,sp,48
    8000451e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80004520:	05050493          	addi	s1,a0,80
    80004524:	08050913          	addi	s2,a0,128
    80004528:	a021                	j	80004530 <itrunc+0x20>
    8000452a:	0491                	addi	s1,s1,4
    8000452c:	01248b63          	beq	s1,s2,80004542 <itrunc+0x32>
    if(ip->addrs[i]){
    80004530:	408c                	lw	a1,0(s1)
    80004532:	dde5                	beqz	a1,8000452a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80004534:	0009a503          	lw	a0,0(s3)
    80004538:	a17ff0ef          	jal	80003f4e <bfree>
      ip->addrs[i] = 0;
    8000453c:	0004a023          	sw	zero,0(s1)
    80004540:	b7ed                	j	8000452a <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80004542:	0809a583          	lw	a1,128(s3)
    80004546:	ed89                	bnez	a1,80004560 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80004548:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000454c:	854e                	mv	a0,s3
    8000454e:	e21ff0ef          	jal	8000436e <iupdate>
}
    80004552:	70a2                	ld	ra,40(sp)
    80004554:	7402                	ld	s0,32(sp)
    80004556:	64e2                	ld	s1,24(sp)
    80004558:	6942                	ld	s2,16(sp)
    8000455a:	69a2                	ld	s3,8(sp)
    8000455c:	6145                	addi	sp,sp,48
    8000455e:	8082                	ret
    80004560:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80004562:	0009a503          	lw	a0,0(s3)
    80004566:	ff0ff0ef          	jal	80003d56 <bread>
    8000456a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000456c:	05850493          	addi	s1,a0,88
    80004570:	45850913          	addi	s2,a0,1112
    80004574:	a021                	j	8000457c <itrunc+0x6c>
    80004576:	0491                	addi	s1,s1,4
    80004578:	01248963          	beq	s1,s2,8000458a <itrunc+0x7a>
      if(a[j])
    8000457c:	408c                	lw	a1,0(s1)
    8000457e:	dde5                	beqz	a1,80004576 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80004580:	0009a503          	lw	a0,0(s3)
    80004584:	9cbff0ef          	jal	80003f4e <bfree>
    80004588:	b7fd                	j	80004576 <itrunc+0x66>
    brelse(bp);
    8000458a:	8552                	mv	a0,s4
    8000458c:	8d3ff0ef          	jal	80003e5e <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80004590:	0809a583          	lw	a1,128(s3)
    80004594:	0009a503          	lw	a0,0(s3)
    80004598:	9b7ff0ef          	jal	80003f4e <bfree>
    ip->addrs[NDIRECT] = 0;
    8000459c:	0809a023          	sw	zero,128(s3)
    800045a0:	6a02                	ld	s4,0(sp)
    800045a2:	b75d                	j	80004548 <itrunc+0x38>

00000000800045a4 <iput>:
{
    800045a4:	1101                	addi	sp,sp,-32
    800045a6:	ec06                	sd	ra,24(sp)
    800045a8:	e822                	sd	s0,16(sp)
    800045aa:	e426                	sd	s1,8(sp)
    800045ac:	1000                	addi	s0,sp,32
    800045ae:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800045b0:	00064517          	auipc	a0,0x64
    800045b4:	0b050513          	addi	a0,a0,176 # 80068660 <itable>
    800045b8:	e16fc0ef          	jal	80000bce <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800045bc:	4498                	lw	a4,8(s1)
    800045be:	4785                	li	a5,1
    800045c0:	02f70063          	beq	a4,a5,800045e0 <iput+0x3c>
  ip->ref--;
    800045c4:	449c                	lw	a5,8(s1)
    800045c6:	37fd                	addiw	a5,a5,-1
    800045c8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800045ca:	00064517          	auipc	a0,0x64
    800045ce:	09650513          	addi	a0,a0,150 # 80068660 <itable>
    800045d2:	e94fc0ef          	jal	80000c66 <release>
}
    800045d6:	60e2                	ld	ra,24(sp)
    800045d8:	6442                	ld	s0,16(sp)
    800045da:	64a2                	ld	s1,8(sp)
    800045dc:	6105                	addi	sp,sp,32
    800045de:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800045e0:	40bc                	lw	a5,64(s1)
    800045e2:	d3ed                	beqz	a5,800045c4 <iput+0x20>
    800045e4:	04a49783          	lh	a5,74(s1)
    800045e8:	fff1                	bnez	a5,800045c4 <iput+0x20>
    800045ea:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800045ec:	01048913          	addi	s2,s1,16
    800045f0:	854a                	mv	a0,s2
    800045f2:	297000ef          	jal	80005088 <acquiresleep>
    release(&itable.lock);
    800045f6:	00064517          	auipc	a0,0x64
    800045fa:	06a50513          	addi	a0,a0,106 # 80068660 <itable>
    800045fe:	e68fc0ef          	jal	80000c66 <release>
    itrunc(ip);
    80004602:	8526                	mv	a0,s1
    80004604:	f0dff0ef          	jal	80004510 <itrunc>
    ip->type = 0;
    80004608:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    8000460c:	8526                	mv	a0,s1
    8000460e:	d61ff0ef          	jal	8000436e <iupdate>
    ip->valid = 0;
    80004612:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80004616:	854a                	mv	a0,s2
    80004618:	2b7000ef          	jal	800050ce <releasesleep>
    acquire(&itable.lock);
    8000461c:	00064517          	auipc	a0,0x64
    80004620:	04450513          	addi	a0,a0,68 # 80068660 <itable>
    80004624:	daafc0ef          	jal	80000bce <acquire>
    80004628:	6902                	ld	s2,0(sp)
    8000462a:	bf69                	j	800045c4 <iput+0x20>

000000008000462c <iunlockput>:
{
    8000462c:	1101                	addi	sp,sp,-32
    8000462e:	ec06                	sd	ra,24(sp)
    80004630:	e822                	sd	s0,16(sp)
    80004632:	e426                	sd	s1,8(sp)
    80004634:	1000                	addi	s0,sp,32
    80004636:	84aa                	mv	s1,a0
  iunlock(ip);
    80004638:	e99ff0ef          	jal	800044d0 <iunlock>
  iput(ip);
    8000463c:	8526                	mv	a0,s1
    8000463e:	f67ff0ef          	jal	800045a4 <iput>
}
    80004642:	60e2                	ld	ra,24(sp)
    80004644:	6442                	ld	s0,16(sp)
    80004646:	64a2                	ld	s1,8(sp)
    80004648:	6105                	addi	sp,sp,32
    8000464a:	8082                	ret

000000008000464c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000464c:	00064717          	auipc	a4,0x64
    80004650:	00072703          	lw	a4,0(a4) # 8006864c <sb+0xc>
    80004654:	4785                	li	a5,1
    80004656:	0ae7ff63          	bgeu	a5,a4,80004714 <ireclaim+0xc8>
{
    8000465a:	7139                	addi	sp,sp,-64
    8000465c:	fc06                	sd	ra,56(sp)
    8000465e:	f822                	sd	s0,48(sp)
    80004660:	f426                	sd	s1,40(sp)
    80004662:	f04a                	sd	s2,32(sp)
    80004664:	ec4e                	sd	s3,24(sp)
    80004666:	e852                	sd	s4,16(sp)
    80004668:	e456                	sd	s5,8(sp)
    8000466a:	e05a                	sd	s6,0(sp)
    8000466c:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000466e:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80004670:	00050a1b          	sext.w	s4,a0
    80004674:	00064a97          	auipc	s5,0x64
    80004678:	fcca8a93          	addi	s5,s5,-52 # 80068640 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    8000467c:	00004b17          	auipc	s6,0x4
    80004680:	254b0b13          	addi	s6,s6,596 # 800088d0 <etext+0x8d0>
    80004684:	a099                	j	800046ca <ireclaim+0x7e>
    80004686:	85ce                	mv	a1,s3
    80004688:	855a                	mv	a0,s6
    8000468a:	e71fb0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000468e:	85ce                	mv	a1,s3
    80004690:	8552                	mv	a0,s4
    80004692:	b1dff0ef          	jal	800041ae <iget>
    80004696:	89aa                	mv	s3,a0
    brelse(bp);
    80004698:	854a                	mv	a0,s2
    8000469a:	fc4ff0ef          	jal	80003e5e <brelse>
    if (ip) {
    8000469e:	00098f63          	beqz	s3,800046bc <ireclaim+0x70>
      begin_op();
    800046a2:	76a000ef          	jal	80004e0c <begin_op>
      ilock(ip);
    800046a6:	854e                	mv	a0,s3
    800046a8:	d7bff0ef          	jal	80004422 <ilock>
      iunlock(ip);
    800046ac:	854e                	mv	a0,s3
    800046ae:	e23ff0ef          	jal	800044d0 <iunlock>
      iput(ip);
    800046b2:	854e                	mv	a0,s3
    800046b4:	ef1ff0ef          	jal	800045a4 <iput>
      end_op();
    800046b8:	7be000ef          	jal	80004e76 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800046bc:	0485                	addi	s1,s1,1
    800046be:	00caa703          	lw	a4,12(s5)
    800046c2:	0004879b          	sext.w	a5,s1
    800046c6:	02e7fd63          	bgeu	a5,a4,80004700 <ireclaim+0xb4>
    800046ca:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800046ce:	0044d593          	srli	a1,s1,0x4
    800046d2:	018aa783          	lw	a5,24(s5)
    800046d6:	9dbd                	addw	a1,a1,a5
    800046d8:	8552                	mv	a0,s4
    800046da:	e7cff0ef          	jal	80003d56 <bread>
    800046de:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800046e0:	05850793          	addi	a5,a0,88
    800046e4:	00f9f713          	andi	a4,s3,15
    800046e8:	071a                	slli	a4,a4,0x6
    800046ea:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    800046ec:	00079703          	lh	a4,0(a5)
    800046f0:	c701                	beqz	a4,800046f8 <ireclaim+0xac>
    800046f2:	00679783          	lh	a5,6(a5)
    800046f6:	dbc1                	beqz	a5,80004686 <ireclaim+0x3a>
    brelse(bp);
    800046f8:	854a                	mv	a0,s2
    800046fa:	f64ff0ef          	jal	80003e5e <brelse>
    if (ip) {
    800046fe:	bf7d                	j	800046bc <ireclaim+0x70>
}
    80004700:	70e2                	ld	ra,56(sp)
    80004702:	7442                	ld	s0,48(sp)
    80004704:	74a2                	ld	s1,40(sp)
    80004706:	7902                	ld	s2,32(sp)
    80004708:	69e2                	ld	s3,24(sp)
    8000470a:	6a42                	ld	s4,16(sp)
    8000470c:	6aa2                	ld	s5,8(sp)
    8000470e:	6b02                	ld	s6,0(sp)
    80004710:	6121                	addi	sp,sp,64
    80004712:	8082                	ret
    80004714:	8082                	ret

0000000080004716 <fsinit>:
fsinit(int dev) {
    80004716:	7179                	addi	sp,sp,-48
    80004718:	f406                	sd	ra,40(sp)
    8000471a:	f022                	sd	s0,32(sp)
    8000471c:	ec26                	sd	s1,24(sp)
    8000471e:	e84a                	sd	s2,16(sp)
    80004720:	e44e                	sd	s3,8(sp)
    80004722:	1800                	addi	s0,sp,48
    80004724:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80004726:	4585                	li	a1,1
    80004728:	e2eff0ef          	jal	80003d56 <bread>
    8000472c:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000472e:	00064997          	auipc	s3,0x64
    80004732:	f1298993          	addi	s3,s3,-238 # 80068640 <sb>
    80004736:	02000613          	li	a2,32
    8000473a:	05850593          	addi	a1,a0,88
    8000473e:	854e                	mv	a0,s3
    80004740:	dbefc0ef          	jal	80000cfe <memmove>
  brelse(bp);
    80004744:	854a                	mv	a0,s2
    80004746:	f18ff0ef          	jal	80003e5e <brelse>
  if(sb.magic != FSMAGIC)
    8000474a:	0009a703          	lw	a4,0(s3)
    8000474e:	102037b7          	lui	a5,0x10203
    80004752:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80004756:	02f71363          	bne	a4,a5,8000477c <fsinit+0x66>
  initlog(dev, &sb);
    8000475a:	00064597          	auipc	a1,0x64
    8000475e:	ee658593          	addi	a1,a1,-282 # 80068640 <sb>
    80004762:	8526                	mv	a0,s1
    80004764:	62a000ef          	jal	80004d8e <initlog>
  ireclaim(dev);
    80004768:	8526                	mv	a0,s1
    8000476a:	ee3ff0ef          	jal	8000464c <ireclaim>
}
    8000476e:	70a2                	ld	ra,40(sp)
    80004770:	7402                	ld	s0,32(sp)
    80004772:	64e2                	ld	s1,24(sp)
    80004774:	6942                	ld	s2,16(sp)
    80004776:	69a2                	ld	s3,8(sp)
    80004778:	6145                	addi	sp,sp,48
    8000477a:	8082                	ret
    panic("invalid file system");
    8000477c:	00004517          	auipc	a0,0x4
    80004780:	17450513          	addi	a0,a0,372 # 800088f0 <etext+0x8f0>
    80004784:	85cfc0ef          	jal	800007e0 <panic>

0000000080004788 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80004788:	1141                	addi	sp,sp,-16
    8000478a:	e422                	sd	s0,8(sp)
    8000478c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000478e:	411c                	lw	a5,0(a0)
    80004790:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80004792:	415c                	lw	a5,4(a0)
    80004794:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80004796:	04451783          	lh	a5,68(a0)
    8000479a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000479e:	04a51783          	lh	a5,74(a0)
    800047a2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800047a6:	04c56783          	lwu	a5,76(a0)
    800047aa:	e99c                	sd	a5,16(a1)
}
    800047ac:	6422                	ld	s0,8(sp)
    800047ae:	0141                	addi	sp,sp,16
    800047b0:	8082                	ret

00000000800047b2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800047b2:	457c                	lw	a5,76(a0)
    800047b4:	0ed7eb63          	bltu	a5,a3,800048aa <readi+0xf8>
{
    800047b8:	7159                	addi	sp,sp,-112
    800047ba:	f486                	sd	ra,104(sp)
    800047bc:	f0a2                	sd	s0,96(sp)
    800047be:	eca6                	sd	s1,88(sp)
    800047c0:	e0d2                	sd	s4,64(sp)
    800047c2:	fc56                	sd	s5,56(sp)
    800047c4:	f85a                	sd	s6,48(sp)
    800047c6:	f45e                	sd	s7,40(sp)
    800047c8:	1880                	addi	s0,sp,112
    800047ca:	8b2a                	mv	s6,a0
    800047cc:	8bae                	mv	s7,a1
    800047ce:	8a32                	mv	s4,a2
    800047d0:	84b6                	mv	s1,a3
    800047d2:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800047d4:	9f35                	addw	a4,a4,a3
    return 0;
    800047d6:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800047d8:	0cd76063          	bltu	a4,a3,80004898 <readi+0xe6>
    800047dc:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    800047de:	00e7f463          	bgeu	a5,a4,800047e6 <readi+0x34>
    n = ip->size - off;
    800047e2:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800047e6:	080a8f63          	beqz	s5,80004884 <readi+0xd2>
    800047ea:	e8ca                	sd	s2,80(sp)
    800047ec:	f062                	sd	s8,32(sp)
    800047ee:	ec66                	sd	s9,24(sp)
    800047f0:	e86a                	sd	s10,16(sp)
    800047f2:	e46e                	sd	s11,8(sp)
    800047f4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800047f6:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800047fa:	5c7d                	li	s8,-1
    800047fc:	a80d                	j	8000482e <readi+0x7c>
    800047fe:	020d1d93          	slli	s11,s10,0x20
    80004802:	020ddd93          	srli	s11,s11,0x20
    80004806:	05890613          	addi	a2,s2,88
    8000480a:	86ee                	mv	a3,s11
    8000480c:	963a                	add	a2,a2,a4
    8000480e:	85d2                	mv	a1,s4
    80004810:	855e                	mv	a0,s7
    80004812:	ac9fe0ef          	jal	800032da <either_copyout>
    80004816:	05850763          	beq	a0,s8,80004864 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000481a:	854a                	mv	a0,s2
    8000481c:	e42ff0ef          	jal	80003e5e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80004820:	013d09bb          	addw	s3,s10,s3
    80004824:	009d04bb          	addw	s1,s10,s1
    80004828:	9a6e                	add	s4,s4,s11
    8000482a:	0559f763          	bgeu	s3,s5,80004878 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    8000482e:	00a4d59b          	srliw	a1,s1,0xa
    80004832:	855a                	mv	a0,s6
    80004834:	8a7ff0ef          	jal	800040da <bmap>
    80004838:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000483c:	c5b1                	beqz	a1,80004888 <readi+0xd6>
    bp = bread(ip->dev, addr);
    8000483e:	000b2503          	lw	a0,0(s6)
    80004842:	d14ff0ef          	jal	80003d56 <bread>
    80004846:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80004848:	3ff4f713          	andi	a4,s1,1023
    8000484c:	40ec87bb          	subw	a5,s9,a4
    80004850:	413a86bb          	subw	a3,s5,s3
    80004854:	8d3e                	mv	s10,a5
    80004856:	2781                	sext.w	a5,a5
    80004858:	0006861b          	sext.w	a2,a3
    8000485c:	faf671e3          	bgeu	a2,a5,800047fe <readi+0x4c>
    80004860:	8d36                	mv	s10,a3
    80004862:	bf71                	j	800047fe <readi+0x4c>
      brelse(bp);
    80004864:	854a                	mv	a0,s2
    80004866:	df8ff0ef          	jal	80003e5e <brelse>
      tot = -1;
    8000486a:	59fd                	li	s3,-1
      break;
    8000486c:	6946                	ld	s2,80(sp)
    8000486e:	7c02                	ld	s8,32(sp)
    80004870:	6ce2                	ld	s9,24(sp)
    80004872:	6d42                	ld	s10,16(sp)
    80004874:	6da2                	ld	s11,8(sp)
    80004876:	a831                	j	80004892 <readi+0xe0>
    80004878:	6946                	ld	s2,80(sp)
    8000487a:	7c02                	ld	s8,32(sp)
    8000487c:	6ce2                	ld	s9,24(sp)
    8000487e:	6d42                	ld	s10,16(sp)
    80004880:	6da2                	ld	s11,8(sp)
    80004882:	a801                	j	80004892 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80004884:	89d6                	mv	s3,s5
    80004886:	a031                	j	80004892 <readi+0xe0>
    80004888:	6946                	ld	s2,80(sp)
    8000488a:	7c02                	ld	s8,32(sp)
    8000488c:	6ce2                	ld	s9,24(sp)
    8000488e:	6d42                	ld	s10,16(sp)
    80004890:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80004892:	0009851b          	sext.w	a0,s3
    80004896:	69a6                	ld	s3,72(sp)
}
    80004898:	70a6                	ld	ra,104(sp)
    8000489a:	7406                	ld	s0,96(sp)
    8000489c:	64e6                	ld	s1,88(sp)
    8000489e:	6a06                	ld	s4,64(sp)
    800048a0:	7ae2                	ld	s5,56(sp)
    800048a2:	7b42                	ld	s6,48(sp)
    800048a4:	7ba2                	ld	s7,40(sp)
    800048a6:	6165                	addi	sp,sp,112
    800048a8:	8082                	ret
    return 0;
    800048aa:	4501                	li	a0,0
}
    800048ac:	8082                	ret

00000000800048ae <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800048ae:	457c                	lw	a5,76(a0)
    800048b0:	10d7e063          	bltu	a5,a3,800049b0 <writei+0x102>
{
    800048b4:	7159                	addi	sp,sp,-112
    800048b6:	f486                	sd	ra,104(sp)
    800048b8:	f0a2                	sd	s0,96(sp)
    800048ba:	e8ca                	sd	s2,80(sp)
    800048bc:	e0d2                	sd	s4,64(sp)
    800048be:	fc56                	sd	s5,56(sp)
    800048c0:	f85a                	sd	s6,48(sp)
    800048c2:	f45e                	sd	s7,40(sp)
    800048c4:	1880                	addi	s0,sp,112
    800048c6:	8aaa                	mv	s5,a0
    800048c8:	8bae                	mv	s7,a1
    800048ca:	8a32                	mv	s4,a2
    800048cc:	8936                	mv	s2,a3
    800048ce:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    800048d0:	00e687bb          	addw	a5,a3,a4
    800048d4:	0ed7e063          	bltu	a5,a3,800049b4 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    800048d8:	00043737          	lui	a4,0x43
    800048dc:	0cf76e63          	bltu	a4,a5,800049b8 <writei+0x10a>
    800048e0:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800048e2:	0a0b0f63          	beqz	s6,800049a0 <writei+0xf2>
    800048e6:	eca6                	sd	s1,88(sp)
    800048e8:	f062                	sd	s8,32(sp)
    800048ea:	ec66                	sd	s9,24(sp)
    800048ec:	e86a                	sd	s10,16(sp)
    800048ee:	e46e                	sd	s11,8(sp)
    800048f0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800048f2:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800048f6:	5c7d                	li	s8,-1
    800048f8:	a825                	j	80004930 <writei+0x82>
    800048fa:	020d1d93          	slli	s11,s10,0x20
    800048fe:	020ddd93          	srli	s11,s11,0x20
    80004902:	05848513          	addi	a0,s1,88
    80004906:	86ee                	mv	a3,s11
    80004908:	8652                	mv	a2,s4
    8000490a:	85de                	mv	a1,s7
    8000490c:	953a                	add	a0,a0,a4
    8000490e:	a17fe0ef          	jal	80003324 <either_copyin>
    80004912:	05850a63          	beq	a0,s8,80004966 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    80004916:	8526                	mv	a0,s1
    80004918:	678000ef          	jal	80004f90 <log_write>
    brelse(bp);
    8000491c:	8526                	mv	a0,s1
    8000491e:	d40ff0ef          	jal	80003e5e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80004922:	013d09bb          	addw	s3,s10,s3
    80004926:	012d093b          	addw	s2,s10,s2
    8000492a:	9a6e                	add	s4,s4,s11
    8000492c:	0569f063          	bgeu	s3,s6,8000496c <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80004930:	00a9559b          	srliw	a1,s2,0xa
    80004934:	8556                	mv	a0,s5
    80004936:	fa4ff0ef          	jal	800040da <bmap>
    8000493a:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000493e:	c59d                	beqz	a1,8000496c <writei+0xbe>
    bp = bread(ip->dev, addr);
    80004940:	000aa503          	lw	a0,0(s5)
    80004944:	c12ff0ef          	jal	80003d56 <bread>
    80004948:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    8000494a:	3ff97713          	andi	a4,s2,1023
    8000494e:	40ec87bb          	subw	a5,s9,a4
    80004952:	413b06bb          	subw	a3,s6,s3
    80004956:	8d3e                	mv	s10,a5
    80004958:	2781                	sext.w	a5,a5
    8000495a:	0006861b          	sext.w	a2,a3
    8000495e:	f8f67ee3          	bgeu	a2,a5,800048fa <writei+0x4c>
    80004962:	8d36                	mv	s10,a3
    80004964:	bf59                	j	800048fa <writei+0x4c>
      brelse(bp);
    80004966:	8526                	mv	a0,s1
    80004968:	cf6ff0ef          	jal	80003e5e <brelse>
  }

  if(off > ip->size)
    8000496c:	04caa783          	lw	a5,76(s5)
    80004970:	0327fa63          	bgeu	a5,s2,800049a4 <writei+0xf6>
    ip->size = off;
    80004974:	052aa623          	sw	s2,76(s5)
    80004978:	64e6                	ld	s1,88(sp)
    8000497a:	7c02                	ld	s8,32(sp)
    8000497c:	6ce2                	ld	s9,24(sp)
    8000497e:	6d42                	ld	s10,16(sp)
    80004980:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80004982:	8556                	mv	a0,s5
    80004984:	9ebff0ef          	jal	8000436e <iupdate>

  return tot;
    80004988:	0009851b          	sext.w	a0,s3
    8000498c:	69a6                	ld	s3,72(sp)
}
    8000498e:	70a6                	ld	ra,104(sp)
    80004990:	7406                	ld	s0,96(sp)
    80004992:	6946                	ld	s2,80(sp)
    80004994:	6a06                	ld	s4,64(sp)
    80004996:	7ae2                	ld	s5,56(sp)
    80004998:	7b42                	ld	s6,48(sp)
    8000499a:	7ba2                	ld	s7,40(sp)
    8000499c:	6165                	addi	sp,sp,112
    8000499e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800049a0:	89da                	mv	s3,s6
    800049a2:	b7c5                	j	80004982 <writei+0xd4>
    800049a4:	64e6                	ld	s1,88(sp)
    800049a6:	7c02                	ld	s8,32(sp)
    800049a8:	6ce2                	ld	s9,24(sp)
    800049aa:	6d42                	ld	s10,16(sp)
    800049ac:	6da2                	ld	s11,8(sp)
    800049ae:	bfd1                	j	80004982 <writei+0xd4>
    return -1;
    800049b0:	557d                	li	a0,-1
}
    800049b2:	8082                	ret
    return -1;
    800049b4:	557d                	li	a0,-1
    800049b6:	bfe1                	j	8000498e <writei+0xe0>
    return -1;
    800049b8:	557d                	li	a0,-1
    800049ba:	bfd1                	j	8000498e <writei+0xe0>

00000000800049bc <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    800049bc:	1141                	addi	sp,sp,-16
    800049be:	e406                	sd	ra,8(sp)
    800049c0:	e022                	sd	s0,0(sp)
    800049c2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    800049c4:	4639                	li	a2,14
    800049c6:	ba8fc0ef          	jal	80000d6e <strncmp>
}
    800049ca:	60a2                	ld	ra,8(sp)
    800049cc:	6402                	ld	s0,0(sp)
    800049ce:	0141                	addi	sp,sp,16
    800049d0:	8082                	ret

00000000800049d2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    800049d2:	7139                	addi	sp,sp,-64
    800049d4:	fc06                	sd	ra,56(sp)
    800049d6:	f822                	sd	s0,48(sp)
    800049d8:	f426                	sd	s1,40(sp)
    800049da:	f04a                	sd	s2,32(sp)
    800049dc:	ec4e                	sd	s3,24(sp)
    800049de:	e852                	sd	s4,16(sp)
    800049e0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    800049e2:	04451703          	lh	a4,68(a0)
    800049e6:	4785                	li	a5,1
    800049e8:	00f71a63          	bne	a4,a5,800049fc <dirlookup+0x2a>
    800049ec:	892a                	mv	s2,a0
    800049ee:	89ae                	mv	s3,a1
    800049f0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800049f2:	457c                	lw	a5,76(a0)
    800049f4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800049f6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800049f8:	e39d                	bnez	a5,80004a1e <dirlookup+0x4c>
    800049fa:	a095                	j	80004a5e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800049fc:	00004517          	auipc	a0,0x4
    80004a00:	f0c50513          	addi	a0,a0,-244 # 80008908 <etext+0x908>
    80004a04:	dddfb0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    80004a08:	00004517          	auipc	a0,0x4
    80004a0c:	f1850513          	addi	a0,a0,-232 # 80008920 <etext+0x920>
    80004a10:	dd1fb0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004a14:	24c1                	addiw	s1,s1,16
    80004a16:	04c92783          	lw	a5,76(s2)
    80004a1a:	04f4f163          	bgeu	s1,a5,80004a5c <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004a1e:	4741                	li	a4,16
    80004a20:	86a6                	mv	a3,s1
    80004a22:	fc040613          	addi	a2,s0,-64
    80004a26:	4581                	li	a1,0
    80004a28:	854a                	mv	a0,s2
    80004a2a:	d89ff0ef          	jal	800047b2 <readi>
    80004a2e:	47c1                	li	a5,16
    80004a30:	fcf51ce3          	bne	a0,a5,80004a08 <dirlookup+0x36>
    if(de.inum == 0)
    80004a34:	fc045783          	lhu	a5,-64(s0)
    80004a38:	dff1                	beqz	a5,80004a14 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    80004a3a:	fc240593          	addi	a1,s0,-62
    80004a3e:	854e                	mv	a0,s3
    80004a40:	f7dff0ef          	jal	800049bc <namecmp>
    80004a44:	f961                	bnez	a0,80004a14 <dirlookup+0x42>
      if(poff)
    80004a46:	000a0463          	beqz	s4,80004a4e <dirlookup+0x7c>
        *poff = off;
    80004a4a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80004a4e:	fc045583          	lhu	a1,-64(s0)
    80004a52:	00092503          	lw	a0,0(s2)
    80004a56:	f58ff0ef          	jal	800041ae <iget>
    80004a5a:	a011                	j	80004a5e <dirlookup+0x8c>
  return 0;
    80004a5c:	4501                	li	a0,0
}
    80004a5e:	70e2                	ld	ra,56(sp)
    80004a60:	7442                	ld	s0,48(sp)
    80004a62:	74a2                	ld	s1,40(sp)
    80004a64:	7902                	ld	s2,32(sp)
    80004a66:	69e2                	ld	s3,24(sp)
    80004a68:	6a42                	ld	s4,16(sp)
    80004a6a:	6121                	addi	sp,sp,64
    80004a6c:	8082                	ret

0000000080004a6e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80004a6e:	711d                	addi	sp,sp,-96
    80004a70:	ec86                	sd	ra,88(sp)
    80004a72:	e8a2                	sd	s0,80(sp)
    80004a74:	e4a6                	sd	s1,72(sp)
    80004a76:	e0ca                	sd	s2,64(sp)
    80004a78:	fc4e                	sd	s3,56(sp)
    80004a7a:	f852                	sd	s4,48(sp)
    80004a7c:	f456                	sd	s5,40(sp)
    80004a7e:	f05a                	sd	s6,32(sp)
    80004a80:	ec5e                	sd	s7,24(sp)
    80004a82:	e862                	sd	s8,16(sp)
    80004a84:	e466                	sd	s9,8(sp)
    80004a86:	1080                	addi	s0,sp,96
    80004a88:	84aa                	mv	s1,a0
    80004a8a:	8b2e                	mv	s6,a1
    80004a8c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80004a8e:	00054703          	lbu	a4,0(a0)
    80004a92:	02f00793          	li	a5,47
    80004a96:	00f70e63          	beq	a4,a5,80004ab2 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80004a9a:	d73fd0ef          	jal	8000280c <myproc>
    80004a9e:	15053503          	ld	a0,336(a0)
    80004aa2:	94bff0ef          	jal	800043ec <idup>
    80004aa6:	8a2a                	mv	s4,a0
  while(*path == '/')
    80004aa8:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80004aac:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80004aae:	4b85                	li	s7,1
    80004ab0:	a871                	j	80004b4c <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    80004ab2:	4585                	li	a1,1
    80004ab4:	4505                	li	a0,1
    80004ab6:	ef8ff0ef          	jal	800041ae <iget>
    80004aba:	8a2a                	mv	s4,a0
    80004abc:	b7f5                	j	80004aa8 <namex+0x3a>
      iunlockput(ip);
    80004abe:	8552                	mv	a0,s4
    80004ac0:	b6dff0ef          	jal	8000462c <iunlockput>
      return 0;
    80004ac4:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80004ac6:	8552                	mv	a0,s4
    80004ac8:	60e6                	ld	ra,88(sp)
    80004aca:	6446                	ld	s0,80(sp)
    80004acc:	64a6                	ld	s1,72(sp)
    80004ace:	6906                	ld	s2,64(sp)
    80004ad0:	79e2                	ld	s3,56(sp)
    80004ad2:	7a42                	ld	s4,48(sp)
    80004ad4:	7aa2                	ld	s5,40(sp)
    80004ad6:	7b02                	ld	s6,32(sp)
    80004ad8:	6be2                	ld	s7,24(sp)
    80004ada:	6c42                	ld	s8,16(sp)
    80004adc:	6ca2                	ld	s9,8(sp)
    80004ade:	6125                	addi	sp,sp,96
    80004ae0:	8082                	ret
      iunlock(ip);
    80004ae2:	8552                	mv	a0,s4
    80004ae4:	9edff0ef          	jal	800044d0 <iunlock>
      return ip;
    80004ae8:	bff9                	j	80004ac6 <namex+0x58>
      iunlockput(ip);
    80004aea:	8552                	mv	a0,s4
    80004aec:	b41ff0ef          	jal	8000462c <iunlockput>
      return 0;
    80004af0:	8a4e                	mv	s4,s3
    80004af2:	bfd1                	j	80004ac6 <namex+0x58>
  len = path - s;
    80004af4:	40998633          	sub	a2,s3,s1
    80004af8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80004afc:	099c5063          	bge	s8,s9,80004b7c <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80004b00:	4639                	li	a2,14
    80004b02:	85a6                	mv	a1,s1
    80004b04:	8556                	mv	a0,s5
    80004b06:	9f8fc0ef          	jal	80000cfe <memmove>
    80004b0a:	84ce                	mv	s1,s3
  while(*path == '/')
    80004b0c:	0004c783          	lbu	a5,0(s1)
    80004b10:	01279763          	bne	a5,s2,80004b1e <namex+0xb0>
    path++;
    80004b14:	0485                	addi	s1,s1,1
  while(*path == '/')
    80004b16:	0004c783          	lbu	a5,0(s1)
    80004b1a:	ff278de3          	beq	a5,s2,80004b14 <namex+0xa6>
    ilock(ip);
    80004b1e:	8552                	mv	a0,s4
    80004b20:	903ff0ef          	jal	80004422 <ilock>
    if(ip->type != T_DIR){
    80004b24:	044a1783          	lh	a5,68(s4)
    80004b28:	f9779be3          	bne	a5,s7,80004abe <namex+0x50>
    if(nameiparent && *path == '\0'){
    80004b2c:	000b0563          	beqz	s6,80004b36 <namex+0xc8>
    80004b30:	0004c783          	lbu	a5,0(s1)
    80004b34:	d7dd                	beqz	a5,80004ae2 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80004b36:	4601                	li	a2,0
    80004b38:	85d6                	mv	a1,s5
    80004b3a:	8552                	mv	a0,s4
    80004b3c:	e97ff0ef          	jal	800049d2 <dirlookup>
    80004b40:	89aa                	mv	s3,a0
    80004b42:	d545                	beqz	a0,80004aea <namex+0x7c>
    iunlockput(ip);
    80004b44:	8552                	mv	a0,s4
    80004b46:	ae7ff0ef          	jal	8000462c <iunlockput>
    ip = next;
    80004b4a:	8a4e                	mv	s4,s3
  while(*path == '/')
    80004b4c:	0004c783          	lbu	a5,0(s1)
    80004b50:	01279763          	bne	a5,s2,80004b5e <namex+0xf0>
    path++;
    80004b54:	0485                	addi	s1,s1,1
  while(*path == '/')
    80004b56:	0004c783          	lbu	a5,0(s1)
    80004b5a:	ff278de3          	beq	a5,s2,80004b54 <namex+0xe6>
  if(*path == 0)
    80004b5e:	cb8d                	beqz	a5,80004b90 <namex+0x122>
  while(*path != '/' && *path != 0)
    80004b60:	0004c783          	lbu	a5,0(s1)
    80004b64:	89a6                	mv	s3,s1
  len = path - s;
    80004b66:	4c81                	li	s9,0
    80004b68:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80004b6a:	01278963          	beq	a5,s2,80004b7c <namex+0x10e>
    80004b6e:	d3d9                	beqz	a5,80004af4 <namex+0x86>
    path++;
    80004b70:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80004b72:	0009c783          	lbu	a5,0(s3)
    80004b76:	ff279ce3          	bne	a5,s2,80004b6e <namex+0x100>
    80004b7a:	bfad                	j	80004af4 <namex+0x86>
    memmove(name, s, len);
    80004b7c:	2601                	sext.w	a2,a2
    80004b7e:	85a6                	mv	a1,s1
    80004b80:	8556                	mv	a0,s5
    80004b82:	97cfc0ef          	jal	80000cfe <memmove>
    name[len] = 0;
    80004b86:	9cd6                	add	s9,s9,s5
    80004b88:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80004b8c:	84ce                	mv	s1,s3
    80004b8e:	bfbd                	j	80004b0c <namex+0x9e>
  if(nameiparent){
    80004b90:	f20b0be3          	beqz	s6,80004ac6 <namex+0x58>
    iput(ip);
    80004b94:	8552                	mv	a0,s4
    80004b96:	a0fff0ef          	jal	800045a4 <iput>
    return 0;
    80004b9a:	4a01                	li	s4,0
    80004b9c:	b72d                	j	80004ac6 <namex+0x58>

0000000080004b9e <dirlink>:
{
    80004b9e:	7139                	addi	sp,sp,-64
    80004ba0:	fc06                	sd	ra,56(sp)
    80004ba2:	f822                	sd	s0,48(sp)
    80004ba4:	f04a                	sd	s2,32(sp)
    80004ba6:	ec4e                	sd	s3,24(sp)
    80004ba8:	e852                	sd	s4,16(sp)
    80004baa:	0080                	addi	s0,sp,64
    80004bac:	892a                	mv	s2,a0
    80004bae:	8a2e                	mv	s4,a1
    80004bb0:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80004bb2:	4601                	li	a2,0
    80004bb4:	e1fff0ef          	jal	800049d2 <dirlookup>
    80004bb8:	e535                	bnez	a0,80004c24 <dirlink+0x86>
    80004bba:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004bbc:	04c92483          	lw	s1,76(s2)
    80004bc0:	c48d                	beqz	s1,80004bea <dirlink+0x4c>
    80004bc2:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004bc4:	4741                	li	a4,16
    80004bc6:	86a6                	mv	a3,s1
    80004bc8:	fc040613          	addi	a2,s0,-64
    80004bcc:	4581                	li	a1,0
    80004bce:	854a                	mv	a0,s2
    80004bd0:	be3ff0ef          	jal	800047b2 <readi>
    80004bd4:	47c1                	li	a5,16
    80004bd6:	04f51b63          	bne	a0,a5,80004c2c <dirlink+0x8e>
    if(de.inum == 0)
    80004bda:	fc045783          	lhu	a5,-64(s0)
    80004bde:	c791                	beqz	a5,80004bea <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004be0:	24c1                	addiw	s1,s1,16
    80004be2:	04c92783          	lw	a5,76(s2)
    80004be6:	fcf4efe3          	bltu	s1,a5,80004bc4 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80004bea:	4639                	li	a2,14
    80004bec:	85d2                	mv	a1,s4
    80004bee:	fc240513          	addi	a0,s0,-62
    80004bf2:	9b2fc0ef          	jal	80000da4 <strncpy>
  de.inum = inum;
    80004bf6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004bfa:	4741                	li	a4,16
    80004bfc:	86a6                	mv	a3,s1
    80004bfe:	fc040613          	addi	a2,s0,-64
    80004c02:	4581                	li	a1,0
    80004c04:	854a                	mv	a0,s2
    80004c06:	ca9ff0ef          	jal	800048ae <writei>
    80004c0a:	1541                	addi	a0,a0,-16
    80004c0c:	00a03533          	snez	a0,a0
    80004c10:	40a00533          	neg	a0,a0
    80004c14:	74a2                	ld	s1,40(sp)
}
    80004c16:	70e2                	ld	ra,56(sp)
    80004c18:	7442                	ld	s0,48(sp)
    80004c1a:	7902                	ld	s2,32(sp)
    80004c1c:	69e2                	ld	s3,24(sp)
    80004c1e:	6a42                	ld	s4,16(sp)
    80004c20:	6121                	addi	sp,sp,64
    80004c22:	8082                	ret
    iput(ip);
    80004c24:	981ff0ef          	jal	800045a4 <iput>
    return -1;
    80004c28:	557d                	li	a0,-1
    80004c2a:	b7f5                	j	80004c16 <dirlink+0x78>
      panic("dirlink read");
    80004c2c:	00004517          	auipc	a0,0x4
    80004c30:	d0450513          	addi	a0,a0,-764 # 80008930 <etext+0x930>
    80004c34:	badfb0ef          	jal	800007e0 <panic>

0000000080004c38 <namei>:

struct inode*
namei(char *path)
{
    80004c38:	1101                	addi	sp,sp,-32
    80004c3a:	ec06                	sd	ra,24(sp)
    80004c3c:	e822                	sd	s0,16(sp)
    80004c3e:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80004c40:	fe040613          	addi	a2,s0,-32
    80004c44:	4581                	li	a1,0
    80004c46:	e29ff0ef          	jal	80004a6e <namex>
}
    80004c4a:	60e2                	ld	ra,24(sp)
    80004c4c:	6442                	ld	s0,16(sp)
    80004c4e:	6105                	addi	sp,sp,32
    80004c50:	8082                	ret

0000000080004c52 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80004c52:	1141                	addi	sp,sp,-16
    80004c54:	e406                	sd	ra,8(sp)
    80004c56:	e022                	sd	s0,0(sp)
    80004c58:	0800                	addi	s0,sp,16
    80004c5a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004c5c:	4585                	li	a1,1
    80004c5e:	e11ff0ef          	jal	80004a6e <namex>
}
    80004c62:	60a2                	ld	ra,8(sp)
    80004c64:	6402                	ld	s0,0(sp)
    80004c66:	0141                	addi	sp,sp,16
    80004c68:	8082                	ret

0000000080004c6a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004c6a:	1101                	addi	sp,sp,-32
    80004c6c:	ec06                	sd	ra,24(sp)
    80004c6e:	e822                	sd	s0,16(sp)
    80004c70:	e426                	sd	s1,8(sp)
    80004c72:	e04a                	sd	s2,0(sp)
    80004c74:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004c76:	00065917          	auipc	s2,0x65
    80004c7a:	49290913          	addi	s2,s2,1170 # 8006a108 <log>
    80004c7e:	01892583          	lw	a1,24(s2)
    80004c82:	02492503          	lw	a0,36(s2)
    80004c86:	8d0ff0ef          	jal	80003d56 <bread>
    80004c8a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80004c8c:	02892603          	lw	a2,40(s2)
    80004c90:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004c92:	00c05f63          	blez	a2,80004cb0 <write_head+0x46>
    80004c96:	00065717          	auipc	a4,0x65
    80004c9a:	49e70713          	addi	a4,a4,1182 # 8006a134 <log+0x2c>
    80004c9e:	87aa                	mv	a5,a0
    80004ca0:	060a                	slli	a2,a2,0x2
    80004ca2:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004ca4:	4314                	lw	a3,0(a4)
    80004ca6:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004ca8:	0711                	addi	a4,a4,4
    80004caa:	0791                	addi	a5,a5,4
    80004cac:	fec79ce3          	bne	a5,a2,80004ca4 <write_head+0x3a>
  }
  bwrite(buf);
    80004cb0:	8526                	mv	a0,s1
    80004cb2:	97aff0ef          	jal	80003e2c <bwrite>
  brelse(buf);
    80004cb6:	8526                	mv	a0,s1
    80004cb8:	9a6ff0ef          	jal	80003e5e <brelse>
}
    80004cbc:	60e2                	ld	ra,24(sp)
    80004cbe:	6442                	ld	s0,16(sp)
    80004cc0:	64a2                	ld	s1,8(sp)
    80004cc2:	6902                	ld	s2,0(sp)
    80004cc4:	6105                	addi	sp,sp,32
    80004cc6:	8082                	ret

0000000080004cc8 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004cc8:	00065797          	auipc	a5,0x65
    80004ccc:	4687a783          	lw	a5,1128(a5) # 8006a130 <log+0x28>
    80004cd0:	0af05e63          	blez	a5,80004d8c <install_trans+0xc4>
{
    80004cd4:	715d                	addi	sp,sp,-80
    80004cd6:	e486                	sd	ra,72(sp)
    80004cd8:	e0a2                	sd	s0,64(sp)
    80004cda:	fc26                	sd	s1,56(sp)
    80004cdc:	f84a                	sd	s2,48(sp)
    80004cde:	f44e                	sd	s3,40(sp)
    80004ce0:	f052                	sd	s4,32(sp)
    80004ce2:	ec56                	sd	s5,24(sp)
    80004ce4:	e85a                	sd	s6,16(sp)
    80004ce6:	e45e                	sd	s7,8(sp)
    80004ce8:	0880                	addi	s0,sp,80
    80004cea:	8b2a                	mv	s6,a0
    80004cec:	00065a97          	auipc	s5,0x65
    80004cf0:	448a8a93          	addi	s5,s5,1096 # 8006a134 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004cf4:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004cf6:	00004b97          	auipc	s7,0x4
    80004cfa:	c4ab8b93          	addi	s7,s7,-950 # 80008940 <etext+0x940>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004cfe:	00065a17          	auipc	s4,0x65
    80004d02:	40aa0a13          	addi	s4,s4,1034 # 8006a108 <log>
    80004d06:	a025                	j	80004d2e <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004d08:	000aa603          	lw	a2,0(s5)
    80004d0c:	85ce                	mv	a1,s3
    80004d0e:	855e                	mv	a0,s7
    80004d10:	feafb0ef          	jal	800004fa <printf>
    80004d14:	a839                	j	80004d32 <install_trans+0x6a>
    brelse(lbuf);
    80004d16:	854a                	mv	a0,s2
    80004d18:	946ff0ef          	jal	80003e5e <brelse>
    brelse(dbuf);
    80004d1c:	8526                	mv	a0,s1
    80004d1e:	940ff0ef          	jal	80003e5e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004d22:	2985                	addiw	s3,s3,1
    80004d24:	0a91                	addi	s5,s5,4
    80004d26:	028a2783          	lw	a5,40(s4)
    80004d2a:	04f9d663          	bge	s3,a5,80004d76 <install_trans+0xae>
    if(recovering) {
    80004d2e:	fc0b1de3          	bnez	s6,80004d08 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004d32:	018a2583          	lw	a1,24(s4)
    80004d36:	013585bb          	addw	a1,a1,s3
    80004d3a:	2585                	addiw	a1,a1,1
    80004d3c:	024a2503          	lw	a0,36(s4)
    80004d40:	816ff0ef          	jal	80003d56 <bread>
    80004d44:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80004d46:	000aa583          	lw	a1,0(s5)
    80004d4a:	024a2503          	lw	a0,36(s4)
    80004d4e:	808ff0ef          	jal	80003d56 <bread>
    80004d52:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80004d54:	40000613          	li	a2,1024
    80004d58:	05890593          	addi	a1,s2,88
    80004d5c:	05850513          	addi	a0,a0,88
    80004d60:	f9ffb0ef          	jal	80000cfe <memmove>
    bwrite(dbuf);  // write dst to disk
    80004d64:	8526                	mv	a0,s1
    80004d66:	8c6ff0ef          	jal	80003e2c <bwrite>
    if(recovering == 0)
    80004d6a:	fa0b16e3          	bnez	s6,80004d16 <install_trans+0x4e>
      bunpin(dbuf);
    80004d6e:	8526                	mv	a0,s1
    80004d70:	9aaff0ef          	jal	80003f1a <bunpin>
    80004d74:	b74d                	j	80004d16 <install_trans+0x4e>
}
    80004d76:	60a6                	ld	ra,72(sp)
    80004d78:	6406                	ld	s0,64(sp)
    80004d7a:	74e2                	ld	s1,56(sp)
    80004d7c:	7942                	ld	s2,48(sp)
    80004d7e:	79a2                	ld	s3,40(sp)
    80004d80:	7a02                	ld	s4,32(sp)
    80004d82:	6ae2                	ld	s5,24(sp)
    80004d84:	6b42                	ld	s6,16(sp)
    80004d86:	6ba2                	ld	s7,8(sp)
    80004d88:	6161                	addi	sp,sp,80
    80004d8a:	8082                	ret
    80004d8c:	8082                	ret

0000000080004d8e <initlog>:
{
    80004d8e:	7179                	addi	sp,sp,-48
    80004d90:	f406                	sd	ra,40(sp)
    80004d92:	f022                	sd	s0,32(sp)
    80004d94:	ec26                	sd	s1,24(sp)
    80004d96:	e84a                	sd	s2,16(sp)
    80004d98:	e44e                	sd	s3,8(sp)
    80004d9a:	1800                	addi	s0,sp,48
    80004d9c:	892a                	mv	s2,a0
    80004d9e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004da0:	00065497          	auipc	s1,0x65
    80004da4:	36848493          	addi	s1,s1,872 # 8006a108 <log>
    80004da8:	00004597          	auipc	a1,0x4
    80004dac:	bb858593          	addi	a1,a1,-1096 # 80008960 <etext+0x960>
    80004db0:	8526                	mv	a0,s1
    80004db2:	d9dfb0ef          	jal	80000b4e <initlock>
  log.start = sb->logstart;
    80004db6:	0149a583          	lw	a1,20(s3)
    80004dba:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80004dbc:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004dc0:	854a                	mv	a0,s2
    80004dc2:	f95fe0ef          	jal	80003d56 <bread>
  log.lh.n = lh->n;
    80004dc6:	4d30                	lw	a2,88(a0)
    80004dc8:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80004dca:	00c05f63          	blez	a2,80004de8 <initlog+0x5a>
    80004dce:	87aa                	mv	a5,a0
    80004dd0:	00065717          	auipc	a4,0x65
    80004dd4:	36470713          	addi	a4,a4,868 # 8006a134 <log+0x2c>
    80004dd8:	060a                	slli	a2,a2,0x2
    80004dda:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004ddc:	4ff4                	lw	a3,92(a5)
    80004dde:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004de0:	0791                	addi	a5,a5,4
    80004de2:	0711                	addi	a4,a4,4
    80004de4:	fec79ce3          	bne	a5,a2,80004ddc <initlog+0x4e>
  brelse(buf);
    80004de8:	876ff0ef          	jal	80003e5e <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004dec:	4505                	li	a0,1
    80004dee:	edbff0ef          	jal	80004cc8 <install_trans>
  log.lh.n = 0;
    80004df2:	00065797          	auipc	a5,0x65
    80004df6:	3207af23          	sw	zero,830(a5) # 8006a130 <log+0x28>
  write_head(); // clear the log
    80004dfa:	e71ff0ef          	jal	80004c6a <write_head>
}
    80004dfe:	70a2                	ld	ra,40(sp)
    80004e00:	7402                	ld	s0,32(sp)
    80004e02:	64e2                	ld	s1,24(sp)
    80004e04:	6942                	ld	s2,16(sp)
    80004e06:	69a2                	ld	s3,8(sp)
    80004e08:	6145                	addi	sp,sp,48
    80004e0a:	8082                	ret

0000000080004e0c <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004e0c:	1101                	addi	sp,sp,-32
    80004e0e:	ec06                	sd	ra,24(sp)
    80004e10:	e822                	sd	s0,16(sp)
    80004e12:	e426                	sd	s1,8(sp)
    80004e14:	e04a                	sd	s2,0(sp)
    80004e16:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004e18:	00065517          	auipc	a0,0x65
    80004e1c:	2f050513          	addi	a0,a0,752 # 8006a108 <log>
    80004e20:	daffb0ef          	jal	80000bce <acquire>
  while(1){
    if(log.committing){
    80004e24:	00065497          	auipc	s1,0x65
    80004e28:	2e448493          	addi	s1,s1,740 # 8006a108 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80004e2c:	4979                	li	s2,30
    80004e2e:	a029                	j	80004e38 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80004e30:	85a6                	mv	a1,s1
    80004e32:	8526                	mv	a0,s1
    80004e34:	8e4fe0ef          	jal	80002f18 <sleep>
    if(log.committing){
    80004e38:	509c                	lw	a5,32(s1)
    80004e3a:	fbfd                	bnez	a5,80004e30 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80004e3c:	4cd8                	lw	a4,28(s1)
    80004e3e:	2705                	addiw	a4,a4,1
    80004e40:	0027179b          	slliw	a5,a4,0x2
    80004e44:	9fb9                	addw	a5,a5,a4
    80004e46:	0017979b          	slliw	a5,a5,0x1
    80004e4a:	5494                	lw	a3,40(s1)
    80004e4c:	9fb5                	addw	a5,a5,a3
    80004e4e:	00f95763          	bge	s2,a5,80004e5c <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80004e52:	85a6                	mv	a1,s1
    80004e54:	8526                	mv	a0,s1
    80004e56:	8c2fe0ef          	jal	80002f18 <sleep>
    80004e5a:	bff9                	j	80004e38 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80004e5c:	00065517          	auipc	a0,0x65
    80004e60:	2ac50513          	addi	a0,a0,684 # 8006a108 <log>
    80004e64:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80004e66:	e01fb0ef          	jal	80000c66 <release>
      break;
    }
  }
}
    80004e6a:	60e2                	ld	ra,24(sp)
    80004e6c:	6442                	ld	s0,16(sp)
    80004e6e:	64a2                	ld	s1,8(sp)
    80004e70:	6902                	ld	s2,0(sp)
    80004e72:	6105                	addi	sp,sp,32
    80004e74:	8082                	ret

0000000080004e76 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004e76:	7139                	addi	sp,sp,-64
    80004e78:	fc06                	sd	ra,56(sp)
    80004e7a:	f822                	sd	s0,48(sp)
    80004e7c:	f426                	sd	s1,40(sp)
    80004e7e:	f04a                	sd	s2,32(sp)
    80004e80:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004e82:	00065497          	auipc	s1,0x65
    80004e86:	28648493          	addi	s1,s1,646 # 8006a108 <log>
    80004e8a:	8526                	mv	a0,s1
    80004e8c:	d43fb0ef          	jal	80000bce <acquire>
  log.outstanding -= 1;
    80004e90:	4cdc                	lw	a5,28(s1)
    80004e92:	37fd                	addiw	a5,a5,-1
    80004e94:	0007891b          	sext.w	s2,a5
    80004e98:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80004e9a:	509c                	lw	a5,32(s1)
    80004e9c:	ef9d                	bnez	a5,80004eda <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80004e9e:	04091763          	bnez	s2,80004eec <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80004ea2:	00065497          	auipc	s1,0x65
    80004ea6:	26648493          	addi	s1,s1,614 # 8006a108 <log>
    80004eaa:	4785                	li	a5,1
    80004eac:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004eae:	8526                	mv	a0,s1
    80004eb0:	db7fb0ef          	jal	80000c66 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004eb4:	549c                	lw	a5,40(s1)
    80004eb6:	04f04b63          	bgtz	a5,80004f0c <end_op+0x96>
    acquire(&log.lock);
    80004eba:	00065497          	auipc	s1,0x65
    80004ebe:	24e48493          	addi	s1,s1,590 # 8006a108 <log>
    80004ec2:	8526                	mv	a0,s1
    80004ec4:	d0bfb0ef          	jal	80000bce <acquire>
    log.committing = 0;
    80004ec8:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80004ecc:	8526                	mv	a0,s1
    80004ece:	896fe0ef          	jal	80002f64 <wakeup>
    release(&log.lock);
    80004ed2:	8526                	mv	a0,s1
    80004ed4:	d93fb0ef          	jal	80000c66 <release>
}
    80004ed8:	a025                	j	80004f00 <end_op+0x8a>
    80004eda:	ec4e                	sd	s3,24(sp)
    80004edc:	e852                	sd	s4,16(sp)
    80004ede:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004ee0:	00004517          	auipc	a0,0x4
    80004ee4:	a8850513          	addi	a0,a0,-1400 # 80008968 <etext+0x968>
    80004ee8:	8f9fb0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80004eec:	00065497          	auipc	s1,0x65
    80004ef0:	21c48493          	addi	s1,s1,540 # 8006a108 <log>
    80004ef4:	8526                	mv	a0,s1
    80004ef6:	86efe0ef          	jal	80002f64 <wakeup>
  release(&log.lock);
    80004efa:	8526                	mv	a0,s1
    80004efc:	d6bfb0ef          	jal	80000c66 <release>
}
    80004f00:	70e2                	ld	ra,56(sp)
    80004f02:	7442                	ld	s0,48(sp)
    80004f04:	74a2                	ld	s1,40(sp)
    80004f06:	7902                	ld	s2,32(sp)
    80004f08:	6121                	addi	sp,sp,64
    80004f0a:	8082                	ret
    80004f0c:	ec4e                	sd	s3,24(sp)
    80004f0e:	e852                	sd	s4,16(sp)
    80004f10:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004f12:	00065a97          	auipc	s5,0x65
    80004f16:	222a8a93          	addi	s5,s5,546 # 8006a134 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80004f1a:	00065a17          	auipc	s4,0x65
    80004f1e:	1eea0a13          	addi	s4,s4,494 # 8006a108 <log>
    80004f22:	018a2583          	lw	a1,24(s4)
    80004f26:	012585bb          	addw	a1,a1,s2
    80004f2a:	2585                	addiw	a1,a1,1
    80004f2c:	024a2503          	lw	a0,36(s4)
    80004f30:	e27fe0ef          	jal	80003d56 <bread>
    80004f34:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004f36:	000aa583          	lw	a1,0(s5)
    80004f3a:	024a2503          	lw	a0,36(s4)
    80004f3e:	e19fe0ef          	jal	80003d56 <bread>
    80004f42:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004f44:	40000613          	li	a2,1024
    80004f48:	05850593          	addi	a1,a0,88
    80004f4c:	05848513          	addi	a0,s1,88
    80004f50:	daffb0ef          	jal	80000cfe <memmove>
    bwrite(to);  // write the log
    80004f54:	8526                	mv	a0,s1
    80004f56:	ed7fe0ef          	jal	80003e2c <bwrite>
    brelse(from);
    80004f5a:	854e                	mv	a0,s3
    80004f5c:	f03fe0ef          	jal	80003e5e <brelse>
    brelse(to);
    80004f60:	8526                	mv	a0,s1
    80004f62:	efdfe0ef          	jal	80003e5e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004f66:	2905                	addiw	s2,s2,1
    80004f68:	0a91                	addi	s5,s5,4
    80004f6a:	028a2783          	lw	a5,40(s4)
    80004f6e:	faf94ae3          	blt	s2,a5,80004f22 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80004f72:	cf9ff0ef          	jal	80004c6a <write_head>
    install_trans(0); // Now install writes to home locations
    80004f76:	4501                	li	a0,0
    80004f78:	d51ff0ef          	jal	80004cc8 <install_trans>
    log.lh.n = 0;
    80004f7c:	00065797          	auipc	a5,0x65
    80004f80:	1a07aa23          	sw	zero,436(a5) # 8006a130 <log+0x28>
    write_head();    // Erase the transaction from the log
    80004f84:	ce7ff0ef          	jal	80004c6a <write_head>
    80004f88:	69e2                	ld	s3,24(sp)
    80004f8a:	6a42                	ld	s4,16(sp)
    80004f8c:	6aa2                	ld	s5,8(sp)
    80004f8e:	b735                	j	80004eba <end_op+0x44>

0000000080004f90 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004f90:	1101                	addi	sp,sp,-32
    80004f92:	ec06                	sd	ra,24(sp)
    80004f94:	e822                	sd	s0,16(sp)
    80004f96:	e426                	sd	s1,8(sp)
    80004f98:	e04a                	sd	s2,0(sp)
    80004f9a:	1000                	addi	s0,sp,32
    80004f9c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004f9e:	00065917          	auipc	s2,0x65
    80004fa2:	16a90913          	addi	s2,s2,362 # 8006a108 <log>
    80004fa6:	854a                	mv	a0,s2
    80004fa8:	c27fb0ef          	jal	80000bce <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004fac:	02892603          	lw	a2,40(s2)
    80004fb0:	47f5                	li	a5,29
    80004fb2:	04c7cc63          	blt	a5,a2,8000500a <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004fb6:	00065797          	auipc	a5,0x65
    80004fba:	16e7a783          	lw	a5,366(a5) # 8006a124 <log+0x1c>
    80004fbe:	04f05c63          	blez	a5,80005016 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004fc2:	4781                	li	a5,0
    80004fc4:	04c05f63          	blez	a2,80005022 <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004fc8:	44cc                	lw	a1,12(s1)
    80004fca:	00065717          	auipc	a4,0x65
    80004fce:	16a70713          	addi	a4,a4,362 # 8006a134 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80004fd2:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004fd4:	4314                	lw	a3,0(a4)
    80004fd6:	04b68663          	beq	a3,a1,80005022 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80004fda:	2785                	addiw	a5,a5,1
    80004fdc:	0711                	addi	a4,a4,4
    80004fde:	fef61be3          	bne	a2,a5,80004fd4 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004fe2:	0621                	addi	a2,a2,8
    80004fe4:	060a                	slli	a2,a2,0x2
    80004fe6:	00065797          	auipc	a5,0x65
    80004fea:	12278793          	addi	a5,a5,290 # 8006a108 <log>
    80004fee:	97b2                	add	a5,a5,a2
    80004ff0:	44d8                	lw	a4,12(s1)
    80004ff2:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004ff4:	8526                	mv	a0,s1
    80004ff6:	ef1fe0ef          	jal	80003ee6 <bpin>
    log.lh.n++;
    80004ffa:	00065717          	auipc	a4,0x65
    80004ffe:	10e70713          	addi	a4,a4,270 # 8006a108 <log>
    80005002:	571c                	lw	a5,40(a4)
    80005004:	2785                	addiw	a5,a5,1
    80005006:	d71c                	sw	a5,40(a4)
    80005008:	a80d                	j	8000503a <log_write+0xaa>
    panic("too big a transaction");
    8000500a:	00004517          	auipc	a0,0x4
    8000500e:	96e50513          	addi	a0,a0,-1682 # 80008978 <etext+0x978>
    80005012:	fcefb0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    80005016:	00004517          	auipc	a0,0x4
    8000501a:	97a50513          	addi	a0,a0,-1670 # 80008990 <etext+0x990>
    8000501e:	fc2fb0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    80005022:	00878693          	addi	a3,a5,8
    80005026:	068a                	slli	a3,a3,0x2
    80005028:	00065717          	auipc	a4,0x65
    8000502c:	0e070713          	addi	a4,a4,224 # 8006a108 <log>
    80005030:	9736                	add	a4,a4,a3
    80005032:	44d4                	lw	a3,12(s1)
    80005034:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80005036:	faf60fe3          	beq	a2,a5,80004ff4 <log_write+0x64>
  }
  release(&log.lock);
    8000503a:	00065517          	auipc	a0,0x65
    8000503e:	0ce50513          	addi	a0,a0,206 # 8006a108 <log>
    80005042:	c25fb0ef          	jal	80000c66 <release>
}
    80005046:	60e2                	ld	ra,24(sp)
    80005048:	6442                	ld	s0,16(sp)
    8000504a:	64a2                	ld	s1,8(sp)
    8000504c:	6902                	ld	s2,0(sp)
    8000504e:	6105                	addi	sp,sp,32
    80005050:	8082                	ret

0000000080005052 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80005052:	1101                	addi	sp,sp,-32
    80005054:	ec06                	sd	ra,24(sp)
    80005056:	e822                	sd	s0,16(sp)
    80005058:	e426                	sd	s1,8(sp)
    8000505a:	e04a                	sd	s2,0(sp)
    8000505c:	1000                	addi	s0,sp,32
    8000505e:	84aa                	mv	s1,a0
    80005060:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80005062:	00004597          	auipc	a1,0x4
    80005066:	94e58593          	addi	a1,a1,-1714 # 800089b0 <etext+0x9b0>
    8000506a:	0521                	addi	a0,a0,8
    8000506c:	ae3fb0ef          	jal	80000b4e <initlock>
  lk->name = name;
    80005070:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80005074:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80005078:	0204a423          	sw	zero,40(s1)
}
    8000507c:	60e2                	ld	ra,24(sp)
    8000507e:	6442                	ld	s0,16(sp)
    80005080:	64a2                	ld	s1,8(sp)
    80005082:	6902                	ld	s2,0(sp)
    80005084:	6105                	addi	sp,sp,32
    80005086:	8082                	ret

0000000080005088 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80005088:	1101                	addi	sp,sp,-32
    8000508a:	ec06                	sd	ra,24(sp)
    8000508c:	e822                	sd	s0,16(sp)
    8000508e:	e426                	sd	s1,8(sp)
    80005090:	e04a                	sd	s2,0(sp)
    80005092:	1000                	addi	s0,sp,32
    80005094:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80005096:	00850913          	addi	s2,a0,8
    8000509a:	854a                	mv	a0,s2
    8000509c:	b33fb0ef          	jal	80000bce <acquire>
  while (lk->locked) {
    800050a0:	409c                	lw	a5,0(s1)
    800050a2:	c799                	beqz	a5,800050b0 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    800050a4:	85ca                	mv	a1,s2
    800050a6:	8526                	mv	a0,s1
    800050a8:	e71fd0ef          	jal	80002f18 <sleep>
  while (lk->locked) {
    800050ac:	409c                	lw	a5,0(s1)
    800050ae:	fbfd                	bnez	a5,800050a4 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800050b0:	4785                	li	a5,1
    800050b2:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800050b4:	f58fd0ef          	jal	8000280c <myproc>
    800050b8:	591c                	lw	a5,48(a0)
    800050ba:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800050bc:	854a                	mv	a0,s2
    800050be:	ba9fb0ef          	jal	80000c66 <release>
}
    800050c2:	60e2                	ld	ra,24(sp)
    800050c4:	6442                	ld	s0,16(sp)
    800050c6:	64a2                	ld	s1,8(sp)
    800050c8:	6902                	ld	s2,0(sp)
    800050ca:	6105                	addi	sp,sp,32
    800050cc:	8082                	ret

00000000800050ce <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800050ce:	1101                	addi	sp,sp,-32
    800050d0:	ec06                	sd	ra,24(sp)
    800050d2:	e822                	sd	s0,16(sp)
    800050d4:	e426                	sd	s1,8(sp)
    800050d6:	e04a                	sd	s2,0(sp)
    800050d8:	1000                	addi	s0,sp,32
    800050da:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800050dc:	00850913          	addi	s2,a0,8
    800050e0:	854a                	mv	a0,s2
    800050e2:	aedfb0ef          	jal	80000bce <acquire>
  lk->locked = 0;
    800050e6:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800050ea:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800050ee:	8526                	mv	a0,s1
    800050f0:	e75fd0ef          	jal	80002f64 <wakeup>
  release(&lk->lk);
    800050f4:	854a                	mv	a0,s2
    800050f6:	b71fb0ef          	jal	80000c66 <release>
}
    800050fa:	60e2                	ld	ra,24(sp)
    800050fc:	6442                	ld	s0,16(sp)
    800050fe:	64a2                	ld	s1,8(sp)
    80005100:	6902                	ld	s2,0(sp)
    80005102:	6105                	addi	sp,sp,32
    80005104:	8082                	ret

0000000080005106 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80005106:	7179                	addi	sp,sp,-48
    80005108:	f406                	sd	ra,40(sp)
    8000510a:	f022                	sd	s0,32(sp)
    8000510c:	ec26                	sd	s1,24(sp)
    8000510e:	e84a                	sd	s2,16(sp)
    80005110:	1800                	addi	s0,sp,48
    80005112:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80005114:	00850913          	addi	s2,a0,8
    80005118:	854a                	mv	a0,s2
    8000511a:	ab5fb0ef          	jal	80000bce <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    8000511e:	409c                	lw	a5,0(s1)
    80005120:	ef81                	bnez	a5,80005138 <holdingsleep+0x32>
    80005122:	4481                	li	s1,0
  release(&lk->lk);
    80005124:	854a                	mv	a0,s2
    80005126:	b41fb0ef          	jal	80000c66 <release>
  return r;
}
    8000512a:	8526                	mv	a0,s1
    8000512c:	70a2                	ld	ra,40(sp)
    8000512e:	7402                	ld	s0,32(sp)
    80005130:	64e2                	ld	s1,24(sp)
    80005132:	6942                	ld	s2,16(sp)
    80005134:	6145                	addi	sp,sp,48
    80005136:	8082                	ret
    80005138:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000513a:	0284a983          	lw	s3,40(s1)
    8000513e:	ecefd0ef          	jal	8000280c <myproc>
    80005142:	5904                	lw	s1,48(a0)
    80005144:	413484b3          	sub	s1,s1,s3
    80005148:	0014b493          	seqz	s1,s1
    8000514c:	69a2                	ld	s3,8(sp)
    8000514e:	bfd9                	j	80005124 <holdingsleep+0x1e>

0000000080005150 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80005150:	1141                	addi	sp,sp,-16
    80005152:	e406                	sd	ra,8(sp)
    80005154:	e022                	sd	s0,0(sp)
    80005156:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80005158:	00004597          	auipc	a1,0x4
    8000515c:	86858593          	addi	a1,a1,-1944 # 800089c0 <etext+0x9c0>
    80005160:	00065517          	auipc	a0,0x65
    80005164:	0f050513          	addi	a0,a0,240 # 8006a250 <ftable>
    80005168:	9e7fb0ef          	jal	80000b4e <initlock>
}
    8000516c:	60a2                	ld	ra,8(sp)
    8000516e:	6402                	ld	s0,0(sp)
    80005170:	0141                	addi	sp,sp,16
    80005172:	8082                	ret

0000000080005174 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80005174:	1101                	addi	sp,sp,-32
    80005176:	ec06                	sd	ra,24(sp)
    80005178:	e822                	sd	s0,16(sp)
    8000517a:	e426                	sd	s1,8(sp)
    8000517c:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000517e:	00065517          	auipc	a0,0x65
    80005182:	0d250513          	addi	a0,a0,210 # 8006a250 <ftable>
    80005186:	a49fb0ef          	jal	80000bce <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000518a:	00065497          	auipc	s1,0x65
    8000518e:	0de48493          	addi	s1,s1,222 # 8006a268 <ftable+0x18>
    80005192:	00066717          	auipc	a4,0x66
    80005196:	07670713          	addi	a4,a4,118 # 8006b208 <disk>
    if(f->ref == 0){
    8000519a:	40dc                	lw	a5,4(s1)
    8000519c:	cf89                	beqz	a5,800051b6 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000519e:	02848493          	addi	s1,s1,40
    800051a2:	fee49ce3          	bne	s1,a4,8000519a <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800051a6:	00065517          	auipc	a0,0x65
    800051aa:	0aa50513          	addi	a0,a0,170 # 8006a250 <ftable>
    800051ae:	ab9fb0ef          	jal	80000c66 <release>
  return 0;
    800051b2:	4481                	li	s1,0
    800051b4:	a809                	j	800051c6 <filealloc+0x52>
      f->ref = 1;
    800051b6:	4785                	li	a5,1
    800051b8:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800051ba:	00065517          	auipc	a0,0x65
    800051be:	09650513          	addi	a0,a0,150 # 8006a250 <ftable>
    800051c2:	aa5fb0ef          	jal	80000c66 <release>
}
    800051c6:	8526                	mv	a0,s1
    800051c8:	60e2                	ld	ra,24(sp)
    800051ca:	6442                	ld	s0,16(sp)
    800051cc:	64a2                	ld	s1,8(sp)
    800051ce:	6105                	addi	sp,sp,32
    800051d0:	8082                	ret

00000000800051d2 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800051d2:	1101                	addi	sp,sp,-32
    800051d4:	ec06                	sd	ra,24(sp)
    800051d6:	e822                	sd	s0,16(sp)
    800051d8:	e426                	sd	s1,8(sp)
    800051da:	1000                	addi	s0,sp,32
    800051dc:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800051de:	00065517          	auipc	a0,0x65
    800051e2:	07250513          	addi	a0,a0,114 # 8006a250 <ftable>
    800051e6:	9e9fb0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    800051ea:	40dc                	lw	a5,4(s1)
    800051ec:	02f05063          	blez	a5,8000520c <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800051f0:	2785                	addiw	a5,a5,1
    800051f2:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800051f4:	00065517          	auipc	a0,0x65
    800051f8:	05c50513          	addi	a0,a0,92 # 8006a250 <ftable>
    800051fc:	a6bfb0ef          	jal	80000c66 <release>
  return f;
}
    80005200:	8526                	mv	a0,s1
    80005202:	60e2                	ld	ra,24(sp)
    80005204:	6442                	ld	s0,16(sp)
    80005206:	64a2                	ld	s1,8(sp)
    80005208:	6105                	addi	sp,sp,32
    8000520a:	8082                	ret
    panic("filedup");
    8000520c:	00003517          	auipc	a0,0x3
    80005210:	7bc50513          	addi	a0,a0,1980 # 800089c8 <etext+0x9c8>
    80005214:	dccfb0ef          	jal	800007e0 <panic>

0000000080005218 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80005218:	7139                	addi	sp,sp,-64
    8000521a:	fc06                	sd	ra,56(sp)
    8000521c:	f822                	sd	s0,48(sp)
    8000521e:	f426                	sd	s1,40(sp)
    80005220:	0080                	addi	s0,sp,64
    80005222:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80005224:	00065517          	auipc	a0,0x65
    80005228:	02c50513          	addi	a0,a0,44 # 8006a250 <ftable>
    8000522c:	9a3fb0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    80005230:	40dc                	lw	a5,4(s1)
    80005232:	04f05a63          	blez	a5,80005286 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80005236:	37fd                	addiw	a5,a5,-1
    80005238:	0007871b          	sext.w	a4,a5
    8000523c:	c0dc                	sw	a5,4(s1)
    8000523e:	04e04e63          	bgtz	a4,8000529a <fileclose+0x82>
    80005242:	f04a                	sd	s2,32(sp)
    80005244:	ec4e                	sd	s3,24(sp)
    80005246:	e852                	sd	s4,16(sp)
    80005248:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000524a:	0004a903          	lw	s2,0(s1)
    8000524e:	0094ca83          	lbu	s5,9(s1)
    80005252:	0104ba03          	ld	s4,16(s1)
    80005256:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    8000525a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000525e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80005262:	00065517          	auipc	a0,0x65
    80005266:	fee50513          	addi	a0,a0,-18 # 8006a250 <ftable>
    8000526a:	9fdfb0ef          	jal	80000c66 <release>

  if(ff.type == FD_PIPE){
    8000526e:	4785                	li	a5,1
    80005270:	04f90063          	beq	s2,a5,800052b0 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80005274:	3979                	addiw	s2,s2,-2
    80005276:	4785                	li	a5,1
    80005278:	0527f563          	bgeu	a5,s2,800052c2 <fileclose+0xaa>
    8000527c:	7902                	ld	s2,32(sp)
    8000527e:	69e2                	ld	s3,24(sp)
    80005280:	6a42                	ld	s4,16(sp)
    80005282:	6aa2                	ld	s5,8(sp)
    80005284:	a00d                	j	800052a6 <fileclose+0x8e>
    80005286:	f04a                	sd	s2,32(sp)
    80005288:	ec4e                	sd	s3,24(sp)
    8000528a:	e852                	sd	s4,16(sp)
    8000528c:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000528e:	00003517          	auipc	a0,0x3
    80005292:	74250513          	addi	a0,a0,1858 # 800089d0 <etext+0x9d0>
    80005296:	d4afb0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    8000529a:	00065517          	auipc	a0,0x65
    8000529e:	fb650513          	addi	a0,a0,-74 # 8006a250 <ftable>
    800052a2:	9c5fb0ef          	jal	80000c66 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800052a6:	70e2                	ld	ra,56(sp)
    800052a8:	7442                	ld	s0,48(sp)
    800052aa:	74a2                	ld	s1,40(sp)
    800052ac:	6121                	addi	sp,sp,64
    800052ae:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800052b0:	85d6                	mv	a1,s5
    800052b2:	8552                	mv	a0,s4
    800052b4:	336000ef          	jal	800055ea <pipeclose>
    800052b8:	7902                	ld	s2,32(sp)
    800052ba:	69e2                	ld	s3,24(sp)
    800052bc:	6a42                	ld	s4,16(sp)
    800052be:	6aa2                	ld	s5,8(sp)
    800052c0:	b7dd                	j	800052a6 <fileclose+0x8e>
    begin_op();
    800052c2:	b4bff0ef          	jal	80004e0c <begin_op>
    iput(ff.ip);
    800052c6:	854e                	mv	a0,s3
    800052c8:	adcff0ef          	jal	800045a4 <iput>
    end_op();
    800052cc:	babff0ef          	jal	80004e76 <end_op>
    800052d0:	7902                	ld	s2,32(sp)
    800052d2:	69e2                	ld	s3,24(sp)
    800052d4:	6a42                	ld	s4,16(sp)
    800052d6:	6aa2                	ld	s5,8(sp)
    800052d8:	b7f9                	j	800052a6 <fileclose+0x8e>

00000000800052da <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800052da:	715d                	addi	sp,sp,-80
    800052dc:	e486                	sd	ra,72(sp)
    800052de:	e0a2                	sd	s0,64(sp)
    800052e0:	fc26                	sd	s1,56(sp)
    800052e2:	f44e                	sd	s3,40(sp)
    800052e4:	0880                	addi	s0,sp,80
    800052e6:	84aa                	mv	s1,a0
    800052e8:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800052ea:	d22fd0ef          	jal	8000280c <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800052ee:	409c                	lw	a5,0(s1)
    800052f0:	37f9                	addiw	a5,a5,-2
    800052f2:	4705                	li	a4,1
    800052f4:	04f76063          	bltu	a4,a5,80005334 <filestat+0x5a>
    800052f8:	f84a                	sd	s2,48(sp)
    800052fa:	892a                	mv	s2,a0
    ilock(f->ip);
    800052fc:	6c88                	ld	a0,24(s1)
    800052fe:	924ff0ef          	jal	80004422 <ilock>
    stati(f->ip, &st);
    80005302:	fb840593          	addi	a1,s0,-72
    80005306:	6c88                	ld	a0,24(s1)
    80005308:	c80ff0ef          	jal	80004788 <stati>
    iunlock(f->ip);
    8000530c:	6c88                	ld	a0,24(s1)
    8000530e:	9c2ff0ef          	jal	800044d0 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80005312:	46e1                	li	a3,24
    80005314:	fb840613          	addi	a2,s0,-72
    80005318:	85ce                	mv	a1,s3
    8000531a:	05093503          	ld	a0,80(s2)
    8000531e:	f4dfc0ef          	jal	8000226a <copyout>
    80005322:	41f5551b          	sraiw	a0,a0,0x1f
    80005326:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80005328:	60a6                	ld	ra,72(sp)
    8000532a:	6406                	ld	s0,64(sp)
    8000532c:	74e2                	ld	s1,56(sp)
    8000532e:	79a2                	ld	s3,40(sp)
    80005330:	6161                	addi	sp,sp,80
    80005332:	8082                	ret
  return -1;
    80005334:	557d                	li	a0,-1
    80005336:	bfcd                	j	80005328 <filestat+0x4e>

0000000080005338 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80005338:	7179                	addi	sp,sp,-48
    8000533a:	f406                	sd	ra,40(sp)
    8000533c:	f022                	sd	s0,32(sp)
    8000533e:	e84a                	sd	s2,16(sp)
    80005340:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80005342:	00854783          	lbu	a5,8(a0)
    80005346:	cfd1                	beqz	a5,800053e2 <fileread+0xaa>
    80005348:	ec26                	sd	s1,24(sp)
    8000534a:	e44e                	sd	s3,8(sp)
    8000534c:	84aa                	mv	s1,a0
    8000534e:	89ae                	mv	s3,a1
    80005350:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80005352:	411c                	lw	a5,0(a0)
    80005354:	4705                	li	a4,1
    80005356:	04e78363          	beq	a5,a4,8000539c <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000535a:	470d                	li	a4,3
    8000535c:	04e78763          	beq	a5,a4,800053aa <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80005360:	4709                	li	a4,2
    80005362:	06e79a63          	bne	a5,a4,800053d6 <fileread+0x9e>
    ilock(f->ip);
    80005366:	6d08                	ld	a0,24(a0)
    80005368:	8baff0ef          	jal	80004422 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000536c:	874a                	mv	a4,s2
    8000536e:	5094                	lw	a3,32(s1)
    80005370:	864e                	mv	a2,s3
    80005372:	4585                	li	a1,1
    80005374:	6c88                	ld	a0,24(s1)
    80005376:	c3cff0ef          	jal	800047b2 <readi>
    8000537a:	892a                	mv	s2,a0
    8000537c:	00a05563          	blez	a0,80005386 <fileread+0x4e>
      f->off += r;
    80005380:	509c                	lw	a5,32(s1)
    80005382:	9fa9                	addw	a5,a5,a0
    80005384:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80005386:	6c88                	ld	a0,24(s1)
    80005388:	948ff0ef          	jal	800044d0 <iunlock>
    8000538c:	64e2                	ld	s1,24(sp)
    8000538e:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80005390:	854a                	mv	a0,s2
    80005392:	70a2                	ld	ra,40(sp)
    80005394:	7402                	ld	s0,32(sp)
    80005396:	6942                	ld	s2,16(sp)
    80005398:	6145                	addi	sp,sp,48
    8000539a:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000539c:	6908                	ld	a0,16(a0)
    8000539e:	388000ef          	jal	80005726 <piperead>
    800053a2:	892a                	mv	s2,a0
    800053a4:	64e2                	ld	s1,24(sp)
    800053a6:	69a2                	ld	s3,8(sp)
    800053a8:	b7e5                	j	80005390 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800053aa:	02451783          	lh	a5,36(a0)
    800053ae:	03079693          	slli	a3,a5,0x30
    800053b2:	92c1                	srli	a3,a3,0x30
    800053b4:	4725                	li	a4,9
    800053b6:	02d76863          	bltu	a4,a3,800053e6 <fileread+0xae>
    800053ba:	0792                	slli	a5,a5,0x4
    800053bc:	00065717          	auipc	a4,0x65
    800053c0:	df470713          	addi	a4,a4,-524 # 8006a1b0 <devsw>
    800053c4:	97ba                	add	a5,a5,a4
    800053c6:	639c                	ld	a5,0(a5)
    800053c8:	c39d                	beqz	a5,800053ee <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    800053ca:	4505                	li	a0,1
    800053cc:	9782                	jalr	a5
    800053ce:	892a                	mv	s2,a0
    800053d0:	64e2                	ld	s1,24(sp)
    800053d2:	69a2                	ld	s3,8(sp)
    800053d4:	bf75                	j	80005390 <fileread+0x58>
    panic("fileread");
    800053d6:	00003517          	auipc	a0,0x3
    800053da:	60a50513          	addi	a0,a0,1546 # 800089e0 <etext+0x9e0>
    800053de:	c02fb0ef          	jal	800007e0 <panic>
    return -1;
    800053e2:	597d                	li	s2,-1
    800053e4:	b775                	j	80005390 <fileread+0x58>
      return -1;
    800053e6:	597d                	li	s2,-1
    800053e8:	64e2                	ld	s1,24(sp)
    800053ea:	69a2                	ld	s3,8(sp)
    800053ec:	b755                	j	80005390 <fileread+0x58>
    800053ee:	597d                	li	s2,-1
    800053f0:	64e2                	ld	s1,24(sp)
    800053f2:	69a2                	ld	s3,8(sp)
    800053f4:	bf71                	j	80005390 <fileread+0x58>

00000000800053f6 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800053f6:	00954783          	lbu	a5,9(a0)
    800053fa:	10078b63          	beqz	a5,80005510 <filewrite+0x11a>
{
    800053fe:	715d                	addi	sp,sp,-80
    80005400:	e486                	sd	ra,72(sp)
    80005402:	e0a2                	sd	s0,64(sp)
    80005404:	f84a                	sd	s2,48(sp)
    80005406:	f052                	sd	s4,32(sp)
    80005408:	e85a                	sd	s6,16(sp)
    8000540a:	0880                	addi	s0,sp,80
    8000540c:	892a                	mv	s2,a0
    8000540e:	8b2e                	mv	s6,a1
    80005410:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80005412:	411c                	lw	a5,0(a0)
    80005414:	4705                	li	a4,1
    80005416:	02e78763          	beq	a5,a4,80005444 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000541a:	470d                	li	a4,3
    8000541c:	02e78863          	beq	a5,a4,8000544c <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80005420:	4709                	li	a4,2
    80005422:	0ce79c63          	bne	a5,a4,800054fa <filewrite+0x104>
    80005426:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80005428:	0ac05863          	blez	a2,800054d8 <filewrite+0xe2>
    8000542c:	fc26                	sd	s1,56(sp)
    8000542e:	ec56                	sd	s5,24(sp)
    80005430:	e45e                	sd	s7,8(sp)
    80005432:	e062                	sd	s8,0(sp)
    int i = 0;
    80005434:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80005436:	6b85                	lui	s7,0x1
    80005438:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000543c:	6c05                	lui	s8,0x1
    8000543e:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80005442:	a8b5                	j	800054be <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    80005444:	6908                	ld	a0,16(a0)
    80005446:	1fc000ef          	jal	80005642 <pipewrite>
    8000544a:	a04d                	j	800054ec <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000544c:	02451783          	lh	a5,36(a0)
    80005450:	03079693          	slli	a3,a5,0x30
    80005454:	92c1                	srli	a3,a3,0x30
    80005456:	4725                	li	a4,9
    80005458:	0ad76e63          	bltu	a4,a3,80005514 <filewrite+0x11e>
    8000545c:	0792                	slli	a5,a5,0x4
    8000545e:	00065717          	auipc	a4,0x65
    80005462:	d5270713          	addi	a4,a4,-686 # 8006a1b0 <devsw>
    80005466:	97ba                	add	a5,a5,a4
    80005468:	679c                	ld	a5,8(a5)
    8000546a:	c7dd                	beqz	a5,80005518 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    8000546c:	4505                	li	a0,1
    8000546e:	9782                	jalr	a5
    80005470:	a8b5                	j	800054ec <filewrite+0xf6>
      if(n1 > max)
    80005472:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80005476:	997ff0ef          	jal	80004e0c <begin_op>
      ilock(f->ip);
    8000547a:	01893503          	ld	a0,24(s2)
    8000547e:	fa5fe0ef          	jal	80004422 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80005482:	8756                	mv	a4,s5
    80005484:	02092683          	lw	a3,32(s2)
    80005488:	01698633          	add	a2,s3,s6
    8000548c:	4585                	li	a1,1
    8000548e:	01893503          	ld	a0,24(s2)
    80005492:	c1cff0ef          	jal	800048ae <writei>
    80005496:	84aa                	mv	s1,a0
    80005498:	00a05763          	blez	a0,800054a6 <filewrite+0xb0>
        f->off += r;
    8000549c:	02092783          	lw	a5,32(s2)
    800054a0:	9fa9                	addw	a5,a5,a0
    800054a2:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800054a6:	01893503          	ld	a0,24(s2)
    800054aa:	826ff0ef          	jal	800044d0 <iunlock>
      end_op();
    800054ae:	9c9ff0ef          	jal	80004e76 <end_op>

      if(r != n1){
    800054b2:	029a9563          	bne	s5,s1,800054dc <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    800054b6:	013489bb          	addw	s3,s1,s3
    while(i < n){
    800054ba:	0149da63          	bge	s3,s4,800054ce <filewrite+0xd8>
      int n1 = n - i;
    800054be:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    800054c2:	0004879b          	sext.w	a5,s1
    800054c6:	fafbd6e3          	bge	s7,a5,80005472 <filewrite+0x7c>
    800054ca:	84e2                	mv	s1,s8
    800054cc:	b75d                	j	80005472 <filewrite+0x7c>
    800054ce:	74e2                	ld	s1,56(sp)
    800054d0:	6ae2                	ld	s5,24(sp)
    800054d2:	6ba2                	ld	s7,8(sp)
    800054d4:	6c02                	ld	s8,0(sp)
    800054d6:	a039                	j	800054e4 <filewrite+0xee>
    int i = 0;
    800054d8:	4981                	li	s3,0
    800054da:	a029                	j	800054e4 <filewrite+0xee>
    800054dc:	74e2                	ld	s1,56(sp)
    800054de:	6ae2                	ld	s5,24(sp)
    800054e0:	6ba2                	ld	s7,8(sp)
    800054e2:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    800054e4:	033a1c63          	bne	s4,s3,8000551c <filewrite+0x126>
    800054e8:	8552                	mv	a0,s4
    800054ea:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800054ec:	60a6                	ld	ra,72(sp)
    800054ee:	6406                	ld	s0,64(sp)
    800054f0:	7942                	ld	s2,48(sp)
    800054f2:	7a02                	ld	s4,32(sp)
    800054f4:	6b42                	ld	s6,16(sp)
    800054f6:	6161                	addi	sp,sp,80
    800054f8:	8082                	ret
    800054fa:	fc26                	sd	s1,56(sp)
    800054fc:	f44e                	sd	s3,40(sp)
    800054fe:	ec56                	sd	s5,24(sp)
    80005500:	e45e                	sd	s7,8(sp)
    80005502:	e062                	sd	s8,0(sp)
    panic("filewrite");
    80005504:	00003517          	auipc	a0,0x3
    80005508:	4ec50513          	addi	a0,a0,1260 # 800089f0 <etext+0x9f0>
    8000550c:	ad4fb0ef          	jal	800007e0 <panic>
    return -1;
    80005510:	557d                	li	a0,-1
}
    80005512:	8082                	ret
      return -1;
    80005514:	557d                	li	a0,-1
    80005516:	bfd9                	j	800054ec <filewrite+0xf6>
    80005518:	557d                	li	a0,-1
    8000551a:	bfc9                	j	800054ec <filewrite+0xf6>
    ret = (i == n ? n : -1);
    8000551c:	557d                	li	a0,-1
    8000551e:	79a2                	ld	s3,40(sp)
    80005520:	b7f1                	j	800054ec <filewrite+0xf6>

0000000080005522 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80005522:	7179                	addi	sp,sp,-48
    80005524:	f406                	sd	ra,40(sp)
    80005526:	f022                	sd	s0,32(sp)
    80005528:	ec26                	sd	s1,24(sp)
    8000552a:	e052                	sd	s4,0(sp)
    8000552c:	1800                	addi	s0,sp,48
    8000552e:	84aa                	mv	s1,a0
    80005530:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80005532:	0005b023          	sd	zero,0(a1)
    80005536:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000553a:	c3bff0ef          	jal	80005174 <filealloc>
    8000553e:	e088                	sd	a0,0(s1)
    80005540:	c549                	beqz	a0,800055ca <pipealloc+0xa8>
    80005542:	c33ff0ef          	jal	80005174 <filealloc>
    80005546:	00aa3023          	sd	a0,0(s4)
    8000554a:	cd25                	beqz	a0,800055c2 <pipealloc+0xa0>
    8000554c:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    8000554e:	db0fb0ef          	jal	80000afe <kalloc>
    80005552:	892a                	mv	s2,a0
    80005554:	c12d                	beqz	a0,800055b6 <pipealloc+0x94>
    80005556:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80005558:	4985                	li	s3,1
    8000555a:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000555e:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80005562:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80005566:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000556a:	00003597          	auipc	a1,0x3
    8000556e:	49658593          	addi	a1,a1,1174 # 80008a00 <etext+0xa00>
    80005572:	ddcfb0ef          	jal	80000b4e <initlock>
  (*f0)->type = FD_PIPE;
    80005576:	609c                	ld	a5,0(s1)
    80005578:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    8000557c:	609c                	ld	a5,0(s1)
    8000557e:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80005582:	609c                	ld	a5,0(s1)
    80005584:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80005588:	609c                	ld	a5,0(s1)
    8000558a:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000558e:	000a3783          	ld	a5,0(s4)
    80005592:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80005596:	000a3783          	ld	a5,0(s4)
    8000559a:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000559e:	000a3783          	ld	a5,0(s4)
    800055a2:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800055a6:	000a3783          	ld	a5,0(s4)
    800055aa:	0127b823          	sd	s2,16(a5)
  return 0;
    800055ae:	4501                	li	a0,0
    800055b0:	6942                	ld	s2,16(sp)
    800055b2:	69a2                	ld	s3,8(sp)
    800055b4:	a01d                	j	800055da <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800055b6:	6088                	ld	a0,0(s1)
    800055b8:	c119                	beqz	a0,800055be <pipealloc+0x9c>
    800055ba:	6942                	ld	s2,16(sp)
    800055bc:	a029                	j	800055c6 <pipealloc+0xa4>
    800055be:	6942                	ld	s2,16(sp)
    800055c0:	a029                	j	800055ca <pipealloc+0xa8>
    800055c2:	6088                	ld	a0,0(s1)
    800055c4:	c10d                	beqz	a0,800055e6 <pipealloc+0xc4>
    fileclose(*f0);
    800055c6:	c53ff0ef          	jal	80005218 <fileclose>
  if(*f1)
    800055ca:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800055ce:	557d                	li	a0,-1
  if(*f1)
    800055d0:	c789                	beqz	a5,800055da <pipealloc+0xb8>
    fileclose(*f1);
    800055d2:	853e                	mv	a0,a5
    800055d4:	c45ff0ef          	jal	80005218 <fileclose>
  return -1;
    800055d8:	557d                	li	a0,-1
}
    800055da:	70a2                	ld	ra,40(sp)
    800055dc:	7402                	ld	s0,32(sp)
    800055de:	64e2                	ld	s1,24(sp)
    800055e0:	6a02                	ld	s4,0(sp)
    800055e2:	6145                	addi	sp,sp,48
    800055e4:	8082                	ret
  return -1;
    800055e6:	557d                	li	a0,-1
    800055e8:	bfcd                	j	800055da <pipealloc+0xb8>

00000000800055ea <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800055ea:	1101                	addi	sp,sp,-32
    800055ec:	ec06                	sd	ra,24(sp)
    800055ee:	e822                	sd	s0,16(sp)
    800055f0:	e426                	sd	s1,8(sp)
    800055f2:	e04a                	sd	s2,0(sp)
    800055f4:	1000                	addi	s0,sp,32
    800055f6:	84aa                	mv	s1,a0
    800055f8:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800055fa:	dd4fb0ef          	jal	80000bce <acquire>
  if(writable){
    800055fe:	02090763          	beqz	s2,8000562c <pipeclose+0x42>
    pi->writeopen = 0;
    80005602:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80005606:	21848513          	addi	a0,s1,536
    8000560a:	95bfd0ef          	jal	80002f64 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    8000560e:	2204b783          	ld	a5,544(s1)
    80005612:	e785                	bnez	a5,8000563a <pipeclose+0x50>
    release(&pi->lock);
    80005614:	8526                	mv	a0,s1
    80005616:	e50fb0ef          	jal	80000c66 <release>
    kfree((char*)pi);
    8000561a:	8526                	mv	a0,s1
    8000561c:	c00fb0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    80005620:	60e2                	ld	ra,24(sp)
    80005622:	6442                	ld	s0,16(sp)
    80005624:	64a2                	ld	s1,8(sp)
    80005626:	6902                	ld	s2,0(sp)
    80005628:	6105                	addi	sp,sp,32
    8000562a:	8082                	ret
    pi->readopen = 0;
    8000562c:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80005630:	21c48513          	addi	a0,s1,540
    80005634:	931fd0ef          	jal	80002f64 <wakeup>
    80005638:	bfd9                	j	8000560e <pipeclose+0x24>
    release(&pi->lock);
    8000563a:	8526                	mv	a0,s1
    8000563c:	e2afb0ef          	jal	80000c66 <release>
}
    80005640:	b7c5                	j	80005620 <pipeclose+0x36>

0000000080005642 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80005642:	711d                	addi	sp,sp,-96
    80005644:	ec86                	sd	ra,88(sp)
    80005646:	e8a2                	sd	s0,80(sp)
    80005648:	e4a6                	sd	s1,72(sp)
    8000564a:	e0ca                	sd	s2,64(sp)
    8000564c:	fc4e                	sd	s3,56(sp)
    8000564e:	f852                	sd	s4,48(sp)
    80005650:	f456                	sd	s5,40(sp)
    80005652:	1080                	addi	s0,sp,96
    80005654:	84aa                	mv	s1,a0
    80005656:	8aae                	mv	s5,a1
    80005658:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000565a:	9b2fd0ef          	jal	8000280c <myproc>
    8000565e:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80005660:	8526                	mv	a0,s1
    80005662:	d6cfb0ef          	jal	80000bce <acquire>
  while(i < n){
    80005666:	0b405a63          	blez	s4,8000571a <pipewrite+0xd8>
    8000566a:	f05a                	sd	s6,32(sp)
    8000566c:	ec5e                	sd	s7,24(sp)
    8000566e:	e862                	sd	s8,16(sp)
  int i = 0;
    80005670:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80005672:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80005674:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80005678:	21c48b93          	addi	s7,s1,540
    8000567c:	a81d                	j	800056b2 <pipewrite+0x70>
      release(&pi->lock);
    8000567e:	8526                	mv	a0,s1
    80005680:	de6fb0ef          	jal	80000c66 <release>
      return -1;
    80005684:	597d                	li	s2,-1
    80005686:	7b02                	ld	s6,32(sp)
    80005688:	6be2                	ld	s7,24(sp)
    8000568a:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    8000568c:	854a                	mv	a0,s2
    8000568e:	60e6                	ld	ra,88(sp)
    80005690:	6446                	ld	s0,80(sp)
    80005692:	64a6                	ld	s1,72(sp)
    80005694:	6906                	ld	s2,64(sp)
    80005696:	79e2                	ld	s3,56(sp)
    80005698:	7a42                	ld	s4,48(sp)
    8000569a:	7aa2                	ld	s5,40(sp)
    8000569c:	6125                	addi	sp,sp,96
    8000569e:	8082                	ret
      wakeup(&pi->nread);
    800056a0:	8562                	mv	a0,s8
    800056a2:	8c3fd0ef          	jal	80002f64 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    800056a6:	85a6                	mv	a1,s1
    800056a8:	855e                	mv	a0,s7
    800056aa:	86ffd0ef          	jal	80002f18 <sleep>
  while(i < n){
    800056ae:	05495b63          	bge	s2,s4,80005704 <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    800056b2:	2204a783          	lw	a5,544(s1)
    800056b6:	d7e1                	beqz	a5,8000567e <pipewrite+0x3c>
    800056b8:	854e                	mv	a0,s3
    800056ba:	afbfd0ef          	jal	800031b4 <killed>
    800056be:	f161                	bnez	a0,8000567e <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800056c0:	2184a783          	lw	a5,536(s1)
    800056c4:	21c4a703          	lw	a4,540(s1)
    800056c8:	2007879b          	addiw	a5,a5,512
    800056cc:	fcf70ae3          	beq	a4,a5,800056a0 <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800056d0:	4685                	li	a3,1
    800056d2:	01590633          	add	a2,s2,s5
    800056d6:	faf40593          	addi	a1,s0,-81
    800056da:	0509b503          	ld	a0,80(s3)
    800056de:	d6ffc0ef          	jal	8000244c <copyin>
    800056e2:	03650e63          	beq	a0,s6,8000571e <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800056e6:	21c4a783          	lw	a5,540(s1)
    800056ea:	0017871b          	addiw	a4,a5,1
    800056ee:	20e4ae23          	sw	a4,540(s1)
    800056f2:	1ff7f793          	andi	a5,a5,511
    800056f6:	97a6                	add	a5,a5,s1
    800056f8:	faf44703          	lbu	a4,-81(s0)
    800056fc:	00e78c23          	sb	a4,24(a5)
      i++;
    80005700:	2905                	addiw	s2,s2,1
    80005702:	b775                	j	800056ae <pipewrite+0x6c>
    80005704:	7b02                	ld	s6,32(sp)
    80005706:	6be2                	ld	s7,24(sp)
    80005708:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    8000570a:	21848513          	addi	a0,s1,536
    8000570e:	857fd0ef          	jal	80002f64 <wakeup>
  release(&pi->lock);
    80005712:	8526                	mv	a0,s1
    80005714:	d52fb0ef          	jal	80000c66 <release>
  return i;
    80005718:	bf95                	j	8000568c <pipewrite+0x4a>
  int i = 0;
    8000571a:	4901                	li	s2,0
    8000571c:	b7fd                	j	8000570a <pipewrite+0xc8>
    8000571e:	7b02                	ld	s6,32(sp)
    80005720:	6be2                	ld	s7,24(sp)
    80005722:	6c42                	ld	s8,16(sp)
    80005724:	b7dd                	j	8000570a <pipewrite+0xc8>

0000000080005726 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80005726:	715d                	addi	sp,sp,-80
    80005728:	e486                	sd	ra,72(sp)
    8000572a:	e0a2                	sd	s0,64(sp)
    8000572c:	fc26                	sd	s1,56(sp)
    8000572e:	f84a                	sd	s2,48(sp)
    80005730:	f44e                	sd	s3,40(sp)
    80005732:	f052                	sd	s4,32(sp)
    80005734:	ec56                	sd	s5,24(sp)
    80005736:	0880                	addi	s0,sp,80
    80005738:	84aa                	mv	s1,a0
    8000573a:	892e                	mv	s2,a1
    8000573c:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000573e:	8cefd0ef          	jal	8000280c <myproc>
    80005742:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80005744:	8526                	mv	a0,s1
    80005746:	c88fb0ef          	jal	80000bce <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000574a:	2184a703          	lw	a4,536(s1)
    8000574e:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80005752:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005756:	02f71563          	bne	a4,a5,80005780 <piperead+0x5a>
    8000575a:	2244a783          	lw	a5,548(s1)
    8000575e:	cb85                	beqz	a5,8000578e <piperead+0x68>
    if(killed(pr)){
    80005760:	8552                	mv	a0,s4
    80005762:	a53fd0ef          	jal	800031b4 <killed>
    80005766:	ed19                	bnez	a0,80005784 <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80005768:	85a6                	mv	a1,s1
    8000576a:	854e                	mv	a0,s3
    8000576c:	facfd0ef          	jal	80002f18 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005770:	2184a703          	lw	a4,536(s1)
    80005774:	21c4a783          	lw	a5,540(s1)
    80005778:	fef701e3          	beq	a4,a5,8000575a <piperead+0x34>
    8000577c:	e85a                	sd	s6,16(sp)
    8000577e:	a809                	j	80005790 <piperead+0x6a>
    80005780:	e85a                	sd	s6,16(sp)
    80005782:	a039                	j	80005790 <piperead+0x6a>
      release(&pi->lock);
    80005784:	8526                	mv	a0,s1
    80005786:	ce0fb0ef          	jal	80000c66 <release>
      return -1;
    8000578a:	59fd                	li	s3,-1
    8000578c:	a8b9                	j	800057ea <piperead+0xc4>
    8000578e:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005790:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    80005792:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005794:	05505363          	blez	s5,800057da <piperead+0xb4>
    if(pi->nread == pi->nwrite)
    80005798:	2184a783          	lw	a5,536(s1)
    8000579c:	21c4a703          	lw	a4,540(s1)
    800057a0:	02f70d63          	beq	a4,a5,800057da <piperead+0xb4>
    ch = pi->data[pi->nread % PIPESIZE];
    800057a4:	1ff7f793          	andi	a5,a5,511
    800057a8:	97a6                	add	a5,a5,s1
    800057aa:	0187c783          	lbu	a5,24(a5)
    800057ae:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    800057b2:	4685                	li	a3,1
    800057b4:	fbf40613          	addi	a2,s0,-65
    800057b8:	85ca                	mv	a1,s2
    800057ba:	050a3503          	ld	a0,80(s4)
    800057be:	aadfc0ef          	jal	8000226a <copyout>
    800057c2:	03650e63          	beq	a0,s6,800057fe <piperead+0xd8>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    800057c6:	2184a783          	lw	a5,536(s1)
    800057ca:	2785                	addiw	a5,a5,1
    800057cc:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800057d0:	2985                	addiw	s3,s3,1
    800057d2:	0905                	addi	s2,s2,1
    800057d4:	fd3a92e3          	bne	s5,s3,80005798 <piperead+0x72>
    800057d8:	89d6                	mv	s3,s5
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800057da:	21c48513          	addi	a0,s1,540
    800057de:	f86fd0ef          	jal	80002f64 <wakeup>
  release(&pi->lock);
    800057e2:	8526                	mv	a0,s1
    800057e4:	c82fb0ef          	jal	80000c66 <release>
    800057e8:	6b42                	ld	s6,16(sp)
  return i;
}
    800057ea:	854e                	mv	a0,s3
    800057ec:	60a6                	ld	ra,72(sp)
    800057ee:	6406                	ld	s0,64(sp)
    800057f0:	74e2                	ld	s1,56(sp)
    800057f2:	7942                	ld	s2,48(sp)
    800057f4:	79a2                	ld	s3,40(sp)
    800057f6:	7a02                	ld	s4,32(sp)
    800057f8:	6ae2                	ld	s5,24(sp)
    800057fa:	6161                	addi	sp,sp,80
    800057fc:	8082                	ret
      if(i == 0)
    800057fe:	fc099ee3          	bnez	s3,800057da <piperead+0xb4>
        i = -1;
    80005802:	89aa                	mv	s3,a0
    80005804:	bfd9                	j	800057da <piperead+0xb4>

0000000080005806 <flags2perm>:
#include "fcntl.h"
#include "stat.h"

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80005806:	1141                	addi	sp,sp,-16
    80005808:	e422                	sd	s0,8(sp)
    8000580a:	0800                	addi	s0,sp,16
    8000580c:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    8000580e:	8905                	andi	a0,a0,1
    80005810:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80005812:	8b89                	andi	a5,a5,2
    80005814:	c399                	beqz	a5,8000581a <flags2perm+0x14>
      perm |= PTE_W;
    80005816:	00456513          	ori	a0,a0,4
    return perm;
}
    8000581a:	6422                	ld	s0,8(sp)
    8000581c:	0141                	addi	sp,sp,16
    8000581e:	8082                	ret

0000000080005820 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80005820:	da010113          	addi	sp,sp,-608
    80005824:	24113c23          	sd	ra,600(sp)
    80005828:	24813823          	sd	s0,592(sp)
    8000582c:	24913423          	sd	s1,584(sp)
    80005830:	23413823          	sd	s4,560(sp)
    80005834:	1480                	addi	s0,sp,608
    80005836:	84aa                	mv	s1,a0
    80005838:	daa43c23          	sd	a0,-584(s0)
    8000583c:	dcb43023          	sd	a1,-576(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80005840:	fcdfc0ef          	jal	8000280c <myproc>
    80005844:	8a2a                	mv	s4,a0

  begin_op();
    80005846:	dc6ff0ef          	jal	80004e0c <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    8000584a:	8526                	mv	a0,s1
    8000584c:	becff0ef          	jal	80004c38 <namei>
    80005850:	cd31                	beqz	a0,800058ac <kexec+0x8c>
    80005852:	25213023          	sd	s2,576(sp)
    80005856:	892a                	mv	s2,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80005858:	bcbfe0ef          	jal	80004422 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    8000585c:	04000713          	li	a4,64
    80005860:	4681                	li	a3,0
    80005862:	e5040613          	addi	a2,s0,-432
    80005866:	4581                	li	a1,0
    80005868:	854a                	mv	a0,s2
    8000586a:	f49fe0ef          	jal	800047b2 <readi>
    8000586e:	04000793          	li	a5,64
    80005872:	00f51a63          	bne	a0,a5,80005886 <kexec+0x66>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80005876:	e5042703          	lw	a4,-432(s0)
    8000587a:	464c47b7          	lui	a5,0x464c4
    8000587e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80005882:	02f70963          	beq	a4,a5,800058b4 <kexec+0x94>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80005886:	854a                	mv	a0,s2
    80005888:	da5fe0ef          	jal	8000462c <iunlockput>
    end_op();
    8000588c:	deaff0ef          	jal	80004e76 <end_op>
  }
  return -1;
    80005890:	557d                	li	a0,-1
    80005892:	24013903          	ld	s2,576(sp)
}
    80005896:	25813083          	ld	ra,600(sp)
    8000589a:	25013403          	ld	s0,592(sp)
    8000589e:	24813483          	ld	s1,584(sp)
    800058a2:	23013a03          	ld	s4,560(sp)
    800058a6:	26010113          	addi	sp,sp,608
    800058aa:	8082                	ret
    end_op();
    800058ac:	dcaff0ef          	jal	80004e76 <end_op>
    return -1;
    800058b0:	557d                	li	a0,-1
    800058b2:	b7d5                	j	80005896 <kexec+0x76>
  if((pagetable = proc_pagetable(p)) == 0)
    800058b4:	8552                	mv	a0,s4
    800058b6:	85cfd0ef          	jal	80002912 <proc_pagetable>
    800058ba:	daa43423          	sd	a0,-600(s0)
    800058be:	d561                	beqz	a0,80005886 <kexec+0x66>
    800058c0:	23313c23          	sd	s3,568(sp)
    800058c4:	23513423          	sd	s5,552(sp)
    800058c8:	23613023          	sd	s6,544(sp)
    800058cc:	21713c23          	sd	s7,536(sp)
    800058d0:	21813823          	sd	s8,528(sp)
  p->num_segments = 0;
    800058d4:	200a2823          	sw	zero,528(s4)
  p->num_pages = 0;
    800058d8:	6785                	lui	a5,0x1
    800058da:	97d2                	add	a5,a5,s4
    800058dc:	2007ac23          	sw	zero,536(a5) # 1218 <_entry-0x7fffede8>
  p->next_seq = 1;
    800058e0:	4705                	li	a4,1
    800058e2:	22e7b023          	sd	a4,544(a5)
  p->text_start = 0xffffffffffffffff;
    800058e6:	577d                	li	a4,-1
    800058e8:	2ce7bc23          	sd	a4,728(a5)
  p->text_end = 0;
    800058ec:	2e07b023          	sd	zero,736(a5)
  p->data_end = 0;
    800058f0:	2e07b423          	sd	zero,744(a5)
  p->swap_used = 0;
    800058f4:	2c07a823          	sw	zero,720(a5)
  for(int j = 0; j < MAX_SWAP_SLOTS/8; j++) {
    800058f8:	6785                	lui	a5,0x1
    800058fa:	25078793          	addi	a5,a5,592 # 1250 <_entry-0x7fffedb0>
    800058fe:	97d2                	add	a5,a5,s4
    80005900:	6705                	lui	a4,0x1
    80005902:	2d070713          	addi	a4,a4,720 # 12d0 <_entry-0x7fffed30>
    80005906:	9752                	add	a4,a4,s4
    p->swap_bitmap[j] = 0;
    80005908:	00078023          	sb	zero,0(a5)
  for(int j = 0; j < MAX_SWAP_SLOTS/8; j++) {
    8000590c:	0785                	addi	a5,a5,1
    8000590e:	fee79de3          	bne	a5,a4,80005908 <kexec+0xe8>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80005912:	e7042983          	lw	s3,-400(s0)
    80005916:	e8845783          	lhu	a5,-376(s0)
    8000591a:	2e078663          	beqz	a5,80005c06 <kexec+0x3e6>
    8000591e:	21913423          	sd	s9,520(sp)
    80005922:	21a13023          	sd	s10,512(sp)
    80005926:	ffee                	sd	s11,504(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80005928:	dc043423          	sd	zero,-568(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000592c:	4b81                	li	s7,0
    if(ph.type != ELF_PROG_LOAD)
    8000592e:	4d85                	li	s11,1
    if(ph.vaddr % PGSIZE != 0)
    80005930:	6d05                	lui	s10,0x1
    80005932:	fffd0793          	addi	a5,s10,-1 # fff <_entry-0x7ffff001>
    80005936:	daf43823          	sd	a5,-592(s0)
    if(ph.vaddr < p->text_start)
    8000593a:	9d52                	add	s10,s10,s4
    8000593c:	a831                	j	80005958 <kexec+0x138>
    if(ph.vaddr + ph.memsz > sz)
    8000593e:	dc843783          	ld	a5,-568(s0)
    80005942:	0187f463          	bgeu	a5,s8,8000594a <kexec+0x12a>
    80005946:	dd843423          	sd	s8,-568(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000594a:	2b85                	addiw	s7,s7,1
    8000594c:	0389899b          	addiw	s3,s3,56
    80005950:	e8845783          	lhu	a5,-376(s0)
    80005954:	0afbdb63          	bge	s7,a5,80005a0a <kexec+0x1ea>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80005958:	2981                	sext.w	s3,s3
    8000595a:	03800713          	li	a4,56
    8000595e:	86ce                	mv	a3,s3
    80005960:	e1840613          	addi	a2,s0,-488
    80005964:	4581                	li	a1,0
    80005966:	854a                	mv	a0,s2
    80005968:	e4bfe0ef          	jal	800047b2 <readi>
    8000596c:	03800793          	li	a5,56
    80005970:	44f51b63          	bne	a0,a5,80005dc6 <kexec+0x5a6>
    if(ph.type != ELF_PROG_LOAD)
    80005974:	e1842783          	lw	a5,-488(s0)
    80005978:	fdb799e3          	bne	a5,s11,8000594a <kexec+0x12a>
    if(ph.memsz < ph.filesz)
    8000597c:	e4043783          	ld	a5,-448(s0)
    80005980:	e3843703          	ld	a4,-456(s0)
    80005984:	46e7ec63          	bltu	a5,a4,80005dfc <kexec+0x5dc>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80005988:	e2843b03          	ld	s6,-472(s0)
    8000598c:	01678c33          	add	s8,a5,s6
    80005990:	476c6c63          	bltu	s8,s6,80005e08 <kexec+0x5e8>
    if(ph.vaddr % PGSIZE != 0)
    80005994:	db043683          	ld	a3,-592(s0)
    80005998:	00db76b3          	and	a3,s6,a3
    8000599c:	46069c63          	bnez	a3,80005e14 <kexec+0x5f4>
    if(p->num_segments >= MAX_PROG_SEGS)
    800059a0:	210a2a83          	lw	s5,528(s4)
    800059a4:	468d                	li	a3,3
    800059a6:	4756cd63          	blt	a3,s5,80005e20 <kexec+0x600>
    p->segments[p->num_segments].vaddr = ph.vaddr;
    800059aa:	002a9493          	slli	s1,s5,0x2
    800059ae:	94d6                	add	s1,s1,s5
    800059b0:	048e                	slli	s1,s1,0x3
    800059b2:	94d2                	add	s1,s1,s4
    800059b4:	1764b823          	sd	s6,368(s1)
    p->segments[p->num_segments].filesz = ph.filesz;
    800059b8:	16e4bc23          	sd	a4,376(s1)
    p->segments[p->num_segments].memsz = ph.memsz;
    800059bc:	18f4b023          	sd	a5,384(s1)
    p->segments[p->num_segments].offset = ph.off;
    800059c0:	e2043783          	ld	a5,-480(s0)
    800059c4:	18f4b423          	sd	a5,392(s1)
    p->segments[p->num_segments].perm = flags2perm(ph.flags);
    800059c8:	e1c42c83          	lw	s9,-484(s0)
    800059cc:	8566                	mv	a0,s9
    800059ce:	e39ff0ef          	jal	80005806 <flags2perm>
    800059d2:	18a4a823          	sw	a0,400(s1)
    p->num_segments++;
    800059d6:	2a85                	addiw	s5,s5,1
    800059d8:	215a2823          	sw	s5,528(s4)
    if(ph.vaddr < p->text_start)
    800059dc:	2d8d3783          	ld	a5,728(s10)
    800059e0:	00fb7463          	bgeu	s6,a5,800059e8 <kexec+0x1c8>
      p->text_start = ph.vaddr;
    800059e4:	2d6d3c23          	sd	s6,728(s10)
    if(seg_end > p->data_end)
    800059e8:	2e8d3783          	ld	a5,744(s10)
    800059ec:	0187f463          	bgeu	a5,s8,800059f4 <kexec+0x1d4>
      p->data_end = seg_end;
    800059f0:	2f8d3423          	sd	s8,744(s10)
    if(ph.flags & ELF_PROG_FLAG_EXEC) {
    800059f4:	001cfc93          	andi	s9,s9,1
    800059f8:	f40c83e3          	beqz	s9,8000593e <kexec+0x11e>
      if(seg_end > p->text_end)
    800059fc:	2e0d3783          	ld	a5,736(s10)
    80005a00:	f387ffe3          	bgeu	a5,s8,8000593e <kexec+0x11e>
        p->text_end = seg_end;
    80005a04:	2f8d3023          	sd	s8,736(s10)
    80005a08:	bf1d                	j	8000593e <kexec+0x11e>
    80005a0a:	20813c83          	ld	s9,520(sp)
    80005a0e:	20013d03          	ld	s10,512(sp)
    80005a12:	7dfe                	ld	s11,504(sp)
  p->exec_inode = idup(ip);
    80005a14:	854a                	mv	a0,s2
    80005a16:	9d7fe0ef          	jal	800043ec <idup>
    80005a1a:	16aa3423          	sd	a0,360(s4)
  iunlockput(ip);
    80005a1e:	854a                	mv	a0,s2
    80005a20:	c0dfe0ef          	jal	8000462c <iunlockput>
  end_op();
    80005a24:	c52ff0ef          	jal	80004e76 <end_op>
  swapname[0] = '/';
    80005a28:	02f00793          	li	a5,47
    80005a2c:	def40c23          	sb	a5,-520(s0)
  swapname[1] = 'p';
    80005a30:	07000793          	li	a5,112
    80005a34:	def40ca3          	sb	a5,-519(s0)
  swapname[2] = 'g';
    80005a38:	06700713          	li	a4,103
    80005a3c:	dee40d23          	sb	a4,-518(s0)
  swapname[3] = 's';
    80005a40:	07300713          	li	a4,115
    80005a44:	dee40da3          	sb	a4,-517(s0)
  swapname[4] = 'w';
    80005a48:	07700713          	li	a4,119
    80005a4c:	dee40e23          	sb	a4,-516(s0)
  swapname[5] = 'p';
    80005a50:	def40ea3          	sb	a5,-515(s0)
  int pid_val = p->pid;
    80005a54:	030a2683          	lw	a3,48(s4)
  for(int k = 10; k >= 6; k--) {
    80005a58:	e0240793          	addi	a5,s0,-510
    80005a5c:	dfd40593          	addi	a1,s0,-515
    swapname[k] = '0' + (pid_val % 10);
    80005a60:	4629                	li	a2,10
    80005a62:	02c6e73b          	remw	a4,a3,a2
    80005a66:	0307071b          	addiw	a4,a4,48
    80005a6a:	00e78023          	sb	a4,0(a5)
    pid_val /= 10;
    80005a6e:	02c6c6bb          	divw	a3,a3,a2
  for(int k = 10; k >= 6; k--) {
    80005a72:	17fd                	addi	a5,a5,-1
    80005a74:	feb797e3          	bne	a5,a1,80005a62 <kexec+0x242>
  swapname[11] = '\0';
    80005a78:	e00401a3          	sb	zero,-509(s0)
  begin_op();
    80005a7c:	b90ff0ef          	jal	80004e0c <begin_op>
  struct inode *swapip = create(swapname, T_FILE, 0, 0);
    80005a80:	4681                	li	a3,0
    80005a82:	4601                	li	a2,0
    80005a84:	4589                	li	a1,2
    80005a86:	df840513          	addi	a0,s0,-520
    80005a8a:	02b000ef          	jal	800062b4 <create>
    80005a8e:	892a                	mv	s2,a0
  if(swapip == 0) {
    80005a90:	16050e63          	beqz	a0,80005c0c <kexec+0x3ec>
  struct file *swapf = filealloc();
    80005a94:	ee0ff0ef          	jal	80005174 <filealloc>
    80005a98:	84aa                	mv	s1,a0
  if(swapf == 0) {
    80005a9a:	16050d63          	beqz	a0,80005c14 <kexec+0x3f4>
  swapf->type = FD_INODE;
    80005a9e:	4789                	li	a5,2
    80005aa0:	c11c                	sw	a5,0(a0)
  swapf->ip = swapip;
    80005aa2:	01253c23          	sd	s2,24(a0)
  swapf->off = 0;
    80005aa6:	02052023          	sw	zero,32(a0)
  swapf->readable = 1;
    80005aaa:	4785                	li	a5,1
    80005aac:	00f50423          	sb	a5,8(a0)
  swapf->writable = 1;
    80005ab0:	00f504a3          	sb	a5,9(a0)
  iunlock(swapip);
    80005ab4:	854a                	mv	a0,s2
    80005ab6:	a1bfe0ef          	jal	800044d0 <iunlock>
  end_op();
    80005aba:	bbcff0ef          	jal	80004e76 <end_op>
  p->swapfile = swapf;
    80005abe:	6905                	lui	s2,0x1
    80005ac0:	012a07b3          	add	a5,s4,s2
    80005ac4:	2297b423          	sd	s1,552(a5)
  safestrcpy(p->swappath, swapname, sizeof(p->swappath));
    80005ac8:	6505                	lui	a0,0x1
    80005aca:	23050513          	addi	a0,a0,560 # 1230 <_entry-0x7fffedd0>
    80005ace:	02000613          	li	a2,32
    80005ad2:	df840593          	addi	a1,s0,-520
    80005ad6:	9552                	add	a0,a0,s4
    80005ad8:	b08fb0ef          	jal	80000de0 <safestrcpy>
  p = myproc();
    80005adc:	d31fc0ef          	jal	8000280c <myproc>
    80005ae0:	8a2a                	mv	s4,a0
  uint64 oldsz = p->sz;
    80005ae2:	04853a83          	ld	s5,72(a0)
  uint64 heap_start = PGROUNDUP(p->data_end);
    80005ae6:	012507b3          	add	a5,a0,s2
    80005aea:	2e87bb03          	ld	s6,744(a5)
  sz = PGROUNDUP(sz);
    80005aee:	fff90493          	addi	s1,s2,-1 # fff <_entry-0x7ffff001>
    80005af2:	dc843783          	ld	a5,-568(s0)
    80005af6:	94be                	add	s1,s1,a5
    80005af8:	77fd                	lui	a5,0xfffff
    80005afa:	8cfd                	and	s1,s1,a5
  sz = sz + (USERSTACK+1)*PGSIZE;  // Reserve space for guard + stack
    80005afc:	6789                	lui	a5,0x2
    80005afe:	97a6                	add	a5,a5,s1
    80005b00:	dcf43423          	sd	a5,-568(s0)
  char *guard_mem = kalloc();
    80005b04:	ffbfa0ef          	jal	80000afe <kalloc>
    80005b08:	892a                	mv	s2,a0
  if(guard_mem == 0)
    80005b0a:	10050363          	beqz	a0,80005c10 <kexec+0x3f0>
  memset(guard_mem, 0, PGSIZE);
    80005b0e:	6605                	lui	a2,0x1
    80005b10:	4581                	li	a1,0
    80005b12:	990fb0ef          	jal	80000ca2 <memset>
  if(mappages(pagetable, sz-(USERSTACK+1)*PGSIZE, PGSIZE, (uint64)guard_mem, 0) != 0){
    80005b16:	4701                	li	a4,0
    80005b18:	86ca                	mv	a3,s2
    80005b1a:	6605                	lui	a2,0x1
    80005b1c:	85a6                	mv	a1,s1
    80005b1e:	da843503          	ld	a0,-600(s0)
    80005b22:	cccfb0ef          	jal	80000fee <mappages>
    80005b26:	0e051d63          	bnez	a0,80005c20 <kexec+0x400>
  stackbase = sp - USERSTACK*PGSIZE;
    80005b2a:	6785                	lui	a5,0x1
    80005b2c:	00f489b3          	add	s3,s1,a5
  p->stack_bottom = stackbase;
    80005b30:	00fa0633          	add	a2,s4,a5
    80005b34:	2f363823          	sd	s3,752(a2) # 12f0 <_entry-0x7fffed10>
  printf("[PID %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
    80005b38:	2e063683          	ld	a3,736(a2)
  uint64 heap_start = PGROUNDUP(p->data_end);
    80005b3c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80005b3e:	9b3e                	add	s6,s6,a5
  printf("[PID %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
    80005b40:	dc843883          	ld	a7,-568(s0)
    80005b44:	787d                	lui	a6,0xfffff
    80005b46:	010b7833          	and	a6,s6,a6
    80005b4a:	2e863783          	ld	a5,744(a2)
    80005b4e:	8736                	mv	a4,a3
    80005b50:	2d863603          	ld	a2,728(a2)
    80005b54:	030a2583          	lw	a1,48(s4)
    80005b58:	00003517          	auipc	a0,0x3
    80005b5c:	eb050513          	addi	a0,a0,-336 # 80008a08 <etext+0xa08>
    80005b60:	99bfa0ef          	jal	800004fa <printf>
  char *stack_mem = kalloc();
    80005b64:	f9bfa0ef          	jal	80000afe <kalloc>
    80005b68:	892a                	mv	s2,a0
  if(stack_mem == 0)
    80005b6a:	c15d                	beqz	a0,80005c10 <kexec+0x3f0>
  uint64 top_stack_page = PGROUNDDOWN(sp - 1);
    80005b6c:	6789                	lui	a5,0x2
    80005b6e:	17fd                	addi	a5,a5,-1 # 1fff <_entry-0x7fffe001>
    80005b70:	94be                	add	s1,s1,a5
    80005b72:	77fd                	lui	a5,0xfffff
    80005b74:	8cfd                	and	s1,s1,a5
  memset(stack_mem, 0, PGSIZE);
    80005b76:	6605                	lui	a2,0x1
    80005b78:	4581                	li	a1,0
    80005b7a:	928fb0ef          	jal	80000ca2 <memset>
  if(mappages(pagetable, top_stack_page, PGSIZE, (uint64)stack_mem, PTE_R|PTE_W|PTE_U) != 0){
    80005b7e:	4759                	li	a4,22
    80005b80:	86ca                	mv	a3,s2
    80005b82:	6605                	lui	a2,0x1
    80005b84:	85a6                	mv	a1,s1
    80005b86:	da843503          	ld	a0,-600(s0)
    80005b8a:	c64fb0ef          	jal	80000fee <mappages>
    80005b8e:	ed49                	bnez	a0,80005c28 <kexec+0x408>
  addpage_metadata(p, top_stack_page, 0, 0);
    80005b90:	4681                	li	a3,0
    80005b92:	4601                	li	a2,0
    80005b94:	85a6                	mv	a1,s1
    80005b96:	8552                	mv	a0,s4
    80005b98:	edefb0ef          	jal	80001276 <addpage_metadata>
  for(argc = 0; argv[argc]; argc++) {
    80005b9c:	dc043783          	ld	a5,-576(s0)
    80005ba0:	6388                	ld	a0,0(a5)
    80005ba2:	c559                	beqz	a0,80005c30 <kexec+0x410>
    80005ba4:	e9040b13          	addi	s6,s0,-368
  sp = sz;
    80005ba8:	dc843903          	ld	s2,-568(s0)
  for(argc = 0; argv[argc]; argc++) {
    80005bac:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80005bae:	a64fb0ef          	jal	80000e12 <strlen>
    80005bb2:	0015079b          	addiw	a5,a0,1
    80005bb6:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005bba:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80005bbe:	21396063          	bltu	s2,s3,80005dbe <kexec+0x59e>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005bc2:	dc043c03          	ld	s8,-576(s0)
    80005bc6:	000c3b83          	ld	s7,0(s8)
    80005bca:	855e                	mv	a0,s7
    80005bcc:	a46fb0ef          	jal	80000e12 <strlen>
    80005bd0:	0015069b          	addiw	a3,a0,1
    80005bd4:	865e                	mv	a2,s7
    80005bd6:	85ca                	mv	a1,s2
    80005bd8:	da843503          	ld	a0,-600(s0)
    80005bdc:	e8efc0ef          	jal	8000226a <copyout>
    80005be0:	1e054163          	bltz	a0,80005dc2 <kexec+0x5a2>
    ustack[argc] = sp;
    80005be4:	012b3023          	sd	s2,0(s6)
  for(argc = 0; argv[argc]; argc++) {
    80005be8:	0485                	addi	s1,s1,1
    80005bea:	008c0793          	addi	a5,s8,8
    80005bee:	dcf43023          	sd	a5,-576(s0)
    80005bf2:	008c3503          	ld	a0,8(s8)
    80005bf6:	c121                	beqz	a0,80005c36 <kexec+0x416>
    if(argc >= MAXARG)
    80005bf8:	0b21                	addi	s6,s6,8
    80005bfa:	f9040793          	addi	a5,s0,-112
    80005bfe:	fafb18e3          	bne	s6,a5,80005bae <kexec+0x38e>
  ip = 0;
    80005c02:	4901                	li	s2,0
    80005c04:	a2f1                	j	80005dd0 <kexec+0x5b0>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80005c06:	dc043423          	sd	zero,-568(s0)
    80005c0a:	b529                	j	80005a14 <kexec+0x1f4>
    end_op();
    80005c0c:	a6aff0ef          	jal	80004e76 <end_op>
  ip = 0;
    80005c10:	4901                	li	s2,0
    80005c12:	aa7d                	j	80005dd0 <kexec+0x5b0>
    iunlockput(swapip);
    80005c14:	854a                	mv	a0,s2
    80005c16:	a17fe0ef          	jal	8000462c <iunlockput>
    end_op();
    80005c1a:	a5cff0ef          	jal	80004e76 <end_op>
    goto bad;
    80005c1e:	bfcd                	j	80005c10 <kexec+0x3f0>
    kfree(guard_mem);
    80005c20:	854a                	mv	a0,s2
    80005c22:	dfbfa0ef          	jal	80000a1c <kfree>
    goto bad;
    80005c26:	b7ed                	j	80005c10 <kexec+0x3f0>
    kfree(stack_mem);
    80005c28:	854a                	mv	a0,s2
    80005c2a:	df3fa0ef          	jal	80000a1c <kfree>
    goto bad;
    80005c2e:	b7cd                	j	80005c10 <kexec+0x3f0>
  sp = sz;
    80005c30:	dc843903          	ld	s2,-568(s0)
  for(argc = 0; argv[argc]; argc++) {
    80005c34:	4481                	li	s1,0
  ustack[argc] = 0;
    80005c36:	00349793          	slli	a5,s1,0x3
    80005c3a:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ff93c48>
    80005c3e:	97a2                	add	a5,a5,s0
    80005c40:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80005c44:	00148693          	addi	a3,s1,1
    80005c48:	068e                	slli	a3,a3,0x3
    80005c4a:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80005c4e:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    80005c52:	fb396fe3          	bltu	s2,s3,80005c10 <kexec+0x3f0>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80005c56:	e9040613          	addi	a2,s0,-368
    80005c5a:	85ca                	mv	a1,s2
    80005c5c:	da843503          	ld	a0,-600(s0)
    80005c60:	e0afc0ef          	jal	8000226a <copyout>
    80005c64:	fa0546e3          	bltz	a0,80005c10 <kexec+0x3f0>
  p->trapframe->a1 = sp;
    80005c68:	058a3783          	ld	a5,88(s4)
    80005c6c:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80005c70:	db843783          	ld	a5,-584(s0)
    80005c74:	0007c703          	lbu	a4,0(a5)
    80005c78:	cf11                	beqz	a4,80005c94 <kexec+0x474>
    80005c7a:	0785                	addi	a5,a5,1
    if(*s == '/')
    80005c7c:	02f00693          	li	a3,47
    80005c80:	a029                	j	80005c8a <kexec+0x46a>
  for(last=s=path; *s; s++)
    80005c82:	0785                	addi	a5,a5,1
    80005c84:	fff7c703          	lbu	a4,-1(a5)
    80005c88:	c711                	beqz	a4,80005c94 <kexec+0x474>
    if(*s == '/')
    80005c8a:	fed71ce3          	bne	a4,a3,80005c82 <kexec+0x462>
      last = s+1;
    80005c8e:	daf43c23          	sd	a5,-584(s0)
    80005c92:	bfc5                	j	80005c82 <kexec+0x462>
  safestrcpy(p->name, last, sizeof(p->name));
    80005c94:	4641                	li	a2,16
    80005c96:	db843583          	ld	a1,-584(s0)
    80005c9a:	158a0513          	addi	a0,s4,344
    80005c9e:	942fb0ef          	jal	80000de0 <safestrcpy>
  safestrcpy(p->swappath, "/pgswp", sizeof(p->swappath));
    80005ca2:	6b85                	lui	s7,0x1
    80005ca4:	230b8b93          	addi	s7,s7,560 # 1230 <_entry-0x7fffedd0>
    80005ca8:	9bd2                	add	s7,s7,s4
    80005caa:	02000613          	li	a2,32
    80005cae:	00003597          	auipc	a1,0x3
    80005cb2:	dba58593          	addi	a1,a1,-582 # 80008a68 <etext+0xa68>
    80005cb6:	855e                	mv	a0,s7
    80005cb8:	928fb0ef          	jal	80000de0 <safestrcpy>
  int pid_temp = p->pid;
    80005cbc:	030a2783          	lw	a5,48(s4)
  if(pid_temp == 0) {
    80005cc0:	cf9d                	beqz	a5,80005cfe <kexec+0x4de>
    while(pid_temp > 0) {
    80005cc2:	dd840613          	addi	a2,s0,-552
    80005cc6:	8732                	mv	a4,a2
      pidbuf[pidlen++] = '0' + (pid_temp % 10);
    80005cc8:	45a9                	li	a1,10
    while(pid_temp > 0) {
    80005cca:	4525                	li	a0,9
    80005ccc:	02f05463          	blez	a5,80005cf4 <kexec+0x4d4>
      pidbuf[pidlen++] = '0' + (pid_temp % 10);
    80005cd0:	02b7e6bb          	remw	a3,a5,a1
    80005cd4:	0306869b          	addiw	a3,a3,48
    80005cd8:	00d70023          	sb	a3,0(a4)
      pid_temp /= 10;
    80005cdc:	86be                	mv	a3,a5
    80005cde:	02b7c7bb          	divw	a5,a5,a1
    while(pid_temp > 0) {
    80005ce2:	89ba                	mv	s3,a4
    80005ce4:	0705                	addi	a4,a4,1
    80005ce6:	fed545e3          	blt	a0,a3,80005cd0 <kexec+0x4b0>
      pidbuf[pidlen++] = '0' + (pid_temp % 10);
    80005cea:	40c989bb          	subw	s3,s3,a2
    80005cee:	2985                	addiw	s3,s3,1
  for(i = 0; i < pidlen; i++) {
    80005cf0:	01304c63          	bgtz	s3,80005d08 <kexec+0x4e8>
  int swappath_len = strlen(p->swappath);
    80005cf4:	855e                	mv	a0,s7
    80005cf6:	91cfb0ef          	jal	80000e12 <strlen>
    80005cfa:	89aa                	mv	s3,a0
  for(i = 0; i < pidlen && swappath_len < 31; i++) {
    80005cfc:	a0ad                	j	80005d66 <kexec+0x546>
    pidbuf[pidlen++] = '0';
    80005cfe:	03000793          	li	a5,48
    80005d02:	dcf40c23          	sb	a5,-552(s0)
    80005d06:	4985                	li	s3,1
    80005d08:	dd840793          	addi	a5,s0,-552
    80005d0c:	01378733          	add	a4,a5,s3
    80005d10:	de840b13          	addi	s6,s0,-536
    80005d14:	86da                	mv	a3,s6
    pidstr[i] = pidbuf[pidlen - 1 - i];
    80005d16:	fff74603          	lbu	a2,-1(a4)
    80005d1a:	00c68023          	sb	a2,0(a3)
  for(i = 0; i < pidlen; i++) {
    80005d1e:	177d                	addi	a4,a4,-1
    80005d20:	0685                	addi	a3,a3,1
    80005d22:	fef71ae3          	bne	a4,a5,80005d16 <kexec+0x4f6>
  pidstr[pidlen] = '\0';
    80005d26:	f9098793          	addi	a5,s3,-112
    80005d2a:	97a2                	add	a5,a5,s0
    80005d2c:	e4078c23          	sb	zero,-424(a5)
  int swappath_len = strlen(p->swappath);
    80005d30:	855e                	mv	a0,s7
    80005d32:	8e0fb0ef          	jal	80000e12 <strlen>
    80005d36:	87aa                	mv	a5,a0
  for(i = 0; i < pidlen && swappath_len < 31; i++) {
    80005d38:	4779                	li	a4,30
    80005d3a:	08a74063          	blt	a4,a0,80005dba <kexec+0x59a>
    80005d3e:	6705                	lui	a4,0x1
    80005d40:	23070713          	addi	a4,a4,560 # 1230 <_entry-0x7fffedd0>
    80005d44:	972a                	add	a4,a4,a0
    80005d46:	9752                	add	a4,a4,s4
    80005d48:	00a989bb          	addw	s3,s3,a0
    80005d4c:	46fd                	li	a3,31
    p->swappath[swappath_len++] = pidstr[i];
    80005d4e:	2785                	addiw	a5,a5,1
    80005d50:	000b4603          	lbu	a2,0(s6)
    80005d54:	00c70023          	sb	a2,0(a4)
  for(i = 0; i < pidlen && swappath_len < 31; i++) {
    80005d58:	01378763          	beq	a5,s3,80005d66 <kexec+0x546>
    80005d5c:	0b05                	addi	s6,s6,1
    80005d5e:	0705                	addi	a4,a4,1
    80005d60:	fed797e3          	bne	a5,a3,80005d4e <kexec+0x52e>
    80005d64:	89be                	mv	s3,a5
  p->swappath[swappath_len] = '\0';
    80005d66:	99d2                	add	s3,s3,s4
    80005d68:	6785                	lui	a5,0x1
    80005d6a:	97ce                	add	a5,a5,s3
    80005d6c:	22078823          	sb	zero,560(a5) # 1230 <_entry-0x7fffedd0>
  oldpagetable = p->pagetable;
    80005d70:	050a3503          	ld	a0,80(s4)
  p->pagetable = pagetable;
    80005d74:	da843783          	ld	a5,-600(s0)
    80005d78:	04fa3823          	sd	a5,80(s4)
  p->sz = sz;
    80005d7c:	dc843783          	ld	a5,-568(s0)
    80005d80:	04fa3423          	sd	a5,72(s4)
  p->trapframe->epc = elf.entry;  // initial program counter
    80005d84:	058a3783          	ld	a5,88(s4)
    80005d88:	e6843703          	ld	a4,-408(s0)
    80005d8c:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80005d8e:	058a3783          	ld	a5,88(s4)
    80005d92:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005d96:	85d6                	mv	a1,s5
    80005d98:	bfffc0ef          	jal	80002996 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005d9c:	0004851b          	sext.w	a0,s1
    80005da0:	24013903          	ld	s2,576(sp)
    80005da4:	23813983          	ld	s3,568(sp)
    80005da8:	22813a83          	ld	s5,552(sp)
    80005dac:	22013b03          	ld	s6,544(sp)
    80005db0:	21813b83          	ld	s7,536(sp)
    80005db4:	21013c03          	ld	s8,528(sp)
    80005db8:	bcf9                	j	80005896 <kexec+0x76>
  int swappath_len = strlen(p->swappath);
    80005dba:	89aa                	mv	s3,a0
    80005dbc:	b76d                	j	80005d66 <kexec+0x546>
  ip = 0;
    80005dbe:	4901                	li	s2,0
    80005dc0:	a801                	j	80005dd0 <kexec+0x5b0>
    80005dc2:	4901                	li	s2,0
  if(pagetable)
    80005dc4:	a031                	j	80005dd0 <kexec+0x5b0>
    80005dc6:	20813c83          	ld	s9,520(sp)
    80005dca:	20013d03          	ld	s10,512(sp)
    80005dce:	7dfe                	ld	s11,504(sp)
    proc_freepagetable(pagetable, sz);
    80005dd0:	dc843583          	ld	a1,-568(s0)
    80005dd4:	da843503          	ld	a0,-600(s0)
    80005dd8:	bbffc0ef          	jal	80002996 <proc_freepagetable>
  return -1;
    80005ddc:	557d                	li	a0,-1
  if(ip){
    80005dde:	04091763          	bnez	s2,80005e2c <kexec+0x60c>
    80005de2:	24013903          	ld	s2,576(sp)
    80005de6:	23813983          	ld	s3,568(sp)
    80005dea:	22813a83          	ld	s5,552(sp)
    80005dee:	22013b03          	ld	s6,544(sp)
    80005df2:	21813b83          	ld	s7,536(sp)
    80005df6:	21013c03          	ld	s8,528(sp)
    80005dfa:	bc71                	j	80005896 <kexec+0x76>
    80005dfc:	20813c83          	ld	s9,520(sp)
    80005e00:	20013d03          	ld	s10,512(sp)
    80005e04:	7dfe                	ld	s11,504(sp)
    80005e06:	b7e9                	j	80005dd0 <kexec+0x5b0>
    80005e08:	20813c83          	ld	s9,520(sp)
    80005e0c:	20013d03          	ld	s10,512(sp)
    80005e10:	7dfe                	ld	s11,504(sp)
    80005e12:	bf7d                	j	80005dd0 <kexec+0x5b0>
    80005e14:	20813c83          	ld	s9,520(sp)
    80005e18:	20013d03          	ld	s10,512(sp)
    80005e1c:	7dfe                	ld	s11,504(sp)
    80005e1e:	bf4d                	j	80005dd0 <kexec+0x5b0>
    80005e20:	20813c83          	ld	s9,520(sp)
    80005e24:	20013d03          	ld	s10,512(sp)
    80005e28:	7dfe                	ld	s11,504(sp)
    80005e2a:	b75d                	j	80005dd0 <kexec+0x5b0>
    80005e2c:	23813983          	ld	s3,568(sp)
    80005e30:	22813a83          	ld	s5,552(sp)
    80005e34:	22013b03          	ld	s6,544(sp)
    80005e38:	21813b83          	ld	s7,536(sp)
    80005e3c:	21013c03          	ld	s8,528(sp)
    80005e40:	b499                	j	80005886 <kexec+0x66>

0000000080005e42 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005e42:	7179                	addi	sp,sp,-48
    80005e44:	f406                	sd	ra,40(sp)
    80005e46:	f022                	sd	s0,32(sp)
    80005e48:	ec26                	sd	s1,24(sp)
    80005e4a:	e84a                	sd	s2,16(sp)
    80005e4c:	1800                	addi	s0,sp,48
    80005e4e:	892e                	mv	s2,a1
    80005e50:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005e52:	fdc40593          	addi	a1,s0,-36
    80005e56:	a3dfd0ef          	jal	80003892 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80005e5a:	fdc42703          	lw	a4,-36(s0)
    80005e5e:	47bd                	li	a5,15
    80005e60:	02e7e963          	bltu	a5,a4,80005e92 <argfd+0x50>
    80005e64:	9a9fc0ef          	jal	8000280c <myproc>
    80005e68:	fdc42703          	lw	a4,-36(s0)
    80005e6c:	01a70793          	addi	a5,a4,26
    80005e70:	078e                	slli	a5,a5,0x3
    80005e72:	953e                	add	a0,a0,a5
    80005e74:	611c                	ld	a5,0(a0)
    80005e76:	c385                	beqz	a5,80005e96 <argfd+0x54>
    return -1;
  if(pfd)
    80005e78:	00090463          	beqz	s2,80005e80 <argfd+0x3e>
    *pfd = fd;
    80005e7c:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80005e80:	4501                	li	a0,0
  if(pf)
    80005e82:	c091                	beqz	s1,80005e86 <argfd+0x44>
    *pf = f;
    80005e84:	e09c                	sd	a5,0(s1)
}
    80005e86:	70a2                	ld	ra,40(sp)
    80005e88:	7402                	ld	s0,32(sp)
    80005e8a:	64e2                	ld	s1,24(sp)
    80005e8c:	6942                	ld	s2,16(sp)
    80005e8e:	6145                	addi	sp,sp,48
    80005e90:	8082                	ret
    return -1;
    80005e92:	557d                	li	a0,-1
    80005e94:	bfcd                	j	80005e86 <argfd+0x44>
    80005e96:	557d                	li	a0,-1
    80005e98:	b7fd                	j	80005e86 <argfd+0x44>

0000000080005e9a <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80005e9a:	1101                	addi	sp,sp,-32
    80005e9c:	ec06                	sd	ra,24(sp)
    80005e9e:	e822                	sd	s0,16(sp)
    80005ea0:	e426                	sd	s1,8(sp)
    80005ea2:	1000                	addi	s0,sp,32
    80005ea4:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005ea6:	967fc0ef          	jal	8000280c <myproc>
    80005eaa:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80005eac:	0d050793          	addi	a5,a0,208
    80005eb0:	4501                	li	a0,0
    80005eb2:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005eb4:	6398                	ld	a4,0(a5)
    80005eb6:	cb19                	beqz	a4,80005ecc <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80005eb8:	2505                	addiw	a0,a0,1
    80005eba:	07a1                	addi	a5,a5,8
    80005ebc:	fed51ce3          	bne	a0,a3,80005eb4 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005ec0:	557d                	li	a0,-1
}
    80005ec2:	60e2                	ld	ra,24(sp)
    80005ec4:	6442                	ld	s0,16(sp)
    80005ec6:	64a2                	ld	s1,8(sp)
    80005ec8:	6105                	addi	sp,sp,32
    80005eca:	8082                	ret
      p->ofile[fd] = f;
    80005ecc:	01a50793          	addi	a5,a0,26
    80005ed0:	078e                	slli	a5,a5,0x3
    80005ed2:	963e                	add	a2,a2,a5
    80005ed4:	e204                	sd	s1,0(a2)
      return fd;
    80005ed6:	b7f5                	j	80005ec2 <fdalloc+0x28>

0000000080005ed8 <sys_dup>:

uint64
sys_dup(void)
{
    80005ed8:	7179                	addi	sp,sp,-48
    80005eda:	f406                	sd	ra,40(sp)
    80005edc:	f022                	sd	s0,32(sp)
    80005ede:	1800                	addi	s0,sp,48
  struct file *f;
  int fd;

  if(argfd(0, 0, &f) < 0)
    80005ee0:	fd840613          	addi	a2,s0,-40
    80005ee4:	4581                	li	a1,0
    80005ee6:	4501                	li	a0,0
    80005ee8:	f5bff0ef          	jal	80005e42 <argfd>
    return -1;
    80005eec:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80005eee:	02054363          	bltz	a0,80005f14 <sys_dup+0x3c>
    80005ef2:	ec26                	sd	s1,24(sp)
    80005ef4:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80005ef6:	fd843903          	ld	s2,-40(s0)
    80005efa:	854a                	mv	a0,s2
    80005efc:	f9fff0ef          	jal	80005e9a <fdalloc>
    80005f00:	84aa                	mv	s1,a0
    return -1;
    80005f02:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005f04:	00054d63          	bltz	a0,80005f1e <sys_dup+0x46>
  filedup(f);
    80005f08:	854a                	mv	a0,s2
    80005f0a:	ac8ff0ef          	jal	800051d2 <filedup>
  return fd;
    80005f0e:	87a6                	mv	a5,s1
    80005f10:	64e2                	ld	s1,24(sp)
    80005f12:	6942                	ld	s2,16(sp)
}
    80005f14:	853e                	mv	a0,a5
    80005f16:	70a2                	ld	ra,40(sp)
    80005f18:	7402                	ld	s0,32(sp)
    80005f1a:	6145                	addi	sp,sp,48
    80005f1c:	8082                	ret
    80005f1e:	64e2                	ld	s1,24(sp)
    80005f20:	6942                	ld	s2,16(sp)
    80005f22:	bfcd                	j	80005f14 <sys_dup+0x3c>

0000000080005f24 <sys_read>:

uint64
sys_read(void)
{
    80005f24:	7179                	addi	sp,sp,-48
    80005f26:	f406                	sd	ra,40(sp)
    80005f28:	f022                	sd	s0,32(sp)
    80005f2a:	1800                	addi	s0,sp,48
  struct file *f;
  int n;
  uint64 p;

  argaddr(1, &p);
    80005f2c:	fd840593          	addi	a1,s0,-40
    80005f30:	4505                	li	a0,1
    80005f32:	97dfd0ef          	jal	800038ae <argaddr>
  argint(2, &n);
    80005f36:	fe440593          	addi	a1,s0,-28
    80005f3a:	4509                	li	a0,2
    80005f3c:	957fd0ef          	jal	80003892 <argint>
  if(argfd(0, 0, &f) < 0)
    80005f40:	fe840613          	addi	a2,s0,-24
    80005f44:	4581                	li	a1,0
    80005f46:	4501                	li	a0,0
    80005f48:	efbff0ef          	jal	80005e42 <argfd>
    80005f4c:	87aa                	mv	a5,a0
    return -1;
    80005f4e:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005f50:	0007ca63          	bltz	a5,80005f64 <sys_read+0x40>
  return fileread(f, p, n);
    80005f54:	fe442603          	lw	a2,-28(s0)
    80005f58:	fd843583          	ld	a1,-40(s0)
    80005f5c:	fe843503          	ld	a0,-24(s0)
    80005f60:	bd8ff0ef          	jal	80005338 <fileread>
}
    80005f64:	70a2                	ld	ra,40(sp)
    80005f66:	7402                	ld	s0,32(sp)
    80005f68:	6145                	addi	sp,sp,48
    80005f6a:	8082                	ret

0000000080005f6c <sys_write>:

uint64
sys_write(void)
{
    80005f6c:	7179                	addi	sp,sp,-48
    80005f6e:	f406                	sd	ra,40(sp)
    80005f70:	f022                	sd	s0,32(sp)
    80005f72:	1800                	addi	s0,sp,48
  struct file *f;
  int n;
  uint64 p;
  
  argaddr(1, &p);
    80005f74:	fd840593          	addi	a1,s0,-40
    80005f78:	4505                	li	a0,1
    80005f7a:	935fd0ef          	jal	800038ae <argaddr>
  argint(2, &n);
    80005f7e:	fe440593          	addi	a1,s0,-28
    80005f82:	4509                	li	a0,2
    80005f84:	90ffd0ef          	jal	80003892 <argint>
  if(argfd(0, 0, &f) < 0)
    80005f88:	fe840613          	addi	a2,s0,-24
    80005f8c:	4581                	li	a1,0
    80005f8e:	4501                	li	a0,0
    80005f90:	eb3ff0ef          	jal	80005e42 <argfd>
    80005f94:	87aa                	mv	a5,a0
    return -1;
    80005f96:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005f98:	0007ca63          	bltz	a5,80005fac <sys_write+0x40>

  return filewrite(f, p, n);
    80005f9c:	fe442603          	lw	a2,-28(s0)
    80005fa0:	fd843583          	ld	a1,-40(s0)
    80005fa4:	fe843503          	ld	a0,-24(s0)
    80005fa8:	c4eff0ef          	jal	800053f6 <filewrite>
}
    80005fac:	70a2                	ld	ra,40(sp)
    80005fae:	7402                	ld	s0,32(sp)
    80005fb0:	6145                	addi	sp,sp,48
    80005fb2:	8082                	ret

0000000080005fb4 <sys_close>:

uint64
sys_close(void)
{
    80005fb4:	1101                	addi	sp,sp,-32
    80005fb6:	ec06                	sd	ra,24(sp)
    80005fb8:	e822                	sd	s0,16(sp)
    80005fba:	1000                	addi	s0,sp,32
  int fd;
  struct file *f;

  if(argfd(0, &fd, &f) < 0)
    80005fbc:	fe040613          	addi	a2,s0,-32
    80005fc0:	fec40593          	addi	a1,s0,-20
    80005fc4:	4501                	li	a0,0
    80005fc6:	e7dff0ef          	jal	80005e42 <argfd>
    return -1;
    80005fca:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80005fcc:	02054063          	bltz	a0,80005fec <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80005fd0:	83dfc0ef          	jal	8000280c <myproc>
    80005fd4:	fec42783          	lw	a5,-20(s0)
    80005fd8:	07e9                	addi	a5,a5,26
    80005fda:	078e                	slli	a5,a5,0x3
    80005fdc:	953e                	add	a0,a0,a5
    80005fde:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005fe2:	fe043503          	ld	a0,-32(s0)
    80005fe6:	a32ff0ef          	jal	80005218 <fileclose>
  return 0;
    80005fea:	4781                	li	a5,0
}
    80005fec:	853e                	mv	a0,a5
    80005fee:	60e2                	ld	ra,24(sp)
    80005ff0:	6442                	ld	s0,16(sp)
    80005ff2:	6105                	addi	sp,sp,32
    80005ff4:	8082                	ret

0000000080005ff6 <sys_fstat>:

uint64
sys_fstat(void)
{
    80005ff6:	1101                	addi	sp,sp,-32
    80005ff8:	ec06                	sd	ra,24(sp)
    80005ffa:	e822                	sd	s0,16(sp)
    80005ffc:	1000                	addi	s0,sp,32
  struct file *f;
  uint64 st; // user pointer to struct stat

  argaddr(1, &st);
    80005ffe:	fe040593          	addi	a1,s0,-32
    80006002:	4505                	li	a0,1
    80006004:	8abfd0ef          	jal	800038ae <argaddr>
  if(argfd(0, 0, &f) < 0)
    80006008:	fe840613          	addi	a2,s0,-24
    8000600c:	4581                	li	a1,0
    8000600e:	4501                	li	a0,0
    80006010:	e33ff0ef          	jal	80005e42 <argfd>
    80006014:	87aa                	mv	a5,a0
    return -1;
    80006016:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80006018:	0007c863          	bltz	a5,80006028 <sys_fstat+0x32>
  return filestat(f, st);
    8000601c:	fe043583          	ld	a1,-32(s0)
    80006020:	fe843503          	ld	a0,-24(s0)
    80006024:	ab6ff0ef          	jal	800052da <filestat>
}
    80006028:	60e2                	ld	ra,24(sp)
    8000602a:	6442                	ld	s0,16(sp)
    8000602c:	6105                	addi	sp,sp,32
    8000602e:	8082                	ret

0000000080006030 <sys_link>:

// Create the path new as a link to the same inode as old.
uint64
sys_link(void)
{
    80006030:	7169                	addi	sp,sp,-304
    80006032:	f606                	sd	ra,296(sp)
    80006034:	f222                	sd	s0,288(sp)
    80006036:	1a00                	addi	s0,sp,304
  char name[DIRSIZ], new[MAXPATH], old[MAXPATH];
  struct inode *dp, *ip;

  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80006038:	08000613          	li	a2,128
    8000603c:	ed040593          	addi	a1,s0,-304
    80006040:	4501                	li	a0,0
    80006042:	889fd0ef          	jal	800038ca <argstr>
    return -1;
    80006046:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80006048:	0c054e63          	bltz	a0,80006124 <sys_link+0xf4>
    8000604c:	08000613          	li	a2,128
    80006050:	f5040593          	addi	a1,s0,-176
    80006054:	4505                	li	a0,1
    80006056:	875fd0ef          	jal	800038ca <argstr>
    return -1;
    8000605a:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000605c:	0c054463          	bltz	a0,80006124 <sys_link+0xf4>
    80006060:	ee26                	sd	s1,280(sp)

  begin_op();
    80006062:	dabfe0ef          	jal	80004e0c <begin_op>
  if((ip = namei(old)) == 0){
    80006066:	ed040513          	addi	a0,s0,-304
    8000606a:	bcffe0ef          	jal	80004c38 <namei>
    8000606e:	84aa                	mv	s1,a0
    80006070:	c53d                	beqz	a0,800060de <sys_link+0xae>
    end_op();
    return -1;
  }

  ilock(ip);
    80006072:	bb0fe0ef          	jal	80004422 <ilock>
  if(ip->type == T_DIR){
    80006076:	04449703          	lh	a4,68(s1)
    8000607a:	4785                	li	a5,1
    8000607c:	06f70663          	beq	a4,a5,800060e8 <sys_link+0xb8>
    80006080:	ea4a                	sd	s2,272(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->nlink++;
    80006082:	04a4d783          	lhu	a5,74(s1)
    80006086:	2785                	addiw	a5,a5,1
    80006088:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000608c:	8526                	mv	a0,s1
    8000608e:	ae0fe0ef          	jal	8000436e <iupdate>
  iunlock(ip);
    80006092:	8526                	mv	a0,s1
    80006094:	c3cfe0ef          	jal	800044d0 <iunlock>

  if((dp = nameiparent(new, name)) == 0)
    80006098:	fd040593          	addi	a1,s0,-48
    8000609c:	f5040513          	addi	a0,s0,-176
    800060a0:	bb3fe0ef          	jal	80004c52 <nameiparent>
    800060a4:	892a                	mv	s2,a0
    800060a6:	cd21                	beqz	a0,800060fe <sys_link+0xce>
    goto bad;
  ilock(dp);
    800060a8:	b7afe0ef          	jal	80004422 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800060ac:	00092703          	lw	a4,0(s2)
    800060b0:	409c                	lw	a5,0(s1)
    800060b2:	04f71363          	bne	a4,a5,800060f8 <sys_link+0xc8>
    800060b6:	40d0                	lw	a2,4(s1)
    800060b8:	fd040593          	addi	a1,s0,-48
    800060bc:	854a                	mv	a0,s2
    800060be:	ae1fe0ef          	jal	80004b9e <dirlink>
    800060c2:	02054b63          	bltz	a0,800060f8 <sys_link+0xc8>
    iunlockput(dp);
    goto bad;
  }
  iunlockput(dp);
    800060c6:	854a                	mv	a0,s2
    800060c8:	d64fe0ef          	jal	8000462c <iunlockput>
  iput(ip);
    800060cc:	8526                	mv	a0,s1
    800060ce:	cd6fe0ef          	jal	800045a4 <iput>

  end_op();
    800060d2:	da5fe0ef          	jal	80004e76 <end_op>

  return 0;
    800060d6:	4781                	li	a5,0
    800060d8:	64f2                	ld	s1,280(sp)
    800060da:	6952                	ld	s2,272(sp)
    800060dc:	a0a1                	j	80006124 <sys_link+0xf4>
    end_op();
    800060de:	d99fe0ef          	jal	80004e76 <end_op>
    return -1;
    800060e2:	57fd                	li	a5,-1
    800060e4:	64f2                	ld	s1,280(sp)
    800060e6:	a83d                	j	80006124 <sys_link+0xf4>
    iunlockput(ip);
    800060e8:	8526                	mv	a0,s1
    800060ea:	d42fe0ef          	jal	8000462c <iunlockput>
    end_op();
    800060ee:	d89fe0ef          	jal	80004e76 <end_op>
    return -1;
    800060f2:	57fd                	li	a5,-1
    800060f4:	64f2                	ld	s1,280(sp)
    800060f6:	a03d                	j	80006124 <sys_link+0xf4>
    iunlockput(dp);
    800060f8:	854a                	mv	a0,s2
    800060fa:	d32fe0ef          	jal	8000462c <iunlockput>

bad:
  ilock(ip);
    800060fe:	8526                	mv	a0,s1
    80006100:	b22fe0ef          	jal	80004422 <ilock>
  ip->nlink--;
    80006104:	04a4d783          	lhu	a5,74(s1)
    80006108:	37fd                	addiw	a5,a5,-1
    8000610a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000610e:	8526                	mv	a0,s1
    80006110:	a5efe0ef          	jal	8000436e <iupdate>
  iunlockput(ip);
    80006114:	8526                	mv	a0,s1
    80006116:	d16fe0ef          	jal	8000462c <iunlockput>
  end_op();
    8000611a:	d5dfe0ef          	jal	80004e76 <end_op>
  return -1;
    8000611e:	57fd                	li	a5,-1
    80006120:	64f2                	ld	s1,280(sp)
    80006122:	6952                	ld	s2,272(sp)
}
    80006124:	853e                	mv	a0,a5
    80006126:	70b2                	ld	ra,296(sp)
    80006128:	7412                	ld	s0,288(sp)
    8000612a:	6155                	addi	sp,sp,304
    8000612c:	8082                	ret

000000008000612e <sys_unlink>:
  return 1;
}

uint64
sys_unlink(void)
{
    8000612e:	7151                	addi	sp,sp,-240
    80006130:	f586                	sd	ra,232(sp)
    80006132:	f1a2                	sd	s0,224(sp)
    80006134:	1980                	addi	s0,sp,240
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], path[MAXPATH];
  uint off;

  if(argstr(0, path, MAXPATH) < 0)
    80006136:	08000613          	li	a2,128
    8000613a:	f3040593          	addi	a1,s0,-208
    8000613e:	4501                	li	a0,0
    80006140:	f8afd0ef          	jal	800038ca <argstr>
    80006144:	16054063          	bltz	a0,800062a4 <sys_unlink+0x176>
    80006148:	eda6                	sd	s1,216(sp)
    return -1;

  begin_op();
    8000614a:	cc3fe0ef          	jal	80004e0c <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    8000614e:	fb040593          	addi	a1,s0,-80
    80006152:	f3040513          	addi	a0,s0,-208
    80006156:	afdfe0ef          	jal	80004c52 <nameiparent>
    8000615a:	84aa                	mv	s1,a0
    8000615c:	c945                	beqz	a0,8000620c <sys_unlink+0xde>
    end_op();
    return -1;
  }

  ilock(dp);
    8000615e:	ac4fe0ef          	jal	80004422 <ilock>

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80006162:	00003597          	auipc	a1,0x3
    80006166:	90e58593          	addi	a1,a1,-1778 # 80008a70 <etext+0xa70>
    8000616a:	fb040513          	addi	a0,s0,-80
    8000616e:	84ffe0ef          	jal	800049bc <namecmp>
    80006172:	10050e63          	beqz	a0,8000628e <sys_unlink+0x160>
    80006176:	00003597          	auipc	a1,0x3
    8000617a:	90258593          	addi	a1,a1,-1790 # 80008a78 <etext+0xa78>
    8000617e:	fb040513          	addi	a0,s0,-80
    80006182:	83bfe0ef          	jal	800049bc <namecmp>
    80006186:	10050463          	beqz	a0,8000628e <sys_unlink+0x160>
    8000618a:	e9ca                	sd	s2,208(sp)
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
    8000618c:	f2c40613          	addi	a2,s0,-212
    80006190:	fb040593          	addi	a1,s0,-80
    80006194:	8526                	mv	a0,s1
    80006196:	83dfe0ef          	jal	800049d2 <dirlookup>
    8000619a:	892a                	mv	s2,a0
    8000619c:	0e050863          	beqz	a0,8000628c <sys_unlink+0x15e>
    goto bad;
  ilock(ip);
    800061a0:	a82fe0ef          	jal	80004422 <ilock>

  if(ip->nlink < 1)
    800061a4:	04a91783          	lh	a5,74(s2)
    800061a8:	06f05763          	blez	a5,80006216 <sys_unlink+0xe8>
    panic("unlink: nlink < 1");
  if(ip->type == T_DIR && !isdirempty(ip)){
    800061ac:	04491703          	lh	a4,68(s2)
    800061b0:	4785                	li	a5,1
    800061b2:	06f70963          	beq	a4,a5,80006224 <sys_unlink+0xf6>
    iunlockput(ip);
    goto bad;
  }

  memset(&de, 0, sizeof(de));
    800061b6:	4641                	li	a2,16
    800061b8:	4581                	li	a1,0
    800061ba:	fc040513          	addi	a0,s0,-64
    800061be:	ae5fa0ef          	jal	80000ca2 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800061c2:	4741                	li	a4,16
    800061c4:	f2c42683          	lw	a3,-212(s0)
    800061c8:	fc040613          	addi	a2,s0,-64
    800061cc:	4581                	li	a1,0
    800061ce:	8526                	mv	a0,s1
    800061d0:	edefe0ef          	jal	800048ae <writei>
    800061d4:	47c1                	li	a5,16
    800061d6:	08f51b63          	bne	a0,a5,8000626c <sys_unlink+0x13e>
    panic("unlink: writei");
  if(ip->type == T_DIR){
    800061da:	04491703          	lh	a4,68(s2)
    800061de:	4785                	li	a5,1
    800061e0:	08f70d63          	beq	a4,a5,8000627a <sys_unlink+0x14c>
    dp->nlink--;
    iupdate(dp);
  }
  iunlockput(dp);
    800061e4:	8526                	mv	a0,s1
    800061e6:	c46fe0ef          	jal	8000462c <iunlockput>

  ip->nlink--;
    800061ea:	04a95783          	lhu	a5,74(s2)
    800061ee:	37fd                	addiw	a5,a5,-1
    800061f0:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800061f4:	854a                	mv	a0,s2
    800061f6:	978fe0ef          	jal	8000436e <iupdate>
  iunlockput(ip);
    800061fa:	854a                	mv	a0,s2
    800061fc:	c30fe0ef          	jal	8000462c <iunlockput>

  end_op();
    80006200:	c77fe0ef          	jal	80004e76 <end_op>

  return 0;
    80006204:	4501                	li	a0,0
    80006206:	64ee                	ld	s1,216(sp)
    80006208:	694e                	ld	s2,208(sp)
    8000620a:	a849                	j	8000629c <sys_unlink+0x16e>
    end_op();
    8000620c:	c6bfe0ef          	jal	80004e76 <end_op>
    return -1;
    80006210:	557d                	li	a0,-1
    80006212:	64ee                	ld	s1,216(sp)
    80006214:	a061                	j	8000629c <sys_unlink+0x16e>
    80006216:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80006218:	00003517          	auipc	a0,0x3
    8000621c:	86850513          	addi	a0,a0,-1944 # 80008a80 <etext+0xa80>
    80006220:	dc0fa0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80006224:	04c92703          	lw	a4,76(s2)
    80006228:	02000793          	li	a5,32
    8000622c:	f8e7f5e3          	bgeu	a5,a4,800061b6 <sys_unlink+0x88>
    80006230:	e5ce                	sd	s3,200(sp)
    80006232:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80006236:	4741                	li	a4,16
    80006238:	86ce                	mv	a3,s3
    8000623a:	f1840613          	addi	a2,s0,-232
    8000623e:	4581                	li	a1,0
    80006240:	854a                	mv	a0,s2
    80006242:	d70fe0ef          	jal	800047b2 <readi>
    80006246:	47c1                	li	a5,16
    80006248:	00f51c63          	bne	a0,a5,80006260 <sys_unlink+0x132>
    if(de.inum != 0)
    8000624c:	f1845783          	lhu	a5,-232(s0)
    80006250:	efa1                	bnez	a5,800062a8 <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80006252:	29c1                	addiw	s3,s3,16
    80006254:	04c92783          	lw	a5,76(s2)
    80006258:	fcf9efe3          	bltu	s3,a5,80006236 <sys_unlink+0x108>
    8000625c:	69ae                	ld	s3,200(sp)
    8000625e:	bfa1                	j	800061b6 <sys_unlink+0x88>
      panic("isdirempty: readi");
    80006260:	00003517          	auipc	a0,0x3
    80006264:	83850513          	addi	a0,a0,-1992 # 80008a98 <etext+0xa98>
    80006268:	d78fa0ef          	jal	800007e0 <panic>
    8000626c:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    8000626e:	00003517          	auipc	a0,0x3
    80006272:	84250513          	addi	a0,a0,-1982 # 80008ab0 <etext+0xab0>
    80006276:	d6afa0ef          	jal	800007e0 <panic>
    dp->nlink--;
    8000627a:	04a4d783          	lhu	a5,74(s1)
    8000627e:	37fd                	addiw	a5,a5,-1
    80006280:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80006284:	8526                	mv	a0,s1
    80006286:	8e8fe0ef          	jal	8000436e <iupdate>
    8000628a:	bfa9                	j	800061e4 <sys_unlink+0xb6>
    8000628c:	694e                	ld	s2,208(sp)

bad:
  iunlockput(dp);
    8000628e:	8526                	mv	a0,s1
    80006290:	b9cfe0ef          	jal	8000462c <iunlockput>
  end_op();
    80006294:	be3fe0ef          	jal	80004e76 <end_op>
  return -1;
    80006298:	557d                	li	a0,-1
    8000629a:	64ee                	ld	s1,216(sp)
}
    8000629c:	70ae                	ld	ra,232(sp)
    8000629e:	740e                	ld	s0,224(sp)
    800062a0:	616d                	addi	sp,sp,240
    800062a2:	8082                	ret
    return -1;
    800062a4:	557d                	li	a0,-1
    800062a6:	bfdd                	j	8000629c <sys_unlink+0x16e>
    iunlockput(ip);
    800062a8:	854a                	mv	a0,s2
    800062aa:	b82fe0ef          	jal	8000462c <iunlockput>
    goto bad;
    800062ae:	694e                	ld	s2,208(sp)
    800062b0:	69ae                	ld	s3,200(sp)
    800062b2:	bff1                	j	8000628e <sys_unlink+0x160>

00000000800062b4 <create>:

struct inode*
create(char *path, short type, short major, short minor)
{
    800062b4:	715d                	addi	sp,sp,-80
    800062b6:	e486                	sd	ra,72(sp)
    800062b8:	e0a2                	sd	s0,64(sp)
    800062ba:	fc26                	sd	s1,56(sp)
    800062bc:	f84a                	sd	s2,48(sp)
    800062be:	f44e                	sd	s3,40(sp)
    800062c0:	ec56                	sd	s5,24(sp)
    800062c2:	e85a                	sd	s6,16(sp)
    800062c4:	0880                	addi	s0,sp,80
    800062c6:	8b2e                	mv	s6,a1
    800062c8:	89b2                	mv	s3,a2
    800062ca:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    800062cc:	fb040593          	addi	a1,s0,-80
    800062d0:	983fe0ef          	jal	80004c52 <nameiparent>
    800062d4:	84aa                	mv	s1,a0
    800062d6:	10050a63          	beqz	a0,800063ea <create+0x136>
    return 0;

  ilock(dp);
    800062da:	948fe0ef          	jal	80004422 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    800062de:	4601                	li	a2,0
    800062e0:	fb040593          	addi	a1,s0,-80
    800062e4:	8526                	mv	a0,s1
    800062e6:	eecfe0ef          	jal	800049d2 <dirlookup>
    800062ea:	8aaa                	mv	s5,a0
    800062ec:	c129                	beqz	a0,8000632e <create+0x7a>
    iunlockput(dp);
    800062ee:	8526                	mv	a0,s1
    800062f0:	b3cfe0ef          	jal	8000462c <iunlockput>
    ilock(ip);
    800062f4:	8556                	mv	a0,s5
    800062f6:	92cfe0ef          	jal	80004422 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800062fa:	4789                	li	a5,2
    800062fc:	02fb1463          	bne	s6,a5,80006324 <create+0x70>
    80006300:	044ad783          	lhu	a5,68(s5)
    80006304:	37f9                	addiw	a5,a5,-2
    80006306:	17c2                	slli	a5,a5,0x30
    80006308:	93c1                	srli	a5,a5,0x30
    8000630a:	4705                	li	a4,1
    8000630c:	00f76c63          	bltu	a4,a5,80006324 <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80006310:	8556                	mv	a0,s5
    80006312:	60a6                	ld	ra,72(sp)
    80006314:	6406                	ld	s0,64(sp)
    80006316:	74e2                	ld	s1,56(sp)
    80006318:	7942                	ld	s2,48(sp)
    8000631a:	79a2                	ld	s3,40(sp)
    8000631c:	6ae2                	ld	s5,24(sp)
    8000631e:	6b42                	ld	s6,16(sp)
    80006320:	6161                	addi	sp,sp,80
    80006322:	8082                	ret
    iunlockput(ip);
    80006324:	8556                	mv	a0,s5
    80006326:	b06fe0ef          	jal	8000462c <iunlockput>
    return 0;
    8000632a:	4a81                	li	s5,0
    8000632c:	b7d5                	j	80006310 <create+0x5c>
    8000632e:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80006330:	85da                	mv	a1,s6
    80006332:	4088                	lw	a0,0(s1)
    80006334:	f7ffd0ef          	jal	800042b2 <ialloc>
    80006338:	8a2a                	mv	s4,a0
    8000633a:	cd15                	beqz	a0,80006376 <create+0xc2>
  ilock(ip);
    8000633c:	8e6fe0ef          	jal	80004422 <ilock>
  ip->major = major;
    80006340:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80006344:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80006348:	4905                	li	s2,1
    8000634a:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    8000634e:	8552                	mv	a0,s4
    80006350:	81efe0ef          	jal	8000436e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80006354:	032b0763          	beq	s6,s2,80006382 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80006358:	004a2603          	lw	a2,4(s4)
    8000635c:	fb040593          	addi	a1,s0,-80
    80006360:	8526                	mv	a0,s1
    80006362:	83dfe0ef          	jal	80004b9e <dirlink>
    80006366:	06054563          	bltz	a0,800063d0 <create+0x11c>
  iunlockput(dp);
    8000636a:	8526                	mv	a0,s1
    8000636c:	ac0fe0ef          	jal	8000462c <iunlockput>
  return ip;
    80006370:	8ad2                	mv	s5,s4
    80006372:	7a02                	ld	s4,32(sp)
    80006374:	bf71                	j	80006310 <create+0x5c>
    iunlockput(dp);
    80006376:	8526                	mv	a0,s1
    80006378:	ab4fe0ef          	jal	8000462c <iunlockput>
    return 0;
    8000637c:	8ad2                	mv	s5,s4
    8000637e:	7a02                	ld	s4,32(sp)
    80006380:	bf41                	j	80006310 <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80006382:	004a2603          	lw	a2,4(s4)
    80006386:	00002597          	auipc	a1,0x2
    8000638a:	6ea58593          	addi	a1,a1,1770 # 80008a70 <etext+0xa70>
    8000638e:	8552                	mv	a0,s4
    80006390:	80ffe0ef          	jal	80004b9e <dirlink>
    80006394:	02054e63          	bltz	a0,800063d0 <create+0x11c>
    80006398:	40d0                	lw	a2,4(s1)
    8000639a:	00002597          	auipc	a1,0x2
    8000639e:	6de58593          	addi	a1,a1,1758 # 80008a78 <etext+0xa78>
    800063a2:	8552                	mv	a0,s4
    800063a4:	ffafe0ef          	jal	80004b9e <dirlink>
    800063a8:	02054463          	bltz	a0,800063d0 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    800063ac:	004a2603          	lw	a2,4(s4)
    800063b0:	fb040593          	addi	a1,s0,-80
    800063b4:	8526                	mv	a0,s1
    800063b6:	fe8fe0ef          	jal	80004b9e <dirlink>
    800063ba:	00054b63          	bltz	a0,800063d0 <create+0x11c>
    dp->nlink++;  // for ".."
    800063be:	04a4d783          	lhu	a5,74(s1)
    800063c2:	2785                	addiw	a5,a5,1
    800063c4:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800063c8:	8526                	mv	a0,s1
    800063ca:	fa5fd0ef          	jal	8000436e <iupdate>
    800063ce:	bf71                	j	8000636a <create+0xb6>
  ip->nlink = 0;
    800063d0:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    800063d4:	8552                	mv	a0,s4
    800063d6:	f99fd0ef          	jal	8000436e <iupdate>
  iunlockput(ip);
    800063da:	8552                	mv	a0,s4
    800063dc:	a50fe0ef          	jal	8000462c <iunlockput>
  iunlockput(dp);
    800063e0:	8526                	mv	a0,s1
    800063e2:	a4afe0ef          	jal	8000462c <iunlockput>
  return 0;
    800063e6:	7a02                	ld	s4,32(sp)
    800063e8:	b725                	j	80006310 <create+0x5c>
    return 0;
    800063ea:	8aaa                	mv	s5,a0
    800063ec:	b715                	j	80006310 <create+0x5c>

00000000800063ee <sys_open>:

uint64
sys_open(void)
{
    800063ee:	7131                	addi	sp,sp,-192
    800063f0:	fd06                	sd	ra,184(sp)
    800063f2:	f922                	sd	s0,176(sp)
    800063f4:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800063f6:	f4c40593          	addi	a1,s0,-180
    800063fa:	4505                	li	a0,1
    800063fc:	c96fd0ef          	jal	80003892 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80006400:	08000613          	li	a2,128
    80006404:	f5040593          	addi	a1,s0,-176
    80006408:	4501                	li	a0,0
    8000640a:	cc0fd0ef          	jal	800038ca <argstr>
    8000640e:	87aa                	mv	a5,a0
    return -1;
    80006410:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80006412:	0a07c263          	bltz	a5,800064b6 <sys_open+0xc8>
    80006416:	f526                	sd	s1,168(sp)

  begin_op();
    80006418:	9f5fe0ef          	jal	80004e0c <begin_op>

  if(omode & O_CREATE){
    8000641c:	f4c42783          	lw	a5,-180(s0)
    80006420:	2007f793          	andi	a5,a5,512
    80006424:	c3d5                	beqz	a5,800064c8 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80006426:	4681                	li	a3,0
    80006428:	4601                	li	a2,0
    8000642a:	4589                	li	a1,2
    8000642c:	f5040513          	addi	a0,s0,-176
    80006430:	e85ff0ef          	jal	800062b4 <create>
    80006434:	84aa                	mv	s1,a0
    if(ip == 0){
    80006436:	c541                	beqz	a0,800064be <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80006438:	04449703          	lh	a4,68(s1)
    8000643c:	478d                	li	a5,3
    8000643e:	00f71763          	bne	a4,a5,8000644c <sys_open+0x5e>
    80006442:	0464d703          	lhu	a4,70(s1)
    80006446:	47a5                	li	a5,9
    80006448:	0ae7ed63          	bltu	a5,a4,80006502 <sys_open+0x114>
    8000644c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000644e:	d27fe0ef          	jal	80005174 <filealloc>
    80006452:	892a                	mv	s2,a0
    80006454:	c179                	beqz	a0,8000651a <sys_open+0x12c>
    80006456:	ed4e                	sd	s3,152(sp)
    80006458:	a43ff0ef          	jal	80005e9a <fdalloc>
    8000645c:	89aa                	mv	s3,a0
    8000645e:	0a054a63          	bltz	a0,80006512 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80006462:	04449703          	lh	a4,68(s1)
    80006466:	478d                	li	a5,3
    80006468:	0cf70263          	beq	a4,a5,8000652c <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000646c:	4789                	li	a5,2
    8000646e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80006472:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80006476:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000647a:	f4c42783          	lw	a5,-180(s0)
    8000647e:	0017c713          	xori	a4,a5,1
    80006482:	8b05                	andi	a4,a4,1
    80006484:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80006488:	0037f713          	andi	a4,a5,3
    8000648c:	00e03733          	snez	a4,a4
    80006490:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80006494:	4007f793          	andi	a5,a5,1024
    80006498:	c791                	beqz	a5,800064a4 <sys_open+0xb6>
    8000649a:	04449703          	lh	a4,68(s1)
    8000649e:	4789                	li	a5,2
    800064a0:	08f70d63          	beq	a4,a5,8000653a <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800064a4:	8526                	mv	a0,s1
    800064a6:	82afe0ef          	jal	800044d0 <iunlock>
  end_op();
    800064aa:	9cdfe0ef          	jal	80004e76 <end_op>

  return fd;
    800064ae:	854e                	mv	a0,s3
    800064b0:	74aa                	ld	s1,168(sp)
    800064b2:	790a                	ld	s2,160(sp)
    800064b4:	69ea                	ld	s3,152(sp)
}
    800064b6:	70ea                	ld	ra,184(sp)
    800064b8:	744a                	ld	s0,176(sp)
    800064ba:	6129                	addi	sp,sp,192
    800064bc:	8082                	ret
      end_op();
    800064be:	9b9fe0ef          	jal	80004e76 <end_op>
      return -1;
    800064c2:	557d                	li	a0,-1
    800064c4:	74aa                	ld	s1,168(sp)
    800064c6:	bfc5                	j	800064b6 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800064c8:	f5040513          	addi	a0,s0,-176
    800064cc:	f6cfe0ef          	jal	80004c38 <namei>
    800064d0:	84aa                	mv	s1,a0
    800064d2:	c11d                	beqz	a0,800064f8 <sys_open+0x10a>
    ilock(ip);
    800064d4:	f4ffd0ef          	jal	80004422 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800064d8:	04449703          	lh	a4,68(s1)
    800064dc:	4785                	li	a5,1
    800064de:	f4f71de3          	bne	a4,a5,80006438 <sys_open+0x4a>
    800064e2:	f4c42783          	lw	a5,-180(s0)
    800064e6:	d3bd                	beqz	a5,8000644c <sys_open+0x5e>
      iunlockput(ip);
    800064e8:	8526                	mv	a0,s1
    800064ea:	942fe0ef          	jal	8000462c <iunlockput>
      end_op();
    800064ee:	989fe0ef          	jal	80004e76 <end_op>
      return -1;
    800064f2:	557d                	li	a0,-1
    800064f4:	74aa                	ld	s1,168(sp)
    800064f6:	b7c1                	j	800064b6 <sys_open+0xc8>
      end_op();
    800064f8:	97ffe0ef          	jal	80004e76 <end_op>
      return -1;
    800064fc:	557d                	li	a0,-1
    800064fe:	74aa                	ld	s1,168(sp)
    80006500:	bf5d                	j	800064b6 <sys_open+0xc8>
    iunlockput(ip);
    80006502:	8526                	mv	a0,s1
    80006504:	928fe0ef          	jal	8000462c <iunlockput>
    end_op();
    80006508:	96ffe0ef          	jal	80004e76 <end_op>
    return -1;
    8000650c:	557d                	li	a0,-1
    8000650e:	74aa                	ld	s1,168(sp)
    80006510:	b75d                	j	800064b6 <sys_open+0xc8>
      fileclose(f);
    80006512:	854a                	mv	a0,s2
    80006514:	d05fe0ef          	jal	80005218 <fileclose>
    80006518:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000651a:	8526                	mv	a0,s1
    8000651c:	910fe0ef          	jal	8000462c <iunlockput>
    end_op();
    80006520:	957fe0ef          	jal	80004e76 <end_op>
    return -1;
    80006524:	557d                	li	a0,-1
    80006526:	74aa                	ld	s1,168(sp)
    80006528:	790a                	ld	s2,160(sp)
    8000652a:	b771                	j	800064b6 <sys_open+0xc8>
    f->type = FD_DEVICE;
    8000652c:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80006530:	04649783          	lh	a5,70(s1)
    80006534:	02f91223          	sh	a5,36(s2)
    80006538:	bf3d                	j	80006476 <sys_open+0x88>
    itrunc(ip);
    8000653a:	8526                	mv	a0,s1
    8000653c:	fd5fd0ef          	jal	80004510 <itrunc>
    80006540:	b795                	j	800064a4 <sys_open+0xb6>

0000000080006542 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80006542:	7175                	addi	sp,sp,-144
    80006544:	e506                	sd	ra,136(sp)
    80006546:	e122                	sd	s0,128(sp)
    80006548:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000654a:	8c3fe0ef          	jal	80004e0c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000654e:	08000613          	li	a2,128
    80006552:	f7040593          	addi	a1,s0,-144
    80006556:	4501                	li	a0,0
    80006558:	b72fd0ef          	jal	800038ca <argstr>
    8000655c:	02054363          	bltz	a0,80006582 <sys_mkdir+0x40>
    80006560:	4681                	li	a3,0
    80006562:	4601                	li	a2,0
    80006564:	4585                	li	a1,1
    80006566:	f7040513          	addi	a0,s0,-144
    8000656a:	d4bff0ef          	jal	800062b4 <create>
    8000656e:	c911                	beqz	a0,80006582 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80006570:	8bcfe0ef          	jal	8000462c <iunlockput>
  end_op();
    80006574:	903fe0ef          	jal	80004e76 <end_op>
  return 0;
    80006578:	4501                	li	a0,0
}
    8000657a:	60aa                	ld	ra,136(sp)
    8000657c:	640a                	ld	s0,128(sp)
    8000657e:	6149                	addi	sp,sp,144
    80006580:	8082                	ret
    end_op();
    80006582:	8f5fe0ef          	jal	80004e76 <end_op>
    return -1;
    80006586:	557d                	li	a0,-1
    80006588:	bfcd                	j	8000657a <sys_mkdir+0x38>

000000008000658a <sys_mknod>:

uint64
sys_mknod(void)
{
    8000658a:	7135                	addi	sp,sp,-160
    8000658c:	ed06                	sd	ra,152(sp)
    8000658e:	e922                	sd	s0,144(sp)
    80006590:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80006592:	87bfe0ef          	jal	80004e0c <begin_op>
  argint(1, &major);
    80006596:	f6c40593          	addi	a1,s0,-148
    8000659a:	4505                	li	a0,1
    8000659c:	af6fd0ef          	jal	80003892 <argint>
  argint(2, &minor);
    800065a0:	f6840593          	addi	a1,s0,-152
    800065a4:	4509                	li	a0,2
    800065a6:	aecfd0ef          	jal	80003892 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800065aa:	08000613          	li	a2,128
    800065ae:	f7040593          	addi	a1,s0,-144
    800065b2:	4501                	li	a0,0
    800065b4:	b16fd0ef          	jal	800038ca <argstr>
    800065b8:	02054563          	bltz	a0,800065e2 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800065bc:	f6841683          	lh	a3,-152(s0)
    800065c0:	f6c41603          	lh	a2,-148(s0)
    800065c4:	458d                	li	a1,3
    800065c6:	f7040513          	addi	a0,s0,-144
    800065ca:	cebff0ef          	jal	800062b4 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800065ce:	c911                	beqz	a0,800065e2 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800065d0:	85cfe0ef          	jal	8000462c <iunlockput>
  end_op();
    800065d4:	8a3fe0ef          	jal	80004e76 <end_op>
  return 0;
    800065d8:	4501                	li	a0,0
}
    800065da:	60ea                	ld	ra,152(sp)
    800065dc:	644a                	ld	s0,144(sp)
    800065de:	610d                	addi	sp,sp,160
    800065e0:	8082                	ret
    end_op();
    800065e2:	895fe0ef          	jal	80004e76 <end_op>
    return -1;
    800065e6:	557d                	li	a0,-1
    800065e8:	bfcd                	j	800065da <sys_mknod+0x50>

00000000800065ea <sys_chdir>:

uint64
sys_chdir(void)
{
    800065ea:	7135                	addi	sp,sp,-160
    800065ec:	ed06                	sd	ra,152(sp)
    800065ee:	e922                	sd	s0,144(sp)
    800065f0:	e14a                	sd	s2,128(sp)
    800065f2:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800065f4:	a18fc0ef          	jal	8000280c <myproc>
    800065f8:	892a                	mv	s2,a0
  
  begin_op();
    800065fa:	813fe0ef          	jal	80004e0c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800065fe:	08000613          	li	a2,128
    80006602:	f6040593          	addi	a1,s0,-160
    80006606:	4501                	li	a0,0
    80006608:	ac2fd0ef          	jal	800038ca <argstr>
    8000660c:	04054363          	bltz	a0,80006652 <sys_chdir+0x68>
    80006610:	e526                	sd	s1,136(sp)
    80006612:	f6040513          	addi	a0,s0,-160
    80006616:	e22fe0ef          	jal	80004c38 <namei>
    8000661a:	84aa                	mv	s1,a0
    8000661c:	c915                	beqz	a0,80006650 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000661e:	e05fd0ef          	jal	80004422 <ilock>
  if(ip->type != T_DIR){
    80006622:	04449703          	lh	a4,68(s1)
    80006626:	4785                	li	a5,1
    80006628:	02f71963          	bne	a4,a5,8000665a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000662c:	8526                	mv	a0,s1
    8000662e:	ea3fd0ef          	jal	800044d0 <iunlock>
  iput(p->cwd);
    80006632:	15093503          	ld	a0,336(s2)
    80006636:	f6ffd0ef          	jal	800045a4 <iput>
  end_op();
    8000663a:	83dfe0ef          	jal	80004e76 <end_op>
  p->cwd = ip;
    8000663e:	14993823          	sd	s1,336(s2)
  return 0;
    80006642:	4501                	li	a0,0
    80006644:	64aa                	ld	s1,136(sp)
}
    80006646:	60ea                	ld	ra,152(sp)
    80006648:	644a                	ld	s0,144(sp)
    8000664a:	690a                	ld	s2,128(sp)
    8000664c:	610d                	addi	sp,sp,160
    8000664e:	8082                	ret
    80006650:	64aa                	ld	s1,136(sp)
    end_op();
    80006652:	825fe0ef          	jal	80004e76 <end_op>
    return -1;
    80006656:	557d                	li	a0,-1
    80006658:	b7fd                	j	80006646 <sys_chdir+0x5c>
    iunlockput(ip);
    8000665a:	8526                	mv	a0,s1
    8000665c:	fd1fd0ef          	jal	8000462c <iunlockput>
    end_op();
    80006660:	817fe0ef          	jal	80004e76 <end_op>
    return -1;
    80006664:	557d                	li	a0,-1
    80006666:	64aa                	ld	s1,136(sp)
    80006668:	bff9                	j	80006646 <sys_chdir+0x5c>

000000008000666a <sys_exec>:

uint64
sys_exec(void)
{
    8000666a:	7121                	addi	sp,sp,-448
    8000666c:	ff06                	sd	ra,440(sp)
    8000666e:	fb22                	sd	s0,432(sp)
    80006670:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80006672:	e4840593          	addi	a1,s0,-440
    80006676:	4505                	li	a0,1
    80006678:	a36fd0ef          	jal	800038ae <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    8000667c:	08000613          	li	a2,128
    80006680:	f5040593          	addi	a1,s0,-176
    80006684:	4501                	li	a0,0
    80006686:	a44fd0ef          	jal	800038ca <argstr>
    8000668a:	87aa                	mv	a5,a0
    return -1;
    8000668c:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000668e:	0c07c463          	bltz	a5,80006756 <sys_exec+0xec>
    80006692:	f726                	sd	s1,424(sp)
    80006694:	f34a                	sd	s2,416(sp)
    80006696:	ef4e                	sd	s3,408(sp)
    80006698:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    8000669a:	10000613          	li	a2,256
    8000669e:	4581                	li	a1,0
    800066a0:	e5040513          	addi	a0,s0,-432
    800066a4:	dfefa0ef          	jal	80000ca2 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800066a8:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800066ac:	89a6                	mv	s3,s1
    800066ae:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800066b0:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800066b4:	00391513          	slli	a0,s2,0x3
    800066b8:	e4040593          	addi	a1,s0,-448
    800066bc:	e4843783          	ld	a5,-440(s0)
    800066c0:	953e                	add	a0,a0,a5
    800066c2:	946fd0ef          	jal	80003808 <fetchaddr>
    800066c6:	02054663          	bltz	a0,800066f2 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    800066ca:	e4043783          	ld	a5,-448(s0)
    800066ce:	c3a9                	beqz	a5,80006710 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    800066d0:	c2efa0ef          	jal	80000afe <kalloc>
    800066d4:	85aa                	mv	a1,a0
    800066d6:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800066da:	cd01                	beqz	a0,800066f2 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800066dc:	6605                	lui	a2,0x1
    800066de:	e4043503          	ld	a0,-448(s0)
    800066e2:	970fd0ef          	jal	80003852 <fetchstr>
    800066e6:	00054663          	bltz	a0,800066f2 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    800066ea:	0905                	addi	s2,s2,1
    800066ec:	09a1                	addi	s3,s3,8
    800066ee:	fd4913e3          	bne	s2,s4,800066b4 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800066f2:	f5040913          	addi	s2,s0,-176
    800066f6:	6088                	ld	a0,0(s1)
    800066f8:	c931                	beqz	a0,8000674c <sys_exec+0xe2>
    kfree(argv[i]);
    800066fa:	b22fa0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800066fe:	04a1                	addi	s1,s1,8
    80006700:	ff249be3          	bne	s1,s2,800066f6 <sys_exec+0x8c>
  return -1;
    80006704:	557d                	li	a0,-1
    80006706:	74ba                	ld	s1,424(sp)
    80006708:	791a                	ld	s2,416(sp)
    8000670a:	69fa                	ld	s3,408(sp)
    8000670c:	6a5a                	ld	s4,400(sp)
    8000670e:	a0a1                	j	80006756 <sys_exec+0xec>
      argv[i] = 0;
    80006710:	0009079b          	sext.w	a5,s2
    80006714:	078e                	slli	a5,a5,0x3
    80006716:	fd078793          	addi	a5,a5,-48
    8000671a:	97a2                	add	a5,a5,s0
    8000671c:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80006720:	e5040593          	addi	a1,s0,-432
    80006724:	f5040513          	addi	a0,s0,-176
    80006728:	8f8ff0ef          	jal	80005820 <kexec>
    8000672c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000672e:	f5040993          	addi	s3,s0,-176
    80006732:	6088                	ld	a0,0(s1)
    80006734:	c511                	beqz	a0,80006740 <sys_exec+0xd6>
    kfree(argv[i]);
    80006736:	ae6fa0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000673a:	04a1                	addi	s1,s1,8
    8000673c:	ff349be3          	bne	s1,s3,80006732 <sys_exec+0xc8>
  return ret;
    80006740:	854a                	mv	a0,s2
    80006742:	74ba                	ld	s1,424(sp)
    80006744:	791a                	ld	s2,416(sp)
    80006746:	69fa                	ld	s3,408(sp)
    80006748:	6a5a                	ld	s4,400(sp)
    8000674a:	a031                	j	80006756 <sys_exec+0xec>
  return -1;
    8000674c:	557d                	li	a0,-1
    8000674e:	74ba                	ld	s1,424(sp)
    80006750:	791a                	ld	s2,416(sp)
    80006752:	69fa                	ld	s3,408(sp)
    80006754:	6a5a                	ld	s4,400(sp)
}
    80006756:	70fa                	ld	ra,440(sp)
    80006758:	745a                	ld	s0,432(sp)
    8000675a:	6139                	addi	sp,sp,448
    8000675c:	8082                	ret

000000008000675e <sys_pipe>:

uint64
sys_pipe(void)
{
    8000675e:	7139                	addi	sp,sp,-64
    80006760:	fc06                	sd	ra,56(sp)
    80006762:	f822                	sd	s0,48(sp)
    80006764:	f426                	sd	s1,40(sp)
    80006766:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80006768:	8a4fc0ef          	jal	8000280c <myproc>
    8000676c:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000676e:	fd840593          	addi	a1,s0,-40
    80006772:	4501                	li	a0,0
    80006774:	93afd0ef          	jal	800038ae <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80006778:	fc840593          	addi	a1,s0,-56
    8000677c:	fd040513          	addi	a0,s0,-48
    80006780:	da3fe0ef          	jal	80005522 <pipealloc>
    return -1;
    80006784:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80006786:	0a054463          	bltz	a0,8000682e <sys_pipe+0xd0>
  fd0 = -1;
    8000678a:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000678e:	fd043503          	ld	a0,-48(s0)
    80006792:	f08ff0ef          	jal	80005e9a <fdalloc>
    80006796:	fca42223          	sw	a0,-60(s0)
    8000679a:	08054163          	bltz	a0,8000681c <sys_pipe+0xbe>
    8000679e:	fc843503          	ld	a0,-56(s0)
    800067a2:	ef8ff0ef          	jal	80005e9a <fdalloc>
    800067a6:	fca42023          	sw	a0,-64(s0)
    800067aa:	06054063          	bltz	a0,8000680a <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800067ae:	4691                	li	a3,4
    800067b0:	fc440613          	addi	a2,s0,-60
    800067b4:	fd843583          	ld	a1,-40(s0)
    800067b8:	68a8                	ld	a0,80(s1)
    800067ba:	ab1fb0ef          	jal	8000226a <copyout>
    800067be:	00054e63          	bltz	a0,800067da <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800067c2:	4691                	li	a3,4
    800067c4:	fc040613          	addi	a2,s0,-64
    800067c8:	fd843583          	ld	a1,-40(s0)
    800067cc:	0591                	addi	a1,a1,4
    800067ce:	68a8                	ld	a0,80(s1)
    800067d0:	a9bfb0ef          	jal	8000226a <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800067d4:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800067d6:	04055c63          	bgez	a0,8000682e <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    800067da:	fc442783          	lw	a5,-60(s0)
    800067de:	07e9                	addi	a5,a5,26
    800067e0:	078e                	slli	a5,a5,0x3
    800067e2:	97a6                	add	a5,a5,s1
    800067e4:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800067e8:	fc042783          	lw	a5,-64(s0)
    800067ec:	07e9                	addi	a5,a5,26
    800067ee:	078e                	slli	a5,a5,0x3
    800067f0:	94be                	add	s1,s1,a5
    800067f2:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800067f6:	fd043503          	ld	a0,-48(s0)
    800067fa:	a1ffe0ef          	jal	80005218 <fileclose>
    fileclose(wf);
    800067fe:	fc843503          	ld	a0,-56(s0)
    80006802:	a17fe0ef          	jal	80005218 <fileclose>
    return -1;
    80006806:	57fd                	li	a5,-1
    80006808:	a01d                	j	8000682e <sys_pipe+0xd0>
    if(fd0 >= 0)
    8000680a:	fc442783          	lw	a5,-60(s0)
    8000680e:	0007c763          	bltz	a5,8000681c <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80006812:	07e9                	addi	a5,a5,26
    80006814:	078e                	slli	a5,a5,0x3
    80006816:	97a6                	add	a5,a5,s1
    80006818:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000681c:	fd043503          	ld	a0,-48(s0)
    80006820:	9f9fe0ef          	jal	80005218 <fileclose>
    fileclose(wf);
    80006824:	fc843503          	ld	a0,-56(s0)
    80006828:	9f1fe0ef          	jal	80005218 <fileclose>
    return -1;
    8000682c:	57fd                	li	a5,-1
}
    8000682e:	853e                	mv	a0,a5
    80006830:	70e2                	ld	ra,56(sp)
    80006832:	7442                	ld	s0,48(sp)
    80006834:	74a2                	ld	s1,40(sp)
    80006836:	6121                	addi	sp,sp,64
    80006838:	8082                	ret
    8000683a:	0000                	unimp
    8000683c:	0000                	unimp
	...

0000000080006840 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80006840:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80006842:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80006844:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80006846:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80006848:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000684a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000684c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000684e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80006850:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80006852:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80006854:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80006856:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80006858:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000685a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000685c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000685e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80006860:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80006862:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80006864:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80006866:	eb3fc0ef          	jal	80003718 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000686a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000686c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000686e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80006870:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80006872:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80006874:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80006876:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80006878:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000687a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000687c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000687e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80006880:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80006882:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80006884:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80006886:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80006888:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000688a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000688c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000688e:	10200073          	sret
	...

000000008000689e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000689e:	1141                	addi	sp,sp,-16
    800068a0:	e422                	sd	s0,8(sp)
    800068a2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800068a4:	0c0007b7          	lui	a5,0xc000
    800068a8:	4705                	li	a4,1
    800068aa:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800068ac:	0c0007b7          	lui	a5,0xc000
    800068b0:	c3d8                	sw	a4,4(a5)
}
    800068b2:	6422                	ld	s0,8(sp)
    800068b4:	0141                	addi	sp,sp,16
    800068b6:	8082                	ret

00000000800068b8 <plicinithart>:

void
plicinithart(void)
{
    800068b8:	1141                	addi	sp,sp,-16
    800068ba:	e406                	sd	ra,8(sp)
    800068bc:	e022                	sd	s0,0(sp)
    800068be:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800068c0:	f21fb0ef          	jal	800027e0 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800068c4:	0085171b          	slliw	a4,a0,0x8
    800068c8:	0c0027b7          	lui	a5,0xc002
    800068cc:	97ba                	add	a5,a5,a4
    800068ce:	40200713          	li	a4,1026
    800068d2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800068d6:	00d5151b          	slliw	a0,a0,0xd
    800068da:	0c2017b7          	lui	a5,0xc201
    800068de:	97aa                	add	a5,a5,a0
    800068e0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800068e4:	60a2                	ld	ra,8(sp)
    800068e6:	6402                	ld	s0,0(sp)
    800068e8:	0141                	addi	sp,sp,16
    800068ea:	8082                	ret

00000000800068ec <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800068ec:	1141                	addi	sp,sp,-16
    800068ee:	e406                	sd	ra,8(sp)
    800068f0:	e022                	sd	s0,0(sp)
    800068f2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800068f4:	eedfb0ef          	jal	800027e0 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800068f8:	00d5151b          	slliw	a0,a0,0xd
    800068fc:	0c2017b7          	lui	a5,0xc201
    80006900:	97aa                	add	a5,a5,a0
  return irq;
}
    80006902:	43c8                	lw	a0,4(a5)
    80006904:	60a2                	ld	ra,8(sp)
    80006906:	6402                	ld	s0,0(sp)
    80006908:	0141                	addi	sp,sp,16
    8000690a:	8082                	ret

000000008000690c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000690c:	1101                	addi	sp,sp,-32
    8000690e:	ec06                	sd	ra,24(sp)
    80006910:	e822                	sd	s0,16(sp)
    80006912:	e426                	sd	s1,8(sp)
    80006914:	1000                	addi	s0,sp,32
    80006916:	84aa                	mv	s1,a0
  int hart = cpuid();
    80006918:	ec9fb0ef          	jal	800027e0 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000691c:	00d5151b          	slliw	a0,a0,0xd
    80006920:	0c2017b7          	lui	a5,0xc201
    80006924:	97aa                	add	a5,a5,a0
    80006926:	c3c4                	sw	s1,4(a5)
}
    80006928:	60e2                	ld	ra,24(sp)
    8000692a:	6442                	ld	s0,16(sp)
    8000692c:	64a2                	ld	s1,8(sp)
    8000692e:	6105                	addi	sp,sp,32
    80006930:	8082                	ret

0000000080006932 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80006932:	1141                	addi	sp,sp,-16
    80006934:	e406                	sd	ra,8(sp)
    80006936:	e022                	sd	s0,0(sp)
    80006938:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000693a:	479d                	li	a5,7
    8000693c:	04a7ca63          	blt	a5,a0,80006990 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80006940:	00065797          	auipc	a5,0x65
    80006944:	8c878793          	addi	a5,a5,-1848 # 8006b208 <disk>
    80006948:	97aa                	add	a5,a5,a0
    8000694a:	0187c783          	lbu	a5,24(a5)
    8000694e:	e7b9                	bnez	a5,8000699c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006950:	00451693          	slli	a3,a0,0x4
    80006954:	00065797          	auipc	a5,0x65
    80006958:	8b478793          	addi	a5,a5,-1868 # 8006b208 <disk>
    8000695c:	6398                	ld	a4,0(a5)
    8000695e:	9736                	add	a4,a4,a3
    80006960:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80006964:	6398                	ld	a4,0(a5)
    80006966:	9736                	add	a4,a4,a3
    80006968:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000696c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80006970:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80006974:	97aa                	add	a5,a5,a0
    80006976:	4705                	li	a4,1
    80006978:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000697c:	00065517          	auipc	a0,0x65
    80006980:	8a450513          	addi	a0,a0,-1884 # 8006b220 <disk+0x18>
    80006984:	de0fc0ef          	jal	80002f64 <wakeup>
}
    80006988:	60a2                	ld	ra,8(sp)
    8000698a:	6402                	ld	s0,0(sp)
    8000698c:	0141                	addi	sp,sp,16
    8000698e:	8082                	ret
    panic("free_desc 1");
    80006990:	00002517          	auipc	a0,0x2
    80006994:	13050513          	addi	a0,a0,304 # 80008ac0 <etext+0xac0>
    80006998:	e49f90ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    8000699c:	00002517          	auipc	a0,0x2
    800069a0:	13450513          	addi	a0,a0,308 # 80008ad0 <etext+0xad0>
    800069a4:	e3df90ef          	jal	800007e0 <panic>

00000000800069a8 <virtio_disk_init>:
{
    800069a8:	1101                	addi	sp,sp,-32
    800069aa:	ec06                	sd	ra,24(sp)
    800069ac:	e822                	sd	s0,16(sp)
    800069ae:	e426                	sd	s1,8(sp)
    800069b0:	e04a                	sd	s2,0(sp)
    800069b2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800069b4:	00002597          	auipc	a1,0x2
    800069b8:	12c58593          	addi	a1,a1,300 # 80008ae0 <etext+0xae0>
    800069bc:	00065517          	auipc	a0,0x65
    800069c0:	97450513          	addi	a0,a0,-1676 # 8006b330 <disk+0x128>
    800069c4:	98afa0ef          	jal	80000b4e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800069c8:	100017b7          	lui	a5,0x10001
    800069cc:	4398                	lw	a4,0(a5)
    800069ce:	2701                	sext.w	a4,a4
    800069d0:	747277b7          	lui	a5,0x74727
    800069d4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800069d8:	18f71063          	bne	a4,a5,80006b58 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800069dc:	100017b7          	lui	a5,0x10001
    800069e0:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    800069e2:	439c                	lw	a5,0(a5)
    800069e4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800069e6:	4709                	li	a4,2
    800069e8:	16e79863          	bne	a5,a4,80006b58 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800069ec:	100017b7          	lui	a5,0x10001
    800069f0:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    800069f2:	439c                	lw	a5,0(a5)
    800069f4:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800069f6:	16e79163          	bne	a5,a4,80006b58 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800069fa:	100017b7          	lui	a5,0x10001
    800069fe:	47d8                	lw	a4,12(a5)
    80006a00:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006a02:	554d47b7          	lui	a5,0x554d4
    80006a06:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80006a0a:	14f71763          	bne	a4,a5,80006b58 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006a0e:	100017b7          	lui	a5,0x10001
    80006a12:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006a16:	4705                	li	a4,1
    80006a18:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006a1a:	470d                	li	a4,3
    80006a1c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80006a1e:	10001737          	lui	a4,0x10001
    80006a22:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80006a24:	c7ffe737          	lui	a4,0xc7ffe
    80006a28:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47f93417>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80006a2c:	8ef9                	and	a3,a3,a4
    80006a2e:	10001737          	lui	a4,0x10001
    80006a32:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006a34:	472d                	li	a4,11
    80006a36:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006a38:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80006a3c:	439c                	lw	a5,0(a5)
    80006a3e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006a42:	8ba1                	andi	a5,a5,8
    80006a44:	12078063          	beqz	a5,80006b64 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80006a48:	100017b7          	lui	a5,0x10001
    80006a4c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80006a50:	100017b7          	lui	a5,0x10001
    80006a54:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80006a58:	439c                	lw	a5,0(a5)
    80006a5a:	2781                	sext.w	a5,a5
    80006a5c:	10079a63          	bnez	a5,80006b70 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80006a60:	100017b7          	lui	a5,0x10001
    80006a64:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80006a68:	439c                	lw	a5,0(a5)
    80006a6a:	2781                	sext.w	a5,a5
  if(max == 0)
    80006a6c:	10078863          	beqz	a5,80006b7c <virtio_disk_init+0x1d4>
  if(max < NUM)
    80006a70:	471d                	li	a4,7
    80006a72:	10f77b63          	bgeu	a4,a5,80006b88 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    80006a76:	888fa0ef          	jal	80000afe <kalloc>
    80006a7a:	00064497          	auipc	s1,0x64
    80006a7e:	78e48493          	addi	s1,s1,1934 # 8006b208 <disk>
    80006a82:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80006a84:	87afa0ef          	jal	80000afe <kalloc>
    80006a88:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80006a8a:	874fa0ef          	jal	80000afe <kalloc>
    80006a8e:	87aa                	mv	a5,a0
    80006a90:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80006a92:	6088                	ld	a0,0(s1)
    80006a94:	10050063          	beqz	a0,80006b94 <virtio_disk_init+0x1ec>
    80006a98:	00064717          	auipc	a4,0x64
    80006a9c:	77873703          	ld	a4,1912(a4) # 8006b210 <disk+0x8>
    80006aa0:	0e070a63          	beqz	a4,80006b94 <virtio_disk_init+0x1ec>
    80006aa4:	0e078863          	beqz	a5,80006b94 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80006aa8:	6605                	lui	a2,0x1
    80006aaa:	4581                	li	a1,0
    80006aac:	9f6fa0ef          	jal	80000ca2 <memset>
  memset(disk.avail, 0, PGSIZE);
    80006ab0:	00064497          	auipc	s1,0x64
    80006ab4:	75848493          	addi	s1,s1,1880 # 8006b208 <disk>
    80006ab8:	6605                	lui	a2,0x1
    80006aba:	4581                	li	a1,0
    80006abc:	6488                	ld	a0,8(s1)
    80006abe:	9e4fa0ef          	jal	80000ca2 <memset>
  memset(disk.used, 0, PGSIZE);
    80006ac2:	6605                	lui	a2,0x1
    80006ac4:	4581                	li	a1,0
    80006ac6:	6888                	ld	a0,16(s1)
    80006ac8:	9dafa0ef          	jal	80000ca2 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80006acc:	100017b7          	lui	a5,0x10001
    80006ad0:	4721                	li	a4,8
    80006ad2:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80006ad4:	4098                	lw	a4,0(s1)
    80006ad6:	100017b7          	lui	a5,0x10001
    80006ada:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80006ade:	40d8                	lw	a4,4(s1)
    80006ae0:	100017b7          	lui	a5,0x10001
    80006ae4:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006ae8:	649c                	ld	a5,8(s1)
    80006aea:	0007869b          	sext.w	a3,a5
    80006aee:	10001737          	lui	a4,0x10001
    80006af2:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006af6:	9781                	srai	a5,a5,0x20
    80006af8:	10001737          	lui	a4,0x10001
    80006afc:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006b00:	689c                	ld	a5,16(s1)
    80006b02:	0007869b          	sext.w	a3,a5
    80006b06:	10001737          	lui	a4,0x10001
    80006b0a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80006b0e:	9781                	srai	a5,a5,0x20
    80006b10:	10001737          	lui	a4,0x10001
    80006b14:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006b18:	10001737          	lui	a4,0x10001
    80006b1c:	4785                	li	a5,1
    80006b1e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80006b20:	00f48c23          	sb	a5,24(s1)
    80006b24:	00f48ca3          	sb	a5,25(s1)
    80006b28:	00f48d23          	sb	a5,26(s1)
    80006b2c:	00f48da3          	sb	a5,27(s1)
    80006b30:	00f48e23          	sb	a5,28(s1)
    80006b34:	00f48ea3          	sb	a5,29(s1)
    80006b38:	00f48f23          	sb	a5,30(s1)
    80006b3c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80006b40:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006b44:	100017b7          	lui	a5,0x10001
    80006b48:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    80006b4c:	60e2                	ld	ra,24(sp)
    80006b4e:	6442                	ld	s0,16(sp)
    80006b50:	64a2                	ld	s1,8(sp)
    80006b52:	6902                	ld	s2,0(sp)
    80006b54:	6105                	addi	sp,sp,32
    80006b56:	8082                	ret
    panic("could not find virtio disk");
    80006b58:	00002517          	auipc	a0,0x2
    80006b5c:	f9850513          	addi	a0,a0,-104 # 80008af0 <etext+0xaf0>
    80006b60:	c81f90ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    80006b64:	00002517          	auipc	a0,0x2
    80006b68:	fac50513          	addi	a0,a0,-84 # 80008b10 <etext+0xb10>
    80006b6c:	c75f90ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    80006b70:	00002517          	auipc	a0,0x2
    80006b74:	fc050513          	addi	a0,a0,-64 # 80008b30 <etext+0xb30>
    80006b78:	c69f90ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    80006b7c:	00002517          	auipc	a0,0x2
    80006b80:	fd450513          	addi	a0,a0,-44 # 80008b50 <etext+0xb50>
    80006b84:	c5df90ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    80006b88:	00002517          	auipc	a0,0x2
    80006b8c:	fe850513          	addi	a0,a0,-24 # 80008b70 <etext+0xb70>
    80006b90:	c51f90ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    80006b94:	00002517          	auipc	a0,0x2
    80006b98:	ffc50513          	addi	a0,a0,-4 # 80008b90 <etext+0xb90>
    80006b9c:	c45f90ef          	jal	800007e0 <panic>

0000000080006ba0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006ba0:	7159                	addi	sp,sp,-112
    80006ba2:	f486                	sd	ra,104(sp)
    80006ba4:	f0a2                	sd	s0,96(sp)
    80006ba6:	eca6                	sd	s1,88(sp)
    80006ba8:	e8ca                	sd	s2,80(sp)
    80006baa:	e4ce                	sd	s3,72(sp)
    80006bac:	e0d2                	sd	s4,64(sp)
    80006bae:	fc56                	sd	s5,56(sp)
    80006bb0:	f85a                	sd	s6,48(sp)
    80006bb2:	f45e                	sd	s7,40(sp)
    80006bb4:	f062                	sd	s8,32(sp)
    80006bb6:	ec66                	sd	s9,24(sp)
    80006bb8:	1880                	addi	s0,sp,112
    80006bba:	8a2a                	mv	s4,a0
    80006bbc:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006bbe:	00c52c83          	lw	s9,12(a0)
    80006bc2:	001c9c9b          	slliw	s9,s9,0x1
    80006bc6:	1c82                	slli	s9,s9,0x20
    80006bc8:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80006bcc:	00064517          	auipc	a0,0x64
    80006bd0:	76450513          	addi	a0,a0,1892 # 8006b330 <disk+0x128>
    80006bd4:	ffbf90ef          	jal	80000bce <acquire>
  for(int i = 0; i < 3; i++){
    80006bd8:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    80006bda:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006bdc:	00064b17          	auipc	s6,0x64
    80006be0:	62cb0b13          	addi	s6,s6,1580 # 8006b208 <disk>
  for(int i = 0; i < 3; i++){
    80006be4:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006be6:	00064c17          	auipc	s8,0x64
    80006bea:	74ac0c13          	addi	s8,s8,1866 # 8006b330 <disk+0x128>
    80006bee:	a8b9                	j	80006c4c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    80006bf0:	00fb0733          	add	a4,s6,a5
    80006bf4:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80006bf8:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    80006bfa:	0207c563          	bltz	a5,80006c24 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    80006bfe:	2905                	addiw	s2,s2,1
    80006c00:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80006c02:	05590963          	beq	s2,s5,80006c54 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80006c06:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80006c08:	00064717          	auipc	a4,0x64
    80006c0c:	60070713          	addi	a4,a4,1536 # 8006b208 <disk>
    80006c10:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80006c12:	01874683          	lbu	a3,24(a4)
    80006c16:	fee9                	bnez	a3,80006bf0 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80006c18:	2785                	addiw	a5,a5,1
    80006c1a:	0705                	addi	a4,a4,1
    80006c1c:	fe979be3          	bne	a5,s1,80006c12 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80006c20:	57fd                	li	a5,-1
    80006c22:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80006c24:	01205d63          	blez	s2,80006c3e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80006c28:	f9042503          	lw	a0,-112(s0)
    80006c2c:	d07ff0ef          	jal	80006932 <free_desc>
      for(int j = 0; j < i; j++)
    80006c30:	4785                	li	a5,1
    80006c32:	0127d663          	bge	a5,s2,80006c3e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80006c36:	f9442503          	lw	a0,-108(s0)
    80006c3a:	cf9ff0ef          	jal	80006932 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006c3e:	85e2                	mv	a1,s8
    80006c40:	00064517          	auipc	a0,0x64
    80006c44:	5e050513          	addi	a0,a0,1504 # 8006b220 <disk+0x18>
    80006c48:	ad0fc0ef          	jal	80002f18 <sleep>
  for(int i = 0; i < 3; i++){
    80006c4c:	f9040613          	addi	a2,s0,-112
    80006c50:	894e                	mv	s2,s3
    80006c52:	bf55                	j	80006c06 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006c54:	f9042503          	lw	a0,-112(s0)
    80006c58:	00451693          	slli	a3,a0,0x4

  if(write)
    80006c5c:	00064797          	auipc	a5,0x64
    80006c60:	5ac78793          	addi	a5,a5,1452 # 8006b208 <disk>
    80006c64:	00a50713          	addi	a4,a0,10
    80006c68:	0712                	slli	a4,a4,0x4
    80006c6a:	973e                	add	a4,a4,a5
    80006c6c:	01703633          	snez	a2,s7
    80006c70:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80006c72:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80006c76:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80006c7a:	6398                	ld	a4,0(a5)
    80006c7c:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006c7e:	0a868613          	addi	a2,a3,168
    80006c82:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80006c84:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80006c86:	6390                	ld	a2,0(a5)
    80006c88:	00d605b3          	add	a1,a2,a3
    80006c8c:	4741                	li	a4,16
    80006c8e:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80006c90:	4805                	li	a6,1
    80006c92:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80006c96:	f9442703          	lw	a4,-108(s0)
    80006c9a:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006c9e:	0712                	slli	a4,a4,0x4
    80006ca0:	963a                	add	a2,a2,a4
    80006ca2:	058a0593          	addi	a1,s4,88
    80006ca6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006ca8:	0007b883          	ld	a7,0(a5)
    80006cac:	9746                	add	a4,a4,a7
    80006cae:	40000613          	li	a2,1024
    80006cb2:	c710                	sw	a2,8(a4)
  if(write)
    80006cb4:	001bb613          	seqz	a2,s7
    80006cb8:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006cbc:	00166613          	ori	a2,a2,1
    80006cc0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80006cc4:	f9842583          	lw	a1,-104(s0)
    80006cc8:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006ccc:	00250613          	addi	a2,a0,2
    80006cd0:	0612                	slli	a2,a2,0x4
    80006cd2:	963e                	add	a2,a2,a5
    80006cd4:	577d                	li	a4,-1
    80006cd6:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006cda:	0592                	slli	a1,a1,0x4
    80006cdc:	98ae                	add	a7,a7,a1
    80006cde:	03068713          	addi	a4,a3,48
    80006ce2:	973e                	add	a4,a4,a5
    80006ce4:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006ce8:	6398                	ld	a4,0(a5)
    80006cea:	972e                	add	a4,a4,a1
    80006cec:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006cf0:	4689                	li	a3,2
    80006cf2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80006cf6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006cfa:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80006cfe:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80006d02:	6794                	ld	a3,8(a5)
    80006d04:	0026d703          	lhu	a4,2(a3)
    80006d08:	8b1d                	andi	a4,a4,7
    80006d0a:	0706                	slli	a4,a4,0x1
    80006d0c:	96ba                	add	a3,a3,a4
    80006d0e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80006d12:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80006d16:	6798                	ld	a4,8(a5)
    80006d18:	00275783          	lhu	a5,2(a4)
    80006d1c:	2785                	addiw	a5,a5,1
    80006d1e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80006d22:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80006d26:	100017b7          	lui	a5,0x10001
    80006d2a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006d2e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80006d32:	00064917          	auipc	s2,0x64
    80006d36:	5fe90913          	addi	s2,s2,1534 # 8006b330 <disk+0x128>
  while(b->disk == 1) {
    80006d3a:	4485                	li	s1,1
    80006d3c:	01079a63          	bne	a5,a6,80006d50 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80006d40:	85ca                	mv	a1,s2
    80006d42:	8552                	mv	a0,s4
    80006d44:	9d4fc0ef          	jal	80002f18 <sleep>
  while(b->disk == 1) {
    80006d48:	004a2783          	lw	a5,4(s4)
    80006d4c:	fe978ae3          	beq	a5,s1,80006d40 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80006d50:	f9042903          	lw	s2,-112(s0)
    80006d54:	00290713          	addi	a4,s2,2
    80006d58:	0712                	slli	a4,a4,0x4
    80006d5a:	00064797          	auipc	a5,0x64
    80006d5e:	4ae78793          	addi	a5,a5,1198 # 8006b208 <disk>
    80006d62:	97ba                	add	a5,a5,a4
    80006d64:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006d68:	00064997          	auipc	s3,0x64
    80006d6c:	4a098993          	addi	s3,s3,1184 # 8006b208 <disk>
    80006d70:	00491713          	slli	a4,s2,0x4
    80006d74:	0009b783          	ld	a5,0(s3)
    80006d78:	97ba                	add	a5,a5,a4
    80006d7a:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006d7e:	854a                	mv	a0,s2
    80006d80:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80006d84:	bafff0ef          	jal	80006932 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80006d88:	8885                	andi	s1,s1,1
    80006d8a:	f0fd                	bnez	s1,80006d70 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006d8c:	00064517          	auipc	a0,0x64
    80006d90:	5a450513          	addi	a0,a0,1444 # 8006b330 <disk+0x128>
    80006d94:	ed3f90ef          	jal	80000c66 <release>
}
    80006d98:	70a6                	ld	ra,104(sp)
    80006d9a:	7406                	ld	s0,96(sp)
    80006d9c:	64e6                	ld	s1,88(sp)
    80006d9e:	6946                	ld	s2,80(sp)
    80006da0:	69a6                	ld	s3,72(sp)
    80006da2:	6a06                	ld	s4,64(sp)
    80006da4:	7ae2                	ld	s5,56(sp)
    80006da6:	7b42                	ld	s6,48(sp)
    80006da8:	7ba2                	ld	s7,40(sp)
    80006daa:	7c02                	ld	s8,32(sp)
    80006dac:	6ce2                	ld	s9,24(sp)
    80006dae:	6165                	addi	sp,sp,112
    80006db0:	8082                	ret

0000000080006db2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006db2:	1101                	addi	sp,sp,-32
    80006db4:	ec06                	sd	ra,24(sp)
    80006db6:	e822                	sd	s0,16(sp)
    80006db8:	e426                	sd	s1,8(sp)
    80006dba:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006dbc:	00064497          	auipc	s1,0x64
    80006dc0:	44c48493          	addi	s1,s1,1100 # 8006b208 <disk>
    80006dc4:	00064517          	auipc	a0,0x64
    80006dc8:	56c50513          	addi	a0,a0,1388 # 8006b330 <disk+0x128>
    80006dcc:	e03f90ef          	jal	80000bce <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006dd0:	100017b7          	lui	a5,0x10001
    80006dd4:	53b8                	lw	a4,96(a5)
    80006dd6:	8b0d                	andi	a4,a4,3
    80006dd8:	100017b7          	lui	a5,0x10001
    80006ddc:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80006dde:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80006de2:	689c                	ld	a5,16(s1)
    80006de4:	0204d703          	lhu	a4,32(s1)
    80006de8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006dec:	04f70663          	beq	a4,a5,80006e38 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80006df0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006df4:	6898                	ld	a4,16(s1)
    80006df6:	0204d783          	lhu	a5,32(s1)
    80006dfa:	8b9d                	andi	a5,a5,7
    80006dfc:	078e                	slli	a5,a5,0x3
    80006dfe:	97ba                	add	a5,a5,a4
    80006e00:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80006e02:	00278713          	addi	a4,a5,2
    80006e06:	0712                	slli	a4,a4,0x4
    80006e08:	9726                	add	a4,a4,s1
    80006e0a:	01074703          	lbu	a4,16(a4)
    80006e0e:	e321                	bnez	a4,80006e4e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80006e10:	0789                	addi	a5,a5,2
    80006e12:	0792                	slli	a5,a5,0x4
    80006e14:	97a6                	add	a5,a5,s1
    80006e16:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80006e18:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006e1c:	948fc0ef          	jal	80002f64 <wakeup>

    disk.used_idx += 1;
    80006e20:	0204d783          	lhu	a5,32(s1)
    80006e24:	2785                	addiw	a5,a5,1
    80006e26:	17c2                	slli	a5,a5,0x30
    80006e28:	93c1                	srli	a5,a5,0x30
    80006e2a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80006e2e:	6898                	ld	a4,16(s1)
    80006e30:	00275703          	lhu	a4,2(a4)
    80006e34:	faf71ee3          	bne	a4,a5,80006df0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006e38:	00064517          	auipc	a0,0x64
    80006e3c:	4f850513          	addi	a0,a0,1272 # 8006b330 <disk+0x128>
    80006e40:	e27f90ef          	jal	80000c66 <release>
}
    80006e44:	60e2                	ld	ra,24(sp)
    80006e46:	6442                	ld	s0,16(sp)
    80006e48:	64a2                	ld	s1,8(sp)
    80006e4a:	6105                	addi	sp,sp,32
    80006e4c:	8082                	ret
      panic("virtio_disk_intr status");
    80006e4e:	00002517          	auipc	a0,0x2
    80006e52:	d5a50513          	addi	a0,a0,-678 # 80008ba8 <etext+0xba8>
    80006e56:	98bf90ef          	jal	800007e0 <panic>
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	9282                	jalr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
