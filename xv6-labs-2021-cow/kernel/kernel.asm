
kernel/kernel：     文件格式 elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00009117          	auipc	sp,0x9
    80000004:	86013103          	ld	sp,-1952(sp) # 80008860 <_GLOBAL_OFFSET_TABLE_+0x8>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	00d050ef          	jal	ra,80005822 <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    8000001c:	1101                	addi	sp,sp,-32
    8000001e:	ec06                	sd	ra,24(sp)
    80000020:	e822                	sd	s0,16(sp)
    80000022:	e426                	sd	s1,8(sp)
    80000024:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000026:	03451793          	slli	a5,a0,0x34
    8000002a:	e3ad                	bnez	a5,8000008c <kfree+0x70>
    8000002c:	84aa                	mv	s1,a0
    8000002e:	00246797          	auipc	a5,0x246
    80000032:	21278793          	addi	a5,a5,530 # 80246240 <end>
    80000036:	04f56b63          	bltu	a0,a5,8000008c <kfree+0x70>
    8000003a:	47c5                	li	a5,17
    8000003c:	07ee                	slli	a5,a5,0x1b
    8000003e:	04f57763          	bgeu	a0,a5,8000008c <kfree+0x70>
    panic("kfree");

  acquire(&kmem.lock);
    80000042:	00009517          	auipc	a0,0x9
    80000046:	fee50513          	addi	a0,a0,-18 # 80009030 <kmem>
    8000004a:	00006097          	auipc	ra,0x6
    8000004e:	1be080e7          	jalr	446(ra) # 80006208 <acquire>
  // Decrement reference count.
  kmem.reference_count[PA2REF(pa)]--;
    80000052:	00c4d793          	srli	a5,s1,0xc
    80000056:	07a1                	addi	a5,a5,8
    80000058:	078a                	slli	a5,a5,0x2
    8000005a:	00009717          	auipc	a4,0x9
    8000005e:	fd670713          	addi	a4,a4,-42 # 80009030 <kmem>
    80000062:	97ba                	add	a5,a5,a4
    80000064:	4398                	lw	a4,0(a5)
    80000066:	377d                	addiw	a4,a4,-1
    80000068:	0007069b          	sext.w	a3,a4
    8000006c:	c398                	sw	a4,0(a5)
  if((kmem.reference_count[PA2REF(pa)]) <= 0) {
    8000006e:	02d05763          	blez	a3,8000009c <kfree+0x80>
    r = (struct run*)pa;
    r->next = kmem.freelist;
    kmem.freelist = r;
  }

  release(&kmem.lock);
    80000072:	00009517          	auipc	a0,0x9
    80000076:	fbe50513          	addi	a0,a0,-66 # 80009030 <kmem>
    8000007a:	00006097          	auipc	ra,0x6
    8000007e:	242080e7          	jalr	578(ra) # 800062bc <release>
}
    80000082:	60e2                	ld	ra,24(sp)
    80000084:	6442                	ld	s0,16(sp)
    80000086:	64a2                	ld	s1,8(sp)
    80000088:	6105                	addi	sp,sp,32
    8000008a:	8082                	ret
    panic("kfree");
    8000008c:	00008517          	auipc	a0,0x8
    80000090:	f8450513          	addi	a0,a0,-124 # 80008010 <etext+0x10>
    80000094:	00006097          	auipc	ra,0x6
    80000098:	c3c080e7          	jalr	-964(ra) # 80005cd0 <panic>
    memset(pa, 1, PGSIZE);
    8000009c:	6605                	lui	a2,0x1
    8000009e:	4585                	li	a1,1
    800000a0:	8526                	mv	a0,s1
    800000a2:	00000097          	auipc	ra,0x0
    800000a6:	258080e7          	jalr	600(ra) # 800002fa <memset>
    r->next = kmem.freelist;
    800000aa:	00009797          	auipc	a5,0x9
    800000ae:	f8678793          	addi	a5,a5,-122 # 80009030 <kmem>
    800000b2:	6f98                	ld	a4,24(a5)
    800000b4:	e098                	sd	a4,0(s1)
    kmem.freelist = r;
    800000b6:	ef84                	sd	s1,24(a5)
    800000b8:	bf6d                	j	80000072 <kfree+0x56>

00000000800000ba <freerange>:
{
    800000ba:	7179                	addi	sp,sp,-48
    800000bc:	f406                	sd	ra,40(sp)
    800000be:	f022                	sd	s0,32(sp)
    800000c0:	ec26                	sd	s1,24(sp)
    800000c2:	e84a                	sd	s2,16(sp)
    800000c4:	e44e                	sd	s3,8(sp)
    800000c6:	e052                	sd	s4,0(sp)
    800000c8:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    800000ca:	6785                	lui	a5,0x1
    800000cc:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    800000d0:	00e504b3          	add	s1,a0,a4
    800000d4:	777d                	lui	a4,0xfffff
    800000d6:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    800000d8:	94be                	add	s1,s1,a5
    800000da:	0095ee63          	bltu	a1,s1,800000f6 <freerange+0x3c>
    800000de:	892e                	mv	s2,a1
    kfree(p);
    800000e0:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    800000e2:	6985                	lui	s3,0x1
    kfree(p);
    800000e4:	01448533          	add	a0,s1,s4
    800000e8:	00000097          	auipc	ra,0x0
    800000ec:	f34080e7          	jalr	-204(ra) # 8000001c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    800000f0:	94ce                	add	s1,s1,s3
    800000f2:	fe9979e3          	bgeu	s2,s1,800000e4 <freerange+0x2a>
}
    800000f6:	70a2                	ld	ra,40(sp)
    800000f8:	7402                	ld	s0,32(sp)
    800000fa:	64e2                	ld	s1,24(sp)
    800000fc:	6942                	ld	s2,16(sp)
    800000fe:	69a2                	ld	s3,8(sp)
    80000100:	6a02                	ld	s4,0(sp)
    80000102:	6145                	addi	sp,sp,48
    80000104:	8082                	ret

0000000080000106 <kinit>:
{
    80000106:	1141                	addi	sp,sp,-16
    80000108:	e406                	sd	ra,8(sp)
    8000010a:	e022                	sd	s0,0(sp)
    8000010c:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    8000010e:	00008597          	auipc	a1,0x8
    80000112:	f0a58593          	addi	a1,a1,-246 # 80008018 <etext+0x18>
    80000116:	00009517          	auipc	a0,0x9
    8000011a:	f1a50513          	addi	a0,a0,-230 # 80009030 <kmem>
    8000011e:	00006097          	auipc	ra,0x6
    80000122:	05a080e7          	jalr	90(ra) # 80006178 <initlock>
  memset(kmem.reference_count, 0, sizeof(kmem.reference_count) / sizeof(int));
    80000126:	00088637          	lui	a2,0x88
    8000012a:	4581                	li	a1,0
    8000012c:	00009517          	auipc	a0,0x9
    80000130:	f2450513          	addi	a0,a0,-220 # 80009050 <kmem+0x20>
    80000134:	00000097          	auipc	ra,0x0
    80000138:	1c6080e7          	jalr	454(ra) # 800002fa <memset>
  freerange(end, (void*)PHYSTOP);
    8000013c:	45c5                	li	a1,17
    8000013e:	05ee                	slli	a1,a1,0x1b
    80000140:	00246517          	auipc	a0,0x246
    80000144:	10050513          	addi	a0,a0,256 # 80246240 <end>
    80000148:	00000097          	auipc	ra,0x0
    8000014c:	f72080e7          	jalr	-142(ra) # 800000ba <freerange>
}
    80000150:	60a2                	ld	ra,8(sp)
    80000152:	6402                	ld	s0,0(sp)
    80000154:	0141                	addi	sp,sp,16
    80000156:	8082                	ret

0000000080000158 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000158:	1101                	addi	sp,sp,-32
    8000015a:	ec06                	sd	ra,24(sp)
    8000015c:	e822                	sd	s0,16(sp)
    8000015e:	e426                	sd	s1,8(sp)
    80000160:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000162:	00009517          	auipc	a0,0x9
    80000166:	ece50513          	addi	a0,a0,-306 # 80009030 <kmem>
    8000016a:	00006097          	auipc	ra,0x6
    8000016e:	09e080e7          	jalr	158(ra) # 80006208 <acquire>
  r = kmem.freelist;
    80000172:	00009497          	auipc	s1,0x9
    80000176:	ed64b483          	ld	s1,-298(s1) # 80009048 <kmem+0x18>
  if(r) {
    8000017a:	cc9d                	beqz	s1,800001b8 <kalloc+0x60>
    kmem.freelist = r->next;
    8000017c:	609c                	ld	a5,0(s1)
    8000017e:	00009517          	auipc	a0,0x9
    80000182:	eb250513          	addi	a0,a0,-334 # 80009030 <kmem>
    80000186:	ed1c                	sd	a5,24(a0)
    kmem.reference_count[PA2REF(r)] = 1;
    80000188:	00c4d793          	srli	a5,s1,0xc
    8000018c:	07a1                	addi	a5,a5,8
    8000018e:	078a                	slli	a5,a5,0x2
    80000190:	97aa                	add	a5,a5,a0
    80000192:	4705                	li	a4,1
    80000194:	c398                	sw	a4,0(a5)
  }
  release(&kmem.lock);
    80000196:	00006097          	auipc	ra,0x6
    8000019a:	126080e7          	jalr	294(ra) # 800062bc <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    8000019e:	6605                	lui	a2,0x1
    800001a0:	4595                	li	a1,5
    800001a2:	8526                	mv	a0,s1
    800001a4:	00000097          	auipc	ra,0x0
    800001a8:	156080e7          	jalr	342(ra) # 800002fa <memset>
  return (void*)r;
}
    800001ac:	8526                	mv	a0,s1
    800001ae:	60e2                	ld	ra,24(sp)
    800001b0:	6442                	ld	s0,16(sp)
    800001b2:	64a2                	ld	s1,8(sp)
    800001b4:	6105                	addi	sp,sp,32
    800001b6:	8082                	ret
  release(&kmem.lock);
    800001b8:	00009517          	auipc	a0,0x9
    800001bc:	e7850513          	addi	a0,a0,-392 # 80009030 <kmem>
    800001c0:	00006097          	auipc	ra,0x6
    800001c4:	0fc080e7          	jalr	252(ra) # 800062bc <release>
  if(r)
    800001c8:	b7d5                	j	800001ac <kalloc+0x54>

00000000800001ca <increment_reference_count>:

// Increment the reference count for a physical address 'pa'.
void increment_reference_count(void *pa)
{
    800001ca:	1101                	addi	sp,sp,-32
    800001cc:	ec06                	sd	ra,24(sp)
    800001ce:	e822                	sd	s0,16(sp)
    800001d0:	e426                	sd	s1,8(sp)
    800001d2:	1000                	addi	s0,sp,32
    800001d4:	84aa                	mv	s1,a0
  acquire(&kmem.lock);
    800001d6:	00009517          	auipc	a0,0x9
    800001da:	e5a50513          	addi	a0,a0,-422 # 80009030 <kmem>
    800001de:	00006097          	auipc	ra,0x6
    800001e2:	02a080e7          	jalr	42(ra) # 80006208 <acquire>
  kmem.reference_count[PA2REF(pa)] += 1;
    800001e6:	00c4d793          	srli	a5,s1,0xc
    800001ea:	00009517          	auipc	a0,0x9
    800001ee:	e4650513          	addi	a0,a0,-442 # 80009030 <kmem>
    800001f2:	07a1                	addi	a5,a5,8
    800001f4:	078a                	slli	a5,a5,0x2
    800001f6:	97aa                	add	a5,a5,a0
    800001f8:	4398                	lw	a4,0(a5)
    800001fa:	2705                	addiw	a4,a4,1 # fffffffffffff001 <end+0xffffffff7fdb8dc1>
    800001fc:	c398                	sw	a4,0(a5)
  release(&kmem.lock);
    800001fe:	00006097          	auipc	ra,0x6
    80000202:	0be080e7          	jalr	190(ra) # 800062bc <release>
}
    80000206:	60e2                	ld	ra,24(sp)
    80000208:	6442                	ld	s0,16(sp)
    8000020a:	64a2                	ld	s1,8(sp)
    8000020c:	6105                	addi	sp,sp,32
    8000020e:	8082                	ret

0000000080000210 <handle_page_fault>:

// Handle a page fault at virtual address 'va' in the given 'pagetable'.
int handle_page_fault(pagetable_t pagetable, uint64 va)
{
  if (va >= MAXVA)
    80000210:	57fd                	li	a5,-1
    80000212:	83e9                	srli	a5,a5,0x1a
    80000214:	0cb7eb63          	bltu	a5,a1,800002ea <handle_page_fault+0xda>
{
    80000218:	7179                	addi	sp,sp,-48
    8000021a:	f406                	sd	ra,40(sp)
    8000021c:	f022                	sd	s0,32(sp)
    8000021e:	ec26                	sd	s1,24(sp)
    80000220:	e84a                	sd	s2,16(sp)
    80000222:	e44e                	sd	s3,8(sp)
    80000224:	1800                	addi	s0,sp,48
    return -1; // Invalid virtual address.

  pte_t *pte = walk(pagetable, va, 0);
    80000226:	4601                	li	a2,0
    80000228:	00000097          	auipc	ra,0x0
    8000022c:	3b2080e7          	jalr	946(ra) # 800005da <walk>
    80000230:	892a                	mv	s2,a0
  if (pte == 0)
    80000232:	cd55                	beqz	a0,800002ee <handle_page_fault+0xde>
    return -1; // Page table entry not found.

  if ((*pte & PTE_V) == 0 || (*pte & PTE_U) == 0)
    80000234:	611c                	ld	a5,0(a0)
    80000236:	0117f693          	andi	a3,a5,17
    8000023a:	4745                	li	a4,17
    8000023c:	0ae69b63          	bne	a3,a4,800002f2 <handle_page_fault+0xe2>
    return -1; // Invalid or not user-accessible page.

  uint64 mem, pa;
  pa = (uint64)PTE2PA(*pte);
    80000240:	00a7d493          	srli	s1,a5,0xa
    80000244:	00c49993          	slli	s3,s1,0xc

  acquire(&kmem.lock);
    80000248:	00009517          	auipc	a0,0x9
    8000024c:	de850513          	addi	a0,a0,-536 # 80009030 <kmem>
    80000250:	00006097          	auipc	ra,0x6
    80000254:	fb8080e7          	jalr	-72(ra) # 80006208 <acquire>
  if (kmem.reference_count[PA2REF(pa)] == 1)
    80000258:	00a9d793          	srli	a5,s3,0xa
    8000025c:	00009717          	auipc	a4,0x9
    80000260:	df470713          	addi	a4,a4,-524 # 80009050 <kmem+0x20>
    80000264:	97ba                	add	a5,a5,a4
    80000266:	4398                	lw	a4,0(a5)
    80000268:	4785                	li	a5,1
    8000026a:	04f70e63          	beq	a4,a5,800002c6 <handle_page_fault+0xb6>
    *pte &= ~PTE_COW;
    *pte |= PTE_W;
    release(&kmem.lock);
    return 0; // Successfully handled page fault.
  }
  release(&kmem.lock);
    8000026e:	00009517          	auipc	a0,0x9
    80000272:	dc250513          	addi	a0,a0,-574 # 80009030 <kmem>
    80000276:	00006097          	auipc	ra,0x6
    8000027a:	046080e7          	jalr	70(ra) # 800062bc <release>

  if ((mem = (uint64)kalloc()) == 0)
    8000027e:	00000097          	auipc	ra,0x0
    80000282:	eda080e7          	jalr	-294(ra) # 80000158 <kalloc>
    80000286:	84aa                	mv	s1,a0
    80000288:	c53d                	beqz	a0,800002f6 <handle_page_fault+0xe6>
    return -1; // Failed to allocate a new page.

  memmove((void *)mem, (void *)pa, PGSIZE); // Copy contents to the new page.
    8000028a:	6605                	lui	a2,0x1
    8000028c:	85ce                	mv	a1,s3
    8000028e:	00000097          	auipc	ra,0x0
    80000292:	0c8080e7          	jalr	200(ra) # 80000356 <memmove>
  kfree((void *)pa);                        // Decrease reference count and free 'pa' if necessary.
    80000296:	854e                	mv	a0,s3
    80000298:	00000097          	auipc	ra,0x0
    8000029c:	d84080e7          	jalr	-636(ra) # 8000001c <kfree>

  // Modify mappings and unset COW.
  *pte = PA2PTE(mem) | PTE_FLAGS(*pte);
    800002a0:	80b1                	srli	s1,s1,0xc
    800002a2:	04aa                	slli	s1,s1,0xa
    800002a4:	00093783          	ld	a5,0(s2)
    800002a8:	2ff7f793          	andi	a5,a5,767
  *pte &= ~PTE_COW; // Unset PTE_COW.
    800002ac:	8fc5                	or	a5,a5,s1
  *pte |= PTE_W;  // Set PTE_W (write permission).
    800002ae:	0047e793          	ori	a5,a5,4
    800002b2:	00f93023          	sd	a5,0(s2)

  return 0; // Successfully handled page fault.
    800002b6:	4501                	li	a0,0
    800002b8:	70a2                	ld	ra,40(sp)
    800002ba:	7402                	ld	s0,32(sp)
    800002bc:	64e2                	ld	s1,24(sp)
    800002be:	6942                	ld	s2,16(sp)
    800002c0:	69a2                	ld	s3,8(sp)
    800002c2:	6145                	addi	sp,sp,48
    800002c4:	8082                	ret
    *pte &= ~PTE_COW;
    800002c6:	00093783          	ld	a5,0(s2)
    800002ca:	eff7f793          	andi	a5,a5,-257
    *pte |= PTE_W;
    800002ce:	0047e793          	ori	a5,a5,4
    800002d2:	00f93023          	sd	a5,0(s2)
    release(&kmem.lock);
    800002d6:	00009517          	auipc	a0,0x9
    800002da:	d5a50513          	addi	a0,a0,-678 # 80009030 <kmem>
    800002de:	00006097          	auipc	ra,0x6
    800002e2:	fde080e7          	jalr	-34(ra) # 800062bc <release>
    return 0; // Successfully handled page fault.
    800002e6:	4501                	li	a0,0
    800002e8:	bfc1                	j	800002b8 <handle_page_fault+0xa8>
    return -1; // Invalid virtual address.
    800002ea:	557d                	li	a0,-1
    800002ec:	8082                	ret
    return -1; // Page table entry not found.
    800002ee:	557d                	li	a0,-1
    800002f0:	b7e1                	j	800002b8 <handle_page_fault+0xa8>
    return -1; // Invalid or not user-accessible page.
    800002f2:	557d                	li	a0,-1
    800002f4:	b7d1                	j	800002b8 <handle_page_fault+0xa8>
    return -1; // Failed to allocate a new page.
    800002f6:	557d                	li	a0,-1
    800002f8:	b7c1                	j	800002b8 <handle_page_fault+0xa8>

00000000800002fa <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    800002fa:	1141                	addi	sp,sp,-16
    800002fc:	e422                	sd	s0,8(sp)
    800002fe:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000300:	ca19                	beqz	a2,80000316 <memset+0x1c>
    80000302:	87aa                	mv	a5,a0
    80000304:	1602                	slli	a2,a2,0x20
    80000306:	9201                	srli	a2,a2,0x20
    80000308:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    8000030c:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000310:	0785                	addi	a5,a5,1
    80000312:	fee79de3          	bne	a5,a4,8000030c <memset+0x12>
  }
  return dst;
}
    80000316:	6422                	ld	s0,8(sp)
    80000318:	0141                	addi	sp,sp,16
    8000031a:	8082                	ret

000000008000031c <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    8000031c:	1141                	addi	sp,sp,-16
    8000031e:	e422                	sd	s0,8(sp)
    80000320:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000322:	ca05                	beqz	a2,80000352 <memcmp+0x36>
    80000324:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000328:	1682                	slli	a3,a3,0x20
    8000032a:	9281                	srli	a3,a3,0x20
    8000032c:	0685                	addi	a3,a3,1
    8000032e:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000330:	00054783          	lbu	a5,0(a0)
    80000334:	0005c703          	lbu	a4,0(a1)
    80000338:	00e79863          	bne	a5,a4,80000348 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    8000033c:	0505                	addi	a0,a0,1
    8000033e:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000340:	fed518e3          	bne	a0,a3,80000330 <memcmp+0x14>
  }

  return 0;
    80000344:	4501                	li	a0,0
    80000346:	a019                	j	8000034c <memcmp+0x30>
      return *s1 - *s2;
    80000348:	40e7853b          	subw	a0,a5,a4
}
    8000034c:	6422                	ld	s0,8(sp)
    8000034e:	0141                	addi	sp,sp,16
    80000350:	8082                	ret
  return 0;
    80000352:	4501                	li	a0,0
    80000354:	bfe5                	j	8000034c <memcmp+0x30>

0000000080000356 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000356:	1141                	addi	sp,sp,-16
    80000358:	e422                	sd	s0,8(sp)
    8000035a:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    8000035c:	c205                	beqz	a2,8000037c <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    8000035e:	02a5e263          	bltu	a1,a0,80000382 <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000362:	1602                	slli	a2,a2,0x20
    80000364:	9201                	srli	a2,a2,0x20
    80000366:	00c587b3          	add	a5,a1,a2
{
    8000036a:	872a                	mv	a4,a0
      *d++ = *s++;
    8000036c:	0585                	addi	a1,a1,1
    8000036e:	0705                	addi	a4,a4,1
    80000370:	fff5c683          	lbu	a3,-1(a1)
    80000374:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000378:	fef59ae3          	bne	a1,a5,8000036c <memmove+0x16>

  return dst;
}
    8000037c:	6422                	ld	s0,8(sp)
    8000037e:	0141                	addi	sp,sp,16
    80000380:	8082                	ret
  if(s < d && s + n > d){
    80000382:	02061693          	slli	a3,a2,0x20
    80000386:	9281                	srli	a3,a3,0x20
    80000388:	00d58733          	add	a4,a1,a3
    8000038c:	fce57be3          	bgeu	a0,a4,80000362 <memmove+0xc>
    d += n;
    80000390:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000392:	fff6079b          	addiw	a5,a2,-1
    80000396:	1782                	slli	a5,a5,0x20
    80000398:	9381                	srli	a5,a5,0x20
    8000039a:	fff7c793          	not	a5,a5
    8000039e:	97ba                	add	a5,a5,a4
      *--d = *--s;
    800003a0:	177d                	addi	a4,a4,-1
    800003a2:	16fd                	addi	a3,a3,-1
    800003a4:	00074603          	lbu	a2,0(a4)
    800003a8:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    800003ac:	fee79ae3          	bne	a5,a4,800003a0 <memmove+0x4a>
    800003b0:	b7f1                	j	8000037c <memmove+0x26>

00000000800003b2 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    800003b2:	1141                	addi	sp,sp,-16
    800003b4:	e406                	sd	ra,8(sp)
    800003b6:	e022                	sd	s0,0(sp)
    800003b8:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    800003ba:	00000097          	auipc	ra,0x0
    800003be:	f9c080e7          	jalr	-100(ra) # 80000356 <memmove>
}
    800003c2:	60a2                	ld	ra,8(sp)
    800003c4:	6402                	ld	s0,0(sp)
    800003c6:	0141                	addi	sp,sp,16
    800003c8:	8082                	ret

00000000800003ca <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    800003ca:	1141                	addi	sp,sp,-16
    800003cc:	e422                	sd	s0,8(sp)
    800003ce:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    800003d0:	ce11                	beqz	a2,800003ec <strncmp+0x22>
    800003d2:	00054783          	lbu	a5,0(a0)
    800003d6:	cf89                	beqz	a5,800003f0 <strncmp+0x26>
    800003d8:	0005c703          	lbu	a4,0(a1)
    800003dc:	00f71a63          	bne	a4,a5,800003f0 <strncmp+0x26>
    n--, p++, q++;
    800003e0:	367d                	addiw	a2,a2,-1
    800003e2:	0505                	addi	a0,a0,1
    800003e4:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    800003e6:	f675                	bnez	a2,800003d2 <strncmp+0x8>
  if(n == 0)
    return 0;
    800003e8:	4501                	li	a0,0
    800003ea:	a809                	j	800003fc <strncmp+0x32>
    800003ec:	4501                	li	a0,0
    800003ee:	a039                	j	800003fc <strncmp+0x32>
  if(n == 0)
    800003f0:	ca09                	beqz	a2,80000402 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    800003f2:	00054503          	lbu	a0,0(a0)
    800003f6:	0005c783          	lbu	a5,0(a1)
    800003fa:	9d1d                	subw	a0,a0,a5
}
    800003fc:	6422                	ld	s0,8(sp)
    800003fe:	0141                	addi	sp,sp,16
    80000400:	8082                	ret
    return 0;
    80000402:	4501                	li	a0,0
    80000404:	bfe5                	j	800003fc <strncmp+0x32>

0000000080000406 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000406:	1141                	addi	sp,sp,-16
    80000408:	e422                	sd	s0,8(sp)
    8000040a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    8000040c:	872a                	mv	a4,a0
    8000040e:	8832                	mv	a6,a2
    80000410:	367d                	addiw	a2,a2,-1
    80000412:	01005963          	blez	a6,80000424 <strncpy+0x1e>
    80000416:	0705                	addi	a4,a4,1
    80000418:	0005c783          	lbu	a5,0(a1)
    8000041c:	fef70fa3          	sb	a5,-1(a4)
    80000420:	0585                	addi	a1,a1,1
    80000422:	f7f5                	bnez	a5,8000040e <strncpy+0x8>
    ;
  while(n-- > 0)
    80000424:	86ba                	mv	a3,a4
    80000426:	00c05c63          	blez	a2,8000043e <strncpy+0x38>
    *s++ = 0;
    8000042a:	0685                	addi	a3,a3,1
    8000042c:	fe068fa3          	sb	zero,-1(a3)
  while(n-- > 0)
    80000430:	40d707bb          	subw	a5,a4,a3
    80000434:	37fd                	addiw	a5,a5,-1
    80000436:	010787bb          	addw	a5,a5,a6
    8000043a:	fef048e3          	bgtz	a5,8000042a <strncpy+0x24>
  return os;
}
    8000043e:	6422                	ld	s0,8(sp)
    80000440:	0141                	addi	sp,sp,16
    80000442:	8082                	ret

0000000080000444 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000444:	1141                	addi	sp,sp,-16
    80000446:	e422                	sd	s0,8(sp)
    80000448:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    8000044a:	02c05363          	blez	a2,80000470 <safestrcpy+0x2c>
    8000044e:	fff6069b          	addiw	a3,a2,-1
    80000452:	1682                	slli	a3,a3,0x20
    80000454:	9281                	srli	a3,a3,0x20
    80000456:	96ae                	add	a3,a3,a1
    80000458:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    8000045a:	00d58963          	beq	a1,a3,8000046c <safestrcpy+0x28>
    8000045e:	0585                	addi	a1,a1,1
    80000460:	0785                	addi	a5,a5,1
    80000462:	fff5c703          	lbu	a4,-1(a1)
    80000466:	fee78fa3          	sb	a4,-1(a5)
    8000046a:	fb65                	bnez	a4,8000045a <safestrcpy+0x16>
    ;
  *s = 0;
    8000046c:	00078023          	sb	zero,0(a5)
  return os;
}
    80000470:	6422                	ld	s0,8(sp)
    80000472:	0141                	addi	sp,sp,16
    80000474:	8082                	ret

0000000080000476 <strlen>:

int
strlen(const char *s)
{
    80000476:	1141                	addi	sp,sp,-16
    80000478:	e422                	sd	s0,8(sp)
    8000047a:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    8000047c:	00054783          	lbu	a5,0(a0)
    80000480:	cf91                	beqz	a5,8000049c <strlen+0x26>
    80000482:	0505                	addi	a0,a0,1
    80000484:	87aa                	mv	a5,a0
    80000486:	4685                	li	a3,1
    80000488:	9e89                	subw	a3,a3,a0
    8000048a:	00f6853b          	addw	a0,a3,a5
    8000048e:	0785                	addi	a5,a5,1
    80000490:	fff7c703          	lbu	a4,-1(a5)
    80000494:	fb7d                	bnez	a4,8000048a <strlen+0x14>
    ;
  return n;
}
    80000496:	6422                	ld	s0,8(sp)
    80000498:	0141                	addi	sp,sp,16
    8000049a:	8082                	ret
  for(n = 0; s[n]; n++)
    8000049c:	4501                	li	a0,0
    8000049e:	bfe5                	j	80000496 <strlen+0x20>

00000000800004a0 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    800004a0:	1141                	addi	sp,sp,-16
    800004a2:	e406                	sd	ra,8(sp)
    800004a4:	e022                	sd	s0,0(sp)
    800004a6:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    800004a8:	00001097          	auipc	ra,0x1
    800004ac:	b14080e7          	jalr	-1260(ra) # 80000fbc <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    800004b0:	00009717          	auipc	a4,0x9
    800004b4:	b5070713          	addi	a4,a4,-1200 # 80009000 <started>
  if(cpuid() == 0){
    800004b8:	c139                	beqz	a0,800004fe <main+0x5e>
    while(started == 0)
    800004ba:	431c                	lw	a5,0(a4)
    800004bc:	2781                	sext.w	a5,a5
    800004be:	dff5                	beqz	a5,800004ba <main+0x1a>
      ;
    __sync_synchronize();
    800004c0:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    800004c4:	00001097          	auipc	ra,0x1
    800004c8:	af8080e7          	jalr	-1288(ra) # 80000fbc <cpuid>
    800004cc:	85aa                	mv	a1,a0
    800004ce:	00008517          	auipc	a0,0x8
    800004d2:	b6a50513          	addi	a0,a0,-1174 # 80008038 <etext+0x38>
    800004d6:	00006097          	auipc	ra,0x6
    800004da:	844080e7          	jalr	-1980(ra) # 80005d1a <printf>
    kvminithart();    // turn on paging
    800004de:	00000097          	auipc	ra,0x0
    800004e2:	0d8080e7          	jalr	216(ra) # 800005b6 <kvminithart>
    trapinithart();   // install kernel trap vector
    800004e6:	00001097          	auipc	ra,0x1
    800004ea:	758080e7          	jalr	1880(ra) # 80001c3e <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    800004ee:	00005097          	auipc	ra,0x5
    800004f2:	d12080e7          	jalr	-750(ra) # 80005200 <plicinithart>
  }

  scheduler();        
    800004f6:	00001097          	auipc	ra,0x1
    800004fa:	004080e7          	jalr	4(ra) # 800014fa <scheduler>
    consoleinit();
    800004fe:	00005097          	auipc	ra,0x5
    80000502:	6e2080e7          	jalr	1762(ra) # 80005be0 <consoleinit>
    printfinit();
    80000506:	00006097          	auipc	ra,0x6
    8000050a:	9f4080e7          	jalr	-1548(ra) # 80005efa <printfinit>
    printf("\n");
    8000050e:	00008517          	auipc	a0,0x8
    80000512:	b3a50513          	addi	a0,a0,-1222 # 80008048 <etext+0x48>
    80000516:	00006097          	auipc	ra,0x6
    8000051a:	804080e7          	jalr	-2044(ra) # 80005d1a <printf>
    printf("xv6 kernel is booting\n");
    8000051e:	00008517          	auipc	a0,0x8
    80000522:	b0250513          	addi	a0,a0,-1278 # 80008020 <etext+0x20>
    80000526:	00005097          	auipc	ra,0x5
    8000052a:	7f4080e7          	jalr	2036(ra) # 80005d1a <printf>
    printf("\n");
    8000052e:	00008517          	auipc	a0,0x8
    80000532:	b1a50513          	addi	a0,a0,-1254 # 80008048 <etext+0x48>
    80000536:	00005097          	auipc	ra,0x5
    8000053a:	7e4080e7          	jalr	2020(ra) # 80005d1a <printf>
    kinit();         // physical page allocator
    8000053e:	00000097          	auipc	ra,0x0
    80000542:	bc8080e7          	jalr	-1080(ra) # 80000106 <kinit>
    kvminit();       // create kernel page table
    80000546:	00000097          	auipc	ra,0x0
    8000054a:	322080e7          	jalr	802(ra) # 80000868 <kvminit>
    kvminithart();   // turn on paging
    8000054e:	00000097          	auipc	ra,0x0
    80000552:	068080e7          	jalr	104(ra) # 800005b6 <kvminithart>
    procinit();      // process table
    80000556:	00001097          	auipc	ra,0x1
    8000055a:	9b6080e7          	jalr	-1610(ra) # 80000f0c <procinit>
    trapinit();      // trap vectors
    8000055e:	00001097          	auipc	ra,0x1
    80000562:	6b8080e7          	jalr	1720(ra) # 80001c16 <trapinit>
    trapinithart();  // install kernel trap vector
    80000566:	00001097          	auipc	ra,0x1
    8000056a:	6d8080e7          	jalr	1752(ra) # 80001c3e <trapinithart>
    plicinit();      // set up interrupt controller
    8000056e:	00005097          	auipc	ra,0x5
    80000572:	c7c080e7          	jalr	-900(ra) # 800051ea <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000576:	00005097          	auipc	ra,0x5
    8000057a:	c8a080e7          	jalr	-886(ra) # 80005200 <plicinithart>
    binit();         // buffer cache
    8000057e:	00002097          	auipc	ra,0x2
    80000582:	e4a080e7          	jalr	-438(ra) # 800023c8 <binit>
    iinit();         // inode table
    80000586:	00002097          	auipc	ra,0x2
    8000058a:	4d8080e7          	jalr	1240(ra) # 80002a5e <iinit>
    fileinit();      // file table
    8000058e:	00003097          	auipc	ra,0x3
    80000592:	48a080e7          	jalr	1162(ra) # 80003a18 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000596:	00005097          	auipc	ra,0x5
    8000059a:	d8a080e7          	jalr	-630(ra) # 80005320 <virtio_disk_init>
    userinit();      // first user process
    8000059e:	00001097          	auipc	ra,0x1
    800005a2:	d22080e7          	jalr	-734(ra) # 800012c0 <userinit>
    __sync_synchronize();
    800005a6:	0ff0000f          	fence
    started = 1;
    800005aa:	4785                	li	a5,1
    800005ac:	00009717          	auipc	a4,0x9
    800005b0:	a4f72a23          	sw	a5,-1452(a4) # 80009000 <started>
    800005b4:	b789                	j	800004f6 <main+0x56>

00000000800005b6 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    800005b6:	1141                	addi	sp,sp,-16
    800005b8:	e422                	sd	s0,8(sp)
    800005ba:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kernel_pagetable));
    800005bc:	00009797          	auipc	a5,0x9
    800005c0:	a4c7b783          	ld	a5,-1460(a5) # 80009008 <kernel_pagetable>
    800005c4:	83b1                	srli	a5,a5,0xc
    800005c6:	577d                	li	a4,-1
    800005c8:	177e                	slli	a4,a4,0x3f
    800005ca:	8fd9                	or	a5,a5,a4
// supervisor address translation and protection;
// holds the address of the page table.
static inline void 
w_satp(uint64 x)
{
  asm volatile("csrw satp, %0" : : "r" (x));
    800005cc:	18079073          	csrw	satp,a5
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    800005d0:	12000073          	sfence.vma
  sfence_vma();
}
    800005d4:	6422                	ld	s0,8(sp)
    800005d6:	0141                	addi	sp,sp,16
    800005d8:	8082                	ret

00000000800005da <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    800005da:	7139                	addi	sp,sp,-64
    800005dc:	fc06                	sd	ra,56(sp)
    800005de:	f822                	sd	s0,48(sp)
    800005e0:	f426                	sd	s1,40(sp)
    800005e2:	f04a                	sd	s2,32(sp)
    800005e4:	ec4e                	sd	s3,24(sp)
    800005e6:	e852                	sd	s4,16(sp)
    800005e8:	e456                	sd	s5,8(sp)
    800005ea:	e05a                	sd	s6,0(sp)
    800005ec:	0080                	addi	s0,sp,64
    800005ee:	84aa                	mv	s1,a0
    800005f0:	89ae                	mv	s3,a1
    800005f2:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    800005f4:	57fd                	li	a5,-1
    800005f6:	83e9                	srli	a5,a5,0x1a
    800005f8:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    800005fa:	4b31                	li	s6,12
  if(va >= MAXVA)
    800005fc:	04b7f263          	bgeu	a5,a1,80000640 <walk+0x66>
    panic("walk");
    80000600:	00008517          	auipc	a0,0x8
    80000604:	a5050513          	addi	a0,a0,-1456 # 80008050 <etext+0x50>
    80000608:	00005097          	auipc	ra,0x5
    8000060c:	6c8080e7          	jalr	1736(ra) # 80005cd0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000610:	060a8663          	beqz	s5,8000067c <walk+0xa2>
    80000614:	00000097          	auipc	ra,0x0
    80000618:	b44080e7          	jalr	-1212(ra) # 80000158 <kalloc>
    8000061c:	84aa                	mv	s1,a0
    8000061e:	c529                	beqz	a0,80000668 <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000620:	6605                	lui	a2,0x1
    80000622:	4581                	li	a1,0
    80000624:	00000097          	auipc	ra,0x0
    80000628:	cd6080e7          	jalr	-810(ra) # 800002fa <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000062c:	00c4d793          	srli	a5,s1,0xc
    80000630:	07aa                	slli	a5,a5,0xa
    80000632:	0017e793          	ori	a5,a5,1
    80000636:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    8000063a:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7fdb8db7>
    8000063c:	036a0063          	beq	s4,s6,8000065c <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    80000640:	0149d933          	srl	s2,s3,s4
    80000644:	1ff97913          	andi	s2,s2,511
    80000648:	090e                	slli	s2,s2,0x3
    8000064a:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    8000064c:	00093483          	ld	s1,0(s2)
    80000650:	0014f793          	andi	a5,s1,1
    80000654:	dfd5                	beqz	a5,80000610 <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000656:	80a9                	srli	s1,s1,0xa
    80000658:	04b2                	slli	s1,s1,0xc
    8000065a:	b7c5                	j	8000063a <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    8000065c:	00c9d513          	srli	a0,s3,0xc
    80000660:	1ff57513          	andi	a0,a0,511
    80000664:	050e                	slli	a0,a0,0x3
    80000666:	9526                	add	a0,a0,s1
}
    80000668:	70e2                	ld	ra,56(sp)
    8000066a:	7442                	ld	s0,48(sp)
    8000066c:	74a2                	ld	s1,40(sp)
    8000066e:	7902                	ld	s2,32(sp)
    80000670:	69e2                	ld	s3,24(sp)
    80000672:	6a42                	ld	s4,16(sp)
    80000674:	6aa2                	ld	s5,8(sp)
    80000676:	6b02                	ld	s6,0(sp)
    80000678:	6121                	addi	sp,sp,64
    8000067a:	8082                	ret
        return 0;
    8000067c:	4501                	li	a0,0
    8000067e:	b7ed                	j	80000668 <walk+0x8e>

0000000080000680 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000680:	57fd                	li	a5,-1
    80000682:	83e9                	srli	a5,a5,0x1a
    80000684:	00b7f463          	bgeu	a5,a1,8000068c <walkaddr+0xc>
    return 0;
    80000688:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    8000068a:	8082                	ret
{
    8000068c:	1141                	addi	sp,sp,-16
    8000068e:	e406                	sd	ra,8(sp)
    80000690:	e022                	sd	s0,0(sp)
    80000692:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000694:	4601                	li	a2,0
    80000696:	00000097          	auipc	ra,0x0
    8000069a:	f44080e7          	jalr	-188(ra) # 800005da <walk>
  if(pte == 0)
    8000069e:	c105                	beqz	a0,800006be <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    800006a0:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800006a2:	0117f693          	andi	a3,a5,17
    800006a6:	4745                	li	a4,17
    return 0;
    800006a8:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    800006aa:	00e68663          	beq	a3,a4,800006b6 <walkaddr+0x36>
}
    800006ae:	60a2                	ld	ra,8(sp)
    800006b0:	6402                	ld	s0,0(sp)
    800006b2:	0141                	addi	sp,sp,16
    800006b4:	8082                	ret
  pa = PTE2PA(*pte);
    800006b6:	83a9                	srli	a5,a5,0xa
    800006b8:	00c79513          	slli	a0,a5,0xc
  return pa;
    800006bc:	bfcd                	j	800006ae <walkaddr+0x2e>
    return 0;
    800006be:	4501                	li	a0,0
    800006c0:	b7fd                	j	800006ae <walkaddr+0x2e>

00000000800006c2 <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800006c2:	715d                	addi	sp,sp,-80
    800006c4:	e486                	sd	ra,72(sp)
    800006c6:	e0a2                	sd	s0,64(sp)
    800006c8:	fc26                	sd	s1,56(sp)
    800006ca:	f84a                	sd	s2,48(sp)
    800006cc:	f44e                	sd	s3,40(sp)
    800006ce:	f052                	sd	s4,32(sp)
    800006d0:	ec56                	sd	s5,24(sp)
    800006d2:	e85a                	sd	s6,16(sp)
    800006d4:	e45e                	sd	s7,8(sp)
    800006d6:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if(size == 0)
    800006d8:	c639                	beqz	a2,80000726 <mappages+0x64>
    800006da:	8aaa                	mv	s5,a0
    800006dc:	8b3a                	mv	s6,a4
    panic("mappages: size");
  
  a = PGROUNDDOWN(va);
    800006de:	777d                	lui	a4,0xfffff
    800006e0:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    800006e4:	fff58993          	addi	s3,a1,-1
    800006e8:	99b2                	add	s3,s3,a2
    800006ea:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    800006ee:	893e                	mv	s2,a5
    800006f0:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800006f4:	6b85                	lui	s7,0x1
    800006f6:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    800006fa:	4605                	li	a2,1
    800006fc:	85ca                	mv	a1,s2
    800006fe:	8556                	mv	a0,s5
    80000700:	00000097          	auipc	ra,0x0
    80000704:	eda080e7          	jalr	-294(ra) # 800005da <walk>
    80000708:	cd1d                	beqz	a0,80000746 <mappages+0x84>
    if(*pte & PTE_V)
    8000070a:	611c                	ld	a5,0(a0)
    8000070c:	8b85                	andi	a5,a5,1
    8000070e:	e785                	bnez	a5,80000736 <mappages+0x74>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80000710:	80b1                	srli	s1,s1,0xc
    80000712:	04aa                	slli	s1,s1,0xa
    80000714:	0164e4b3          	or	s1,s1,s6
    80000718:	0014e493          	ori	s1,s1,1
    8000071c:	e104                	sd	s1,0(a0)
    if(a == last)
    8000071e:	05390063          	beq	s2,s3,8000075e <mappages+0x9c>
    a += PGSIZE;
    80000722:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80000724:	bfc9                	j	800006f6 <mappages+0x34>
    panic("mappages: size");
    80000726:	00008517          	auipc	a0,0x8
    8000072a:	93250513          	addi	a0,a0,-1742 # 80008058 <etext+0x58>
    8000072e:	00005097          	auipc	ra,0x5
    80000732:	5a2080e7          	jalr	1442(ra) # 80005cd0 <panic>
      panic("mappages: remap");
    80000736:	00008517          	auipc	a0,0x8
    8000073a:	93250513          	addi	a0,a0,-1742 # 80008068 <etext+0x68>
    8000073e:	00005097          	auipc	ra,0x5
    80000742:	592080e7          	jalr	1426(ra) # 80005cd0 <panic>
      return -1;
    80000746:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80000748:	60a6                	ld	ra,72(sp)
    8000074a:	6406                	ld	s0,64(sp)
    8000074c:	74e2                	ld	s1,56(sp)
    8000074e:	7942                	ld	s2,48(sp)
    80000750:	79a2                	ld	s3,40(sp)
    80000752:	7a02                	ld	s4,32(sp)
    80000754:	6ae2                	ld	s5,24(sp)
    80000756:	6b42                	ld	s6,16(sp)
    80000758:	6ba2                	ld	s7,8(sp)
    8000075a:	6161                	addi	sp,sp,80
    8000075c:	8082                	ret
  return 0;
    8000075e:	4501                	li	a0,0
    80000760:	b7e5                	j	80000748 <mappages+0x86>

0000000080000762 <kvmmap>:
{
    80000762:	1141                	addi	sp,sp,-16
    80000764:	e406                	sd	ra,8(sp)
    80000766:	e022                	sd	s0,0(sp)
    80000768:	0800                	addi	s0,sp,16
    8000076a:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000076c:	86b2                	mv	a3,a2
    8000076e:	863e                	mv	a2,a5
    80000770:	00000097          	auipc	ra,0x0
    80000774:	f52080e7          	jalr	-174(ra) # 800006c2 <mappages>
    80000778:	e509                	bnez	a0,80000782 <kvmmap+0x20>
}
    8000077a:	60a2                	ld	ra,8(sp)
    8000077c:	6402                	ld	s0,0(sp)
    8000077e:	0141                	addi	sp,sp,16
    80000780:	8082                	ret
    panic("kvmmap");
    80000782:	00008517          	auipc	a0,0x8
    80000786:	8f650513          	addi	a0,a0,-1802 # 80008078 <etext+0x78>
    8000078a:	00005097          	auipc	ra,0x5
    8000078e:	546080e7          	jalr	1350(ra) # 80005cd0 <panic>

0000000080000792 <kvmmake>:
{
    80000792:	1101                	addi	sp,sp,-32
    80000794:	ec06                	sd	ra,24(sp)
    80000796:	e822                	sd	s0,16(sp)
    80000798:	e426                	sd	s1,8(sp)
    8000079a:	e04a                	sd	s2,0(sp)
    8000079c:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    8000079e:	00000097          	auipc	ra,0x0
    800007a2:	9ba080e7          	jalr	-1606(ra) # 80000158 <kalloc>
    800007a6:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800007a8:	6605                	lui	a2,0x1
    800007aa:	4581                	li	a1,0
    800007ac:	00000097          	auipc	ra,0x0
    800007b0:	b4e080e7          	jalr	-1202(ra) # 800002fa <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800007b4:	4719                	li	a4,6
    800007b6:	6685                	lui	a3,0x1
    800007b8:	10000637          	lui	a2,0x10000
    800007bc:	100005b7          	lui	a1,0x10000
    800007c0:	8526                	mv	a0,s1
    800007c2:	00000097          	auipc	ra,0x0
    800007c6:	fa0080e7          	jalr	-96(ra) # 80000762 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800007ca:	4719                	li	a4,6
    800007cc:	6685                	lui	a3,0x1
    800007ce:	10001637          	lui	a2,0x10001
    800007d2:	100015b7          	lui	a1,0x10001
    800007d6:	8526                	mv	a0,s1
    800007d8:	00000097          	auipc	ra,0x0
    800007dc:	f8a080e7          	jalr	-118(ra) # 80000762 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    800007e0:	4719                	li	a4,6
    800007e2:	004006b7          	lui	a3,0x400
    800007e6:	0c000637          	lui	a2,0xc000
    800007ea:	0c0005b7          	lui	a1,0xc000
    800007ee:	8526                	mv	a0,s1
    800007f0:	00000097          	auipc	ra,0x0
    800007f4:	f72080e7          	jalr	-142(ra) # 80000762 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800007f8:	00008917          	auipc	s2,0x8
    800007fc:	80890913          	addi	s2,s2,-2040 # 80008000 <etext>
    80000800:	4729                	li	a4,10
    80000802:	80007697          	auipc	a3,0x80007
    80000806:	7fe68693          	addi	a3,a3,2046 # 8000 <_entry-0x7fff8000>
    8000080a:	4605                	li	a2,1
    8000080c:	067e                	slli	a2,a2,0x1f
    8000080e:	85b2                	mv	a1,a2
    80000810:	8526                	mv	a0,s1
    80000812:	00000097          	auipc	ra,0x0
    80000816:	f50080e7          	jalr	-176(ra) # 80000762 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000081a:	4719                	li	a4,6
    8000081c:	46c5                	li	a3,17
    8000081e:	06ee                	slli	a3,a3,0x1b
    80000820:	412686b3          	sub	a3,a3,s2
    80000824:	864a                	mv	a2,s2
    80000826:	85ca                	mv	a1,s2
    80000828:	8526                	mv	a0,s1
    8000082a:	00000097          	auipc	ra,0x0
    8000082e:	f38080e7          	jalr	-200(ra) # 80000762 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80000832:	4729                	li	a4,10
    80000834:	6685                	lui	a3,0x1
    80000836:	00006617          	auipc	a2,0x6
    8000083a:	7ca60613          	addi	a2,a2,1994 # 80007000 <_trampoline>
    8000083e:	040005b7          	lui	a1,0x4000
    80000842:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000844:	05b2                	slli	a1,a1,0xc
    80000846:	8526                	mv	a0,s1
    80000848:	00000097          	auipc	ra,0x0
    8000084c:	f1a080e7          	jalr	-230(ra) # 80000762 <kvmmap>
  proc_mapstacks(kpgtbl);
    80000850:	8526                	mv	a0,s1
    80000852:	00000097          	auipc	ra,0x0
    80000856:	624080e7          	jalr	1572(ra) # 80000e76 <proc_mapstacks>
}
    8000085a:	8526                	mv	a0,s1
    8000085c:	60e2                	ld	ra,24(sp)
    8000085e:	6442                	ld	s0,16(sp)
    80000860:	64a2                	ld	s1,8(sp)
    80000862:	6902                	ld	s2,0(sp)
    80000864:	6105                	addi	sp,sp,32
    80000866:	8082                	ret

0000000080000868 <kvminit>:
{
    80000868:	1141                	addi	sp,sp,-16
    8000086a:	e406                	sd	ra,8(sp)
    8000086c:	e022                	sd	s0,0(sp)
    8000086e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80000870:	00000097          	auipc	ra,0x0
    80000874:	f22080e7          	jalr	-222(ra) # 80000792 <kvmmake>
    80000878:	00008797          	auipc	a5,0x8
    8000087c:	78a7b823          	sd	a0,1936(a5) # 80009008 <kernel_pagetable>
}
    80000880:	60a2                	ld	ra,8(sp)
    80000882:	6402                	ld	s0,0(sp)
    80000884:	0141                	addi	sp,sp,16
    80000886:	8082                	ret

0000000080000888 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80000888:	715d                	addi	sp,sp,-80
    8000088a:	e486                	sd	ra,72(sp)
    8000088c:	e0a2                	sd	s0,64(sp)
    8000088e:	fc26                	sd	s1,56(sp)
    80000890:	f84a                	sd	s2,48(sp)
    80000892:	f44e                	sd	s3,40(sp)
    80000894:	f052                	sd	s4,32(sp)
    80000896:	ec56                	sd	s5,24(sp)
    80000898:	e85a                	sd	s6,16(sp)
    8000089a:	e45e                	sd	s7,8(sp)
    8000089c:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000089e:	03459793          	slli	a5,a1,0x34
    800008a2:	e795                	bnez	a5,800008ce <uvmunmap+0x46>
    800008a4:	8a2a                	mv	s4,a0
    800008a6:	892e                	mv	s2,a1
    800008a8:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800008aa:	0632                	slli	a2,a2,0xc
    800008ac:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    800008b0:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800008b2:	6b05                	lui	s6,0x1
    800008b4:	0735e263          	bltu	a1,s3,80000918 <uvmunmap+0x90>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    800008b8:	60a6                	ld	ra,72(sp)
    800008ba:	6406                	ld	s0,64(sp)
    800008bc:	74e2                	ld	s1,56(sp)
    800008be:	7942                	ld	s2,48(sp)
    800008c0:	79a2                	ld	s3,40(sp)
    800008c2:	7a02                	ld	s4,32(sp)
    800008c4:	6ae2                	ld	s5,24(sp)
    800008c6:	6b42                	ld	s6,16(sp)
    800008c8:	6ba2                	ld	s7,8(sp)
    800008ca:	6161                	addi	sp,sp,80
    800008cc:	8082                	ret
    panic("uvmunmap: not aligned");
    800008ce:	00007517          	auipc	a0,0x7
    800008d2:	7b250513          	addi	a0,a0,1970 # 80008080 <etext+0x80>
    800008d6:	00005097          	auipc	ra,0x5
    800008da:	3fa080e7          	jalr	1018(ra) # 80005cd0 <panic>
      panic("uvmunmap: walk");
    800008de:	00007517          	auipc	a0,0x7
    800008e2:	7ba50513          	addi	a0,a0,1978 # 80008098 <etext+0x98>
    800008e6:	00005097          	auipc	ra,0x5
    800008ea:	3ea080e7          	jalr	1002(ra) # 80005cd0 <panic>
      panic("uvmunmap: not mapped");
    800008ee:	00007517          	auipc	a0,0x7
    800008f2:	7ba50513          	addi	a0,a0,1978 # 800080a8 <etext+0xa8>
    800008f6:	00005097          	auipc	ra,0x5
    800008fa:	3da080e7          	jalr	986(ra) # 80005cd0 <panic>
      panic("uvmunmap: not a leaf");
    800008fe:	00007517          	auipc	a0,0x7
    80000902:	7c250513          	addi	a0,a0,1986 # 800080c0 <etext+0xc0>
    80000906:	00005097          	auipc	ra,0x5
    8000090a:	3ca080e7          	jalr	970(ra) # 80005cd0 <panic>
    *pte = 0;
    8000090e:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80000912:	995a                	add	s2,s2,s6
    80000914:	fb3972e3          	bgeu	s2,s3,800008b8 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    80000918:	4601                	li	a2,0
    8000091a:	85ca                	mv	a1,s2
    8000091c:	8552                	mv	a0,s4
    8000091e:	00000097          	auipc	ra,0x0
    80000922:	cbc080e7          	jalr	-836(ra) # 800005da <walk>
    80000926:	84aa                	mv	s1,a0
    80000928:	d95d                	beqz	a0,800008de <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    8000092a:	6108                	ld	a0,0(a0)
    8000092c:	00157793          	andi	a5,a0,1
    80000930:	dfdd                	beqz	a5,800008ee <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    80000932:	3ff57793          	andi	a5,a0,1023
    80000936:	fd7784e3          	beq	a5,s7,800008fe <uvmunmap+0x76>
    if(do_free){
    8000093a:	fc0a8ae3          	beqz	s5,8000090e <uvmunmap+0x86>
      uint64 pa = PTE2PA(*pte);
    8000093e:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80000940:	0532                	slli	a0,a0,0xc
    80000942:	fffff097          	auipc	ra,0xfffff
    80000946:	6da080e7          	jalr	1754(ra) # 8000001c <kfree>
    8000094a:	b7d1                	j	8000090e <uvmunmap+0x86>

000000008000094c <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000094c:	1101                	addi	sp,sp,-32
    8000094e:	ec06                	sd	ra,24(sp)
    80000950:	e822                	sd	s0,16(sp)
    80000952:	e426                	sd	s1,8(sp)
    80000954:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80000956:	00000097          	auipc	ra,0x0
    8000095a:	802080e7          	jalr	-2046(ra) # 80000158 <kalloc>
    8000095e:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80000960:	c519                	beqz	a0,8000096e <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80000962:	6605                	lui	a2,0x1
    80000964:	4581                	li	a1,0
    80000966:	00000097          	auipc	ra,0x0
    8000096a:	994080e7          	jalr	-1644(ra) # 800002fa <memset>
  return pagetable;
}
    8000096e:	8526                	mv	a0,s1
    80000970:	60e2                	ld	ra,24(sp)
    80000972:	6442                	ld	s0,16(sp)
    80000974:	64a2                	ld	s1,8(sp)
    80000976:	6105                	addi	sp,sp,32
    80000978:	8082                	ret

000000008000097a <uvminit>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvminit(pagetable_t pagetable, uchar *src, uint sz)
{
    8000097a:	7179                	addi	sp,sp,-48
    8000097c:	f406                	sd	ra,40(sp)
    8000097e:	f022                	sd	s0,32(sp)
    80000980:	ec26                	sd	s1,24(sp)
    80000982:	e84a                	sd	s2,16(sp)
    80000984:	e44e                	sd	s3,8(sp)
    80000986:	e052                	sd	s4,0(sp)
    80000988:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    8000098a:	6785                	lui	a5,0x1
    8000098c:	04f67863          	bgeu	a2,a5,800009dc <uvminit+0x62>
    80000990:	8a2a                	mv	s4,a0
    80000992:	89ae                	mv	s3,a1
    80000994:	84b2                	mv	s1,a2
    panic("inituvm: more than a page");
  mem = kalloc();
    80000996:	fffff097          	auipc	ra,0xfffff
    8000099a:	7c2080e7          	jalr	1986(ra) # 80000158 <kalloc>
    8000099e:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    800009a0:	6605                	lui	a2,0x1
    800009a2:	4581                	li	a1,0
    800009a4:	00000097          	auipc	ra,0x0
    800009a8:	956080e7          	jalr	-1706(ra) # 800002fa <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    800009ac:	4779                	li	a4,30
    800009ae:	86ca                	mv	a3,s2
    800009b0:	6605                	lui	a2,0x1
    800009b2:	4581                	li	a1,0
    800009b4:	8552                	mv	a0,s4
    800009b6:	00000097          	auipc	ra,0x0
    800009ba:	d0c080e7          	jalr	-756(ra) # 800006c2 <mappages>
  memmove(mem, src, sz);
    800009be:	8626                	mv	a2,s1
    800009c0:	85ce                	mv	a1,s3
    800009c2:	854a                	mv	a0,s2
    800009c4:	00000097          	auipc	ra,0x0
    800009c8:	992080e7          	jalr	-1646(ra) # 80000356 <memmove>
}
    800009cc:	70a2                	ld	ra,40(sp)
    800009ce:	7402                	ld	s0,32(sp)
    800009d0:	64e2                	ld	s1,24(sp)
    800009d2:	6942                	ld	s2,16(sp)
    800009d4:	69a2                	ld	s3,8(sp)
    800009d6:	6a02                	ld	s4,0(sp)
    800009d8:	6145                	addi	sp,sp,48
    800009da:	8082                	ret
    panic("inituvm: more than a page");
    800009dc:	00007517          	auipc	a0,0x7
    800009e0:	6fc50513          	addi	a0,a0,1788 # 800080d8 <etext+0xd8>
    800009e4:	00005097          	auipc	ra,0x5
    800009e8:	2ec080e7          	jalr	748(ra) # 80005cd0 <panic>

00000000800009ec <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800009ec:	1101                	addi	sp,sp,-32
    800009ee:	ec06                	sd	ra,24(sp)
    800009f0:	e822                	sd	s0,16(sp)
    800009f2:	e426                	sd	s1,8(sp)
    800009f4:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800009f6:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800009f8:	00b67d63          	bgeu	a2,a1,80000a12 <uvmdealloc+0x26>
    800009fc:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800009fe:	6785                	lui	a5,0x1
    80000a00:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000a02:	00f60733          	add	a4,a2,a5
    80000a06:	76fd                	lui	a3,0xfffff
    80000a08:	8f75                	and	a4,a4,a3
    80000a0a:	97ae                	add	a5,a5,a1
    80000a0c:	8ff5                	and	a5,a5,a3
    80000a0e:	00f76863          	bltu	a4,a5,80000a1e <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80000a12:	8526                	mv	a0,s1
    80000a14:	60e2                	ld	ra,24(sp)
    80000a16:	6442                	ld	s0,16(sp)
    80000a18:	64a2                	ld	s1,8(sp)
    80000a1a:	6105                	addi	sp,sp,32
    80000a1c:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80000a1e:	8f99                	sub	a5,a5,a4
    80000a20:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80000a22:	4685                	li	a3,1
    80000a24:	0007861b          	sext.w	a2,a5
    80000a28:	85ba                	mv	a1,a4
    80000a2a:	00000097          	auipc	ra,0x0
    80000a2e:	e5e080e7          	jalr	-418(ra) # 80000888 <uvmunmap>
    80000a32:	b7c5                	j	80000a12 <uvmdealloc+0x26>

0000000080000a34 <uvmalloc>:
  if(newsz < oldsz)
    80000a34:	0ab66163          	bltu	a2,a1,80000ad6 <uvmalloc+0xa2>
{
    80000a38:	7139                	addi	sp,sp,-64
    80000a3a:	fc06                	sd	ra,56(sp)
    80000a3c:	f822                	sd	s0,48(sp)
    80000a3e:	f426                	sd	s1,40(sp)
    80000a40:	f04a                	sd	s2,32(sp)
    80000a42:	ec4e                	sd	s3,24(sp)
    80000a44:	e852                	sd	s4,16(sp)
    80000a46:	e456                	sd	s5,8(sp)
    80000a48:	0080                	addi	s0,sp,64
    80000a4a:	8aaa                	mv	s5,a0
    80000a4c:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80000a4e:	6785                	lui	a5,0x1
    80000a50:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000a52:	95be                	add	a1,a1,a5
    80000a54:	77fd                	lui	a5,0xfffff
    80000a56:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    80000a5a:	08c9f063          	bgeu	s3,a2,80000ada <uvmalloc+0xa6>
    80000a5e:	894e                	mv	s2,s3
    mem = kalloc();
    80000a60:	fffff097          	auipc	ra,0xfffff
    80000a64:	6f8080e7          	jalr	1784(ra) # 80000158 <kalloc>
    80000a68:	84aa                	mv	s1,a0
    if(mem == 0){
    80000a6a:	c51d                	beqz	a0,80000a98 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    80000a6c:	6605                	lui	a2,0x1
    80000a6e:	4581                	li	a1,0
    80000a70:	00000097          	auipc	ra,0x0
    80000a74:	88a080e7          	jalr	-1910(ra) # 800002fa <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_W|PTE_X|PTE_R|PTE_U) != 0){
    80000a78:	4779                	li	a4,30
    80000a7a:	86a6                	mv	a3,s1
    80000a7c:	6605                	lui	a2,0x1
    80000a7e:	85ca                	mv	a1,s2
    80000a80:	8556                	mv	a0,s5
    80000a82:	00000097          	auipc	ra,0x0
    80000a86:	c40080e7          	jalr	-960(ra) # 800006c2 <mappages>
    80000a8a:	e905                	bnez	a0,80000aba <uvmalloc+0x86>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80000a8c:	6785                	lui	a5,0x1
    80000a8e:	993e                	add	s2,s2,a5
    80000a90:	fd4968e3          	bltu	s2,s4,80000a60 <uvmalloc+0x2c>
  return newsz;
    80000a94:	8552                	mv	a0,s4
    80000a96:	a809                	j	80000aa8 <uvmalloc+0x74>
      uvmdealloc(pagetable, a, oldsz);
    80000a98:	864e                	mv	a2,s3
    80000a9a:	85ca                	mv	a1,s2
    80000a9c:	8556                	mv	a0,s5
    80000a9e:	00000097          	auipc	ra,0x0
    80000aa2:	f4e080e7          	jalr	-178(ra) # 800009ec <uvmdealloc>
      return 0;
    80000aa6:	4501                	li	a0,0
}
    80000aa8:	70e2                	ld	ra,56(sp)
    80000aaa:	7442                	ld	s0,48(sp)
    80000aac:	74a2                	ld	s1,40(sp)
    80000aae:	7902                	ld	s2,32(sp)
    80000ab0:	69e2                	ld	s3,24(sp)
    80000ab2:	6a42                	ld	s4,16(sp)
    80000ab4:	6aa2                	ld	s5,8(sp)
    80000ab6:	6121                	addi	sp,sp,64
    80000ab8:	8082                	ret
      kfree(mem);
    80000aba:	8526                	mv	a0,s1
    80000abc:	fffff097          	auipc	ra,0xfffff
    80000ac0:	560080e7          	jalr	1376(ra) # 8000001c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80000ac4:	864e                	mv	a2,s3
    80000ac6:	85ca                	mv	a1,s2
    80000ac8:	8556                	mv	a0,s5
    80000aca:	00000097          	auipc	ra,0x0
    80000ace:	f22080e7          	jalr	-222(ra) # 800009ec <uvmdealloc>
      return 0;
    80000ad2:	4501                	li	a0,0
    80000ad4:	bfd1                	j	80000aa8 <uvmalloc+0x74>
    return oldsz;
    80000ad6:	852e                	mv	a0,a1
}
    80000ad8:	8082                	ret
  return newsz;
    80000ada:	8532                	mv	a0,a2
    80000adc:	b7f1                	j	80000aa8 <uvmalloc+0x74>

0000000080000ade <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80000ade:	7179                	addi	sp,sp,-48
    80000ae0:	f406                	sd	ra,40(sp)
    80000ae2:	f022                	sd	s0,32(sp)
    80000ae4:	ec26                	sd	s1,24(sp)
    80000ae6:	e84a                	sd	s2,16(sp)
    80000ae8:	e44e                	sd	s3,8(sp)
    80000aea:	e052                	sd	s4,0(sp)
    80000aec:	1800                	addi	s0,sp,48
    80000aee:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80000af0:	84aa                	mv	s1,a0
    80000af2:	6905                	lui	s2,0x1
    80000af4:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80000af6:	4985                	li	s3,1
    80000af8:	a829                	j	80000b12 <freewalk+0x34>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80000afa:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80000afc:	00c79513          	slli	a0,a5,0xc
    80000b00:	00000097          	auipc	ra,0x0
    80000b04:	fde080e7          	jalr	-34(ra) # 80000ade <freewalk>
      pagetable[i] = 0;
    80000b08:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80000b0c:	04a1                	addi	s1,s1,8
    80000b0e:	03248163          	beq	s1,s2,80000b30 <freewalk+0x52>
    pte_t pte = pagetable[i];
    80000b12:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80000b14:	00f7f713          	andi	a4,a5,15
    80000b18:	ff3701e3          	beq	a4,s3,80000afa <freewalk+0x1c>
    } else if(pte & PTE_V){
    80000b1c:	8b85                	andi	a5,a5,1
    80000b1e:	d7fd                	beqz	a5,80000b0c <freewalk+0x2e>
      panic("freewalk: leaf");
    80000b20:	00007517          	auipc	a0,0x7
    80000b24:	5d850513          	addi	a0,a0,1496 # 800080f8 <etext+0xf8>
    80000b28:	00005097          	auipc	ra,0x5
    80000b2c:	1a8080e7          	jalr	424(ra) # 80005cd0 <panic>
    }
  }
  kfree((void*)pagetable);
    80000b30:	8552                	mv	a0,s4
    80000b32:	fffff097          	auipc	ra,0xfffff
    80000b36:	4ea080e7          	jalr	1258(ra) # 8000001c <kfree>
}
    80000b3a:	70a2                	ld	ra,40(sp)
    80000b3c:	7402                	ld	s0,32(sp)
    80000b3e:	64e2                	ld	s1,24(sp)
    80000b40:	6942                	ld	s2,16(sp)
    80000b42:	69a2                	ld	s3,8(sp)
    80000b44:	6a02                	ld	s4,0(sp)
    80000b46:	6145                	addi	sp,sp,48
    80000b48:	8082                	ret

0000000080000b4a <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80000b4a:	1101                	addi	sp,sp,-32
    80000b4c:	ec06                	sd	ra,24(sp)
    80000b4e:	e822                	sd	s0,16(sp)
    80000b50:	e426                	sd	s1,8(sp)
    80000b52:	1000                	addi	s0,sp,32
    80000b54:	84aa                	mv	s1,a0
  if(sz > 0)
    80000b56:	e999                	bnez	a1,80000b6c <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80000b58:	8526                	mv	a0,s1
    80000b5a:	00000097          	auipc	ra,0x0
    80000b5e:	f84080e7          	jalr	-124(ra) # 80000ade <freewalk>
}
    80000b62:	60e2                	ld	ra,24(sp)
    80000b64:	6442                	ld	s0,16(sp)
    80000b66:	64a2                	ld	s1,8(sp)
    80000b68:	6105                	addi	sp,sp,32
    80000b6a:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80000b6c:	6785                	lui	a5,0x1
    80000b6e:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000b70:	95be                	add	a1,a1,a5
    80000b72:	4685                	li	a3,1
    80000b74:	00c5d613          	srli	a2,a1,0xc
    80000b78:	4581                	li	a1,0
    80000b7a:	00000097          	auipc	ra,0x0
    80000b7e:	d0e080e7          	jalr	-754(ra) # 80000888 <uvmunmap>
    80000b82:	bfd9                	j	80000b58 <uvmfree+0xe>

0000000080000b84 <uvmcopy>:
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int
uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
    80000b84:	711d                	addi	sp,sp,-96
    80000b86:	ec86                	sd	ra,88(sp)
    80000b88:	e8a2                	sd	s0,80(sp)
    80000b8a:	e4a6                	sd	s1,72(sp)
    80000b8c:	e0ca                	sd	s2,64(sp)
    80000b8e:	fc4e                	sd	s3,56(sp)
    80000b90:	f852                	sd	s4,48(sp)
    80000b92:	f456                	sd	s5,40(sp)
    80000b94:	f05a                	sd	s6,32(sp)
    80000b96:	ec5e                	sd	s7,24(sp)
    80000b98:	e862                	sd	s8,16(sp)
    80000b9a:	e466                	sd	s9,8(sp)
    80000b9c:	e06a                	sd	s10,0(sp)
    80000b9e:	1080                	addi	s0,sp,96
  pte_t *pte;
  uint64 pa, i;
  uint flags;

  for(i = 0; i < sz; i += PGSIZE){
    80000ba0:	c261                	beqz	a2,80000c60 <uvmcopy+0xdc>
    80000ba2:	8caa                	mv	s9,a0
    80000ba4:	8c2e                	mv	s8,a1
    80000ba6:	8bb2                	mv	s7,a2
    80000ba8:	4981                	li	s3,0
    flags = PTE_FLAGS(*pte);
    flags = (flags | PTE_COW) & (~PTE_W); // Set COW and unset write permission.
    if(mappages(new, i, PGSIZE, pa, flags) != 0){
      goto err;
    }
    *pte = PA2PTE(pa) | flags;
    80000baa:	7d7d                	lui	s10,0xfffff
    80000bac:	002d5d13          	srli	s10,s10,0x2
    if((pte = walk(old, i, 0)) == 0)
    80000bb0:	4601                	li	a2,0
    80000bb2:	85ce                	mv	a1,s3
    80000bb4:	8566                	mv	a0,s9
    80000bb6:	00000097          	auipc	ra,0x0
    80000bba:	a24080e7          	jalr	-1500(ra) # 800005da <walk>
    80000bbe:	892a                	mv	s2,a0
    80000bc0:	c539                	beqz	a0,80000c0e <uvmcopy+0x8a>
    if((*pte & PTE_V) == 0)
    80000bc2:	6104                	ld	s1,0(a0)
    80000bc4:	0014f793          	andi	a5,s1,1
    80000bc8:	cbb9                	beqz	a5,80000c1e <uvmcopy+0x9a>
    pa = PTE2PA(*pte);
    80000bca:	00a4da13          	srli	s4,s1,0xa
    80000bce:	0a32                	slli	s4,s4,0xc
    flags = (flags | PTE_COW) & (~PTE_W); // Set COW and unset write permission.
    80000bd0:	3fb4f713          	andi	a4,s1,1019
    80000bd4:	10076b13          	ori	s6,a4,256
    if(mappages(new, i, PGSIZE, pa, flags) != 0){
    80000bd8:	875a                	mv	a4,s6
    80000bda:	86d2                	mv	a3,s4
    80000bdc:	6605                	lui	a2,0x1
    80000bde:	85ce                	mv	a1,s3
    80000be0:	8562                	mv	a0,s8
    80000be2:	00000097          	auipc	ra,0x0
    80000be6:	ae0080e7          	jalr	-1312(ra) # 800006c2 <mappages>
    80000bea:	8aaa                	mv	s5,a0
    80000bec:	e129                	bnez	a0,80000c2e <uvmcopy+0xaa>
    *pte = PA2PTE(pa) | flags;
    80000bee:	01a4f4b3          	and	s1,s1,s10
    80000bf2:	009b6b33          	or	s6,s6,s1
    80000bf6:	01693023          	sd	s6,0(s2) # 1000 <_entry-0x7ffff000>
    increment_reference_count((void *)pa);
    80000bfa:	8552                	mv	a0,s4
    80000bfc:	fffff097          	auipc	ra,0xfffff
    80000c00:	5ce080e7          	jalr	1486(ra) # 800001ca <increment_reference_count>
  for(i = 0; i < sz; i += PGSIZE){
    80000c04:	6785                	lui	a5,0x1
    80000c06:	99be                	add	s3,s3,a5
    80000c08:	fb79e4e3          	bltu	s3,s7,80000bb0 <uvmcopy+0x2c>
    80000c0c:	a81d                	j	80000c42 <uvmcopy+0xbe>
      panic("uvmcopy: pte should exist");
    80000c0e:	00007517          	auipc	a0,0x7
    80000c12:	4fa50513          	addi	a0,a0,1274 # 80008108 <etext+0x108>
    80000c16:	00005097          	auipc	ra,0x5
    80000c1a:	0ba080e7          	jalr	186(ra) # 80005cd0 <panic>
      panic("uvmcopy: page not present");
    80000c1e:	00007517          	auipc	a0,0x7
    80000c22:	50a50513          	addi	a0,a0,1290 # 80008128 <etext+0x128>
    80000c26:	00005097          	auipc	ra,0x5
    80000c2a:	0aa080e7          	jalr	170(ra) # 80005cd0 <panic>
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80000c2e:	4685                	li	a3,1
    80000c30:	00c9d613          	srli	a2,s3,0xc
    80000c34:	4581                	li	a1,0
    80000c36:	8562                	mv	a0,s8
    80000c38:	00000097          	auipc	ra,0x0
    80000c3c:	c50080e7          	jalr	-944(ra) # 80000888 <uvmunmap>
  return -1;
    80000c40:	5afd                	li	s5,-1
}
    80000c42:	8556                	mv	a0,s5
    80000c44:	60e6                	ld	ra,88(sp)
    80000c46:	6446                	ld	s0,80(sp)
    80000c48:	64a6                	ld	s1,72(sp)
    80000c4a:	6906                	ld	s2,64(sp)
    80000c4c:	79e2                	ld	s3,56(sp)
    80000c4e:	7a42                	ld	s4,48(sp)
    80000c50:	7aa2                	ld	s5,40(sp)
    80000c52:	7b02                	ld	s6,32(sp)
    80000c54:	6be2                	ld	s7,24(sp)
    80000c56:	6c42                	ld	s8,16(sp)
    80000c58:	6ca2                	ld	s9,8(sp)
    80000c5a:	6d02                	ld	s10,0(sp)
    80000c5c:	6125                	addi	sp,sp,96
    80000c5e:	8082                	ret
  return 0;
    80000c60:	4a81                	li	s5,0
    80000c62:	b7c5                	j	80000c42 <uvmcopy+0xbe>

0000000080000c64 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80000c64:	1141                	addi	sp,sp,-16
    80000c66:	e406                	sd	ra,8(sp)
    80000c68:	e022                	sd	s0,0(sp)
    80000c6a:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80000c6c:	4601                	li	a2,0
    80000c6e:	00000097          	auipc	ra,0x0
    80000c72:	96c080e7          	jalr	-1684(ra) # 800005da <walk>
  if(pte == 0)
    80000c76:	c901                	beqz	a0,80000c86 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80000c78:	611c                	ld	a5,0(a0)
    80000c7a:	9bbd                	andi	a5,a5,-17
    80000c7c:	e11c                	sd	a5,0(a0)
}
    80000c7e:	60a2                	ld	ra,8(sp)
    80000c80:	6402                	ld	s0,0(sp)
    80000c82:	0141                	addi	sp,sp,16
    80000c84:	8082                	ret
    panic("uvmclear");
    80000c86:	00007517          	auipc	a0,0x7
    80000c8a:	4c250513          	addi	a0,a0,1218 # 80008148 <etext+0x148>
    80000c8e:	00005097          	auipc	ra,0x5
    80000c92:	042080e7          	jalr	66(ra) # 80005cd0 <panic>

0000000080000c96 <copyout>:
// Copy from kernel to user.
// Copy len bytes from src to virtual address dstva in a given page table.
// Return 0 on success, -1 on error.
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
    80000c96:	711d                	addi	sp,sp,-96
    80000c98:	ec86                	sd	ra,88(sp)
    80000c9a:	e8a2                	sd	s0,80(sp)
    80000c9c:	e4a6                	sd	s1,72(sp)
    80000c9e:	e0ca                	sd	s2,64(sp)
    80000ca0:	fc4e                	sd	s3,56(sp)
    80000ca2:	f852                	sd	s4,48(sp)
    80000ca4:	f456                	sd	s5,40(sp)
    80000ca6:	f05a                	sd	s6,32(sp)
    80000ca8:	ec5e                	sd	s7,24(sp)
    80000caa:	e862                	sd	s8,16(sp)
    80000cac:	e466                	sd	s9,8(sp)
    80000cae:	1080                	addi	s0,sp,96
  uint64 n, va0, pa0;

  while(len > 0){
    80000cb0:	c2ad                	beqz	a3,80000d12 <copyout+0x7c>
    80000cb2:	8baa                	mv	s7,a0
    80000cb4:	892e                	mv	s2,a1
    80000cb6:	8b32                	mv	s6,a2
    80000cb8:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    80000cba:	7cfd                	lui	s9,0xfffff
    if(handle_page_fault(pagetable, va0) != 0)
      return -1;
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80000cbc:	6c05                	lui	s8,0x1
    80000cbe:	a015                	j	80000ce2 <copyout+0x4c>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80000cc0:	41390933          	sub	s2,s2,s3
    80000cc4:	0004861b          	sext.w	a2,s1
    80000cc8:	85da                	mv	a1,s6
    80000cca:	954a                	add	a0,a0,s2
    80000ccc:	fffff097          	auipc	ra,0xfffff
    80000cd0:	68a080e7          	jalr	1674(ra) # 80000356 <memmove>

    len -= n;
    80000cd4:	409a0a33          	sub	s4,s4,s1
    src += n;
    80000cd8:	9b26                	add	s6,s6,s1
    dstva = va0 + PGSIZE;
    80000cda:	01898933          	add	s2,s3,s8
  while(len > 0){
    80000cde:	020a0d63          	beqz	s4,80000d18 <copyout+0x82>
    va0 = PGROUNDDOWN(dstva);
    80000ce2:	019979b3          	and	s3,s2,s9
    if(handle_page_fault(pagetable, va0) != 0)
    80000ce6:	85ce                	mv	a1,s3
    80000ce8:	855e                	mv	a0,s7
    80000cea:	fffff097          	auipc	ra,0xfffff
    80000cee:	526080e7          	jalr	1318(ra) # 80000210 <handle_page_fault>
    80000cf2:	8aaa                	mv	s5,a0
    80000cf4:	e10d                	bnez	a0,80000d16 <copyout+0x80>
    pa0 = walkaddr(pagetable, va0);
    80000cf6:	85ce                	mv	a1,s3
    80000cf8:	855e                	mv	a0,s7
    80000cfa:	00000097          	auipc	ra,0x0
    80000cfe:	986080e7          	jalr	-1658(ra) # 80000680 <walkaddr>
    if(pa0 == 0)
    80000d02:	c90d                	beqz	a0,80000d34 <copyout+0x9e>
    n = PGSIZE - (dstva - va0);
    80000d04:	412984b3          	sub	s1,s3,s2
    80000d08:	94e2                	add	s1,s1,s8
    80000d0a:	fa9a7be3          	bgeu	s4,s1,80000cc0 <copyout+0x2a>
    80000d0e:	84d2                	mv	s1,s4
    80000d10:	bf45                	j	80000cc0 <copyout+0x2a>
  }
  return 0;
    80000d12:	4a81                	li	s5,0
    80000d14:	a011                	j	80000d18 <copyout+0x82>
      return -1;
    80000d16:	5afd                	li	s5,-1
}
    80000d18:	8556                	mv	a0,s5
    80000d1a:	60e6                	ld	ra,88(sp)
    80000d1c:	6446                	ld	s0,80(sp)
    80000d1e:	64a6                	ld	s1,72(sp)
    80000d20:	6906                	ld	s2,64(sp)
    80000d22:	79e2                	ld	s3,56(sp)
    80000d24:	7a42                	ld	s4,48(sp)
    80000d26:	7aa2                	ld	s5,40(sp)
    80000d28:	7b02                	ld	s6,32(sp)
    80000d2a:	6be2                	ld	s7,24(sp)
    80000d2c:	6c42                	ld	s8,16(sp)
    80000d2e:	6ca2                	ld	s9,8(sp)
    80000d30:	6125                	addi	sp,sp,96
    80000d32:	8082                	ret
      return -1;
    80000d34:	5afd                	li	s5,-1
    80000d36:	b7cd                	j	80000d18 <copyout+0x82>

0000000080000d38 <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    80000d38:	caa5                	beqz	a3,80000da8 <copyin+0x70>
{
    80000d3a:	715d                	addi	sp,sp,-80
    80000d3c:	e486                	sd	ra,72(sp)
    80000d3e:	e0a2                	sd	s0,64(sp)
    80000d40:	fc26                	sd	s1,56(sp)
    80000d42:	f84a                	sd	s2,48(sp)
    80000d44:	f44e                	sd	s3,40(sp)
    80000d46:	f052                	sd	s4,32(sp)
    80000d48:	ec56                	sd	s5,24(sp)
    80000d4a:	e85a                	sd	s6,16(sp)
    80000d4c:	e45e                	sd	s7,8(sp)
    80000d4e:	e062                	sd	s8,0(sp)
    80000d50:	0880                	addi	s0,sp,80
    80000d52:	8b2a                	mv	s6,a0
    80000d54:	8a2e                	mv	s4,a1
    80000d56:	8c32                	mv	s8,a2
    80000d58:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80000d5a:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80000d5c:	6a85                	lui	s5,0x1
    80000d5e:	a01d                	j	80000d84 <copyin+0x4c>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80000d60:	018505b3          	add	a1,a0,s8
    80000d64:	0004861b          	sext.w	a2,s1
    80000d68:	412585b3          	sub	a1,a1,s2
    80000d6c:	8552                	mv	a0,s4
    80000d6e:	fffff097          	auipc	ra,0xfffff
    80000d72:	5e8080e7          	jalr	1512(ra) # 80000356 <memmove>

    len -= n;
    80000d76:	409989b3          	sub	s3,s3,s1
    dst += n;
    80000d7a:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    80000d7c:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80000d80:	02098263          	beqz	s3,80000da4 <copyin+0x6c>
    va0 = PGROUNDDOWN(srcva);
    80000d84:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80000d88:	85ca                	mv	a1,s2
    80000d8a:	855a                	mv	a0,s6
    80000d8c:	00000097          	auipc	ra,0x0
    80000d90:	8f4080e7          	jalr	-1804(ra) # 80000680 <walkaddr>
    if(pa0 == 0)
    80000d94:	cd01                	beqz	a0,80000dac <copyin+0x74>
    n = PGSIZE - (srcva - va0);
    80000d96:	418904b3          	sub	s1,s2,s8
    80000d9a:	94d6                	add	s1,s1,s5
    80000d9c:	fc99f2e3          	bgeu	s3,s1,80000d60 <copyin+0x28>
    80000da0:	84ce                	mv	s1,s3
    80000da2:	bf7d                	j	80000d60 <copyin+0x28>
  }
  return 0;
    80000da4:	4501                	li	a0,0
    80000da6:	a021                	j	80000dae <copyin+0x76>
    80000da8:	4501                	li	a0,0
}
    80000daa:	8082                	ret
      return -1;
    80000dac:	557d                	li	a0,-1
}
    80000dae:	60a6                	ld	ra,72(sp)
    80000db0:	6406                	ld	s0,64(sp)
    80000db2:	74e2                	ld	s1,56(sp)
    80000db4:	7942                	ld	s2,48(sp)
    80000db6:	79a2                	ld	s3,40(sp)
    80000db8:	7a02                	ld	s4,32(sp)
    80000dba:	6ae2                	ld	s5,24(sp)
    80000dbc:	6b42                	ld	s6,16(sp)
    80000dbe:	6ba2                	ld	s7,8(sp)
    80000dc0:	6c02                	ld	s8,0(sp)
    80000dc2:	6161                	addi	sp,sp,80
    80000dc4:	8082                	ret

0000000080000dc6 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80000dc6:	c2dd                	beqz	a3,80000e6c <copyinstr+0xa6>
{
    80000dc8:	715d                	addi	sp,sp,-80
    80000dca:	e486                	sd	ra,72(sp)
    80000dcc:	e0a2                	sd	s0,64(sp)
    80000dce:	fc26                	sd	s1,56(sp)
    80000dd0:	f84a                	sd	s2,48(sp)
    80000dd2:	f44e                	sd	s3,40(sp)
    80000dd4:	f052                	sd	s4,32(sp)
    80000dd6:	ec56                	sd	s5,24(sp)
    80000dd8:	e85a                	sd	s6,16(sp)
    80000dda:	e45e                	sd	s7,8(sp)
    80000ddc:	0880                	addi	s0,sp,80
    80000dde:	8a2a                	mv	s4,a0
    80000de0:	8b2e                	mv	s6,a1
    80000de2:	8bb2                	mv	s7,a2
    80000de4:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    80000de6:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80000de8:	6985                	lui	s3,0x1
    80000dea:	a02d                	j	80000e14 <copyinstr+0x4e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80000dec:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80000df0:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80000df2:	37fd                	addiw	a5,a5,-1
    80000df4:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80000df8:	60a6                	ld	ra,72(sp)
    80000dfa:	6406                	ld	s0,64(sp)
    80000dfc:	74e2                	ld	s1,56(sp)
    80000dfe:	7942                	ld	s2,48(sp)
    80000e00:	79a2                	ld	s3,40(sp)
    80000e02:	7a02                	ld	s4,32(sp)
    80000e04:	6ae2                	ld	s5,24(sp)
    80000e06:	6b42                	ld	s6,16(sp)
    80000e08:	6ba2                	ld	s7,8(sp)
    80000e0a:	6161                	addi	sp,sp,80
    80000e0c:	8082                	ret
    srcva = va0 + PGSIZE;
    80000e0e:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    80000e12:	c8a9                	beqz	s1,80000e64 <copyinstr+0x9e>
    va0 = PGROUNDDOWN(srcva);
    80000e14:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    80000e18:	85ca                	mv	a1,s2
    80000e1a:	8552                	mv	a0,s4
    80000e1c:	00000097          	auipc	ra,0x0
    80000e20:	864080e7          	jalr	-1948(ra) # 80000680 <walkaddr>
    if(pa0 == 0)
    80000e24:	c131                	beqz	a0,80000e68 <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    80000e26:	417906b3          	sub	a3,s2,s7
    80000e2a:	96ce                	add	a3,a3,s3
    80000e2c:	00d4f363          	bgeu	s1,a3,80000e32 <copyinstr+0x6c>
    80000e30:	86a6                	mv	a3,s1
    char *p = (char *) (pa0 + (srcva - va0));
    80000e32:	955e                	add	a0,a0,s7
    80000e34:	41250533          	sub	a0,a0,s2
    while(n > 0){
    80000e38:	daf9                	beqz	a3,80000e0e <copyinstr+0x48>
    80000e3a:	87da                	mv	a5,s6
      if(*p == '\0'){
    80000e3c:	41650633          	sub	a2,a0,s6
    80000e40:	fff48593          	addi	a1,s1,-1
    80000e44:	95da                	add	a1,a1,s6
    while(n > 0){
    80000e46:	96da                	add	a3,a3,s6
      if(*p == '\0'){
    80000e48:	00f60733          	add	a4,a2,a5
    80000e4c:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7fdb8dc0>
    80000e50:	df51                	beqz	a4,80000dec <copyinstr+0x26>
        *dst = *p;
    80000e52:	00e78023          	sb	a4,0(a5)
      --max;
    80000e56:	40f584b3          	sub	s1,a1,a5
      dst++;
    80000e5a:	0785                	addi	a5,a5,1
    while(n > 0){
    80000e5c:	fed796e3          	bne	a5,a3,80000e48 <copyinstr+0x82>
      dst++;
    80000e60:	8b3e                	mv	s6,a5
    80000e62:	b775                	j	80000e0e <copyinstr+0x48>
    80000e64:	4781                	li	a5,0
    80000e66:	b771                	j	80000df2 <copyinstr+0x2c>
      return -1;
    80000e68:	557d                	li	a0,-1
    80000e6a:	b779                	j	80000df8 <copyinstr+0x32>
  int got_null = 0;
    80000e6c:	4781                	li	a5,0
  if(got_null){
    80000e6e:	37fd                	addiw	a5,a5,-1
    80000e70:	0007851b          	sext.w	a0,a5
}
    80000e74:	8082                	ret

0000000080000e76 <proc_mapstacks>:

// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl) {
    80000e76:	7139                	addi	sp,sp,-64
    80000e78:	fc06                	sd	ra,56(sp)
    80000e7a:	f822                	sd	s0,48(sp)
    80000e7c:	f426                	sd	s1,40(sp)
    80000e7e:	f04a                	sd	s2,32(sp)
    80000e80:	ec4e                	sd	s3,24(sp)
    80000e82:	e852                	sd	s4,16(sp)
    80000e84:	e456                	sd	s5,8(sp)
    80000e86:	e05a                	sd	s6,0(sp)
    80000e88:	0080                	addi	s0,sp,64
    80000e8a:	89aa                	mv	s3,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    80000e8c:	00228497          	auipc	s1,0x228
    80000e90:	5f448493          	addi	s1,s1,1524 # 80229480 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80000e94:	8b26                	mv	s6,s1
    80000e96:	00007a97          	auipc	s5,0x7
    80000e9a:	16aa8a93          	addi	s5,s5,362 # 80008000 <etext>
    80000e9e:	04000937          	lui	s2,0x4000
    80000ea2:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80000ea4:	0932                	slli	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80000ea6:	0022ea17          	auipc	s4,0x22e
    80000eaa:	fdaa0a13          	addi	s4,s4,-38 # 8022ee80 <tickslock>
    char *pa = kalloc();
    80000eae:	fffff097          	auipc	ra,0xfffff
    80000eb2:	2aa080e7          	jalr	682(ra) # 80000158 <kalloc>
    80000eb6:	862a                	mv	a2,a0
    if(pa == 0)
    80000eb8:	c131                	beqz	a0,80000efc <proc_mapstacks+0x86>
    uint64 va = KSTACK((int) (p - proc));
    80000eba:	416485b3          	sub	a1,s1,s6
    80000ebe:	858d                	srai	a1,a1,0x3
    80000ec0:	000ab783          	ld	a5,0(s5)
    80000ec4:	02f585b3          	mul	a1,a1,a5
    80000ec8:	2585                	addiw	a1,a1,1
    80000eca:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000ece:	4719                	li	a4,6
    80000ed0:	6685                	lui	a3,0x1
    80000ed2:	40b905b3          	sub	a1,s2,a1
    80000ed6:	854e                	mv	a0,s3
    80000ed8:	00000097          	auipc	ra,0x0
    80000edc:	88a080e7          	jalr	-1910(ra) # 80000762 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80000ee0:	16848493          	addi	s1,s1,360
    80000ee4:	fd4495e3          	bne	s1,s4,80000eae <proc_mapstacks+0x38>
  }
}
    80000ee8:	70e2                	ld	ra,56(sp)
    80000eea:	7442                	ld	s0,48(sp)
    80000eec:	74a2                	ld	s1,40(sp)
    80000eee:	7902                	ld	s2,32(sp)
    80000ef0:	69e2                	ld	s3,24(sp)
    80000ef2:	6a42                	ld	s4,16(sp)
    80000ef4:	6aa2                	ld	s5,8(sp)
    80000ef6:	6b02                	ld	s6,0(sp)
    80000ef8:	6121                	addi	sp,sp,64
    80000efa:	8082                	ret
      panic("kalloc");
    80000efc:	00007517          	auipc	a0,0x7
    80000f00:	25c50513          	addi	a0,a0,604 # 80008158 <etext+0x158>
    80000f04:	00005097          	auipc	ra,0x5
    80000f08:	dcc080e7          	jalr	-564(ra) # 80005cd0 <panic>

0000000080000f0c <procinit>:

// initialize the proc table at boot time.
void
procinit(void)
{
    80000f0c:	7139                	addi	sp,sp,-64
    80000f0e:	fc06                	sd	ra,56(sp)
    80000f10:	f822                	sd	s0,48(sp)
    80000f12:	f426                	sd	s1,40(sp)
    80000f14:	f04a                	sd	s2,32(sp)
    80000f16:	ec4e                	sd	s3,24(sp)
    80000f18:	e852                	sd	s4,16(sp)
    80000f1a:	e456                	sd	s5,8(sp)
    80000f1c:	e05a                	sd	s6,0(sp)
    80000f1e:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80000f20:	00007597          	auipc	a1,0x7
    80000f24:	24058593          	addi	a1,a1,576 # 80008160 <etext+0x160>
    80000f28:	00228517          	auipc	a0,0x228
    80000f2c:	12850513          	addi	a0,a0,296 # 80229050 <pid_lock>
    80000f30:	00005097          	auipc	ra,0x5
    80000f34:	248080e7          	jalr	584(ra) # 80006178 <initlock>
  initlock(&wait_lock, "wait_lock");
    80000f38:	00007597          	auipc	a1,0x7
    80000f3c:	23058593          	addi	a1,a1,560 # 80008168 <etext+0x168>
    80000f40:	00228517          	auipc	a0,0x228
    80000f44:	12850513          	addi	a0,a0,296 # 80229068 <wait_lock>
    80000f48:	00005097          	auipc	ra,0x5
    80000f4c:	230080e7          	jalr	560(ra) # 80006178 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80000f50:	00228497          	auipc	s1,0x228
    80000f54:	53048493          	addi	s1,s1,1328 # 80229480 <proc>
      initlock(&p->lock, "proc");
    80000f58:	00007b17          	auipc	s6,0x7
    80000f5c:	220b0b13          	addi	s6,s6,544 # 80008178 <etext+0x178>
      p->kstack = KSTACK((int) (p - proc));
    80000f60:	8aa6                	mv	s5,s1
    80000f62:	00007a17          	auipc	s4,0x7
    80000f66:	09ea0a13          	addi	s4,s4,158 # 80008000 <etext>
    80000f6a:	04000937          	lui	s2,0x4000
    80000f6e:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80000f70:	0932                	slli	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80000f72:	0022e997          	auipc	s3,0x22e
    80000f76:	f0e98993          	addi	s3,s3,-242 # 8022ee80 <tickslock>
      initlock(&p->lock, "proc");
    80000f7a:	85da                	mv	a1,s6
    80000f7c:	8526                	mv	a0,s1
    80000f7e:	00005097          	auipc	ra,0x5
    80000f82:	1fa080e7          	jalr	506(ra) # 80006178 <initlock>
      p->kstack = KSTACK((int) (p - proc));
    80000f86:	415487b3          	sub	a5,s1,s5
    80000f8a:	878d                	srai	a5,a5,0x3
    80000f8c:	000a3703          	ld	a4,0(s4)
    80000f90:	02e787b3          	mul	a5,a5,a4
    80000f94:	2785                	addiw	a5,a5,1
    80000f96:	00d7979b          	slliw	a5,a5,0xd
    80000f9a:	40f907b3          	sub	a5,s2,a5
    80000f9e:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80000fa0:	16848493          	addi	s1,s1,360
    80000fa4:	fd349be3          	bne	s1,s3,80000f7a <procinit+0x6e>
  }
}
    80000fa8:	70e2                	ld	ra,56(sp)
    80000faa:	7442                	ld	s0,48(sp)
    80000fac:	74a2                	ld	s1,40(sp)
    80000fae:	7902                	ld	s2,32(sp)
    80000fb0:	69e2                	ld	s3,24(sp)
    80000fb2:	6a42                	ld	s4,16(sp)
    80000fb4:	6aa2                	ld	s5,8(sp)
    80000fb6:	6b02                	ld	s6,0(sp)
    80000fb8:	6121                	addi	sp,sp,64
    80000fba:	8082                	ret

0000000080000fbc <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80000fbc:	1141                	addi	sp,sp,-16
    80000fbe:	e422                	sd	s0,8(sp)
    80000fc0:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80000fc2:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80000fc4:	2501                	sext.w	a0,a0
    80000fc6:	6422                	ld	s0,8(sp)
    80000fc8:	0141                	addi	sp,sp,16
    80000fca:	8082                	ret

0000000080000fcc <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void) {
    80000fcc:	1141                	addi	sp,sp,-16
    80000fce:	e422                	sd	s0,8(sp)
    80000fd0:	0800                	addi	s0,sp,16
    80000fd2:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80000fd4:	2781                	sext.w	a5,a5
    80000fd6:	079e                	slli	a5,a5,0x7
  return c;
}
    80000fd8:	00228517          	auipc	a0,0x228
    80000fdc:	0a850513          	addi	a0,a0,168 # 80229080 <cpus>
    80000fe0:	953e                	add	a0,a0,a5
    80000fe2:	6422                	ld	s0,8(sp)
    80000fe4:	0141                	addi	sp,sp,16
    80000fe6:	8082                	ret

0000000080000fe8 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void) {
    80000fe8:	1101                	addi	sp,sp,-32
    80000fea:	ec06                	sd	ra,24(sp)
    80000fec:	e822                	sd	s0,16(sp)
    80000fee:	e426                	sd	s1,8(sp)
    80000ff0:	1000                	addi	s0,sp,32
  push_off();
    80000ff2:	00005097          	auipc	ra,0x5
    80000ff6:	1ca080e7          	jalr	458(ra) # 800061bc <push_off>
    80000ffa:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80000ffc:	2781                	sext.w	a5,a5
    80000ffe:	079e                	slli	a5,a5,0x7
    80001000:	00228717          	auipc	a4,0x228
    80001004:	05070713          	addi	a4,a4,80 # 80229050 <pid_lock>
    80001008:	97ba                	add	a5,a5,a4
    8000100a:	7b84                	ld	s1,48(a5)
  pop_off();
    8000100c:	00005097          	auipc	ra,0x5
    80001010:	250080e7          	jalr	592(ra) # 8000625c <pop_off>
  return p;
}
    80001014:	8526                	mv	a0,s1
    80001016:	60e2                	ld	ra,24(sp)
    80001018:	6442                	ld	s0,16(sp)
    8000101a:	64a2                	ld	s1,8(sp)
    8000101c:	6105                	addi	sp,sp,32
    8000101e:	8082                	ret

0000000080001020 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001020:	1141                	addi	sp,sp,-16
    80001022:	e406                	sd	ra,8(sp)
    80001024:	e022                	sd	s0,0(sp)
    80001026:	0800                	addi	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001028:	00000097          	auipc	ra,0x0
    8000102c:	fc0080e7          	jalr	-64(ra) # 80000fe8 <myproc>
    80001030:	00005097          	auipc	ra,0x5
    80001034:	28c080e7          	jalr	652(ra) # 800062bc <release>

  if (first) {
    80001038:	00007797          	auipc	a5,0x7
    8000103c:	7d87a783          	lw	a5,2008(a5) # 80008810 <first.1>
    80001040:	eb89                	bnez	a5,80001052 <forkret+0x32>
    // be run from main().
    first = 0;
    fsinit(ROOTDEV);
  }

  usertrapret();
    80001042:	00001097          	auipc	ra,0x1
    80001046:	c14080e7          	jalr	-1004(ra) # 80001c56 <usertrapret>
}
    8000104a:	60a2                	ld	ra,8(sp)
    8000104c:	6402                	ld	s0,0(sp)
    8000104e:	0141                	addi	sp,sp,16
    80001050:	8082                	ret
    first = 0;
    80001052:	00007797          	auipc	a5,0x7
    80001056:	7a07af23          	sw	zero,1982(a5) # 80008810 <first.1>
    fsinit(ROOTDEV);
    8000105a:	4505                	li	a0,1
    8000105c:	00002097          	auipc	ra,0x2
    80001060:	982080e7          	jalr	-1662(ra) # 800029de <fsinit>
    80001064:	bff9                	j	80001042 <forkret+0x22>

0000000080001066 <allocpid>:
allocpid() {
    80001066:	1101                	addi	sp,sp,-32
    80001068:	ec06                	sd	ra,24(sp)
    8000106a:	e822                	sd	s0,16(sp)
    8000106c:	e426                	sd	s1,8(sp)
    8000106e:	e04a                	sd	s2,0(sp)
    80001070:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001072:	00228917          	auipc	s2,0x228
    80001076:	fde90913          	addi	s2,s2,-34 # 80229050 <pid_lock>
    8000107a:	854a                	mv	a0,s2
    8000107c:	00005097          	auipc	ra,0x5
    80001080:	18c080e7          	jalr	396(ra) # 80006208 <acquire>
  pid = nextpid;
    80001084:	00007797          	auipc	a5,0x7
    80001088:	79078793          	addi	a5,a5,1936 # 80008814 <nextpid>
    8000108c:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    8000108e:	0014871b          	addiw	a4,s1,1
    80001092:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001094:	854a                	mv	a0,s2
    80001096:	00005097          	auipc	ra,0x5
    8000109a:	226080e7          	jalr	550(ra) # 800062bc <release>
}
    8000109e:	8526                	mv	a0,s1
    800010a0:	60e2                	ld	ra,24(sp)
    800010a2:	6442                	ld	s0,16(sp)
    800010a4:	64a2                	ld	s1,8(sp)
    800010a6:	6902                	ld	s2,0(sp)
    800010a8:	6105                	addi	sp,sp,32
    800010aa:	8082                	ret

00000000800010ac <proc_pagetable>:
{
    800010ac:	1101                	addi	sp,sp,-32
    800010ae:	ec06                	sd	ra,24(sp)
    800010b0:	e822                	sd	s0,16(sp)
    800010b2:	e426                	sd	s1,8(sp)
    800010b4:	e04a                	sd	s2,0(sp)
    800010b6:	1000                	addi	s0,sp,32
    800010b8:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800010ba:	00000097          	auipc	ra,0x0
    800010be:	892080e7          	jalr	-1902(ra) # 8000094c <uvmcreate>
    800010c2:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800010c4:	c121                	beqz	a0,80001104 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    800010c6:	4729                	li	a4,10
    800010c8:	00006697          	auipc	a3,0x6
    800010cc:	f3868693          	addi	a3,a3,-200 # 80007000 <_trampoline>
    800010d0:	6605                	lui	a2,0x1
    800010d2:	040005b7          	lui	a1,0x4000
    800010d6:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800010d8:	05b2                	slli	a1,a1,0xc
    800010da:	fffff097          	auipc	ra,0xfffff
    800010de:	5e8080e7          	jalr	1512(ra) # 800006c2 <mappages>
    800010e2:	02054863          	bltz	a0,80001112 <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    800010e6:	4719                	li	a4,6
    800010e8:	05893683          	ld	a3,88(s2)
    800010ec:	6605                	lui	a2,0x1
    800010ee:	020005b7          	lui	a1,0x2000
    800010f2:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    800010f4:	05b6                	slli	a1,a1,0xd
    800010f6:	8526                	mv	a0,s1
    800010f8:	fffff097          	auipc	ra,0xfffff
    800010fc:	5ca080e7          	jalr	1482(ra) # 800006c2 <mappages>
    80001100:	02054163          	bltz	a0,80001122 <proc_pagetable+0x76>
}
    80001104:	8526                	mv	a0,s1
    80001106:	60e2                	ld	ra,24(sp)
    80001108:	6442                	ld	s0,16(sp)
    8000110a:	64a2                	ld	s1,8(sp)
    8000110c:	6902                	ld	s2,0(sp)
    8000110e:	6105                	addi	sp,sp,32
    80001110:	8082                	ret
    uvmfree(pagetable, 0);
    80001112:	4581                	li	a1,0
    80001114:	8526                	mv	a0,s1
    80001116:	00000097          	auipc	ra,0x0
    8000111a:	a34080e7          	jalr	-1484(ra) # 80000b4a <uvmfree>
    return 0;
    8000111e:	4481                	li	s1,0
    80001120:	b7d5                	j	80001104 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001122:	4681                	li	a3,0
    80001124:	4605                	li	a2,1
    80001126:	040005b7          	lui	a1,0x4000
    8000112a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000112c:	05b2                	slli	a1,a1,0xc
    8000112e:	8526                	mv	a0,s1
    80001130:	fffff097          	auipc	ra,0xfffff
    80001134:	758080e7          	jalr	1880(ra) # 80000888 <uvmunmap>
    uvmfree(pagetable, 0);
    80001138:	4581                	li	a1,0
    8000113a:	8526                	mv	a0,s1
    8000113c:	00000097          	auipc	ra,0x0
    80001140:	a0e080e7          	jalr	-1522(ra) # 80000b4a <uvmfree>
    return 0;
    80001144:	4481                	li	s1,0
    80001146:	bf7d                	j	80001104 <proc_pagetable+0x58>

0000000080001148 <proc_freepagetable>:
{
    80001148:	1101                	addi	sp,sp,-32
    8000114a:	ec06                	sd	ra,24(sp)
    8000114c:	e822                	sd	s0,16(sp)
    8000114e:	e426                	sd	s1,8(sp)
    80001150:	e04a                	sd	s2,0(sp)
    80001152:	1000                	addi	s0,sp,32
    80001154:	84aa                	mv	s1,a0
    80001156:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001158:	4681                	li	a3,0
    8000115a:	4605                	li	a2,1
    8000115c:	040005b7          	lui	a1,0x4000
    80001160:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001162:	05b2                	slli	a1,a1,0xc
    80001164:	fffff097          	auipc	ra,0xfffff
    80001168:	724080e7          	jalr	1828(ra) # 80000888 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    8000116c:	4681                	li	a3,0
    8000116e:	4605                	li	a2,1
    80001170:	020005b7          	lui	a1,0x2000
    80001174:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001176:	05b6                	slli	a1,a1,0xd
    80001178:	8526                	mv	a0,s1
    8000117a:	fffff097          	auipc	ra,0xfffff
    8000117e:	70e080e7          	jalr	1806(ra) # 80000888 <uvmunmap>
  uvmfree(pagetable, sz);
    80001182:	85ca                	mv	a1,s2
    80001184:	8526                	mv	a0,s1
    80001186:	00000097          	auipc	ra,0x0
    8000118a:	9c4080e7          	jalr	-1596(ra) # 80000b4a <uvmfree>
}
    8000118e:	60e2                	ld	ra,24(sp)
    80001190:	6442                	ld	s0,16(sp)
    80001192:	64a2                	ld	s1,8(sp)
    80001194:	6902                	ld	s2,0(sp)
    80001196:	6105                	addi	sp,sp,32
    80001198:	8082                	ret

000000008000119a <freeproc>:
{
    8000119a:	1101                	addi	sp,sp,-32
    8000119c:	ec06                	sd	ra,24(sp)
    8000119e:	e822                	sd	s0,16(sp)
    800011a0:	e426                	sd	s1,8(sp)
    800011a2:	1000                	addi	s0,sp,32
    800011a4:	84aa                	mv	s1,a0
  if(p->trapframe)
    800011a6:	6d28                	ld	a0,88(a0)
    800011a8:	c509                	beqz	a0,800011b2 <freeproc+0x18>
    kfree((void*)p->trapframe);
    800011aa:	fffff097          	auipc	ra,0xfffff
    800011ae:	e72080e7          	jalr	-398(ra) # 8000001c <kfree>
  p->trapframe = 0;
    800011b2:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    800011b6:	68a8                	ld	a0,80(s1)
    800011b8:	c511                	beqz	a0,800011c4 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    800011ba:	64ac                	ld	a1,72(s1)
    800011bc:	00000097          	auipc	ra,0x0
    800011c0:	f8c080e7          	jalr	-116(ra) # 80001148 <proc_freepagetable>
  p->pagetable = 0;
    800011c4:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    800011c8:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    800011cc:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    800011d0:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    800011d4:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    800011d8:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    800011dc:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    800011e0:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    800011e4:	0004ac23          	sw	zero,24(s1)
}
    800011e8:	60e2                	ld	ra,24(sp)
    800011ea:	6442                	ld	s0,16(sp)
    800011ec:	64a2                	ld	s1,8(sp)
    800011ee:	6105                	addi	sp,sp,32
    800011f0:	8082                	ret

00000000800011f2 <allocproc>:
{
    800011f2:	1101                	addi	sp,sp,-32
    800011f4:	ec06                	sd	ra,24(sp)
    800011f6:	e822                	sd	s0,16(sp)
    800011f8:	e426                	sd	s1,8(sp)
    800011fa:	e04a                	sd	s2,0(sp)
    800011fc:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    800011fe:	00228497          	auipc	s1,0x228
    80001202:	28248493          	addi	s1,s1,642 # 80229480 <proc>
    80001206:	0022e917          	auipc	s2,0x22e
    8000120a:	c7a90913          	addi	s2,s2,-902 # 8022ee80 <tickslock>
    acquire(&p->lock);
    8000120e:	8526                	mv	a0,s1
    80001210:	00005097          	auipc	ra,0x5
    80001214:	ff8080e7          	jalr	-8(ra) # 80006208 <acquire>
    if(p->state == UNUSED) {
    80001218:	4c9c                	lw	a5,24(s1)
    8000121a:	cf81                	beqz	a5,80001232 <allocproc+0x40>
      release(&p->lock);
    8000121c:	8526                	mv	a0,s1
    8000121e:	00005097          	auipc	ra,0x5
    80001222:	09e080e7          	jalr	158(ra) # 800062bc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001226:	16848493          	addi	s1,s1,360
    8000122a:	ff2492e3          	bne	s1,s2,8000120e <allocproc+0x1c>
  return 0;
    8000122e:	4481                	li	s1,0
    80001230:	a889                	j	80001282 <allocproc+0x90>
  p->pid = allocpid();
    80001232:	00000097          	auipc	ra,0x0
    80001236:	e34080e7          	jalr	-460(ra) # 80001066 <allocpid>
    8000123a:	d888                	sw	a0,48(s1)
  p->state = USED;
    8000123c:	4785                	li	a5,1
    8000123e:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001240:	fffff097          	auipc	ra,0xfffff
    80001244:	f18080e7          	jalr	-232(ra) # 80000158 <kalloc>
    80001248:	892a                	mv	s2,a0
    8000124a:	eca8                	sd	a0,88(s1)
    8000124c:	c131                	beqz	a0,80001290 <allocproc+0x9e>
  p->pagetable = proc_pagetable(p);
    8000124e:	8526                	mv	a0,s1
    80001250:	00000097          	auipc	ra,0x0
    80001254:	e5c080e7          	jalr	-420(ra) # 800010ac <proc_pagetable>
    80001258:	892a                	mv	s2,a0
    8000125a:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    8000125c:	c531                	beqz	a0,800012a8 <allocproc+0xb6>
  memset(&p->context, 0, sizeof(p->context));
    8000125e:	07000613          	li	a2,112
    80001262:	4581                	li	a1,0
    80001264:	06048513          	addi	a0,s1,96
    80001268:	fffff097          	auipc	ra,0xfffff
    8000126c:	092080e7          	jalr	146(ra) # 800002fa <memset>
  p->context.ra = (uint64)forkret;
    80001270:	00000797          	auipc	a5,0x0
    80001274:	db078793          	addi	a5,a5,-592 # 80001020 <forkret>
    80001278:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    8000127a:	60bc                	ld	a5,64(s1)
    8000127c:	6705                	lui	a4,0x1
    8000127e:	97ba                	add	a5,a5,a4
    80001280:	f4bc                	sd	a5,104(s1)
}
    80001282:	8526                	mv	a0,s1
    80001284:	60e2                	ld	ra,24(sp)
    80001286:	6442                	ld	s0,16(sp)
    80001288:	64a2                	ld	s1,8(sp)
    8000128a:	6902                	ld	s2,0(sp)
    8000128c:	6105                	addi	sp,sp,32
    8000128e:	8082                	ret
    freeproc(p);
    80001290:	8526                	mv	a0,s1
    80001292:	00000097          	auipc	ra,0x0
    80001296:	f08080e7          	jalr	-248(ra) # 8000119a <freeproc>
    release(&p->lock);
    8000129a:	8526                	mv	a0,s1
    8000129c:	00005097          	auipc	ra,0x5
    800012a0:	020080e7          	jalr	32(ra) # 800062bc <release>
    return 0;
    800012a4:	84ca                	mv	s1,s2
    800012a6:	bff1                	j	80001282 <allocproc+0x90>
    freeproc(p);
    800012a8:	8526                	mv	a0,s1
    800012aa:	00000097          	auipc	ra,0x0
    800012ae:	ef0080e7          	jalr	-272(ra) # 8000119a <freeproc>
    release(&p->lock);
    800012b2:	8526                	mv	a0,s1
    800012b4:	00005097          	auipc	ra,0x5
    800012b8:	008080e7          	jalr	8(ra) # 800062bc <release>
    return 0;
    800012bc:	84ca                	mv	s1,s2
    800012be:	b7d1                	j	80001282 <allocproc+0x90>

00000000800012c0 <userinit>:
{
    800012c0:	1101                	addi	sp,sp,-32
    800012c2:	ec06                	sd	ra,24(sp)
    800012c4:	e822                	sd	s0,16(sp)
    800012c6:	e426                	sd	s1,8(sp)
    800012c8:	1000                	addi	s0,sp,32
  p = allocproc();
    800012ca:	00000097          	auipc	ra,0x0
    800012ce:	f28080e7          	jalr	-216(ra) # 800011f2 <allocproc>
    800012d2:	84aa                	mv	s1,a0
  initproc = p;
    800012d4:	00008797          	auipc	a5,0x8
    800012d8:	d2a7be23          	sd	a0,-708(a5) # 80009010 <initproc>
  uvminit(p->pagetable, initcode, sizeof(initcode));
    800012dc:	03400613          	li	a2,52
    800012e0:	00007597          	auipc	a1,0x7
    800012e4:	54058593          	addi	a1,a1,1344 # 80008820 <initcode>
    800012e8:	6928                	ld	a0,80(a0)
    800012ea:	fffff097          	auipc	ra,0xfffff
    800012ee:	690080e7          	jalr	1680(ra) # 8000097a <uvminit>
  p->sz = PGSIZE;
    800012f2:	6785                	lui	a5,0x1
    800012f4:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    800012f6:	6cb8                	ld	a4,88(s1)
    800012f8:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    800012fc:	6cb8                	ld	a4,88(s1)
    800012fe:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001300:	4641                	li	a2,16
    80001302:	00007597          	auipc	a1,0x7
    80001306:	e7e58593          	addi	a1,a1,-386 # 80008180 <etext+0x180>
    8000130a:	15848513          	addi	a0,s1,344
    8000130e:	fffff097          	auipc	ra,0xfffff
    80001312:	136080e7          	jalr	310(ra) # 80000444 <safestrcpy>
  p->cwd = namei("/");
    80001316:	00007517          	auipc	a0,0x7
    8000131a:	e7a50513          	addi	a0,a0,-390 # 80008190 <etext+0x190>
    8000131e:	00002097          	auipc	ra,0x2
    80001322:	0f6080e7          	jalr	246(ra) # 80003414 <namei>
    80001326:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    8000132a:	478d                	li	a5,3
    8000132c:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    8000132e:	8526                	mv	a0,s1
    80001330:	00005097          	auipc	ra,0x5
    80001334:	f8c080e7          	jalr	-116(ra) # 800062bc <release>
}
    80001338:	60e2                	ld	ra,24(sp)
    8000133a:	6442                	ld	s0,16(sp)
    8000133c:	64a2                	ld	s1,8(sp)
    8000133e:	6105                	addi	sp,sp,32
    80001340:	8082                	ret

0000000080001342 <growproc>:
{
    80001342:	1101                	addi	sp,sp,-32
    80001344:	ec06                	sd	ra,24(sp)
    80001346:	e822                	sd	s0,16(sp)
    80001348:	e426                	sd	s1,8(sp)
    8000134a:	e04a                	sd	s2,0(sp)
    8000134c:	1000                	addi	s0,sp,32
    8000134e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001350:	00000097          	auipc	ra,0x0
    80001354:	c98080e7          	jalr	-872(ra) # 80000fe8 <myproc>
    80001358:	892a                	mv	s2,a0
  sz = p->sz;
    8000135a:	652c                	ld	a1,72(a0)
    8000135c:	0005879b          	sext.w	a5,a1
  if(n > 0){
    80001360:	00904f63          	bgtz	s1,8000137e <growproc+0x3c>
  } else if(n < 0){
    80001364:	0204cd63          	bltz	s1,8000139e <growproc+0x5c>
  p->sz = sz;
    80001368:	1782                	slli	a5,a5,0x20
    8000136a:	9381                	srli	a5,a5,0x20
    8000136c:	04f93423          	sd	a5,72(s2)
  return 0;
    80001370:	4501                	li	a0,0
}
    80001372:	60e2                	ld	ra,24(sp)
    80001374:	6442                	ld	s0,16(sp)
    80001376:	64a2                	ld	s1,8(sp)
    80001378:	6902                	ld	s2,0(sp)
    8000137a:	6105                	addi	sp,sp,32
    8000137c:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n)) == 0) {
    8000137e:	00f4863b          	addw	a2,s1,a5
    80001382:	1602                	slli	a2,a2,0x20
    80001384:	9201                	srli	a2,a2,0x20
    80001386:	1582                	slli	a1,a1,0x20
    80001388:	9181                	srli	a1,a1,0x20
    8000138a:	6928                	ld	a0,80(a0)
    8000138c:	fffff097          	auipc	ra,0xfffff
    80001390:	6a8080e7          	jalr	1704(ra) # 80000a34 <uvmalloc>
    80001394:	0005079b          	sext.w	a5,a0
    80001398:	fbe1                	bnez	a5,80001368 <growproc+0x26>
      return -1;
    8000139a:	557d                	li	a0,-1
    8000139c:	bfd9                	j	80001372 <growproc+0x30>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    8000139e:	00f4863b          	addw	a2,s1,a5
    800013a2:	1602                	slli	a2,a2,0x20
    800013a4:	9201                	srli	a2,a2,0x20
    800013a6:	1582                	slli	a1,a1,0x20
    800013a8:	9181                	srli	a1,a1,0x20
    800013aa:	6928                	ld	a0,80(a0)
    800013ac:	fffff097          	auipc	ra,0xfffff
    800013b0:	640080e7          	jalr	1600(ra) # 800009ec <uvmdealloc>
    800013b4:	0005079b          	sext.w	a5,a0
    800013b8:	bf45                	j	80001368 <growproc+0x26>

00000000800013ba <fork>:
{
    800013ba:	7139                	addi	sp,sp,-64
    800013bc:	fc06                	sd	ra,56(sp)
    800013be:	f822                	sd	s0,48(sp)
    800013c0:	f426                	sd	s1,40(sp)
    800013c2:	f04a                	sd	s2,32(sp)
    800013c4:	ec4e                	sd	s3,24(sp)
    800013c6:	e852                	sd	s4,16(sp)
    800013c8:	e456                	sd	s5,8(sp)
    800013ca:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    800013cc:	00000097          	auipc	ra,0x0
    800013d0:	c1c080e7          	jalr	-996(ra) # 80000fe8 <myproc>
    800013d4:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    800013d6:	00000097          	auipc	ra,0x0
    800013da:	e1c080e7          	jalr	-484(ra) # 800011f2 <allocproc>
    800013de:	10050c63          	beqz	a0,800014f6 <fork+0x13c>
    800013e2:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    800013e4:	048ab603          	ld	a2,72(s5)
    800013e8:	692c                	ld	a1,80(a0)
    800013ea:	050ab503          	ld	a0,80(s5)
    800013ee:	fffff097          	auipc	ra,0xfffff
    800013f2:	796080e7          	jalr	1942(ra) # 80000b84 <uvmcopy>
    800013f6:	04054863          	bltz	a0,80001446 <fork+0x8c>
  np->sz = p->sz;
    800013fa:	048ab783          	ld	a5,72(s5)
    800013fe:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001402:	058ab683          	ld	a3,88(s5)
    80001406:	87b6                	mv	a5,a3
    80001408:	058a3703          	ld	a4,88(s4)
    8000140c:	12068693          	addi	a3,a3,288
    80001410:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001414:	6788                	ld	a0,8(a5)
    80001416:	6b8c                	ld	a1,16(a5)
    80001418:	6f90                	ld	a2,24(a5)
    8000141a:	01073023          	sd	a6,0(a4)
    8000141e:	e708                	sd	a0,8(a4)
    80001420:	eb0c                	sd	a1,16(a4)
    80001422:	ef10                	sd	a2,24(a4)
    80001424:	02078793          	addi	a5,a5,32
    80001428:	02070713          	addi	a4,a4,32
    8000142c:	fed792e3          	bne	a5,a3,80001410 <fork+0x56>
  np->trapframe->a0 = 0;
    80001430:	058a3783          	ld	a5,88(s4)
    80001434:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001438:	0d0a8493          	addi	s1,s5,208
    8000143c:	0d0a0913          	addi	s2,s4,208
    80001440:	150a8993          	addi	s3,s5,336
    80001444:	a00d                	j	80001466 <fork+0xac>
    freeproc(np);
    80001446:	8552                	mv	a0,s4
    80001448:	00000097          	auipc	ra,0x0
    8000144c:	d52080e7          	jalr	-686(ra) # 8000119a <freeproc>
    release(&np->lock);
    80001450:	8552                	mv	a0,s4
    80001452:	00005097          	auipc	ra,0x5
    80001456:	e6a080e7          	jalr	-406(ra) # 800062bc <release>
    return -1;
    8000145a:	597d                	li	s2,-1
    8000145c:	a059                	j	800014e2 <fork+0x128>
  for(i = 0; i < NOFILE; i++)
    8000145e:	04a1                	addi	s1,s1,8
    80001460:	0921                	addi	s2,s2,8
    80001462:	01348b63          	beq	s1,s3,80001478 <fork+0xbe>
    if(p->ofile[i])
    80001466:	6088                	ld	a0,0(s1)
    80001468:	d97d                	beqz	a0,8000145e <fork+0xa4>
      np->ofile[i] = filedup(p->ofile[i]);
    8000146a:	00002097          	auipc	ra,0x2
    8000146e:	640080e7          	jalr	1600(ra) # 80003aaa <filedup>
    80001472:	00a93023          	sd	a0,0(s2)
    80001476:	b7e5                	j	8000145e <fork+0xa4>
  np->cwd = idup(p->cwd);
    80001478:	150ab503          	ld	a0,336(s5)
    8000147c:	00001097          	auipc	ra,0x1
    80001480:	79e080e7          	jalr	1950(ra) # 80002c1a <idup>
    80001484:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001488:	4641                	li	a2,16
    8000148a:	158a8593          	addi	a1,s5,344
    8000148e:	158a0513          	addi	a0,s4,344
    80001492:	fffff097          	auipc	ra,0xfffff
    80001496:	fb2080e7          	jalr	-78(ra) # 80000444 <safestrcpy>
  pid = np->pid;
    8000149a:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    8000149e:	8552                	mv	a0,s4
    800014a0:	00005097          	auipc	ra,0x5
    800014a4:	e1c080e7          	jalr	-484(ra) # 800062bc <release>
  acquire(&wait_lock);
    800014a8:	00228497          	auipc	s1,0x228
    800014ac:	bc048493          	addi	s1,s1,-1088 # 80229068 <wait_lock>
    800014b0:	8526                	mv	a0,s1
    800014b2:	00005097          	auipc	ra,0x5
    800014b6:	d56080e7          	jalr	-682(ra) # 80006208 <acquire>
  np->parent = p;
    800014ba:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    800014be:	8526                	mv	a0,s1
    800014c0:	00005097          	auipc	ra,0x5
    800014c4:	dfc080e7          	jalr	-516(ra) # 800062bc <release>
  acquire(&np->lock);
    800014c8:	8552                	mv	a0,s4
    800014ca:	00005097          	auipc	ra,0x5
    800014ce:	d3e080e7          	jalr	-706(ra) # 80006208 <acquire>
  np->state = RUNNABLE;
    800014d2:	478d                	li	a5,3
    800014d4:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    800014d8:	8552                	mv	a0,s4
    800014da:	00005097          	auipc	ra,0x5
    800014de:	de2080e7          	jalr	-542(ra) # 800062bc <release>
}
    800014e2:	854a                	mv	a0,s2
    800014e4:	70e2                	ld	ra,56(sp)
    800014e6:	7442                	ld	s0,48(sp)
    800014e8:	74a2                	ld	s1,40(sp)
    800014ea:	7902                	ld	s2,32(sp)
    800014ec:	69e2                	ld	s3,24(sp)
    800014ee:	6a42                	ld	s4,16(sp)
    800014f0:	6aa2                	ld	s5,8(sp)
    800014f2:	6121                	addi	sp,sp,64
    800014f4:	8082                	ret
    return -1;
    800014f6:	597d                	li	s2,-1
    800014f8:	b7ed                	j	800014e2 <fork+0x128>

00000000800014fa <scheduler>:
{
    800014fa:	7139                	addi	sp,sp,-64
    800014fc:	fc06                	sd	ra,56(sp)
    800014fe:	f822                	sd	s0,48(sp)
    80001500:	f426                	sd	s1,40(sp)
    80001502:	f04a                	sd	s2,32(sp)
    80001504:	ec4e                	sd	s3,24(sp)
    80001506:	e852                	sd	s4,16(sp)
    80001508:	e456                	sd	s5,8(sp)
    8000150a:	e05a                	sd	s6,0(sp)
    8000150c:	0080                	addi	s0,sp,64
    8000150e:	8792                	mv	a5,tp
  int id = r_tp();
    80001510:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001512:	00779a93          	slli	s5,a5,0x7
    80001516:	00228717          	auipc	a4,0x228
    8000151a:	b3a70713          	addi	a4,a4,-1222 # 80229050 <pid_lock>
    8000151e:	9756                	add	a4,a4,s5
    80001520:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001524:	00228717          	auipc	a4,0x228
    80001528:	b6470713          	addi	a4,a4,-1180 # 80229088 <cpus+0x8>
    8000152c:	9aba                	add	s5,s5,a4
      if(p->state == RUNNABLE) {
    8000152e:	498d                	li	s3,3
        p->state = RUNNING;
    80001530:	4b11                	li	s6,4
        c->proc = p;
    80001532:	079e                	slli	a5,a5,0x7
    80001534:	00228a17          	auipc	s4,0x228
    80001538:	b1ca0a13          	addi	s4,s4,-1252 # 80229050 <pid_lock>
    8000153c:	9a3e                	add	s4,s4,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    8000153e:	0022e917          	auipc	s2,0x22e
    80001542:	94290913          	addi	s2,s2,-1726 # 8022ee80 <tickslock>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001546:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000154a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000154e:	10079073          	csrw	sstatus,a5
    80001552:	00228497          	auipc	s1,0x228
    80001556:	f2e48493          	addi	s1,s1,-210 # 80229480 <proc>
    8000155a:	a811                	j	8000156e <scheduler+0x74>
      release(&p->lock);
    8000155c:	8526                	mv	a0,s1
    8000155e:	00005097          	auipc	ra,0x5
    80001562:	d5e080e7          	jalr	-674(ra) # 800062bc <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001566:	16848493          	addi	s1,s1,360
    8000156a:	fd248ee3          	beq	s1,s2,80001546 <scheduler+0x4c>
      acquire(&p->lock);
    8000156e:	8526                	mv	a0,s1
    80001570:	00005097          	auipc	ra,0x5
    80001574:	c98080e7          	jalr	-872(ra) # 80006208 <acquire>
      if(p->state == RUNNABLE) {
    80001578:	4c9c                	lw	a5,24(s1)
    8000157a:	ff3791e3          	bne	a5,s3,8000155c <scheduler+0x62>
        p->state = RUNNING;
    8000157e:	0164ac23          	sw	s6,24(s1)
        c->proc = p;
    80001582:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001586:	06048593          	addi	a1,s1,96
    8000158a:	8556                	mv	a0,s5
    8000158c:	00000097          	auipc	ra,0x0
    80001590:	620080e7          	jalr	1568(ra) # 80001bac <swtch>
        c->proc = 0;
    80001594:	020a3823          	sd	zero,48(s4)
    80001598:	b7d1                	j	8000155c <scheduler+0x62>

000000008000159a <sched>:
{
    8000159a:	7179                	addi	sp,sp,-48
    8000159c:	f406                	sd	ra,40(sp)
    8000159e:	f022                	sd	s0,32(sp)
    800015a0:	ec26                	sd	s1,24(sp)
    800015a2:	e84a                	sd	s2,16(sp)
    800015a4:	e44e                	sd	s3,8(sp)
    800015a6:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800015a8:	00000097          	auipc	ra,0x0
    800015ac:	a40080e7          	jalr	-1472(ra) # 80000fe8 <myproc>
    800015b0:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    800015b2:	00005097          	auipc	ra,0x5
    800015b6:	bdc080e7          	jalr	-1060(ra) # 8000618e <holding>
    800015ba:	c93d                	beqz	a0,80001630 <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    800015bc:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    800015be:	2781                	sext.w	a5,a5
    800015c0:	079e                	slli	a5,a5,0x7
    800015c2:	00228717          	auipc	a4,0x228
    800015c6:	a8e70713          	addi	a4,a4,-1394 # 80229050 <pid_lock>
    800015ca:	97ba                	add	a5,a5,a4
    800015cc:	0a87a703          	lw	a4,168(a5)
    800015d0:	4785                	li	a5,1
    800015d2:	06f71763          	bne	a4,a5,80001640 <sched+0xa6>
  if(p->state == RUNNING)
    800015d6:	4c98                	lw	a4,24(s1)
    800015d8:	4791                	li	a5,4
    800015da:	06f70b63          	beq	a4,a5,80001650 <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800015de:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800015e2:	8b89                	andi	a5,a5,2
  if(intr_get())
    800015e4:	efb5                	bnez	a5,80001660 <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    800015e6:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    800015e8:	00228917          	auipc	s2,0x228
    800015ec:	a6890913          	addi	s2,s2,-1432 # 80229050 <pid_lock>
    800015f0:	2781                	sext.w	a5,a5
    800015f2:	079e                	slli	a5,a5,0x7
    800015f4:	97ca                	add	a5,a5,s2
    800015f6:	0ac7a983          	lw	s3,172(a5)
    800015fa:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    800015fc:	2781                	sext.w	a5,a5
    800015fe:	079e                	slli	a5,a5,0x7
    80001600:	00228597          	auipc	a1,0x228
    80001604:	a8858593          	addi	a1,a1,-1400 # 80229088 <cpus+0x8>
    80001608:	95be                	add	a1,a1,a5
    8000160a:	06048513          	addi	a0,s1,96
    8000160e:	00000097          	auipc	ra,0x0
    80001612:	59e080e7          	jalr	1438(ra) # 80001bac <swtch>
    80001616:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001618:	2781                	sext.w	a5,a5
    8000161a:	079e                	slli	a5,a5,0x7
    8000161c:	993e                	add	s2,s2,a5
    8000161e:	0b392623          	sw	s3,172(s2)
}
    80001622:	70a2                	ld	ra,40(sp)
    80001624:	7402                	ld	s0,32(sp)
    80001626:	64e2                	ld	s1,24(sp)
    80001628:	6942                	ld	s2,16(sp)
    8000162a:	69a2                	ld	s3,8(sp)
    8000162c:	6145                	addi	sp,sp,48
    8000162e:	8082                	ret
    panic("sched p->lock");
    80001630:	00007517          	auipc	a0,0x7
    80001634:	b6850513          	addi	a0,a0,-1176 # 80008198 <etext+0x198>
    80001638:	00004097          	auipc	ra,0x4
    8000163c:	698080e7          	jalr	1688(ra) # 80005cd0 <panic>
    panic("sched locks");
    80001640:	00007517          	auipc	a0,0x7
    80001644:	b6850513          	addi	a0,a0,-1176 # 800081a8 <etext+0x1a8>
    80001648:	00004097          	auipc	ra,0x4
    8000164c:	688080e7          	jalr	1672(ra) # 80005cd0 <panic>
    panic("sched running");
    80001650:	00007517          	auipc	a0,0x7
    80001654:	b6850513          	addi	a0,a0,-1176 # 800081b8 <etext+0x1b8>
    80001658:	00004097          	auipc	ra,0x4
    8000165c:	678080e7          	jalr	1656(ra) # 80005cd0 <panic>
    panic("sched interruptible");
    80001660:	00007517          	auipc	a0,0x7
    80001664:	b6850513          	addi	a0,a0,-1176 # 800081c8 <etext+0x1c8>
    80001668:	00004097          	auipc	ra,0x4
    8000166c:	668080e7          	jalr	1640(ra) # 80005cd0 <panic>

0000000080001670 <yield>:
{
    80001670:	1101                	addi	sp,sp,-32
    80001672:	ec06                	sd	ra,24(sp)
    80001674:	e822                	sd	s0,16(sp)
    80001676:	e426                	sd	s1,8(sp)
    80001678:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000167a:	00000097          	auipc	ra,0x0
    8000167e:	96e080e7          	jalr	-1682(ra) # 80000fe8 <myproc>
    80001682:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001684:	00005097          	auipc	ra,0x5
    80001688:	b84080e7          	jalr	-1148(ra) # 80006208 <acquire>
  p->state = RUNNABLE;
    8000168c:	478d                	li	a5,3
    8000168e:	cc9c                	sw	a5,24(s1)
  sched();
    80001690:	00000097          	auipc	ra,0x0
    80001694:	f0a080e7          	jalr	-246(ra) # 8000159a <sched>
  release(&p->lock);
    80001698:	8526                	mv	a0,s1
    8000169a:	00005097          	auipc	ra,0x5
    8000169e:	c22080e7          	jalr	-990(ra) # 800062bc <release>
}
    800016a2:	60e2                	ld	ra,24(sp)
    800016a4:	6442                	ld	s0,16(sp)
    800016a6:	64a2                	ld	s1,8(sp)
    800016a8:	6105                	addi	sp,sp,32
    800016aa:	8082                	ret

00000000800016ac <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    800016ac:	7179                	addi	sp,sp,-48
    800016ae:	f406                	sd	ra,40(sp)
    800016b0:	f022                	sd	s0,32(sp)
    800016b2:	ec26                	sd	s1,24(sp)
    800016b4:	e84a                	sd	s2,16(sp)
    800016b6:	e44e                	sd	s3,8(sp)
    800016b8:	1800                	addi	s0,sp,48
    800016ba:	89aa                	mv	s3,a0
    800016bc:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800016be:	00000097          	auipc	ra,0x0
    800016c2:	92a080e7          	jalr	-1750(ra) # 80000fe8 <myproc>
    800016c6:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    800016c8:	00005097          	auipc	ra,0x5
    800016cc:	b40080e7          	jalr	-1216(ra) # 80006208 <acquire>
  release(lk);
    800016d0:	854a                	mv	a0,s2
    800016d2:	00005097          	auipc	ra,0x5
    800016d6:	bea080e7          	jalr	-1046(ra) # 800062bc <release>

  // Go to sleep.
  p->chan = chan;
    800016da:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    800016de:	4789                	li	a5,2
    800016e0:	cc9c                	sw	a5,24(s1)

  sched();
    800016e2:	00000097          	auipc	ra,0x0
    800016e6:	eb8080e7          	jalr	-328(ra) # 8000159a <sched>

  // Tidy up.
  p->chan = 0;
    800016ea:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    800016ee:	8526                	mv	a0,s1
    800016f0:	00005097          	auipc	ra,0x5
    800016f4:	bcc080e7          	jalr	-1076(ra) # 800062bc <release>
  acquire(lk);
    800016f8:	854a                	mv	a0,s2
    800016fa:	00005097          	auipc	ra,0x5
    800016fe:	b0e080e7          	jalr	-1266(ra) # 80006208 <acquire>
}
    80001702:	70a2                	ld	ra,40(sp)
    80001704:	7402                	ld	s0,32(sp)
    80001706:	64e2                	ld	s1,24(sp)
    80001708:	6942                	ld	s2,16(sp)
    8000170a:	69a2                	ld	s3,8(sp)
    8000170c:	6145                	addi	sp,sp,48
    8000170e:	8082                	ret

0000000080001710 <wait>:
{
    80001710:	715d                	addi	sp,sp,-80
    80001712:	e486                	sd	ra,72(sp)
    80001714:	e0a2                	sd	s0,64(sp)
    80001716:	fc26                	sd	s1,56(sp)
    80001718:	f84a                	sd	s2,48(sp)
    8000171a:	f44e                	sd	s3,40(sp)
    8000171c:	f052                	sd	s4,32(sp)
    8000171e:	ec56                	sd	s5,24(sp)
    80001720:	e85a                	sd	s6,16(sp)
    80001722:	e45e                	sd	s7,8(sp)
    80001724:	e062                	sd	s8,0(sp)
    80001726:	0880                	addi	s0,sp,80
    80001728:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000172a:	00000097          	auipc	ra,0x0
    8000172e:	8be080e7          	jalr	-1858(ra) # 80000fe8 <myproc>
    80001732:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80001734:	00228517          	auipc	a0,0x228
    80001738:	93450513          	addi	a0,a0,-1740 # 80229068 <wait_lock>
    8000173c:	00005097          	auipc	ra,0x5
    80001740:	acc080e7          	jalr	-1332(ra) # 80006208 <acquire>
    havekids = 0;
    80001744:	4b81                	li	s7,0
        if(np->state == ZOMBIE){
    80001746:	4a15                	li	s4,5
        havekids = 1;
    80001748:	4a85                	li	s5,1
    for(np = proc; np < &proc[NPROC]; np++){
    8000174a:	0022d997          	auipc	s3,0x22d
    8000174e:	73698993          	addi	s3,s3,1846 # 8022ee80 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80001752:	00228c17          	auipc	s8,0x228
    80001756:	916c0c13          	addi	s8,s8,-1770 # 80229068 <wait_lock>
    havekids = 0;
    8000175a:	875e                	mv	a4,s7
    for(np = proc; np < &proc[NPROC]; np++){
    8000175c:	00228497          	auipc	s1,0x228
    80001760:	d2448493          	addi	s1,s1,-732 # 80229480 <proc>
    80001764:	a0bd                	j	800017d2 <wait+0xc2>
          pid = np->pid;
    80001766:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    8000176a:	000b0e63          	beqz	s6,80001786 <wait+0x76>
    8000176e:	4691                	li	a3,4
    80001770:	02c48613          	addi	a2,s1,44
    80001774:	85da                	mv	a1,s6
    80001776:	05093503          	ld	a0,80(s2)
    8000177a:	fffff097          	auipc	ra,0xfffff
    8000177e:	51c080e7          	jalr	1308(ra) # 80000c96 <copyout>
    80001782:	02054563          	bltz	a0,800017ac <wait+0x9c>
          freeproc(np);
    80001786:	8526                	mv	a0,s1
    80001788:	00000097          	auipc	ra,0x0
    8000178c:	a12080e7          	jalr	-1518(ra) # 8000119a <freeproc>
          release(&np->lock);
    80001790:	8526                	mv	a0,s1
    80001792:	00005097          	auipc	ra,0x5
    80001796:	b2a080e7          	jalr	-1238(ra) # 800062bc <release>
          release(&wait_lock);
    8000179a:	00228517          	auipc	a0,0x228
    8000179e:	8ce50513          	addi	a0,a0,-1842 # 80229068 <wait_lock>
    800017a2:	00005097          	auipc	ra,0x5
    800017a6:	b1a080e7          	jalr	-1254(ra) # 800062bc <release>
          return pid;
    800017aa:	a09d                	j	80001810 <wait+0x100>
            release(&np->lock);
    800017ac:	8526                	mv	a0,s1
    800017ae:	00005097          	auipc	ra,0x5
    800017b2:	b0e080e7          	jalr	-1266(ra) # 800062bc <release>
            release(&wait_lock);
    800017b6:	00228517          	auipc	a0,0x228
    800017ba:	8b250513          	addi	a0,a0,-1870 # 80229068 <wait_lock>
    800017be:	00005097          	auipc	ra,0x5
    800017c2:	afe080e7          	jalr	-1282(ra) # 800062bc <release>
            return -1;
    800017c6:	59fd                	li	s3,-1
    800017c8:	a0a1                	j	80001810 <wait+0x100>
    for(np = proc; np < &proc[NPROC]; np++){
    800017ca:	16848493          	addi	s1,s1,360
    800017ce:	03348463          	beq	s1,s3,800017f6 <wait+0xe6>
      if(np->parent == p){
    800017d2:	7c9c                	ld	a5,56(s1)
    800017d4:	ff279be3          	bne	a5,s2,800017ca <wait+0xba>
        acquire(&np->lock);
    800017d8:	8526                	mv	a0,s1
    800017da:	00005097          	auipc	ra,0x5
    800017de:	a2e080e7          	jalr	-1490(ra) # 80006208 <acquire>
        if(np->state == ZOMBIE){
    800017e2:	4c9c                	lw	a5,24(s1)
    800017e4:	f94781e3          	beq	a5,s4,80001766 <wait+0x56>
        release(&np->lock);
    800017e8:	8526                	mv	a0,s1
    800017ea:	00005097          	auipc	ra,0x5
    800017ee:	ad2080e7          	jalr	-1326(ra) # 800062bc <release>
        havekids = 1;
    800017f2:	8756                	mv	a4,s5
    800017f4:	bfd9                	j	800017ca <wait+0xba>
    if(!havekids || p->killed){
    800017f6:	c701                	beqz	a4,800017fe <wait+0xee>
    800017f8:	02892783          	lw	a5,40(s2)
    800017fc:	c79d                	beqz	a5,8000182a <wait+0x11a>
      release(&wait_lock);
    800017fe:	00228517          	auipc	a0,0x228
    80001802:	86a50513          	addi	a0,a0,-1942 # 80229068 <wait_lock>
    80001806:	00005097          	auipc	ra,0x5
    8000180a:	ab6080e7          	jalr	-1354(ra) # 800062bc <release>
      return -1;
    8000180e:	59fd                	li	s3,-1
}
    80001810:	854e                	mv	a0,s3
    80001812:	60a6                	ld	ra,72(sp)
    80001814:	6406                	ld	s0,64(sp)
    80001816:	74e2                	ld	s1,56(sp)
    80001818:	7942                	ld	s2,48(sp)
    8000181a:	79a2                	ld	s3,40(sp)
    8000181c:	7a02                	ld	s4,32(sp)
    8000181e:	6ae2                	ld	s5,24(sp)
    80001820:	6b42                	ld	s6,16(sp)
    80001822:	6ba2                	ld	s7,8(sp)
    80001824:	6c02                	ld	s8,0(sp)
    80001826:	6161                	addi	sp,sp,80
    80001828:	8082                	ret
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000182a:	85e2                	mv	a1,s8
    8000182c:	854a                	mv	a0,s2
    8000182e:	00000097          	auipc	ra,0x0
    80001832:	e7e080e7          	jalr	-386(ra) # 800016ac <sleep>
    havekids = 0;
    80001836:	b715                	j	8000175a <wait+0x4a>

0000000080001838 <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void
wakeup(void *chan)
{
    80001838:	7139                	addi	sp,sp,-64
    8000183a:	fc06                	sd	ra,56(sp)
    8000183c:	f822                	sd	s0,48(sp)
    8000183e:	f426                	sd	s1,40(sp)
    80001840:	f04a                	sd	s2,32(sp)
    80001842:	ec4e                	sd	s3,24(sp)
    80001844:	e852                	sd	s4,16(sp)
    80001846:	e456                	sd	s5,8(sp)
    80001848:	0080                	addi	s0,sp,64
    8000184a:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000184c:	00228497          	auipc	s1,0x228
    80001850:	c3448493          	addi	s1,s1,-972 # 80229480 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001854:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001856:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001858:	0022d917          	auipc	s2,0x22d
    8000185c:	62890913          	addi	s2,s2,1576 # 8022ee80 <tickslock>
    80001860:	a811                	j	80001874 <wakeup+0x3c>
      }
      release(&p->lock);
    80001862:	8526                	mv	a0,s1
    80001864:	00005097          	auipc	ra,0x5
    80001868:	a58080e7          	jalr	-1448(ra) # 800062bc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000186c:	16848493          	addi	s1,s1,360
    80001870:	03248663          	beq	s1,s2,8000189c <wakeup+0x64>
    if(p != myproc()){
    80001874:	fffff097          	auipc	ra,0xfffff
    80001878:	774080e7          	jalr	1908(ra) # 80000fe8 <myproc>
    8000187c:	fea488e3          	beq	s1,a0,8000186c <wakeup+0x34>
      acquire(&p->lock);
    80001880:	8526                	mv	a0,s1
    80001882:	00005097          	auipc	ra,0x5
    80001886:	986080e7          	jalr	-1658(ra) # 80006208 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    8000188a:	4c9c                	lw	a5,24(s1)
    8000188c:	fd379be3          	bne	a5,s3,80001862 <wakeup+0x2a>
    80001890:	709c                	ld	a5,32(s1)
    80001892:	fd4798e3          	bne	a5,s4,80001862 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001896:	0154ac23          	sw	s5,24(s1)
    8000189a:	b7e1                	j	80001862 <wakeup+0x2a>
    }
  }
}
    8000189c:	70e2                	ld	ra,56(sp)
    8000189e:	7442                	ld	s0,48(sp)
    800018a0:	74a2                	ld	s1,40(sp)
    800018a2:	7902                	ld	s2,32(sp)
    800018a4:	69e2                	ld	s3,24(sp)
    800018a6:	6a42                	ld	s4,16(sp)
    800018a8:	6aa2                	ld	s5,8(sp)
    800018aa:	6121                	addi	sp,sp,64
    800018ac:	8082                	ret

00000000800018ae <reparent>:
{
    800018ae:	7179                	addi	sp,sp,-48
    800018b0:	f406                	sd	ra,40(sp)
    800018b2:	f022                	sd	s0,32(sp)
    800018b4:	ec26                	sd	s1,24(sp)
    800018b6:	e84a                	sd	s2,16(sp)
    800018b8:	e44e                	sd	s3,8(sp)
    800018ba:	e052                	sd	s4,0(sp)
    800018bc:	1800                	addi	s0,sp,48
    800018be:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800018c0:	00228497          	auipc	s1,0x228
    800018c4:	bc048493          	addi	s1,s1,-1088 # 80229480 <proc>
      pp->parent = initproc;
    800018c8:	00007a17          	auipc	s4,0x7
    800018cc:	748a0a13          	addi	s4,s4,1864 # 80009010 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800018d0:	0022d997          	auipc	s3,0x22d
    800018d4:	5b098993          	addi	s3,s3,1456 # 8022ee80 <tickslock>
    800018d8:	a029                	j	800018e2 <reparent+0x34>
    800018da:	16848493          	addi	s1,s1,360
    800018de:	01348d63          	beq	s1,s3,800018f8 <reparent+0x4a>
    if(pp->parent == p){
    800018e2:	7c9c                	ld	a5,56(s1)
    800018e4:	ff279be3          	bne	a5,s2,800018da <reparent+0x2c>
      pp->parent = initproc;
    800018e8:	000a3503          	ld	a0,0(s4)
    800018ec:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800018ee:	00000097          	auipc	ra,0x0
    800018f2:	f4a080e7          	jalr	-182(ra) # 80001838 <wakeup>
    800018f6:	b7d5                	j	800018da <reparent+0x2c>
}
    800018f8:	70a2                	ld	ra,40(sp)
    800018fa:	7402                	ld	s0,32(sp)
    800018fc:	64e2                	ld	s1,24(sp)
    800018fe:	6942                	ld	s2,16(sp)
    80001900:	69a2                	ld	s3,8(sp)
    80001902:	6a02                	ld	s4,0(sp)
    80001904:	6145                	addi	sp,sp,48
    80001906:	8082                	ret

0000000080001908 <exit>:
{
    80001908:	7179                	addi	sp,sp,-48
    8000190a:	f406                	sd	ra,40(sp)
    8000190c:	f022                	sd	s0,32(sp)
    8000190e:	ec26                	sd	s1,24(sp)
    80001910:	e84a                	sd	s2,16(sp)
    80001912:	e44e                	sd	s3,8(sp)
    80001914:	e052                	sd	s4,0(sp)
    80001916:	1800                	addi	s0,sp,48
    80001918:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000191a:	fffff097          	auipc	ra,0xfffff
    8000191e:	6ce080e7          	jalr	1742(ra) # 80000fe8 <myproc>
    80001922:	89aa                	mv	s3,a0
  if(p == initproc)
    80001924:	00007797          	auipc	a5,0x7
    80001928:	6ec7b783          	ld	a5,1772(a5) # 80009010 <initproc>
    8000192c:	0d050493          	addi	s1,a0,208
    80001930:	15050913          	addi	s2,a0,336
    80001934:	02a79363          	bne	a5,a0,8000195a <exit+0x52>
    panic("init exiting");
    80001938:	00007517          	auipc	a0,0x7
    8000193c:	8a850513          	addi	a0,a0,-1880 # 800081e0 <etext+0x1e0>
    80001940:	00004097          	auipc	ra,0x4
    80001944:	390080e7          	jalr	912(ra) # 80005cd0 <panic>
      fileclose(f);
    80001948:	00002097          	auipc	ra,0x2
    8000194c:	1b4080e7          	jalr	436(ra) # 80003afc <fileclose>
      p->ofile[fd] = 0;
    80001950:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80001954:	04a1                	addi	s1,s1,8
    80001956:	01248563          	beq	s1,s2,80001960 <exit+0x58>
    if(p->ofile[fd]){
    8000195a:	6088                	ld	a0,0(s1)
    8000195c:	f575                	bnez	a0,80001948 <exit+0x40>
    8000195e:	bfdd                	j	80001954 <exit+0x4c>
  begin_op();
    80001960:	00002097          	auipc	ra,0x2
    80001964:	cd4080e7          	jalr	-812(ra) # 80003634 <begin_op>
  iput(p->cwd);
    80001968:	1509b503          	ld	a0,336(s3)
    8000196c:	00001097          	auipc	ra,0x1
    80001970:	4a6080e7          	jalr	1190(ra) # 80002e12 <iput>
  end_op();
    80001974:	00002097          	auipc	ra,0x2
    80001978:	d3e080e7          	jalr	-706(ra) # 800036b2 <end_op>
  p->cwd = 0;
    8000197c:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80001980:	00227497          	auipc	s1,0x227
    80001984:	6e848493          	addi	s1,s1,1768 # 80229068 <wait_lock>
    80001988:	8526                	mv	a0,s1
    8000198a:	00005097          	auipc	ra,0x5
    8000198e:	87e080e7          	jalr	-1922(ra) # 80006208 <acquire>
  reparent(p);
    80001992:	854e                	mv	a0,s3
    80001994:	00000097          	auipc	ra,0x0
    80001998:	f1a080e7          	jalr	-230(ra) # 800018ae <reparent>
  wakeup(p->parent);
    8000199c:	0389b503          	ld	a0,56(s3)
    800019a0:	00000097          	auipc	ra,0x0
    800019a4:	e98080e7          	jalr	-360(ra) # 80001838 <wakeup>
  acquire(&p->lock);
    800019a8:	854e                	mv	a0,s3
    800019aa:	00005097          	auipc	ra,0x5
    800019ae:	85e080e7          	jalr	-1954(ra) # 80006208 <acquire>
  p->xstate = status;
    800019b2:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800019b6:	4795                	li	a5,5
    800019b8:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800019bc:	8526                	mv	a0,s1
    800019be:	00005097          	auipc	ra,0x5
    800019c2:	8fe080e7          	jalr	-1794(ra) # 800062bc <release>
  sched();
    800019c6:	00000097          	auipc	ra,0x0
    800019ca:	bd4080e7          	jalr	-1068(ra) # 8000159a <sched>
  panic("zombie exit");
    800019ce:	00007517          	auipc	a0,0x7
    800019d2:	82250513          	addi	a0,a0,-2014 # 800081f0 <etext+0x1f0>
    800019d6:	00004097          	auipc	ra,0x4
    800019da:	2fa080e7          	jalr	762(ra) # 80005cd0 <panic>

00000000800019de <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    800019de:	7179                	addi	sp,sp,-48
    800019e0:	f406                	sd	ra,40(sp)
    800019e2:	f022                	sd	s0,32(sp)
    800019e4:	ec26                	sd	s1,24(sp)
    800019e6:	e84a                	sd	s2,16(sp)
    800019e8:	e44e                	sd	s3,8(sp)
    800019ea:	1800                	addi	s0,sp,48
    800019ec:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800019ee:	00228497          	auipc	s1,0x228
    800019f2:	a9248493          	addi	s1,s1,-1390 # 80229480 <proc>
    800019f6:	0022d997          	auipc	s3,0x22d
    800019fa:	48a98993          	addi	s3,s3,1162 # 8022ee80 <tickslock>
    acquire(&p->lock);
    800019fe:	8526                	mv	a0,s1
    80001a00:	00005097          	auipc	ra,0x5
    80001a04:	808080e7          	jalr	-2040(ra) # 80006208 <acquire>
    if(p->pid == pid){
    80001a08:	589c                	lw	a5,48(s1)
    80001a0a:	01278d63          	beq	a5,s2,80001a24 <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80001a0e:	8526                	mv	a0,s1
    80001a10:	00005097          	auipc	ra,0x5
    80001a14:	8ac080e7          	jalr	-1876(ra) # 800062bc <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80001a18:	16848493          	addi	s1,s1,360
    80001a1c:	ff3491e3          	bne	s1,s3,800019fe <kill+0x20>
  }
  return -1;
    80001a20:	557d                	li	a0,-1
    80001a22:	a829                	j	80001a3c <kill+0x5e>
      p->killed = 1;
    80001a24:	4785                	li	a5,1
    80001a26:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80001a28:	4c98                	lw	a4,24(s1)
    80001a2a:	4789                	li	a5,2
    80001a2c:	00f70f63          	beq	a4,a5,80001a4a <kill+0x6c>
      release(&p->lock);
    80001a30:	8526                	mv	a0,s1
    80001a32:	00005097          	auipc	ra,0x5
    80001a36:	88a080e7          	jalr	-1910(ra) # 800062bc <release>
      return 0;
    80001a3a:	4501                	li	a0,0
}
    80001a3c:	70a2                	ld	ra,40(sp)
    80001a3e:	7402                	ld	s0,32(sp)
    80001a40:	64e2                	ld	s1,24(sp)
    80001a42:	6942                	ld	s2,16(sp)
    80001a44:	69a2                	ld	s3,8(sp)
    80001a46:	6145                	addi	sp,sp,48
    80001a48:	8082                	ret
        p->state = RUNNABLE;
    80001a4a:	478d                	li	a5,3
    80001a4c:	cc9c                	sw	a5,24(s1)
    80001a4e:	b7cd                	j	80001a30 <kill+0x52>

0000000080001a50 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80001a50:	7179                	addi	sp,sp,-48
    80001a52:	f406                	sd	ra,40(sp)
    80001a54:	f022                	sd	s0,32(sp)
    80001a56:	ec26                	sd	s1,24(sp)
    80001a58:	e84a                	sd	s2,16(sp)
    80001a5a:	e44e                	sd	s3,8(sp)
    80001a5c:	e052                	sd	s4,0(sp)
    80001a5e:	1800                	addi	s0,sp,48
    80001a60:	84aa                	mv	s1,a0
    80001a62:	892e                	mv	s2,a1
    80001a64:	89b2                	mv	s3,a2
    80001a66:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80001a68:	fffff097          	auipc	ra,0xfffff
    80001a6c:	580080e7          	jalr	1408(ra) # 80000fe8 <myproc>
  if(user_dst){
    80001a70:	c08d                	beqz	s1,80001a92 <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    80001a72:	86d2                	mv	a3,s4
    80001a74:	864e                	mv	a2,s3
    80001a76:	85ca                	mv	a1,s2
    80001a78:	6928                	ld	a0,80(a0)
    80001a7a:	fffff097          	auipc	ra,0xfffff
    80001a7e:	21c080e7          	jalr	540(ra) # 80000c96 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80001a82:	70a2                	ld	ra,40(sp)
    80001a84:	7402                	ld	s0,32(sp)
    80001a86:	64e2                	ld	s1,24(sp)
    80001a88:	6942                	ld	s2,16(sp)
    80001a8a:	69a2                	ld	s3,8(sp)
    80001a8c:	6a02                	ld	s4,0(sp)
    80001a8e:	6145                	addi	sp,sp,48
    80001a90:	8082                	ret
    memmove((char *)dst, src, len);
    80001a92:	000a061b          	sext.w	a2,s4
    80001a96:	85ce                	mv	a1,s3
    80001a98:	854a                	mv	a0,s2
    80001a9a:	fffff097          	auipc	ra,0xfffff
    80001a9e:	8bc080e7          	jalr	-1860(ra) # 80000356 <memmove>
    return 0;
    80001aa2:	8526                	mv	a0,s1
    80001aa4:	bff9                	j	80001a82 <either_copyout+0x32>

0000000080001aa6 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80001aa6:	7179                	addi	sp,sp,-48
    80001aa8:	f406                	sd	ra,40(sp)
    80001aaa:	f022                	sd	s0,32(sp)
    80001aac:	ec26                	sd	s1,24(sp)
    80001aae:	e84a                	sd	s2,16(sp)
    80001ab0:	e44e                	sd	s3,8(sp)
    80001ab2:	e052                	sd	s4,0(sp)
    80001ab4:	1800                	addi	s0,sp,48
    80001ab6:	892a                	mv	s2,a0
    80001ab8:	84ae                	mv	s1,a1
    80001aba:	89b2                	mv	s3,a2
    80001abc:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80001abe:	fffff097          	auipc	ra,0xfffff
    80001ac2:	52a080e7          	jalr	1322(ra) # 80000fe8 <myproc>
  if(user_src){
    80001ac6:	c08d                	beqz	s1,80001ae8 <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    80001ac8:	86d2                	mv	a3,s4
    80001aca:	864e                	mv	a2,s3
    80001acc:	85ca                	mv	a1,s2
    80001ace:	6928                	ld	a0,80(a0)
    80001ad0:	fffff097          	auipc	ra,0xfffff
    80001ad4:	268080e7          	jalr	616(ra) # 80000d38 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80001ad8:	70a2                	ld	ra,40(sp)
    80001ada:	7402                	ld	s0,32(sp)
    80001adc:	64e2                	ld	s1,24(sp)
    80001ade:	6942                	ld	s2,16(sp)
    80001ae0:	69a2                	ld	s3,8(sp)
    80001ae2:	6a02                	ld	s4,0(sp)
    80001ae4:	6145                	addi	sp,sp,48
    80001ae6:	8082                	ret
    memmove(dst, (char*)src, len);
    80001ae8:	000a061b          	sext.w	a2,s4
    80001aec:	85ce                	mv	a1,s3
    80001aee:	854a                	mv	a0,s2
    80001af0:	fffff097          	auipc	ra,0xfffff
    80001af4:	866080e7          	jalr	-1946(ra) # 80000356 <memmove>
    return 0;
    80001af8:	8526                	mv	a0,s1
    80001afa:	bff9                	j	80001ad8 <either_copyin+0x32>

0000000080001afc <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80001afc:	715d                	addi	sp,sp,-80
    80001afe:	e486                	sd	ra,72(sp)
    80001b00:	e0a2                	sd	s0,64(sp)
    80001b02:	fc26                	sd	s1,56(sp)
    80001b04:	f84a                	sd	s2,48(sp)
    80001b06:	f44e                	sd	s3,40(sp)
    80001b08:	f052                	sd	s4,32(sp)
    80001b0a:	ec56                	sd	s5,24(sp)
    80001b0c:	e85a                	sd	s6,16(sp)
    80001b0e:	e45e                	sd	s7,8(sp)
    80001b10:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80001b12:	00006517          	auipc	a0,0x6
    80001b16:	53650513          	addi	a0,a0,1334 # 80008048 <etext+0x48>
    80001b1a:	00004097          	auipc	ra,0x4
    80001b1e:	200080e7          	jalr	512(ra) # 80005d1a <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80001b22:	00228497          	auipc	s1,0x228
    80001b26:	ab648493          	addi	s1,s1,-1354 # 802295d8 <proc+0x158>
    80001b2a:	0022d917          	auipc	s2,0x22d
    80001b2e:	4ae90913          	addi	s2,s2,1198 # 8022efd8 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001b32:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80001b34:	00006997          	auipc	s3,0x6
    80001b38:	6cc98993          	addi	s3,s3,1740 # 80008200 <etext+0x200>
    printf("%d %s %s", p->pid, state, p->name);
    80001b3c:	00006a97          	auipc	s5,0x6
    80001b40:	6cca8a93          	addi	s5,s5,1740 # 80008208 <etext+0x208>
    printf("\n");
    80001b44:	00006a17          	auipc	s4,0x6
    80001b48:	504a0a13          	addi	s4,s4,1284 # 80008048 <etext+0x48>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001b4c:	00006b97          	auipc	s7,0x6
    80001b50:	6f4b8b93          	addi	s7,s7,1780 # 80008240 <states.0>
    80001b54:	a00d                	j	80001b76 <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    80001b56:	ed86a583          	lw	a1,-296(a3)
    80001b5a:	8556                	mv	a0,s5
    80001b5c:	00004097          	auipc	ra,0x4
    80001b60:	1be080e7          	jalr	446(ra) # 80005d1a <printf>
    printf("\n");
    80001b64:	8552                	mv	a0,s4
    80001b66:	00004097          	auipc	ra,0x4
    80001b6a:	1b4080e7          	jalr	436(ra) # 80005d1a <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80001b6e:	16848493          	addi	s1,s1,360
    80001b72:	03248263          	beq	s1,s2,80001b96 <procdump+0x9a>
    if(p->state == UNUSED)
    80001b76:	86a6                	mv	a3,s1
    80001b78:	ec04a783          	lw	a5,-320(s1)
    80001b7c:	dbed                	beqz	a5,80001b6e <procdump+0x72>
      state = "???";
    80001b7e:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001b80:	fcfb6be3          	bltu	s6,a5,80001b56 <procdump+0x5a>
    80001b84:	02079713          	slli	a4,a5,0x20
    80001b88:	01d75793          	srli	a5,a4,0x1d
    80001b8c:	97de                	add	a5,a5,s7
    80001b8e:	6390                	ld	a2,0(a5)
    80001b90:	f279                	bnez	a2,80001b56 <procdump+0x5a>
      state = "???";
    80001b92:	864e                	mv	a2,s3
    80001b94:	b7c9                	j	80001b56 <procdump+0x5a>
  }
}
    80001b96:	60a6                	ld	ra,72(sp)
    80001b98:	6406                	ld	s0,64(sp)
    80001b9a:	74e2                	ld	s1,56(sp)
    80001b9c:	7942                	ld	s2,48(sp)
    80001b9e:	79a2                	ld	s3,40(sp)
    80001ba0:	7a02                	ld	s4,32(sp)
    80001ba2:	6ae2                	ld	s5,24(sp)
    80001ba4:	6b42                	ld	s6,16(sp)
    80001ba6:	6ba2                	ld	s7,8(sp)
    80001ba8:	6161                	addi	sp,sp,80
    80001baa:	8082                	ret

0000000080001bac <swtch>:
    80001bac:	00153023          	sd	ra,0(a0)
    80001bb0:	00253423          	sd	sp,8(a0)
    80001bb4:	e900                	sd	s0,16(a0)
    80001bb6:	ed04                	sd	s1,24(a0)
    80001bb8:	03253023          	sd	s2,32(a0)
    80001bbc:	03353423          	sd	s3,40(a0)
    80001bc0:	03453823          	sd	s4,48(a0)
    80001bc4:	03553c23          	sd	s5,56(a0)
    80001bc8:	05653023          	sd	s6,64(a0)
    80001bcc:	05753423          	sd	s7,72(a0)
    80001bd0:	05853823          	sd	s8,80(a0)
    80001bd4:	05953c23          	sd	s9,88(a0)
    80001bd8:	07a53023          	sd	s10,96(a0)
    80001bdc:	07b53423          	sd	s11,104(a0)
    80001be0:	0005b083          	ld	ra,0(a1)
    80001be4:	0085b103          	ld	sp,8(a1)
    80001be8:	6980                	ld	s0,16(a1)
    80001bea:	6d84                	ld	s1,24(a1)
    80001bec:	0205b903          	ld	s2,32(a1)
    80001bf0:	0285b983          	ld	s3,40(a1)
    80001bf4:	0305ba03          	ld	s4,48(a1)
    80001bf8:	0385ba83          	ld	s5,56(a1)
    80001bfc:	0405bb03          	ld	s6,64(a1)
    80001c00:	0485bb83          	ld	s7,72(a1)
    80001c04:	0505bc03          	ld	s8,80(a1)
    80001c08:	0585bc83          	ld	s9,88(a1)
    80001c0c:	0605bd03          	ld	s10,96(a1)
    80001c10:	0685bd83          	ld	s11,104(a1)
    80001c14:	8082                	ret

0000000080001c16 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80001c16:	1141                	addi	sp,sp,-16
    80001c18:	e406                	sd	ra,8(sp)
    80001c1a:	e022                	sd	s0,0(sp)
    80001c1c:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80001c1e:	00006597          	auipc	a1,0x6
    80001c22:	65258593          	addi	a1,a1,1618 # 80008270 <states.0+0x30>
    80001c26:	0022d517          	auipc	a0,0x22d
    80001c2a:	25a50513          	addi	a0,a0,602 # 8022ee80 <tickslock>
    80001c2e:	00004097          	auipc	ra,0x4
    80001c32:	54a080e7          	jalr	1354(ra) # 80006178 <initlock>
}
    80001c36:	60a2                	ld	ra,8(sp)
    80001c38:	6402                	ld	s0,0(sp)
    80001c3a:	0141                	addi	sp,sp,16
    80001c3c:	8082                	ret

0000000080001c3e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80001c3e:	1141                	addi	sp,sp,-16
    80001c40:	e422                	sd	s0,8(sp)
    80001c42:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001c44:	00003797          	auipc	a5,0x3
    80001c48:	4ec78793          	addi	a5,a5,1260 # 80005130 <kernelvec>
    80001c4c:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80001c50:	6422                	ld	s0,8(sp)
    80001c52:	0141                	addi	sp,sp,16
    80001c54:	8082                	ret

0000000080001c56 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80001c56:	1141                	addi	sp,sp,-16
    80001c58:	e406                	sd	ra,8(sp)
    80001c5a:	e022                	sd	s0,0(sp)
    80001c5c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80001c5e:	fffff097          	auipc	ra,0xfffff
    80001c62:	38a080e7          	jalr	906(ra) # 80000fe8 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001c66:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001c6a:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001c6c:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to trampoline.S
  w_stvec(TRAMPOLINE + (uservec - trampoline));
    80001c70:	00005697          	auipc	a3,0x5
    80001c74:	39068693          	addi	a3,a3,912 # 80007000 <_trampoline>
    80001c78:	00005717          	auipc	a4,0x5
    80001c7c:	38870713          	addi	a4,a4,904 # 80007000 <_trampoline>
    80001c80:	8f15                	sub	a4,a4,a3
    80001c82:	040007b7          	lui	a5,0x4000
    80001c86:	17fd                	addi	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80001c88:	07b2                	slli	a5,a5,0xc
    80001c8a:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001c8c:	10571073          	csrw	stvec,a4

  // set up trapframe values that uservec will need when
  // the process next re-enters the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80001c90:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80001c92:	18002673          	csrr	a2,satp
    80001c96:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80001c98:	6d30                	ld	a2,88(a0)
    80001c9a:	6138                	ld	a4,64(a0)
    80001c9c:	6585                	lui	a1,0x1
    80001c9e:	972e                	add	a4,a4,a1
    80001ca0:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80001ca2:	6d38                	ld	a4,88(a0)
    80001ca4:	00000617          	auipc	a2,0x0
    80001ca8:	13860613          	addi	a2,a2,312 # 80001ddc <usertrap>
    80001cac:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80001cae:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80001cb0:	8612                	mv	a2,tp
    80001cb2:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001cb4:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80001cb8:	eff77713          	andi	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80001cbc:	02076713          	ori	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001cc0:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80001cc4:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001cc6:	6f18                	ld	a4,24(a4)
    80001cc8:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80001ccc:	692c                	ld	a1,80(a0)
    80001cce:	81b1                	srli	a1,a1,0xc

  // jump to trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 fn = TRAMPOLINE + (userret - trampoline);
    80001cd0:	00005717          	auipc	a4,0x5
    80001cd4:	3c070713          	addi	a4,a4,960 # 80007090 <userret>
    80001cd8:	8f15                	sub	a4,a4,a3
    80001cda:	97ba                	add	a5,a5,a4
  ((void (*)(uint64,uint64))fn)(TRAPFRAME, satp);
    80001cdc:	577d                	li	a4,-1
    80001cde:	177e                	slli	a4,a4,0x3f
    80001ce0:	8dd9                	or	a1,a1,a4
    80001ce2:	02000537          	lui	a0,0x2000
    80001ce6:	157d                	addi	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    80001ce8:	0536                	slli	a0,a0,0xd
    80001cea:	9782                	jalr	a5
}
    80001cec:	60a2                	ld	ra,8(sp)
    80001cee:	6402                	ld	s0,0(sp)
    80001cf0:	0141                	addi	sp,sp,16
    80001cf2:	8082                	ret

0000000080001cf4 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80001cf4:	1101                	addi	sp,sp,-32
    80001cf6:	ec06                	sd	ra,24(sp)
    80001cf8:	e822                	sd	s0,16(sp)
    80001cfa:	e426                	sd	s1,8(sp)
    80001cfc:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    80001cfe:	0022d497          	auipc	s1,0x22d
    80001d02:	18248493          	addi	s1,s1,386 # 8022ee80 <tickslock>
    80001d06:	8526                	mv	a0,s1
    80001d08:	00004097          	auipc	ra,0x4
    80001d0c:	500080e7          	jalr	1280(ra) # 80006208 <acquire>
  ticks++;
    80001d10:	00007517          	auipc	a0,0x7
    80001d14:	30850513          	addi	a0,a0,776 # 80009018 <ticks>
    80001d18:	411c                	lw	a5,0(a0)
    80001d1a:	2785                	addiw	a5,a5,1
    80001d1c:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    80001d1e:	00000097          	auipc	ra,0x0
    80001d22:	b1a080e7          	jalr	-1254(ra) # 80001838 <wakeup>
  release(&tickslock);
    80001d26:	8526                	mv	a0,s1
    80001d28:	00004097          	auipc	ra,0x4
    80001d2c:	594080e7          	jalr	1428(ra) # 800062bc <release>
}
    80001d30:	60e2                	ld	ra,24(sp)
    80001d32:	6442                	ld	s0,16(sp)
    80001d34:	64a2                	ld	s1,8(sp)
    80001d36:	6105                	addi	sp,sp,32
    80001d38:	8082                	ret

0000000080001d3a <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80001d3a:	1101                	addi	sp,sp,-32
    80001d3c:	ec06                	sd	ra,24(sp)
    80001d3e:	e822                	sd	s0,16(sp)
    80001d40:	e426                	sd	s1,8(sp)
    80001d42:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001d44:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if((scause & 0x8000000000000000L) &&
    80001d48:	00074d63          	bltz	a4,80001d62 <devintr+0x28>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000001L){
    80001d4c:	57fd                	li	a5,-1
    80001d4e:	17fe                	slli	a5,a5,0x3f
    80001d50:	0785                	addi	a5,a5,1
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    80001d52:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80001d54:	06f70363          	beq	a4,a5,80001dba <devintr+0x80>
  }
}
    80001d58:	60e2                	ld	ra,24(sp)
    80001d5a:	6442                	ld	s0,16(sp)
    80001d5c:	64a2                	ld	s1,8(sp)
    80001d5e:	6105                	addi	sp,sp,32
    80001d60:	8082                	ret
     (scause & 0xff) == 9){
    80001d62:	0ff77793          	zext.b	a5,a4
  if((scause & 0x8000000000000000L) &&
    80001d66:	46a5                	li	a3,9
    80001d68:	fed792e3          	bne	a5,a3,80001d4c <devintr+0x12>
    int irq = plic_claim();
    80001d6c:	00003097          	auipc	ra,0x3
    80001d70:	4cc080e7          	jalr	1228(ra) # 80005238 <plic_claim>
    80001d74:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80001d76:	47a9                	li	a5,10
    80001d78:	02f50763          	beq	a0,a5,80001da6 <devintr+0x6c>
    } else if(irq == VIRTIO0_IRQ){
    80001d7c:	4785                	li	a5,1
    80001d7e:	02f50963          	beq	a0,a5,80001db0 <devintr+0x76>
    return 1;
    80001d82:	4505                	li	a0,1
    } else if(irq){
    80001d84:	d8f1                	beqz	s1,80001d58 <devintr+0x1e>
      printf("unexpected interrupt irq=%d\n", irq);
    80001d86:	85a6                	mv	a1,s1
    80001d88:	00006517          	auipc	a0,0x6
    80001d8c:	4f050513          	addi	a0,a0,1264 # 80008278 <states.0+0x38>
    80001d90:	00004097          	auipc	ra,0x4
    80001d94:	f8a080e7          	jalr	-118(ra) # 80005d1a <printf>
      plic_complete(irq);
    80001d98:	8526                	mv	a0,s1
    80001d9a:	00003097          	auipc	ra,0x3
    80001d9e:	4c2080e7          	jalr	1218(ra) # 8000525c <plic_complete>
    return 1;
    80001da2:	4505                	li	a0,1
    80001da4:	bf55                	j	80001d58 <devintr+0x1e>
      uartintr();
    80001da6:	00004097          	auipc	ra,0x4
    80001daa:	382080e7          	jalr	898(ra) # 80006128 <uartintr>
    80001dae:	b7ed                	j	80001d98 <devintr+0x5e>
      virtio_disk_intr();
    80001db0:	00004097          	auipc	ra,0x4
    80001db4:	938080e7          	jalr	-1736(ra) # 800056e8 <virtio_disk_intr>
    80001db8:	b7c5                	j	80001d98 <devintr+0x5e>
    if(cpuid() == 0){
    80001dba:	fffff097          	auipc	ra,0xfffff
    80001dbe:	202080e7          	jalr	514(ra) # 80000fbc <cpuid>
    80001dc2:	c901                	beqz	a0,80001dd2 <devintr+0x98>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80001dc4:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80001dc8:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80001dca:	14479073          	csrw	sip,a5
    return 2;
    80001dce:	4509                	li	a0,2
    80001dd0:	b761                	j	80001d58 <devintr+0x1e>
      clockintr();
    80001dd2:	00000097          	auipc	ra,0x0
    80001dd6:	f22080e7          	jalr	-222(ra) # 80001cf4 <clockintr>
    80001dda:	b7ed                	j	80001dc4 <devintr+0x8a>

0000000080001ddc <usertrap>:
{
    80001ddc:	1101                	addi	sp,sp,-32
    80001dde:	ec06                	sd	ra,24(sp)
    80001de0:	e822                	sd	s0,16(sp)
    80001de2:	e426                	sd	s1,8(sp)
    80001de4:	e04a                	sd	s2,0(sp)
    80001de6:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001de8:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80001dec:	1007f793          	andi	a5,a5,256
    80001df0:	eba5                	bnez	a5,80001e60 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001df2:	00003797          	auipc	a5,0x3
    80001df6:	33e78793          	addi	a5,a5,830 # 80005130 <kernelvec>
    80001dfa:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80001dfe:	fffff097          	auipc	ra,0xfffff
    80001e02:	1ea080e7          	jalr	490(ra) # 80000fe8 <myproc>
    80001e06:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80001e08:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001e0a:	14102773          	csrr	a4,sepc
    80001e0e:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001e10:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80001e14:	47a1                	li	a5,8
    80001e16:	04f70d63          	beq	a4,a5,80001e70 <usertrap+0x94>
    80001e1a:	14202773          	csrr	a4,scause
  } else if(r_scause() == 13 || r_scause() == 15){
    80001e1e:	47b5                	li	a5,13
    80001e20:	00f70763          	beq	a4,a5,80001e2e <usertrap+0x52>
    80001e24:	14202773          	csrr	a4,scause
    80001e28:	47bd                	li	a5,15
    80001e2a:	06f71d63          	bne	a4,a5,80001ea4 <usertrap+0xc8>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001e2e:	143025f3          	csrr	a1,stval
    if (va >= MAXVA || va >= p->sz || (va < p->trapframe->sp && va >= PGROUNDDOWN(p->trapframe->sp) - PGSIZE))
    80001e32:	57fd                	li	a5,-1
    80001e34:	83e9                	srli	a5,a5,0x1a
    80001e36:	0ab7e763          	bltu	a5,a1,80001ee4 <usertrap+0x108>
    80001e3a:	64bc                	ld	a5,72(s1)
    80001e3c:	0af5f463          	bgeu	a1,a5,80001ee4 <usertrap+0x108>
    80001e40:	6cbc                	ld	a5,88(s1)
    80001e42:	7b9c                	ld	a5,48(a5)
    80001e44:	00f5f763          	bgeu	a1,a5,80001e52 <usertrap+0x76>
    80001e48:	777d                	lui	a4,0xfffff
    80001e4a:	8ff9                	and	a5,a5,a4
    80001e4c:	97ba                	add	a5,a5,a4
    80001e4e:	08f5fb63          	bgeu	a1,a5,80001ee4 <usertrap+0x108>
    else if (handle_page_fault(p->pagetable, va) != 0)
    80001e52:	68a8                	ld	a0,80(s1)
    80001e54:	ffffe097          	auipc	ra,0xffffe
    80001e58:	3bc080e7          	jalr	956(ra) # 80000210 <handle_page_fault>
    80001e5c:	e541                	bnez	a0,80001ee4 <usertrap+0x108>
    80001e5e:	a80d                	j	80001e90 <usertrap+0xb4>
    panic("usertrap: not from user mode");
    80001e60:	00006517          	auipc	a0,0x6
    80001e64:	43850513          	addi	a0,a0,1080 # 80008298 <states.0+0x58>
    80001e68:	00004097          	auipc	ra,0x4
    80001e6c:	e68080e7          	jalr	-408(ra) # 80005cd0 <panic>
    if(p->killed)
    80001e70:	551c                	lw	a5,40(a0)
    80001e72:	e39d                	bnez	a5,80001e98 <usertrap+0xbc>
    p->trapframe->epc += 4;
    80001e74:	6cb8                	ld	a4,88(s1)
    80001e76:	6f1c                	ld	a5,24(a4)
    80001e78:	0791                	addi	a5,a5,4
    80001e7a:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e7c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001e80:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001e84:	10079073          	csrw	sstatus,a5
    syscall();
    80001e88:	00000097          	auipc	ra,0x0
    80001e8c:	2d2080e7          	jalr	722(ra) # 8000215a <syscall>
  if(p->killed)
    80001e90:	549c                	lw	a5,40(s1)
    80001e92:	c7a5                	beqz	a5,80001efa <usertrap+0x11e>
    80001e94:	4901                	li	s2,0
    80001e96:	a891                	j	80001eea <usertrap+0x10e>
      exit(-1);
    80001e98:	557d                	li	a0,-1
    80001e9a:	00000097          	auipc	ra,0x0
    80001e9e:	a6e080e7          	jalr	-1426(ra) # 80001908 <exit>
    80001ea2:	bfc9                	j	80001e74 <usertrap+0x98>
  } else if ((which_dev = devintr()) != 0){
    80001ea4:	00000097          	auipc	ra,0x0
    80001ea8:	e96080e7          	jalr	-362(ra) # 80001d3a <devintr>
    80001eac:	892a                	mv	s2,a0
    80001eae:	c501                	beqz	a0,80001eb6 <usertrap+0xda>
  if(p->killed)
    80001eb0:	549c                	lw	a5,40(s1)
    80001eb2:	c3a9                	beqz	a5,80001ef4 <usertrap+0x118>
    80001eb4:	a81d                	j	80001eea <usertrap+0x10e>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001eb6:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80001eba:	5890                	lw	a2,48(s1)
    80001ebc:	00006517          	auipc	a0,0x6
    80001ec0:	3fc50513          	addi	a0,a0,1020 # 800082b8 <states.0+0x78>
    80001ec4:	00004097          	auipc	ra,0x4
    80001ec8:	e56080e7          	jalr	-426(ra) # 80005d1a <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001ecc:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001ed0:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80001ed4:	00006517          	auipc	a0,0x6
    80001ed8:	41450513          	addi	a0,a0,1044 # 800082e8 <states.0+0xa8>
    80001edc:	00004097          	auipc	ra,0x4
    80001ee0:	e3e080e7          	jalr	-450(ra) # 80005d1a <printf>
      p->killed = 1;
    80001ee4:	4785                	li	a5,1
    80001ee6:	d49c                	sw	a5,40(s1)
    80001ee8:	4901                	li	s2,0
    exit(-1);
    80001eea:	557d                	li	a0,-1
    80001eec:	00000097          	auipc	ra,0x0
    80001ef0:	a1c080e7          	jalr	-1508(ra) # 80001908 <exit>
  if(which_dev == 2)
    80001ef4:	4789                	li	a5,2
    80001ef6:	00f90c63          	beq	s2,a5,80001f0e <usertrap+0x132>
  usertrapret();
    80001efa:	00000097          	auipc	ra,0x0
    80001efe:	d5c080e7          	jalr	-676(ra) # 80001c56 <usertrapret>
}
    80001f02:	60e2                	ld	ra,24(sp)
    80001f04:	6442                	ld	s0,16(sp)
    80001f06:	64a2                	ld	s1,8(sp)
    80001f08:	6902                	ld	s2,0(sp)
    80001f0a:	6105                	addi	sp,sp,32
    80001f0c:	8082                	ret
    yield();
    80001f0e:	fffff097          	auipc	ra,0xfffff
    80001f12:	762080e7          	jalr	1890(ra) # 80001670 <yield>
    80001f16:	b7d5                	j	80001efa <usertrap+0x11e>

0000000080001f18 <kerneltrap>:
{
    80001f18:	7179                	addi	sp,sp,-48
    80001f1a:	f406                	sd	ra,40(sp)
    80001f1c:	f022                	sd	s0,32(sp)
    80001f1e:	ec26                	sd	s1,24(sp)
    80001f20:	e84a                	sd	s2,16(sp)
    80001f22:	e44e                	sd	s3,8(sp)
    80001f24:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001f26:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f2a:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001f2e:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80001f32:	1004f793          	andi	a5,s1,256
    80001f36:	cb85                	beqz	a5,80001f66 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f38:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f3c:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80001f3e:	ef85                	bnez	a5,80001f76 <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    80001f40:	00000097          	auipc	ra,0x0
    80001f44:	dfa080e7          	jalr	-518(ra) # 80001d3a <devintr>
    80001f48:	cd1d                	beqz	a0,80001f86 <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80001f4a:	4789                	li	a5,2
    80001f4c:	06f50a63          	beq	a0,a5,80001fc0 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001f50:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f54:	10049073          	csrw	sstatus,s1
}
    80001f58:	70a2                	ld	ra,40(sp)
    80001f5a:	7402                	ld	s0,32(sp)
    80001f5c:	64e2                	ld	s1,24(sp)
    80001f5e:	6942                	ld	s2,16(sp)
    80001f60:	69a2                	ld	s3,8(sp)
    80001f62:	6145                	addi	sp,sp,48
    80001f64:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80001f66:	00006517          	auipc	a0,0x6
    80001f6a:	3a250513          	addi	a0,a0,930 # 80008308 <states.0+0xc8>
    80001f6e:	00004097          	auipc	ra,0x4
    80001f72:	d62080e7          	jalr	-670(ra) # 80005cd0 <panic>
    panic("kerneltrap: interrupts enabled");
    80001f76:	00006517          	auipc	a0,0x6
    80001f7a:	3ba50513          	addi	a0,a0,954 # 80008330 <states.0+0xf0>
    80001f7e:	00004097          	auipc	ra,0x4
    80001f82:	d52080e7          	jalr	-686(ra) # 80005cd0 <panic>
    printf("scause %p\n", scause);
    80001f86:	85ce                	mv	a1,s3
    80001f88:	00006517          	auipc	a0,0x6
    80001f8c:	3c850513          	addi	a0,a0,968 # 80008350 <states.0+0x110>
    80001f90:	00004097          	auipc	ra,0x4
    80001f94:	d8a080e7          	jalr	-630(ra) # 80005d1a <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001f98:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001f9c:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80001fa0:	00006517          	auipc	a0,0x6
    80001fa4:	3c050513          	addi	a0,a0,960 # 80008360 <states.0+0x120>
    80001fa8:	00004097          	auipc	ra,0x4
    80001fac:	d72080e7          	jalr	-654(ra) # 80005d1a <printf>
    panic("kerneltrap");
    80001fb0:	00006517          	auipc	a0,0x6
    80001fb4:	3c850513          	addi	a0,a0,968 # 80008378 <states.0+0x138>
    80001fb8:	00004097          	auipc	ra,0x4
    80001fbc:	d18080e7          	jalr	-744(ra) # 80005cd0 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80001fc0:	fffff097          	auipc	ra,0xfffff
    80001fc4:	028080e7          	jalr	40(ra) # 80000fe8 <myproc>
    80001fc8:	d541                	beqz	a0,80001f50 <kerneltrap+0x38>
    80001fca:	fffff097          	auipc	ra,0xfffff
    80001fce:	01e080e7          	jalr	30(ra) # 80000fe8 <myproc>
    80001fd2:	4d18                	lw	a4,24(a0)
    80001fd4:	4791                	li	a5,4
    80001fd6:	f6f71de3          	bne	a4,a5,80001f50 <kerneltrap+0x38>
    yield();
    80001fda:	fffff097          	auipc	ra,0xfffff
    80001fde:	696080e7          	jalr	1686(ra) # 80001670 <yield>
    80001fe2:	b7bd                	j	80001f50 <kerneltrap+0x38>

0000000080001fe4 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80001fe4:	1101                	addi	sp,sp,-32
    80001fe6:	ec06                	sd	ra,24(sp)
    80001fe8:	e822                	sd	s0,16(sp)
    80001fea:	e426                	sd	s1,8(sp)
    80001fec:	1000                	addi	s0,sp,32
    80001fee:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001ff0:	fffff097          	auipc	ra,0xfffff
    80001ff4:	ff8080e7          	jalr	-8(ra) # 80000fe8 <myproc>
  switch (n) {
    80001ff8:	4795                	li	a5,5
    80001ffa:	0497e163          	bltu	a5,s1,8000203c <argraw+0x58>
    80001ffe:	048a                	slli	s1,s1,0x2
    80002000:	00006717          	auipc	a4,0x6
    80002004:	3b070713          	addi	a4,a4,944 # 800083b0 <states.0+0x170>
    80002008:	94ba                	add	s1,s1,a4
    8000200a:	409c                	lw	a5,0(s1)
    8000200c:	97ba                	add	a5,a5,a4
    8000200e:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002010:	6d3c                	ld	a5,88(a0)
    80002012:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002014:	60e2                	ld	ra,24(sp)
    80002016:	6442                	ld	s0,16(sp)
    80002018:	64a2                	ld	s1,8(sp)
    8000201a:	6105                	addi	sp,sp,32
    8000201c:	8082                	ret
    return p->trapframe->a1;
    8000201e:	6d3c                	ld	a5,88(a0)
    80002020:	7fa8                	ld	a0,120(a5)
    80002022:	bfcd                	j	80002014 <argraw+0x30>
    return p->trapframe->a2;
    80002024:	6d3c                	ld	a5,88(a0)
    80002026:	63c8                	ld	a0,128(a5)
    80002028:	b7f5                	j	80002014 <argraw+0x30>
    return p->trapframe->a3;
    8000202a:	6d3c                	ld	a5,88(a0)
    8000202c:	67c8                	ld	a0,136(a5)
    8000202e:	b7dd                	j	80002014 <argraw+0x30>
    return p->trapframe->a4;
    80002030:	6d3c                	ld	a5,88(a0)
    80002032:	6bc8                	ld	a0,144(a5)
    80002034:	b7c5                	j	80002014 <argraw+0x30>
    return p->trapframe->a5;
    80002036:	6d3c                	ld	a5,88(a0)
    80002038:	6fc8                	ld	a0,152(a5)
    8000203a:	bfe9                	j	80002014 <argraw+0x30>
  panic("argraw");
    8000203c:	00006517          	auipc	a0,0x6
    80002040:	34c50513          	addi	a0,a0,844 # 80008388 <states.0+0x148>
    80002044:	00004097          	auipc	ra,0x4
    80002048:	c8c080e7          	jalr	-884(ra) # 80005cd0 <panic>

000000008000204c <fetchaddr>:
{
    8000204c:	1101                	addi	sp,sp,-32
    8000204e:	ec06                	sd	ra,24(sp)
    80002050:	e822                	sd	s0,16(sp)
    80002052:	e426                	sd	s1,8(sp)
    80002054:	e04a                	sd	s2,0(sp)
    80002056:	1000                	addi	s0,sp,32
    80002058:	84aa                	mv	s1,a0
    8000205a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000205c:	fffff097          	auipc	ra,0xfffff
    80002060:	f8c080e7          	jalr	-116(ra) # 80000fe8 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz)
    80002064:	653c                	ld	a5,72(a0)
    80002066:	02f4f863          	bgeu	s1,a5,80002096 <fetchaddr+0x4a>
    8000206a:	00848713          	addi	a4,s1,8
    8000206e:	02e7e663          	bltu	a5,a4,8000209a <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002072:	46a1                	li	a3,8
    80002074:	8626                	mv	a2,s1
    80002076:	85ca                	mv	a1,s2
    80002078:	6928                	ld	a0,80(a0)
    8000207a:	fffff097          	auipc	ra,0xfffff
    8000207e:	cbe080e7          	jalr	-834(ra) # 80000d38 <copyin>
    80002082:	00a03533          	snez	a0,a0
    80002086:	40a00533          	neg	a0,a0
}
    8000208a:	60e2                	ld	ra,24(sp)
    8000208c:	6442                	ld	s0,16(sp)
    8000208e:	64a2                	ld	s1,8(sp)
    80002090:	6902                	ld	s2,0(sp)
    80002092:	6105                	addi	sp,sp,32
    80002094:	8082                	ret
    return -1;
    80002096:	557d                	li	a0,-1
    80002098:	bfcd                	j	8000208a <fetchaddr+0x3e>
    8000209a:	557d                	li	a0,-1
    8000209c:	b7fd                	j	8000208a <fetchaddr+0x3e>

000000008000209e <fetchstr>:
{
    8000209e:	7179                	addi	sp,sp,-48
    800020a0:	f406                	sd	ra,40(sp)
    800020a2:	f022                	sd	s0,32(sp)
    800020a4:	ec26                	sd	s1,24(sp)
    800020a6:	e84a                	sd	s2,16(sp)
    800020a8:	e44e                	sd	s3,8(sp)
    800020aa:	1800                	addi	s0,sp,48
    800020ac:	892a                	mv	s2,a0
    800020ae:	84ae                	mv	s1,a1
    800020b0:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800020b2:	fffff097          	auipc	ra,0xfffff
    800020b6:	f36080e7          	jalr	-202(ra) # 80000fe8 <myproc>
  int err = copyinstr(p->pagetable, buf, addr, max);
    800020ba:	86ce                	mv	a3,s3
    800020bc:	864a                	mv	a2,s2
    800020be:	85a6                	mv	a1,s1
    800020c0:	6928                	ld	a0,80(a0)
    800020c2:	fffff097          	auipc	ra,0xfffff
    800020c6:	d04080e7          	jalr	-764(ra) # 80000dc6 <copyinstr>
  if(err < 0)
    800020ca:	00054763          	bltz	a0,800020d8 <fetchstr+0x3a>
  return strlen(buf);
    800020ce:	8526                	mv	a0,s1
    800020d0:	ffffe097          	auipc	ra,0xffffe
    800020d4:	3a6080e7          	jalr	934(ra) # 80000476 <strlen>
}
    800020d8:	70a2                	ld	ra,40(sp)
    800020da:	7402                	ld	s0,32(sp)
    800020dc:	64e2                	ld	s1,24(sp)
    800020de:	6942                	ld	s2,16(sp)
    800020e0:	69a2                	ld	s3,8(sp)
    800020e2:	6145                	addi	sp,sp,48
    800020e4:	8082                	ret

00000000800020e6 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
    800020e6:	1101                	addi	sp,sp,-32
    800020e8:	ec06                	sd	ra,24(sp)
    800020ea:	e822                	sd	s0,16(sp)
    800020ec:	e426                	sd	s1,8(sp)
    800020ee:	1000                	addi	s0,sp,32
    800020f0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800020f2:	00000097          	auipc	ra,0x0
    800020f6:	ef2080e7          	jalr	-270(ra) # 80001fe4 <argraw>
    800020fa:	c088                	sw	a0,0(s1)
  return 0;
}
    800020fc:	4501                	li	a0,0
    800020fe:	60e2                	ld	ra,24(sp)
    80002100:	6442                	ld	s0,16(sp)
    80002102:	64a2                	ld	s1,8(sp)
    80002104:	6105                	addi	sp,sp,32
    80002106:	8082                	ret

0000000080002108 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
int
argaddr(int n, uint64 *ip)
{
    80002108:	1101                	addi	sp,sp,-32
    8000210a:	ec06                	sd	ra,24(sp)
    8000210c:	e822                	sd	s0,16(sp)
    8000210e:	e426                	sd	s1,8(sp)
    80002110:	1000                	addi	s0,sp,32
    80002112:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002114:	00000097          	auipc	ra,0x0
    80002118:	ed0080e7          	jalr	-304(ra) # 80001fe4 <argraw>
    8000211c:	e088                	sd	a0,0(s1)
  return 0;
}
    8000211e:	4501                	li	a0,0
    80002120:	60e2                	ld	ra,24(sp)
    80002122:	6442                	ld	s0,16(sp)
    80002124:	64a2                	ld	s1,8(sp)
    80002126:	6105                	addi	sp,sp,32
    80002128:	8082                	ret

000000008000212a <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000212a:	1101                	addi	sp,sp,-32
    8000212c:	ec06                	sd	ra,24(sp)
    8000212e:	e822                	sd	s0,16(sp)
    80002130:	e426                	sd	s1,8(sp)
    80002132:	e04a                	sd	s2,0(sp)
    80002134:	1000                	addi	s0,sp,32
    80002136:	84ae                	mv	s1,a1
    80002138:	8932                	mv	s2,a2
  *ip = argraw(n);
    8000213a:	00000097          	auipc	ra,0x0
    8000213e:	eaa080e7          	jalr	-342(ra) # 80001fe4 <argraw>
  uint64 addr;
  if(argaddr(n, &addr) < 0)
    return -1;
  return fetchstr(addr, buf, max);
    80002142:	864a                	mv	a2,s2
    80002144:	85a6                	mv	a1,s1
    80002146:	00000097          	auipc	ra,0x0
    8000214a:	f58080e7          	jalr	-168(ra) # 8000209e <fetchstr>
}
    8000214e:	60e2                	ld	ra,24(sp)
    80002150:	6442                	ld	s0,16(sp)
    80002152:	64a2                	ld	s1,8(sp)
    80002154:	6902                	ld	s2,0(sp)
    80002156:	6105                	addi	sp,sp,32
    80002158:	8082                	ret

000000008000215a <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    8000215a:	1101                	addi	sp,sp,-32
    8000215c:	ec06                	sd	ra,24(sp)
    8000215e:	e822                	sd	s0,16(sp)
    80002160:	e426                	sd	s1,8(sp)
    80002162:	e04a                	sd	s2,0(sp)
    80002164:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002166:	fffff097          	auipc	ra,0xfffff
    8000216a:	e82080e7          	jalr	-382(ra) # 80000fe8 <myproc>
    8000216e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002170:	05853903          	ld	s2,88(a0)
    80002174:	0a893783          	ld	a5,168(s2)
    80002178:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    8000217c:	37fd                	addiw	a5,a5,-1
    8000217e:	4751                	li	a4,20
    80002180:	00f76f63          	bltu	a4,a5,8000219e <syscall+0x44>
    80002184:	00369713          	slli	a4,a3,0x3
    80002188:	00006797          	auipc	a5,0x6
    8000218c:	24078793          	addi	a5,a5,576 # 800083c8 <syscalls>
    80002190:	97ba                	add	a5,a5,a4
    80002192:	639c                	ld	a5,0(a5)
    80002194:	c789                	beqz	a5,8000219e <syscall+0x44>
    p->trapframe->a0 = syscalls[num]();
    80002196:	9782                	jalr	a5
    80002198:	06a93823          	sd	a0,112(s2)
    8000219c:	a839                	j	800021ba <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    8000219e:	15848613          	addi	a2,s1,344
    800021a2:	588c                	lw	a1,48(s1)
    800021a4:	00006517          	auipc	a0,0x6
    800021a8:	1ec50513          	addi	a0,a0,492 # 80008390 <states.0+0x150>
    800021ac:	00004097          	auipc	ra,0x4
    800021b0:	b6e080e7          	jalr	-1170(ra) # 80005d1a <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    800021b4:	6cbc                	ld	a5,88(s1)
    800021b6:	577d                	li	a4,-1
    800021b8:	fbb8                	sd	a4,112(a5)
  }
}
    800021ba:	60e2                	ld	ra,24(sp)
    800021bc:	6442                	ld	s0,16(sp)
    800021be:	64a2                	ld	s1,8(sp)
    800021c0:	6902                	ld	s2,0(sp)
    800021c2:	6105                	addi	sp,sp,32
    800021c4:	8082                	ret

00000000800021c6 <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    800021c6:	1101                	addi	sp,sp,-32
    800021c8:	ec06                	sd	ra,24(sp)
    800021ca:	e822                	sd	s0,16(sp)
    800021cc:	1000                	addi	s0,sp,32
  int n;
  if(argint(0, &n) < 0)
    800021ce:	fec40593          	addi	a1,s0,-20
    800021d2:	4501                	li	a0,0
    800021d4:	00000097          	auipc	ra,0x0
    800021d8:	f12080e7          	jalr	-238(ra) # 800020e6 <argint>
    return -1;
    800021dc:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    800021de:	00054963          	bltz	a0,800021f0 <sys_exit+0x2a>
  exit(n);
    800021e2:	fec42503          	lw	a0,-20(s0)
    800021e6:	fffff097          	auipc	ra,0xfffff
    800021ea:	722080e7          	jalr	1826(ra) # 80001908 <exit>
  return 0;  // not reached
    800021ee:	4781                	li	a5,0
}
    800021f0:	853e                	mv	a0,a5
    800021f2:	60e2                	ld	ra,24(sp)
    800021f4:	6442                	ld	s0,16(sp)
    800021f6:	6105                	addi	sp,sp,32
    800021f8:	8082                	ret

00000000800021fa <sys_getpid>:

uint64
sys_getpid(void)
{
    800021fa:	1141                	addi	sp,sp,-16
    800021fc:	e406                	sd	ra,8(sp)
    800021fe:	e022                	sd	s0,0(sp)
    80002200:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002202:	fffff097          	auipc	ra,0xfffff
    80002206:	de6080e7          	jalr	-538(ra) # 80000fe8 <myproc>
}
    8000220a:	5908                	lw	a0,48(a0)
    8000220c:	60a2                	ld	ra,8(sp)
    8000220e:	6402                	ld	s0,0(sp)
    80002210:	0141                	addi	sp,sp,16
    80002212:	8082                	ret

0000000080002214 <sys_fork>:

uint64
sys_fork(void)
{
    80002214:	1141                	addi	sp,sp,-16
    80002216:	e406                	sd	ra,8(sp)
    80002218:	e022                	sd	s0,0(sp)
    8000221a:	0800                	addi	s0,sp,16
  return fork();
    8000221c:	fffff097          	auipc	ra,0xfffff
    80002220:	19e080e7          	jalr	414(ra) # 800013ba <fork>
}
    80002224:	60a2                	ld	ra,8(sp)
    80002226:	6402                	ld	s0,0(sp)
    80002228:	0141                	addi	sp,sp,16
    8000222a:	8082                	ret

000000008000222c <sys_wait>:

uint64
sys_wait(void)
{
    8000222c:	1101                	addi	sp,sp,-32
    8000222e:	ec06                	sd	ra,24(sp)
    80002230:	e822                	sd	s0,16(sp)
    80002232:	1000                	addi	s0,sp,32
  uint64 p;
  if(argaddr(0, &p) < 0)
    80002234:	fe840593          	addi	a1,s0,-24
    80002238:	4501                	li	a0,0
    8000223a:	00000097          	auipc	ra,0x0
    8000223e:	ece080e7          	jalr	-306(ra) # 80002108 <argaddr>
    80002242:	87aa                	mv	a5,a0
    return -1;
    80002244:	557d                	li	a0,-1
  if(argaddr(0, &p) < 0)
    80002246:	0007c863          	bltz	a5,80002256 <sys_wait+0x2a>
  return wait(p);
    8000224a:	fe843503          	ld	a0,-24(s0)
    8000224e:	fffff097          	auipc	ra,0xfffff
    80002252:	4c2080e7          	jalr	1218(ra) # 80001710 <wait>
}
    80002256:	60e2                	ld	ra,24(sp)
    80002258:	6442                	ld	s0,16(sp)
    8000225a:	6105                	addi	sp,sp,32
    8000225c:	8082                	ret

000000008000225e <sys_sbrk>:

uint64
sys_sbrk(void)
{
    8000225e:	7179                	addi	sp,sp,-48
    80002260:	f406                	sd	ra,40(sp)
    80002262:	f022                	sd	s0,32(sp)
    80002264:	ec26                	sd	s1,24(sp)
    80002266:	1800                	addi	s0,sp,48
  int addr;
  int n;

  if(argint(0, &n) < 0)
    80002268:	fdc40593          	addi	a1,s0,-36
    8000226c:	4501                	li	a0,0
    8000226e:	00000097          	auipc	ra,0x0
    80002272:	e78080e7          	jalr	-392(ra) # 800020e6 <argint>
    80002276:	87aa                	mv	a5,a0
    return -1;
    80002278:	557d                	li	a0,-1
  if(argint(0, &n) < 0)
    8000227a:	0207c063          	bltz	a5,8000229a <sys_sbrk+0x3c>
  addr = myproc()->sz;
    8000227e:	fffff097          	auipc	ra,0xfffff
    80002282:	d6a080e7          	jalr	-662(ra) # 80000fe8 <myproc>
    80002286:	4524                	lw	s1,72(a0)
  if(growproc(n) < 0)
    80002288:	fdc42503          	lw	a0,-36(s0)
    8000228c:	fffff097          	auipc	ra,0xfffff
    80002290:	0b6080e7          	jalr	182(ra) # 80001342 <growproc>
    80002294:	00054863          	bltz	a0,800022a4 <sys_sbrk+0x46>
    return -1;
  return addr;
    80002298:	8526                	mv	a0,s1
}
    8000229a:	70a2                	ld	ra,40(sp)
    8000229c:	7402                	ld	s0,32(sp)
    8000229e:	64e2                	ld	s1,24(sp)
    800022a0:	6145                	addi	sp,sp,48
    800022a2:	8082                	ret
    return -1;
    800022a4:	557d                	li	a0,-1
    800022a6:	bfd5                	j	8000229a <sys_sbrk+0x3c>

00000000800022a8 <sys_sleep>:

uint64
sys_sleep(void)
{
    800022a8:	7139                	addi	sp,sp,-64
    800022aa:	fc06                	sd	ra,56(sp)
    800022ac:	f822                	sd	s0,48(sp)
    800022ae:	f426                	sd	s1,40(sp)
    800022b0:	f04a                	sd	s2,32(sp)
    800022b2:	ec4e                	sd	s3,24(sp)
    800022b4:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    800022b6:	fcc40593          	addi	a1,s0,-52
    800022ba:	4501                	li	a0,0
    800022bc:	00000097          	auipc	ra,0x0
    800022c0:	e2a080e7          	jalr	-470(ra) # 800020e6 <argint>
    return -1;
    800022c4:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    800022c6:	06054563          	bltz	a0,80002330 <sys_sleep+0x88>
  acquire(&tickslock);
    800022ca:	0022d517          	auipc	a0,0x22d
    800022ce:	bb650513          	addi	a0,a0,-1098 # 8022ee80 <tickslock>
    800022d2:	00004097          	auipc	ra,0x4
    800022d6:	f36080e7          	jalr	-202(ra) # 80006208 <acquire>
  ticks0 = ticks;
    800022da:	00007917          	auipc	s2,0x7
    800022de:	d3e92903          	lw	s2,-706(s2) # 80009018 <ticks>
  while(ticks - ticks0 < n){
    800022e2:	fcc42783          	lw	a5,-52(s0)
    800022e6:	cf85                	beqz	a5,8000231e <sys_sleep+0x76>
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    800022e8:	0022d997          	auipc	s3,0x22d
    800022ec:	b9898993          	addi	s3,s3,-1128 # 8022ee80 <tickslock>
    800022f0:	00007497          	auipc	s1,0x7
    800022f4:	d2848493          	addi	s1,s1,-728 # 80009018 <ticks>
    if(myproc()->killed){
    800022f8:	fffff097          	auipc	ra,0xfffff
    800022fc:	cf0080e7          	jalr	-784(ra) # 80000fe8 <myproc>
    80002300:	551c                	lw	a5,40(a0)
    80002302:	ef9d                	bnez	a5,80002340 <sys_sleep+0x98>
    sleep(&ticks, &tickslock);
    80002304:	85ce                	mv	a1,s3
    80002306:	8526                	mv	a0,s1
    80002308:	fffff097          	auipc	ra,0xfffff
    8000230c:	3a4080e7          	jalr	932(ra) # 800016ac <sleep>
  while(ticks - ticks0 < n){
    80002310:	409c                	lw	a5,0(s1)
    80002312:	412787bb          	subw	a5,a5,s2
    80002316:	fcc42703          	lw	a4,-52(s0)
    8000231a:	fce7efe3          	bltu	a5,a4,800022f8 <sys_sleep+0x50>
  }
  release(&tickslock);
    8000231e:	0022d517          	auipc	a0,0x22d
    80002322:	b6250513          	addi	a0,a0,-1182 # 8022ee80 <tickslock>
    80002326:	00004097          	auipc	ra,0x4
    8000232a:	f96080e7          	jalr	-106(ra) # 800062bc <release>
  return 0;
    8000232e:	4781                	li	a5,0
}
    80002330:	853e                	mv	a0,a5
    80002332:	70e2                	ld	ra,56(sp)
    80002334:	7442                	ld	s0,48(sp)
    80002336:	74a2                	ld	s1,40(sp)
    80002338:	7902                	ld	s2,32(sp)
    8000233a:	69e2                	ld	s3,24(sp)
    8000233c:	6121                	addi	sp,sp,64
    8000233e:	8082                	ret
      release(&tickslock);
    80002340:	0022d517          	auipc	a0,0x22d
    80002344:	b4050513          	addi	a0,a0,-1216 # 8022ee80 <tickslock>
    80002348:	00004097          	auipc	ra,0x4
    8000234c:	f74080e7          	jalr	-140(ra) # 800062bc <release>
      return -1;
    80002350:	57fd                	li	a5,-1
    80002352:	bff9                	j	80002330 <sys_sleep+0x88>

0000000080002354 <sys_kill>:

uint64
sys_kill(void)
{
    80002354:	1101                	addi	sp,sp,-32
    80002356:	ec06                	sd	ra,24(sp)
    80002358:	e822                	sd	s0,16(sp)
    8000235a:	1000                	addi	s0,sp,32
  int pid;

  if(argint(0, &pid) < 0)
    8000235c:	fec40593          	addi	a1,s0,-20
    80002360:	4501                	li	a0,0
    80002362:	00000097          	auipc	ra,0x0
    80002366:	d84080e7          	jalr	-636(ra) # 800020e6 <argint>
    8000236a:	87aa                	mv	a5,a0
    return -1;
    8000236c:	557d                	li	a0,-1
  if(argint(0, &pid) < 0)
    8000236e:	0007c863          	bltz	a5,8000237e <sys_kill+0x2a>
  return kill(pid);
    80002372:	fec42503          	lw	a0,-20(s0)
    80002376:	fffff097          	auipc	ra,0xfffff
    8000237a:	668080e7          	jalr	1640(ra) # 800019de <kill>
}
    8000237e:	60e2                	ld	ra,24(sp)
    80002380:	6442                	ld	s0,16(sp)
    80002382:	6105                	addi	sp,sp,32
    80002384:	8082                	ret

0000000080002386 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002386:	1101                	addi	sp,sp,-32
    80002388:	ec06                	sd	ra,24(sp)
    8000238a:	e822                	sd	s0,16(sp)
    8000238c:	e426                	sd	s1,8(sp)
    8000238e:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002390:	0022d517          	auipc	a0,0x22d
    80002394:	af050513          	addi	a0,a0,-1296 # 8022ee80 <tickslock>
    80002398:	00004097          	auipc	ra,0x4
    8000239c:	e70080e7          	jalr	-400(ra) # 80006208 <acquire>
  xticks = ticks;
    800023a0:	00007497          	auipc	s1,0x7
    800023a4:	c784a483          	lw	s1,-904(s1) # 80009018 <ticks>
  release(&tickslock);
    800023a8:	0022d517          	auipc	a0,0x22d
    800023ac:	ad850513          	addi	a0,a0,-1320 # 8022ee80 <tickslock>
    800023b0:	00004097          	auipc	ra,0x4
    800023b4:	f0c080e7          	jalr	-244(ra) # 800062bc <release>
  return xticks;
}
    800023b8:	02049513          	slli	a0,s1,0x20
    800023bc:	9101                	srli	a0,a0,0x20
    800023be:	60e2                	ld	ra,24(sp)
    800023c0:	6442                	ld	s0,16(sp)
    800023c2:	64a2                	ld	s1,8(sp)
    800023c4:	6105                	addi	sp,sp,32
    800023c6:	8082                	ret

00000000800023c8 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    800023c8:	7179                	addi	sp,sp,-48
    800023ca:	f406                	sd	ra,40(sp)
    800023cc:	f022                	sd	s0,32(sp)
    800023ce:	ec26                	sd	s1,24(sp)
    800023d0:	e84a                	sd	s2,16(sp)
    800023d2:	e44e                	sd	s3,8(sp)
    800023d4:	e052                	sd	s4,0(sp)
    800023d6:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800023d8:	00006597          	auipc	a1,0x6
    800023dc:	0a058593          	addi	a1,a1,160 # 80008478 <syscalls+0xb0>
    800023e0:	0022d517          	auipc	a0,0x22d
    800023e4:	ab850513          	addi	a0,a0,-1352 # 8022ee98 <bcache>
    800023e8:	00004097          	auipc	ra,0x4
    800023ec:	d90080e7          	jalr	-624(ra) # 80006178 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800023f0:	00235797          	auipc	a5,0x235
    800023f4:	aa878793          	addi	a5,a5,-1368 # 80236e98 <bcache+0x8000>
    800023f8:	00235717          	auipc	a4,0x235
    800023fc:	d0870713          	addi	a4,a4,-760 # 80237100 <bcache+0x8268>
    80002400:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002404:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002408:	0022d497          	auipc	s1,0x22d
    8000240c:	aa848493          	addi	s1,s1,-1368 # 8022eeb0 <bcache+0x18>
    b->next = bcache.head.next;
    80002410:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002412:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002414:	00006a17          	auipc	s4,0x6
    80002418:	06ca0a13          	addi	s4,s4,108 # 80008480 <syscalls+0xb8>
    b->next = bcache.head.next;
    8000241c:	2b893783          	ld	a5,696(s2)
    80002420:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002422:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002426:	85d2                	mv	a1,s4
    80002428:	01048513          	addi	a0,s1,16
    8000242c:	00001097          	auipc	ra,0x1
    80002430:	4c2080e7          	jalr	1218(ra) # 800038ee <initsleeplock>
    bcache.head.next->prev = b;
    80002434:	2b893783          	ld	a5,696(s2)
    80002438:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    8000243a:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    8000243e:	45848493          	addi	s1,s1,1112
    80002442:	fd349de3          	bne	s1,s3,8000241c <binit+0x54>
  }
}
    80002446:	70a2                	ld	ra,40(sp)
    80002448:	7402                	ld	s0,32(sp)
    8000244a:	64e2                	ld	s1,24(sp)
    8000244c:	6942                	ld	s2,16(sp)
    8000244e:	69a2                	ld	s3,8(sp)
    80002450:	6a02                	ld	s4,0(sp)
    80002452:	6145                	addi	sp,sp,48
    80002454:	8082                	ret

0000000080002456 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002456:	7179                	addi	sp,sp,-48
    80002458:	f406                	sd	ra,40(sp)
    8000245a:	f022                	sd	s0,32(sp)
    8000245c:	ec26                	sd	s1,24(sp)
    8000245e:	e84a                	sd	s2,16(sp)
    80002460:	e44e                	sd	s3,8(sp)
    80002462:	1800                	addi	s0,sp,48
    80002464:	892a                	mv	s2,a0
    80002466:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002468:	0022d517          	auipc	a0,0x22d
    8000246c:	a3050513          	addi	a0,a0,-1488 # 8022ee98 <bcache>
    80002470:	00004097          	auipc	ra,0x4
    80002474:	d98080e7          	jalr	-616(ra) # 80006208 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002478:	00235497          	auipc	s1,0x235
    8000247c:	cd84b483          	ld	s1,-808(s1) # 80237150 <bcache+0x82b8>
    80002480:	00235797          	auipc	a5,0x235
    80002484:	c8078793          	addi	a5,a5,-896 # 80237100 <bcache+0x8268>
    80002488:	02f48f63          	beq	s1,a5,800024c6 <bread+0x70>
    8000248c:	873e                	mv	a4,a5
    8000248e:	a021                	j	80002496 <bread+0x40>
    80002490:	68a4                	ld	s1,80(s1)
    80002492:	02e48a63          	beq	s1,a4,800024c6 <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    80002496:	449c                	lw	a5,8(s1)
    80002498:	ff279ce3          	bne	a5,s2,80002490 <bread+0x3a>
    8000249c:	44dc                	lw	a5,12(s1)
    8000249e:	ff3799e3          	bne	a5,s3,80002490 <bread+0x3a>
      b->refcnt++;
    800024a2:	40bc                	lw	a5,64(s1)
    800024a4:	2785                	addiw	a5,a5,1
    800024a6:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800024a8:	0022d517          	auipc	a0,0x22d
    800024ac:	9f050513          	addi	a0,a0,-1552 # 8022ee98 <bcache>
    800024b0:	00004097          	auipc	ra,0x4
    800024b4:	e0c080e7          	jalr	-500(ra) # 800062bc <release>
      acquiresleep(&b->lock);
    800024b8:	01048513          	addi	a0,s1,16
    800024bc:	00001097          	auipc	ra,0x1
    800024c0:	46c080e7          	jalr	1132(ra) # 80003928 <acquiresleep>
      return b;
    800024c4:	a8b9                	j	80002522 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800024c6:	00235497          	auipc	s1,0x235
    800024ca:	c824b483          	ld	s1,-894(s1) # 80237148 <bcache+0x82b0>
    800024ce:	00235797          	auipc	a5,0x235
    800024d2:	c3278793          	addi	a5,a5,-974 # 80237100 <bcache+0x8268>
    800024d6:	00f48863          	beq	s1,a5,800024e6 <bread+0x90>
    800024da:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    800024dc:	40bc                	lw	a5,64(s1)
    800024de:	cf81                	beqz	a5,800024f6 <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800024e0:	64a4                	ld	s1,72(s1)
    800024e2:	fee49de3          	bne	s1,a4,800024dc <bread+0x86>
  panic("bget: no buffers");
    800024e6:	00006517          	auipc	a0,0x6
    800024ea:	fa250513          	addi	a0,a0,-94 # 80008488 <syscalls+0xc0>
    800024ee:	00003097          	auipc	ra,0x3
    800024f2:	7e2080e7          	jalr	2018(ra) # 80005cd0 <panic>
      b->dev = dev;
    800024f6:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800024fa:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800024fe:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002502:	4785                	li	a5,1
    80002504:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002506:	0022d517          	auipc	a0,0x22d
    8000250a:	99250513          	addi	a0,a0,-1646 # 8022ee98 <bcache>
    8000250e:	00004097          	auipc	ra,0x4
    80002512:	dae080e7          	jalr	-594(ra) # 800062bc <release>
      acquiresleep(&b->lock);
    80002516:	01048513          	addi	a0,s1,16
    8000251a:	00001097          	auipc	ra,0x1
    8000251e:	40e080e7          	jalr	1038(ra) # 80003928 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002522:	409c                	lw	a5,0(s1)
    80002524:	cb89                	beqz	a5,80002536 <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002526:	8526                	mv	a0,s1
    80002528:	70a2                	ld	ra,40(sp)
    8000252a:	7402                	ld	s0,32(sp)
    8000252c:	64e2                	ld	s1,24(sp)
    8000252e:	6942                	ld	s2,16(sp)
    80002530:	69a2                	ld	s3,8(sp)
    80002532:	6145                	addi	sp,sp,48
    80002534:	8082                	ret
    virtio_disk_rw(b, 0);
    80002536:	4581                	li	a1,0
    80002538:	8526                	mv	a0,s1
    8000253a:	00003097          	auipc	ra,0x3
    8000253e:	f28080e7          	jalr	-216(ra) # 80005462 <virtio_disk_rw>
    b->valid = 1;
    80002542:	4785                	li	a5,1
    80002544:	c09c                	sw	a5,0(s1)
  return b;
    80002546:	b7c5                	j	80002526 <bread+0xd0>

0000000080002548 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002548:	1101                	addi	sp,sp,-32
    8000254a:	ec06                	sd	ra,24(sp)
    8000254c:	e822                	sd	s0,16(sp)
    8000254e:	e426                	sd	s1,8(sp)
    80002550:	1000                	addi	s0,sp,32
    80002552:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002554:	0541                	addi	a0,a0,16
    80002556:	00001097          	auipc	ra,0x1
    8000255a:	46c080e7          	jalr	1132(ra) # 800039c2 <holdingsleep>
    8000255e:	cd01                	beqz	a0,80002576 <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002560:	4585                	li	a1,1
    80002562:	8526                	mv	a0,s1
    80002564:	00003097          	auipc	ra,0x3
    80002568:	efe080e7          	jalr	-258(ra) # 80005462 <virtio_disk_rw>
}
    8000256c:	60e2                	ld	ra,24(sp)
    8000256e:	6442                	ld	s0,16(sp)
    80002570:	64a2                	ld	s1,8(sp)
    80002572:	6105                	addi	sp,sp,32
    80002574:	8082                	ret
    panic("bwrite");
    80002576:	00006517          	auipc	a0,0x6
    8000257a:	f2a50513          	addi	a0,a0,-214 # 800084a0 <syscalls+0xd8>
    8000257e:	00003097          	auipc	ra,0x3
    80002582:	752080e7          	jalr	1874(ra) # 80005cd0 <panic>

0000000080002586 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002586:	1101                	addi	sp,sp,-32
    80002588:	ec06                	sd	ra,24(sp)
    8000258a:	e822                	sd	s0,16(sp)
    8000258c:	e426                	sd	s1,8(sp)
    8000258e:	e04a                	sd	s2,0(sp)
    80002590:	1000                	addi	s0,sp,32
    80002592:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002594:	01050913          	addi	s2,a0,16
    80002598:	854a                	mv	a0,s2
    8000259a:	00001097          	auipc	ra,0x1
    8000259e:	428080e7          	jalr	1064(ra) # 800039c2 <holdingsleep>
    800025a2:	c92d                	beqz	a0,80002614 <brelse+0x8e>
    panic("brelse");

  releasesleep(&b->lock);
    800025a4:	854a                	mv	a0,s2
    800025a6:	00001097          	auipc	ra,0x1
    800025aa:	3d8080e7          	jalr	984(ra) # 8000397e <releasesleep>

  acquire(&bcache.lock);
    800025ae:	0022d517          	auipc	a0,0x22d
    800025b2:	8ea50513          	addi	a0,a0,-1814 # 8022ee98 <bcache>
    800025b6:	00004097          	auipc	ra,0x4
    800025ba:	c52080e7          	jalr	-942(ra) # 80006208 <acquire>
  b->refcnt--;
    800025be:	40bc                	lw	a5,64(s1)
    800025c0:	37fd                	addiw	a5,a5,-1
    800025c2:	0007871b          	sext.w	a4,a5
    800025c6:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800025c8:	eb05                	bnez	a4,800025f8 <brelse+0x72>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800025ca:	68bc                	ld	a5,80(s1)
    800025cc:	64b8                	ld	a4,72(s1)
    800025ce:	e7b8                	sd	a4,72(a5)
    b->prev->next = b->next;
    800025d0:	64bc                	ld	a5,72(s1)
    800025d2:	68b8                	ld	a4,80(s1)
    800025d4:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800025d6:	00235797          	auipc	a5,0x235
    800025da:	8c278793          	addi	a5,a5,-1854 # 80236e98 <bcache+0x8000>
    800025de:	2b87b703          	ld	a4,696(a5)
    800025e2:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800025e4:	00235717          	auipc	a4,0x235
    800025e8:	b1c70713          	addi	a4,a4,-1252 # 80237100 <bcache+0x8268>
    800025ec:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800025ee:	2b87b703          	ld	a4,696(a5)
    800025f2:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800025f4:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    800025f8:	0022d517          	auipc	a0,0x22d
    800025fc:	8a050513          	addi	a0,a0,-1888 # 8022ee98 <bcache>
    80002600:	00004097          	auipc	ra,0x4
    80002604:	cbc080e7          	jalr	-836(ra) # 800062bc <release>
}
    80002608:	60e2                	ld	ra,24(sp)
    8000260a:	6442                	ld	s0,16(sp)
    8000260c:	64a2                	ld	s1,8(sp)
    8000260e:	6902                	ld	s2,0(sp)
    80002610:	6105                	addi	sp,sp,32
    80002612:	8082                	ret
    panic("brelse");
    80002614:	00006517          	auipc	a0,0x6
    80002618:	e9450513          	addi	a0,a0,-364 # 800084a8 <syscalls+0xe0>
    8000261c:	00003097          	auipc	ra,0x3
    80002620:	6b4080e7          	jalr	1716(ra) # 80005cd0 <panic>

0000000080002624 <bpin>:

void
bpin(struct buf *b) {
    80002624:	1101                	addi	sp,sp,-32
    80002626:	ec06                	sd	ra,24(sp)
    80002628:	e822                	sd	s0,16(sp)
    8000262a:	e426                	sd	s1,8(sp)
    8000262c:	1000                	addi	s0,sp,32
    8000262e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002630:	0022d517          	auipc	a0,0x22d
    80002634:	86850513          	addi	a0,a0,-1944 # 8022ee98 <bcache>
    80002638:	00004097          	auipc	ra,0x4
    8000263c:	bd0080e7          	jalr	-1072(ra) # 80006208 <acquire>
  b->refcnt++;
    80002640:	40bc                	lw	a5,64(s1)
    80002642:	2785                	addiw	a5,a5,1
    80002644:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002646:	0022d517          	auipc	a0,0x22d
    8000264a:	85250513          	addi	a0,a0,-1966 # 8022ee98 <bcache>
    8000264e:	00004097          	auipc	ra,0x4
    80002652:	c6e080e7          	jalr	-914(ra) # 800062bc <release>
}
    80002656:	60e2                	ld	ra,24(sp)
    80002658:	6442                	ld	s0,16(sp)
    8000265a:	64a2                	ld	s1,8(sp)
    8000265c:	6105                	addi	sp,sp,32
    8000265e:	8082                	ret

0000000080002660 <bunpin>:

void
bunpin(struct buf *b) {
    80002660:	1101                	addi	sp,sp,-32
    80002662:	ec06                	sd	ra,24(sp)
    80002664:	e822                	sd	s0,16(sp)
    80002666:	e426                	sd	s1,8(sp)
    80002668:	1000                	addi	s0,sp,32
    8000266a:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000266c:	0022d517          	auipc	a0,0x22d
    80002670:	82c50513          	addi	a0,a0,-2004 # 8022ee98 <bcache>
    80002674:	00004097          	auipc	ra,0x4
    80002678:	b94080e7          	jalr	-1132(ra) # 80006208 <acquire>
  b->refcnt--;
    8000267c:	40bc                	lw	a5,64(s1)
    8000267e:	37fd                	addiw	a5,a5,-1
    80002680:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002682:	0022d517          	auipc	a0,0x22d
    80002686:	81650513          	addi	a0,a0,-2026 # 8022ee98 <bcache>
    8000268a:	00004097          	auipc	ra,0x4
    8000268e:	c32080e7          	jalr	-974(ra) # 800062bc <release>
}
    80002692:	60e2                	ld	ra,24(sp)
    80002694:	6442                	ld	s0,16(sp)
    80002696:	64a2                	ld	s1,8(sp)
    80002698:	6105                	addi	sp,sp,32
    8000269a:	8082                	ret

000000008000269c <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000269c:	1101                	addi	sp,sp,-32
    8000269e:	ec06                	sd	ra,24(sp)
    800026a0:	e822                	sd	s0,16(sp)
    800026a2:	e426                	sd	s1,8(sp)
    800026a4:	e04a                	sd	s2,0(sp)
    800026a6:	1000                	addi	s0,sp,32
    800026a8:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800026aa:	00d5d59b          	srliw	a1,a1,0xd
    800026ae:	00235797          	auipc	a5,0x235
    800026b2:	ec67a783          	lw	a5,-314(a5) # 80237574 <sb+0x1c>
    800026b6:	9dbd                	addw	a1,a1,a5
    800026b8:	00000097          	auipc	ra,0x0
    800026bc:	d9e080e7          	jalr	-610(ra) # 80002456 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800026c0:	0074f713          	andi	a4,s1,7
    800026c4:	4785                	li	a5,1
    800026c6:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    800026ca:	14ce                	slli	s1,s1,0x33
    800026cc:	90d9                	srli	s1,s1,0x36
    800026ce:	00950733          	add	a4,a0,s1
    800026d2:	05874703          	lbu	a4,88(a4)
    800026d6:	00e7f6b3          	and	a3,a5,a4
    800026da:	c69d                	beqz	a3,80002708 <bfree+0x6c>
    800026dc:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800026de:	94aa                	add	s1,s1,a0
    800026e0:	fff7c793          	not	a5,a5
    800026e4:	8f7d                	and	a4,a4,a5
    800026e6:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800026ea:	00001097          	auipc	ra,0x1
    800026ee:	120080e7          	jalr	288(ra) # 8000380a <log_write>
  brelse(bp);
    800026f2:	854a                	mv	a0,s2
    800026f4:	00000097          	auipc	ra,0x0
    800026f8:	e92080e7          	jalr	-366(ra) # 80002586 <brelse>
}
    800026fc:	60e2                	ld	ra,24(sp)
    800026fe:	6442                	ld	s0,16(sp)
    80002700:	64a2                	ld	s1,8(sp)
    80002702:	6902                	ld	s2,0(sp)
    80002704:	6105                	addi	sp,sp,32
    80002706:	8082                	ret
    panic("freeing free block");
    80002708:	00006517          	auipc	a0,0x6
    8000270c:	da850513          	addi	a0,a0,-600 # 800084b0 <syscalls+0xe8>
    80002710:	00003097          	auipc	ra,0x3
    80002714:	5c0080e7          	jalr	1472(ra) # 80005cd0 <panic>

0000000080002718 <balloc>:
{
    80002718:	711d                	addi	sp,sp,-96
    8000271a:	ec86                	sd	ra,88(sp)
    8000271c:	e8a2                	sd	s0,80(sp)
    8000271e:	e4a6                	sd	s1,72(sp)
    80002720:	e0ca                	sd	s2,64(sp)
    80002722:	fc4e                	sd	s3,56(sp)
    80002724:	f852                	sd	s4,48(sp)
    80002726:	f456                	sd	s5,40(sp)
    80002728:	f05a                	sd	s6,32(sp)
    8000272a:	ec5e                	sd	s7,24(sp)
    8000272c:	e862                	sd	s8,16(sp)
    8000272e:	e466                	sd	s9,8(sp)
    80002730:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002732:	00235797          	auipc	a5,0x235
    80002736:	e2a7a783          	lw	a5,-470(a5) # 8023755c <sb+0x4>
    8000273a:	cbc1                	beqz	a5,800027ca <balloc+0xb2>
    8000273c:	8baa                	mv	s7,a0
    8000273e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002740:	00235b17          	auipc	s6,0x235
    80002744:	e18b0b13          	addi	s6,s6,-488 # 80237558 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002748:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    8000274a:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000274c:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    8000274e:	6c89                	lui	s9,0x2
    80002750:	a831                	j	8000276c <balloc+0x54>
    brelse(bp);
    80002752:	854a                	mv	a0,s2
    80002754:	00000097          	auipc	ra,0x0
    80002758:	e32080e7          	jalr	-462(ra) # 80002586 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    8000275c:	015c87bb          	addw	a5,s9,s5
    80002760:	00078a9b          	sext.w	s5,a5
    80002764:	004b2703          	lw	a4,4(s6)
    80002768:	06eaf163          	bgeu	s5,a4,800027ca <balloc+0xb2>
    bp = bread(dev, BBLOCK(b, sb));
    8000276c:	41fad79b          	sraiw	a5,s5,0x1f
    80002770:	0137d79b          	srliw	a5,a5,0x13
    80002774:	015787bb          	addw	a5,a5,s5
    80002778:	40d7d79b          	sraiw	a5,a5,0xd
    8000277c:	01cb2583          	lw	a1,28(s6)
    80002780:	9dbd                	addw	a1,a1,a5
    80002782:	855e                	mv	a0,s7
    80002784:	00000097          	auipc	ra,0x0
    80002788:	cd2080e7          	jalr	-814(ra) # 80002456 <bread>
    8000278c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000278e:	004b2503          	lw	a0,4(s6)
    80002792:	000a849b          	sext.w	s1,s5
    80002796:	8762                	mv	a4,s8
    80002798:	faa4fde3          	bgeu	s1,a0,80002752 <balloc+0x3a>
      m = 1 << (bi % 8);
    8000279c:	00777693          	andi	a3,a4,7
    800027a0:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800027a4:	41f7579b          	sraiw	a5,a4,0x1f
    800027a8:	01d7d79b          	srliw	a5,a5,0x1d
    800027ac:	9fb9                	addw	a5,a5,a4
    800027ae:	4037d79b          	sraiw	a5,a5,0x3
    800027b2:	00f90633          	add	a2,s2,a5
    800027b6:	05864603          	lbu	a2,88(a2)
    800027ba:	00c6f5b3          	and	a1,a3,a2
    800027be:	cd91                	beqz	a1,800027da <balloc+0xc2>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800027c0:	2705                	addiw	a4,a4,1
    800027c2:	2485                	addiw	s1,s1,1
    800027c4:	fd471ae3          	bne	a4,s4,80002798 <balloc+0x80>
    800027c8:	b769                	j	80002752 <balloc+0x3a>
  panic("balloc: out of blocks");
    800027ca:	00006517          	auipc	a0,0x6
    800027ce:	cfe50513          	addi	a0,a0,-770 # 800084c8 <syscalls+0x100>
    800027d2:	00003097          	auipc	ra,0x3
    800027d6:	4fe080e7          	jalr	1278(ra) # 80005cd0 <panic>
        bp->data[bi/8] |= m;  // Mark block in use.
    800027da:	97ca                	add	a5,a5,s2
    800027dc:	8e55                	or	a2,a2,a3
    800027de:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800027e2:	854a                	mv	a0,s2
    800027e4:	00001097          	auipc	ra,0x1
    800027e8:	026080e7          	jalr	38(ra) # 8000380a <log_write>
        brelse(bp);
    800027ec:	854a                	mv	a0,s2
    800027ee:	00000097          	auipc	ra,0x0
    800027f2:	d98080e7          	jalr	-616(ra) # 80002586 <brelse>
  bp = bread(dev, bno);
    800027f6:	85a6                	mv	a1,s1
    800027f8:	855e                	mv	a0,s7
    800027fa:	00000097          	auipc	ra,0x0
    800027fe:	c5c080e7          	jalr	-932(ra) # 80002456 <bread>
    80002802:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002804:	40000613          	li	a2,1024
    80002808:	4581                	li	a1,0
    8000280a:	05850513          	addi	a0,a0,88
    8000280e:	ffffe097          	auipc	ra,0xffffe
    80002812:	aec080e7          	jalr	-1300(ra) # 800002fa <memset>
  log_write(bp);
    80002816:	854a                	mv	a0,s2
    80002818:	00001097          	auipc	ra,0x1
    8000281c:	ff2080e7          	jalr	-14(ra) # 8000380a <log_write>
  brelse(bp);
    80002820:	854a                	mv	a0,s2
    80002822:	00000097          	auipc	ra,0x0
    80002826:	d64080e7          	jalr	-668(ra) # 80002586 <brelse>
}
    8000282a:	8526                	mv	a0,s1
    8000282c:	60e6                	ld	ra,88(sp)
    8000282e:	6446                	ld	s0,80(sp)
    80002830:	64a6                	ld	s1,72(sp)
    80002832:	6906                	ld	s2,64(sp)
    80002834:	79e2                	ld	s3,56(sp)
    80002836:	7a42                	ld	s4,48(sp)
    80002838:	7aa2                	ld	s5,40(sp)
    8000283a:	7b02                	ld	s6,32(sp)
    8000283c:	6be2                	ld	s7,24(sp)
    8000283e:	6c42                	ld	s8,16(sp)
    80002840:	6ca2                	ld	s9,8(sp)
    80002842:	6125                	addi	sp,sp,96
    80002844:	8082                	ret

0000000080002846 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
    80002846:	7179                	addi	sp,sp,-48
    80002848:	f406                	sd	ra,40(sp)
    8000284a:	f022                	sd	s0,32(sp)
    8000284c:	ec26                	sd	s1,24(sp)
    8000284e:	e84a                	sd	s2,16(sp)
    80002850:	e44e                	sd	s3,8(sp)
    80002852:	e052                	sd	s4,0(sp)
    80002854:	1800                	addi	s0,sp,48
    80002856:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002858:	47ad                	li	a5,11
    8000285a:	04b7fe63          	bgeu	a5,a1,800028b6 <bmap+0x70>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
    8000285e:	ff45849b          	addiw	s1,a1,-12
    80002862:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80002866:	0ff00793          	li	a5,255
    8000286a:	0ae7e463          	bltu	a5,a4,80002912 <bmap+0xcc>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
    8000286e:	08052583          	lw	a1,128(a0)
    80002872:	c5b5                	beqz	a1,800028de <bmap+0x98>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
    80002874:	00092503          	lw	a0,0(s2)
    80002878:	00000097          	auipc	ra,0x0
    8000287c:	bde080e7          	jalr	-1058(ra) # 80002456 <bread>
    80002880:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002882:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80002886:	02049713          	slli	a4,s1,0x20
    8000288a:	01e75593          	srli	a1,a4,0x1e
    8000288e:	00b784b3          	add	s1,a5,a1
    80002892:	0004a983          	lw	s3,0(s1)
    80002896:	04098e63          	beqz	s3,800028f2 <bmap+0xac>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
    8000289a:	8552                	mv	a0,s4
    8000289c:	00000097          	auipc	ra,0x0
    800028a0:	cea080e7          	jalr	-790(ra) # 80002586 <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    800028a4:	854e                	mv	a0,s3
    800028a6:	70a2                	ld	ra,40(sp)
    800028a8:	7402                	ld	s0,32(sp)
    800028aa:	64e2                	ld	s1,24(sp)
    800028ac:	6942                	ld	s2,16(sp)
    800028ae:	69a2                	ld	s3,8(sp)
    800028b0:	6a02                	ld	s4,0(sp)
    800028b2:	6145                	addi	sp,sp,48
    800028b4:	8082                	ret
    if((addr = ip->addrs[bn]) == 0)
    800028b6:	02059793          	slli	a5,a1,0x20
    800028ba:	01e7d593          	srli	a1,a5,0x1e
    800028be:	00b504b3          	add	s1,a0,a1
    800028c2:	0504a983          	lw	s3,80(s1)
    800028c6:	fc099fe3          	bnez	s3,800028a4 <bmap+0x5e>
      ip->addrs[bn] = addr = balloc(ip->dev);
    800028ca:	4108                	lw	a0,0(a0)
    800028cc:	00000097          	auipc	ra,0x0
    800028d0:	e4c080e7          	jalr	-436(ra) # 80002718 <balloc>
    800028d4:	0005099b          	sext.w	s3,a0
    800028d8:	0534a823          	sw	s3,80(s1)
    800028dc:	b7e1                	j	800028a4 <bmap+0x5e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    800028de:	4108                	lw	a0,0(a0)
    800028e0:	00000097          	auipc	ra,0x0
    800028e4:	e38080e7          	jalr	-456(ra) # 80002718 <balloc>
    800028e8:	0005059b          	sext.w	a1,a0
    800028ec:	08b92023          	sw	a1,128(s2)
    800028f0:	b751                	j	80002874 <bmap+0x2e>
      a[bn] = addr = balloc(ip->dev);
    800028f2:	00092503          	lw	a0,0(s2)
    800028f6:	00000097          	auipc	ra,0x0
    800028fa:	e22080e7          	jalr	-478(ra) # 80002718 <balloc>
    800028fe:	0005099b          	sext.w	s3,a0
    80002902:	0134a023          	sw	s3,0(s1)
      log_write(bp);
    80002906:	8552                	mv	a0,s4
    80002908:	00001097          	auipc	ra,0x1
    8000290c:	f02080e7          	jalr	-254(ra) # 8000380a <log_write>
    80002910:	b769                	j	8000289a <bmap+0x54>
  panic("bmap: out of range");
    80002912:	00006517          	auipc	a0,0x6
    80002916:	bce50513          	addi	a0,a0,-1074 # 800084e0 <syscalls+0x118>
    8000291a:	00003097          	auipc	ra,0x3
    8000291e:	3b6080e7          	jalr	950(ra) # 80005cd0 <panic>

0000000080002922 <iget>:
{
    80002922:	7179                	addi	sp,sp,-48
    80002924:	f406                	sd	ra,40(sp)
    80002926:	f022                	sd	s0,32(sp)
    80002928:	ec26                	sd	s1,24(sp)
    8000292a:	e84a                	sd	s2,16(sp)
    8000292c:	e44e                	sd	s3,8(sp)
    8000292e:	e052                	sd	s4,0(sp)
    80002930:	1800                	addi	s0,sp,48
    80002932:	89aa                	mv	s3,a0
    80002934:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80002936:	00235517          	auipc	a0,0x235
    8000293a:	c4250513          	addi	a0,a0,-958 # 80237578 <itable>
    8000293e:	00004097          	auipc	ra,0x4
    80002942:	8ca080e7          	jalr	-1846(ra) # 80006208 <acquire>
  empty = 0;
    80002946:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002948:	00235497          	auipc	s1,0x235
    8000294c:	c4848493          	addi	s1,s1,-952 # 80237590 <itable+0x18>
    80002950:	00236697          	auipc	a3,0x236
    80002954:	6d068693          	addi	a3,a3,1744 # 80239020 <log>
    80002958:	a039                	j	80002966 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000295a:	02090b63          	beqz	s2,80002990 <iget+0x6e>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000295e:	08848493          	addi	s1,s1,136
    80002962:	02d48a63          	beq	s1,a3,80002996 <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80002966:	449c                	lw	a5,8(s1)
    80002968:	fef059e3          	blez	a5,8000295a <iget+0x38>
    8000296c:	4098                	lw	a4,0(s1)
    8000296e:	ff3716e3          	bne	a4,s3,8000295a <iget+0x38>
    80002972:	40d8                	lw	a4,4(s1)
    80002974:	ff4713e3          	bne	a4,s4,8000295a <iget+0x38>
      ip->ref++;
    80002978:	2785                	addiw	a5,a5,1
    8000297a:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000297c:	00235517          	auipc	a0,0x235
    80002980:	bfc50513          	addi	a0,a0,-1028 # 80237578 <itable>
    80002984:	00004097          	auipc	ra,0x4
    80002988:	938080e7          	jalr	-1736(ra) # 800062bc <release>
      return ip;
    8000298c:	8926                	mv	s2,s1
    8000298e:	a03d                	j	800029bc <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002990:	f7f9                	bnez	a5,8000295e <iget+0x3c>
    80002992:	8926                	mv	s2,s1
    80002994:	b7e9                	j	8000295e <iget+0x3c>
  if(empty == 0)
    80002996:	02090c63          	beqz	s2,800029ce <iget+0xac>
  ip->dev = dev;
    8000299a:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    8000299e:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800029a2:	4785                	li	a5,1
    800029a4:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800029a8:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800029ac:	00235517          	auipc	a0,0x235
    800029b0:	bcc50513          	addi	a0,a0,-1076 # 80237578 <itable>
    800029b4:	00004097          	auipc	ra,0x4
    800029b8:	908080e7          	jalr	-1784(ra) # 800062bc <release>
}
    800029bc:	854a                	mv	a0,s2
    800029be:	70a2                	ld	ra,40(sp)
    800029c0:	7402                	ld	s0,32(sp)
    800029c2:	64e2                	ld	s1,24(sp)
    800029c4:	6942                	ld	s2,16(sp)
    800029c6:	69a2                	ld	s3,8(sp)
    800029c8:	6a02                	ld	s4,0(sp)
    800029ca:	6145                	addi	sp,sp,48
    800029cc:	8082                	ret
    panic("iget: no inodes");
    800029ce:	00006517          	auipc	a0,0x6
    800029d2:	b2a50513          	addi	a0,a0,-1238 # 800084f8 <syscalls+0x130>
    800029d6:	00003097          	auipc	ra,0x3
    800029da:	2fa080e7          	jalr	762(ra) # 80005cd0 <panic>

00000000800029de <fsinit>:
fsinit(int dev) {
    800029de:	7179                	addi	sp,sp,-48
    800029e0:	f406                	sd	ra,40(sp)
    800029e2:	f022                	sd	s0,32(sp)
    800029e4:	ec26                	sd	s1,24(sp)
    800029e6:	e84a                	sd	s2,16(sp)
    800029e8:	e44e                	sd	s3,8(sp)
    800029ea:	1800                	addi	s0,sp,48
    800029ec:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800029ee:	4585                	li	a1,1
    800029f0:	00000097          	auipc	ra,0x0
    800029f4:	a66080e7          	jalr	-1434(ra) # 80002456 <bread>
    800029f8:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800029fa:	00235997          	auipc	s3,0x235
    800029fe:	b5e98993          	addi	s3,s3,-1186 # 80237558 <sb>
    80002a02:	02000613          	li	a2,32
    80002a06:	05850593          	addi	a1,a0,88
    80002a0a:	854e                	mv	a0,s3
    80002a0c:	ffffe097          	auipc	ra,0xffffe
    80002a10:	94a080e7          	jalr	-1718(ra) # 80000356 <memmove>
  brelse(bp);
    80002a14:	8526                	mv	a0,s1
    80002a16:	00000097          	auipc	ra,0x0
    80002a1a:	b70080e7          	jalr	-1168(ra) # 80002586 <brelse>
  if(sb.magic != FSMAGIC)
    80002a1e:	0009a703          	lw	a4,0(s3)
    80002a22:	102037b7          	lui	a5,0x10203
    80002a26:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002a2a:	02f71263          	bne	a4,a5,80002a4e <fsinit+0x70>
  initlog(dev, &sb);
    80002a2e:	00235597          	auipc	a1,0x235
    80002a32:	b2a58593          	addi	a1,a1,-1238 # 80237558 <sb>
    80002a36:	854a                	mv	a0,s2
    80002a38:	00001097          	auipc	ra,0x1
    80002a3c:	b56080e7          	jalr	-1194(ra) # 8000358e <initlog>
}
    80002a40:	70a2                	ld	ra,40(sp)
    80002a42:	7402                	ld	s0,32(sp)
    80002a44:	64e2                	ld	s1,24(sp)
    80002a46:	6942                	ld	s2,16(sp)
    80002a48:	69a2                	ld	s3,8(sp)
    80002a4a:	6145                	addi	sp,sp,48
    80002a4c:	8082                	ret
    panic("invalid file system");
    80002a4e:	00006517          	auipc	a0,0x6
    80002a52:	aba50513          	addi	a0,a0,-1350 # 80008508 <syscalls+0x140>
    80002a56:	00003097          	auipc	ra,0x3
    80002a5a:	27a080e7          	jalr	634(ra) # 80005cd0 <panic>

0000000080002a5e <iinit>:
{
    80002a5e:	7179                	addi	sp,sp,-48
    80002a60:	f406                	sd	ra,40(sp)
    80002a62:	f022                	sd	s0,32(sp)
    80002a64:	ec26                	sd	s1,24(sp)
    80002a66:	e84a                	sd	s2,16(sp)
    80002a68:	e44e                	sd	s3,8(sp)
    80002a6a:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80002a6c:	00006597          	auipc	a1,0x6
    80002a70:	ab458593          	addi	a1,a1,-1356 # 80008520 <syscalls+0x158>
    80002a74:	00235517          	auipc	a0,0x235
    80002a78:	b0450513          	addi	a0,a0,-1276 # 80237578 <itable>
    80002a7c:	00003097          	auipc	ra,0x3
    80002a80:	6fc080e7          	jalr	1788(ra) # 80006178 <initlock>
  for(i = 0; i < NINODE; i++) {
    80002a84:	00235497          	auipc	s1,0x235
    80002a88:	b1c48493          	addi	s1,s1,-1252 # 802375a0 <itable+0x28>
    80002a8c:	00236997          	auipc	s3,0x236
    80002a90:	5a498993          	addi	s3,s3,1444 # 80239030 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80002a94:	00006917          	auipc	s2,0x6
    80002a98:	a9490913          	addi	s2,s2,-1388 # 80008528 <syscalls+0x160>
    80002a9c:	85ca                	mv	a1,s2
    80002a9e:	8526                	mv	a0,s1
    80002aa0:	00001097          	auipc	ra,0x1
    80002aa4:	e4e080e7          	jalr	-434(ra) # 800038ee <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80002aa8:	08848493          	addi	s1,s1,136
    80002aac:	ff3498e3          	bne	s1,s3,80002a9c <iinit+0x3e>
}
    80002ab0:	70a2                	ld	ra,40(sp)
    80002ab2:	7402                	ld	s0,32(sp)
    80002ab4:	64e2                	ld	s1,24(sp)
    80002ab6:	6942                	ld	s2,16(sp)
    80002ab8:	69a2                	ld	s3,8(sp)
    80002aba:	6145                	addi	sp,sp,48
    80002abc:	8082                	ret

0000000080002abe <ialloc>:
{
    80002abe:	715d                	addi	sp,sp,-80
    80002ac0:	e486                	sd	ra,72(sp)
    80002ac2:	e0a2                	sd	s0,64(sp)
    80002ac4:	fc26                	sd	s1,56(sp)
    80002ac6:	f84a                	sd	s2,48(sp)
    80002ac8:	f44e                	sd	s3,40(sp)
    80002aca:	f052                	sd	s4,32(sp)
    80002acc:	ec56                	sd	s5,24(sp)
    80002ace:	e85a                	sd	s6,16(sp)
    80002ad0:	e45e                	sd	s7,8(sp)
    80002ad2:	0880                	addi	s0,sp,80
  for(inum = 1; inum < sb.ninodes; inum++){
    80002ad4:	00235717          	auipc	a4,0x235
    80002ad8:	a9072703          	lw	a4,-1392(a4) # 80237564 <sb+0xc>
    80002adc:	4785                	li	a5,1
    80002ade:	04e7fa63          	bgeu	a5,a4,80002b32 <ialloc+0x74>
    80002ae2:	8aaa                	mv	s5,a0
    80002ae4:	8bae                	mv	s7,a1
    80002ae6:	4485                	li	s1,1
    bp = bread(dev, IBLOCK(inum, sb));
    80002ae8:	00235a17          	auipc	s4,0x235
    80002aec:	a70a0a13          	addi	s4,s4,-1424 # 80237558 <sb>
    80002af0:	00048b1b          	sext.w	s6,s1
    80002af4:	0044d593          	srli	a1,s1,0x4
    80002af8:	018a2783          	lw	a5,24(s4)
    80002afc:	9dbd                	addw	a1,a1,a5
    80002afe:	8556                	mv	a0,s5
    80002b00:	00000097          	auipc	ra,0x0
    80002b04:	956080e7          	jalr	-1706(ra) # 80002456 <bread>
    80002b08:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80002b0a:	05850993          	addi	s3,a0,88
    80002b0e:	00f4f793          	andi	a5,s1,15
    80002b12:	079a                	slli	a5,a5,0x6
    80002b14:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80002b16:	00099783          	lh	a5,0(s3)
    80002b1a:	c785                	beqz	a5,80002b42 <ialloc+0x84>
    brelse(bp);
    80002b1c:	00000097          	auipc	ra,0x0
    80002b20:	a6a080e7          	jalr	-1430(ra) # 80002586 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80002b24:	0485                	addi	s1,s1,1
    80002b26:	00ca2703          	lw	a4,12(s4)
    80002b2a:	0004879b          	sext.w	a5,s1
    80002b2e:	fce7e1e3          	bltu	a5,a4,80002af0 <ialloc+0x32>
  panic("ialloc: no inodes");
    80002b32:	00006517          	auipc	a0,0x6
    80002b36:	9fe50513          	addi	a0,a0,-1538 # 80008530 <syscalls+0x168>
    80002b3a:	00003097          	auipc	ra,0x3
    80002b3e:	196080e7          	jalr	406(ra) # 80005cd0 <panic>
      memset(dip, 0, sizeof(*dip));
    80002b42:	04000613          	li	a2,64
    80002b46:	4581                	li	a1,0
    80002b48:	854e                	mv	a0,s3
    80002b4a:	ffffd097          	auipc	ra,0xffffd
    80002b4e:	7b0080e7          	jalr	1968(ra) # 800002fa <memset>
      dip->type = type;
    80002b52:	01799023          	sh	s7,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80002b56:	854a                	mv	a0,s2
    80002b58:	00001097          	auipc	ra,0x1
    80002b5c:	cb2080e7          	jalr	-846(ra) # 8000380a <log_write>
      brelse(bp);
    80002b60:	854a                	mv	a0,s2
    80002b62:	00000097          	auipc	ra,0x0
    80002b66:	a24080e7          	jalr	-1500(ra) # 80002586 <brelse>
      return iget(dev, inum);
    80002b6a:	85da                	mv	a1,s6
    80002b6c:	8556                	mv	a0,s5
    80002b6e:	00000097          	auipc	ra,0x0
    80002b72:	db4080e7          	jalr	-588(ra) # 80002922 <iget>
}
    80002b76:	60a6                	ld	ra,72(sp)
    80002b78:	6406                	ld	s0,64(sp)
    80002b7a:	74e2                	ld	s1,56(sp)
    80002b7c:	7942                	ld	s2,48(sp)
    80002b7e:	79a2                	ld	s3,40(sp)
    80002b80:	7a02                	ld	s4,32(sp)
    80002b82:	6ae2                	ld	s5,24(sp)
    80002b84:	6b42                	ld	s6,16(sp)
    80002b86:	6ba2                	ld	s7,8(sp)
    80002b88:	6161                	addi	sp,sp,80
    80002b8a:	8082                	ret

0000000080002b8c <iupdate>:
{
    80002b8c:	1101                	addi	sp,sp,-32
    80002b8e:	ec06                	sd	ra,24(sp)
    80002b90:	e822                	sd	s0,16(sp)
    80002b92:	e426                	sd	s1,8(sp)
    80002b94:	e04a                	sd	s2,0(sp)
    80002b96:	1000                	addi	s0,sp,32
    80002b98:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002b9a:	415c                	lw	a5,4(a0)
    80002b9c:	0047d79b          	srliw	a5,a5,0x4
    80002ba0:	00235597          	auipc	a1,0x235
    80002ba4:	9d05a583          	lw	a1,-1584(a1) # 80237570 <sb+0x18>
    80002ba8:	9dbd                	addw	a1,a1,a5
    80002baa:	4108                	lw	a0,0(a0)
    80002bac:	00000097          	auipc	ra,0x0
    80002bb0:	8aa080e7          	jalr	-1878(ra) # 80002456 <bread>
    80002bb4:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80002bb6:	05850793          	addi	a5,a0,88
    80002bba:	40d8                	lw	a4,4(s1)
    80002bbc:	8b3d                	andi	a4,a4,15
    80002bbe:	071a                	slli	a4,a4,0x6
    80002bc0:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80002bc2:	04449703          	lh	a4,68(s1)
    80002bc6:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80002bca:	04649703          	lh	a4,70(s1)
    80002bce:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80002bd2:	04849703          	lh	a4,72(s1)
    80002bd6:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80002bda:	04a49703          	lh	a4,74(s1)
    80002bde:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80002be2:	44f8                	lw	a4,76(s1)
    80002be4:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80002be6:	03400613          	li	a2,52
    80002bea:	05048593          	addi	a1,s1,80
    80002bee:	00c78513          	addi	a0,a5,12
    80002bf2:	ffffd097          	auipc	ra,0xffffd
    80002bf6:	764080e7          	jalr	1892(ra) # 80000356 <memmove>
  log_write(bp);
    80002bfa:	854a                	mv	a0,s2
    80002bfc:	00001097          	auipc	ra,0x1
    80002c00:	c0e080e7          	jalr	-1010(ra) # 8000380a <log_write>
  brelse(bp);
    80002c04:	854a                	mv	a0,s2
    80002c06:	00000097          	auipc	ra,0x0
    80002c0a:	980080e7          	jalr	-1664(ra) # 80002586 <brelse>
}
    80002c0e:	60e2                	ld	ra,24(sp)
    80002c10:	6442                	ld	s0,16(sp)
    80002c12:	64a2                	ld	s1,8(sp)
    80002c14:	6902                	ld	s2,0(sp)
    80002c16:	6105                	addi	sp,sp,32
    80002c18:	8082                	ret

0000000080002c1a <idup>:
{
    80002c1a:	1101                	addi	sp,sp,-32
    80002c1c:	ec06                	sd	ra,24(sp)
    80002c1e:	e822                	sd	s0,16(sp)
    80002c20:	e426                	sd	s1,8(sp)
    80002c22:	1000                	addi	s0,sp,32
    80002c24:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002c26:	00235517          	auipc	a0,0x235
    80002c2a:	95250513          	addi	a0,a0,-1710 # 80237578 <itable>
    80002c2e:	00003097          	auipc	ra,0x3
    80002c32:	5da080e7          	jalr	1498(ra) # 80006208 <acquire>
  ip->ref++;
    80002c36:	449c                	lw	a5,8(s1)
    80002c38:	2785                	addiw	a5,a5,1
    80002c3a:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002c3c:	00235517          	auipc	a0,0x235
    80002c40:	93c50513          	addi	a0,a0,-1732 # 80237578 <itable>
    80002c44:	00003097          	auipc	ra,0x3
    80002c48:	678080e7          	jalr	1656(ra) # 800062bc <release>
}
    80002c4c:	8526                	mv	a0,s1
    80002c4e:	60e2                	ld	ra,24(sp)
    80002c50:	6442                	ld	s0,16(sp)
    80002c52:	64a2                	ld	s1,8(sp)
    80002c54:	6105                	addi	sp,sp,32
    80002c56:	8082                	ret

0000000080002c58 <ilock>:
{
    80002c58:	1101                	addi	sp,sp,-32
    80002c5a:	ec06                	sd	ra,24(sp)
    80002c5c:	e822                	sd	s0,16(sp)
    80002c5e:	e426                	sd	s1,8(sp)
    80002c60:	e04a                	sd	s2,0(sp)
    80002c62:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80002c64:	c115                	beqz	a0,80002c88 <ilock+0x30>
    80002c66:	84aa                	mv	s1,a0
    80002c68:	451c                	lw	a5,8(a0)
    80002c6a:	00f05f63          	blez	a5,80002c88 <ilock+0x30>
  acquiresleep(&ip->lock);
    80002c6e:	0541                	addi	a0,a0,16
    80002c70:	00001097          	auipc	ra,0x1
    80002c74:	cb8080e7          	jalr	-840(ra) # 80003928 <acquiresleep>
  if(ip->valid == 0){
    80002c78:	40bc                	lw	a5,64(s1)
    80002c7a:	cf99                	beqz	a5,80002c98 <ilock+0x40>
}
    80002c7c:	60e2                	ld	ra,24(sp)
    80002c7e:	6442                	ld	s0,16(sp)
    80002c80:	64a2                	ld	s1,8(sp)
    80002c82:	6902                	ld	s2,0(sp)
    80002c84:	6105                	addi	sp,sp,32
    80002c86:	8082                	ret
    panic("ilock");
    80002c88:	00006517          	auipc	a0,0x6
    80002c8c:	8c050513          	addi	a0,a0,-1856 # 80008548 <syscalls+0x180>
    80002c90:	00003097          	auipc	ra,0x3
    80002c94:	040080e7          	jalr	64(ra) # 80005cd0 <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002c98:	40dc                	lw	a5,4(s1)
    80002c9a:	0047d79b          	srliw	a5,a5,0x4
    80002c9e:	00235597          	auipc	a1,0x235
    80002ca2:	8d25a583          	lw	a1,-1838(a1) # 80237570 <sb+0x18>
    80002ca6:	9dbd                	addw	a1,a1,a5
    80002ca8:	4088                	lw	a0,0(s1)
    80002caa:	fffff097          	auipc	ra,0xfffff
    80002cae:	7ac080e7          	jalr	1964(ra) # 80002456 <bread>
    80002cb2:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80002cb4:	05850593          	addi	a1,a0,88
    80002cb8:	40dc                	lw	a5,4(s1)
    80002cba:	8bbd                	andi	a5,a5,15
    80002cbc:	079a                	slli	a5,a5,0x6
    80002cbe:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80002cc0:	00059783          	lh	a5,0(a1)
    80002cc4:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80002cc8:	00259783          	lh	a5,2(a1)
    80002ccc:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80002cd0:	00459783          	lh	a5,4(a1)
    80002cd4:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80002cd8:	00659783          	lh	a5,6(a1)
    80002cdc:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80002ce0:	459c                	lw	a5,8(a1)
    80002ce2:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80002ce4:	03400613          	li	a2,52
    80002ce8:	05b1                	addi	a1,a1,12
    80002cea:	05048513          	addi	a0,s1,80
    80002cee:	ffffd097          	auipc	ra,0xffffd
    80002cf2:	668080e7          	jalr	1640(ra) # 80000356 <memmove>
    brelse(bp);
    80002cf6:	854a                	mv	a0,s2
    80002cf8:	00000097          	auipc	ra,0x0
    80002cfc:	88e080e7          	jalr	-1906(ra) # 80002586 <brelse>
    ip->valid = 1;
    80002d00:	4785                	li	a5,1
    80002d02:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80002d04:	04449783          	lh	a5,68(s1)
    80002d08:	fbb5                	bnez	a5,80002c7c <ilock+0x24>
      panic("ilock: no type");
    80002d0a:	00006517          	auipc	a0,0x6
    80002d0e:	84650513          	addi	a0,a0,-1978 # 80008550 <syscalls+0x188>
    80002d12:	00003097          	auipc	ra,0x3
    80002d16:	fbe080e7          	jalr	-66(ra) # 80005cd0 <panic>

0000000080002d1a <iunlock>:
{
    80002d1a:	1101                	addi	sp,sp,-32
    80002d1c:	ec06                	sd	ra,24(sp)
    80002d1e:	e822                	sd	s0,16(sp)
    80002d20:	e426                	sd	s1,8(sp)
    80002d22:	e04a                	sd	s2,0(sp)
    80002d24:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80002d26:	c905                	beqz	a0,80002d56 <iunlock+0x3c>
    80002d28:	84aa                	mv	s1,a0
    80002d2a:	01050913          	addi	s2,a0,16
    80002d2e:	854a                	mv	a0,s2
    80002d30:	00001097          	auipc	ra,0x1
    80002d34:	c92080e7          	jalr	-878(ra) # 800039c2 <holdingsleep>
    80002d38:	cd19                	beqz	a0,80002d56 <iunlock+0x3c>
    80002d3a:	449c                	lw	a5,8(s1)
    80002d3c:	00f05d63          	blez	a5,80002d56 <iunlock+0x3c>
  releasesleep(&ip->lock);
    80002d40:	854a                	mv	a0,s2
    80002d42:	00001097          	auipc	ra,0x1
    80002d46:	c3c080e7          	jalr	-964(ra) # 8000397e <releasesleep>
}
    80002d4a:	60e2                	ld	ra,24(sp)
    80002d4c:	6442                	ld	s0,16(sp)
    80002d4e:	64a2                	ld	s1,8(sp)
    80002d50:	6902                	ld	s2,0(sp)
    80002d52:	6105                	addi	sp,sp,32
    80002d54:	8082                	ret
    panic("iunlock");
    80002d56:	00006517          	auipc	a0,0x6
    80002d5a:	80a50513          	addi	a0,a0,-2038 # 80008560 <syscalls+0x198>
    80002d5e:	00003097          	auipc	ra,0x3
    80002d62:	f72080e7          	jalr	-142(ra) # 80005cd0 <panic>

0000000080002d66 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80002d66:	7179                	addi	sp,sp,-48
    80002d68:	f406                	sd	ra,40(sp)
    80002d6a:	f022                	sd	s0,32(sp)
    80002d6c:	ec26                	sd	s1,24(sp)
    80002d6e:	e84a                	sd	s2,16(sp)
    80002d70:	e44e                	sd	s3,8(sp)
    80002d72:	e052                	sd	s4,0(sp)
    80002d74:	1800                	addi	s0,sp,48
    80002d76:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80002d78:	05050493          	addi	s1,a0,80
    80002d7c:	08050913          	addi	s2,a0,128
    80002d80:	a021                	j	80002d88 <itrunc+0x22>
    80002d82:	0491                	addi	s1,s1,4
    80002d84:	01248d63          	beq	s1,s2,80002d9e <itrunc+0x38>
    if(ip->addrs[i]){
    80002d88:	408c                	lw	a1,0(s1)
    80002d8a:	dde5                	beqz	a1,80002d82 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    80002d8c:	0009a503          	lw	a0,0(s3)
    80002d90:	00000097          	auipc	ra,0x0
    80002d94:	90c080e7          	jalr	-1780(ra) # 8000269c <bfree>
      ip->addrs[i] = 0;
    80002d98:	0004a023          	sw	zero,0(s1)
    80002d9c:	b7dd                	j	80002d82 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80002d9e:	0809a583          	lw	a1,128(s3)
    80002da2:	e185                	bnez	a1,80002dc2 <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80002da4:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80002da8:	854e                	mv	a0,s3
    80002daa:	00000097          	auipc	ra,0x0
    80002dae:	de2080e7          	jalr	-542(ra) # 80002b8c <iupdate>
}
    80002db2:	70a2                	ld	ra,40(sp)
    80002db4:	7402                	ld	s0,32(sp)
    80002db6:	64e2                	ld	s1,24(sp)
    80002db8:	6942                	ld	s2,16(sp)
    80002dba:	69a2                	ld	s3,8(sp)
    80002dbc:	6a02                	ld	s4,0(sp)
    80002dbe:	6145                	addi	sp,sp,48
    80002dc0:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80002dc2:	0009a503          	lw	a0,0(s3)
    80002dc6:	fffff097          	auipc	ra,0xfffff
    80002dca:	690080e7          	jalr	1680(ra) # 80002456 <bread>
    80002dce:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80002dd0:	05850493          	addi	s1,a0,88
    80002dd4:	45850913          	addi	s2,a0,1112
    80002dd8:	a021                	j	80002de0 <itrunc+0x7a>
    80002dda:	0491                	addi	s1,s1,4
    80002ddc:	01248b63          	beq	s1,s2,80002df2 <itrunc+0x8c>
      if(a[j])
    80002de0:	408c                	lw	a1,0(s1)
    80002de2:	dde5                	beqz	a1,80002dda <itrunc+0x74>
        bfree(ip->dev, a[j]);
    80002de4:	0009a503          	lw	a0,0(s3)
    80002de8:	00000097          	auipc	ra,0x0
    80002dec:	8b4080e7          	jalr	-1868(ra) # 8000269c <bfree>
    80002df0:	b7ed                	j	80002dda <itrunc+0x74>
    brelse(bp);
    80002df2:	8552                	mv	a0,s4
    80002df4:	fffff097          	auipc	ra,0xfffff
    80002df8:	792080e7          	jalr	1938(ra) # 80002586 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80002dfc:	0809a583          	lw	a1,128(s3)
    80002e00:	0009a503          	lw	a0,0(s3)
    80002e04:	00000097          	auipc	ra,0x0
    80002e08:	898080e7          	jalr	-1896(ra) # 8000269c <bfree>
    ip->addrs[NDIRECT] = 0;
    80002e0c:	0809a023          	sw	zero,128(s3)
    80002e10:	bf51                	j	80002da4 <itrunc+0x3e>

0000000080002e12 <iput>:
{
    80002e12:	1101                	addi	sp,sp,-32
    80002e14:	ec06                	sd	ra,24(sp)
    80002e16:	e822                	sd	s0,16(sp)
    80002e18:	e426                	sd	s1,8(sp)
    80002e1a:	e04a                	sd	s2,0(sp)
    80002e1c:	1000                	addi	s0,sp,32
    80002e1e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002e20:	00234517          	auipc	a0,0x234
    80002e24:	75850513          	addi	a0,a0,1880 # 80237578 <itable>
    80002e28:	00003097          	auipc	ra,0x3
    80002e2c:	3e0080e7          	jalr	992(ra) # 80006208 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80002e30:	4498                	lw	a4,8(s1)
    80002e32:	4785                	li	a5,1
    80002e34:	02f70363          	beq	a4,a5,80002e5a <iput+0x48>
  ip->ref--;
    80002e38:	449c                	lw	a5,8(s1)
    80002e3a:	37fd                	addiw	a5,a5,-1
    80002e3c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002e3e:	00234517          	auipc	a0,0x234
    80002e42:	73a50513          	addi	a0,a0,1850 # 80237578 <itable>
    80002e46:	00003097          	auipc	ra,0x3
    80002e4a:	476080e7          	jalr	1142(ra) # 800062bc <release>
}
    80002e4e:	60e2                	ld	ra,24(sp)
    80002e50:	6442                	ld	s0,16(sp)
    80002e52:	64a2                	ld	s1,8(sp)
    80002e54:	6902                	ld	s2,0(sp)
    80002e56:	6105                	addi	sp,sp,32
    80002e58:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80002e5a:	40bc                	lw	a5,64(s1)
    80002e5c:	dff1                	beqz	a5,80002e38 <iput+0x26>
    80002e5e:	04a49783          	lh	a5,74(s1)
    80002e62:	fbf9                	bnez	a5,80002e38 <iput+0x26>
    acquiresleep(&ip->lock);
    80002e64:	01048913          	addi	s2,s1,16
    80002e68:	854a                	mv	a0,s2
    80002e6a:	00001097          	auipc	ra,0x1
    80002e6e:	abe080e7          	jalr	-1346(ra) # 80003928 <acquiresleep>
    release(&itable.lock);
    80002e72:	00234517          	auipc	a0,0x234
    80002e76:	70650513          	addi	a0,a0,1798 # 80237578 <itable>
    80002e7a:	00003097          	auipc	ra,0x3
    80002e7e:	442080e7          	jalr	1090(ra) # 800062bc <release>
    itrunc(ip);
    80002e82:	8526                	mv	a0,s1
    80002e84:	00000097          	auipc	ra,0x0
    80002e88:	ee2080e7          	jalr	-286(ra) # 80002d66 <itrunc>
    ip->type = 0;
    80002e8c:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80002e90:	8526                	mv	a0,s1
    80002e92:	00000097          	auipc	ra,0x0
    80002e96:	cfa080e7          	jalr	-774(ra) # 80002b8c <iupdate>
    ip->valid = 0;
    80002e9a:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80002e9e:	854a                	mv	a0,s2
    80002ea0:	00001097          	auipc	ra,0x1
    80002ea4:	ade080e7          	jalr	-1314(ra) # 8000397e <releasesleep>
    acquire(&itable.lock);
    80002ea8:	00234517          	auipc	a0,0x234
    80002eac:	6d050513          	addi	a0,a0,1744 # 80237578 <itable>
    80002eb0:	00003097          	auipc	ra,0x3
    80002eb4:	358080e7          	jalr	856(ra) # 80006208 <acquire>
    80002eb8:	b741                	j	80002e38 <iput+0x26>

0000000080002eba <iunlockput>:
{
    80002eba:	1101                	addi	sp,sp,-32
    80002ebc:	ec06                	sd	ra,24(sp)
    80002ebe:	e822                	sd	s0,16(sp)
    80002ec0:	e426                	sd	s1,8(sp)
    80002ec2:	1000                	addi	s0,sp,32
    80002ec4:	84aa                	mv	s1,a0
  iunlock(ip);
    80002ec6:	00000097          	auipc	ra,0x0
    80002eca:	e54080e7          	jalr	-428(ra) # 80002d1a <iunlock>
  iput(ip);
    80002ece:	8526                	mv	a0,s1
    80002ed0:	00000097          	auipc	ra,0x0
    80002ed4:	f42080e7          	jalr	-190(ra) # 80002e12 <iput>
}
    80002ed8:	60e2                	ld	ra,24(sp)
    80002eda:	6442                	ld	s0,16(sp)
    80002edc:	64a2                	ld	s1,8(sp)
    80002ede:	6105                	addi	sp,sp,32
    80002ee0:	8082                	ret

0000000080002ee2 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80002ee2:	1141                	addi	sp,sp,-16
    80002ee4:	e422                	sd	s0,8(sp)
    80002ee6:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80002ee8:	411c                	lw	a5,0(a0)
    80002eea:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80002eec:	415c                	lw	a5,4(a0)
    80002eee:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80002ef0:	04451783          	lh	a5,68(a0)
    80002ef4:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80002ef8:	04a51783          	lh	a5,74(a0)
    80002efc:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80002f00:	04c56783          	lwu	a5,76(a0)
    80002f04:	e99c                	sd	a5,16(a1)
}
    80002f06:	6422                	ld	s0,8(sp)
    80002f08:	0141                	addi	sp,sp,16
    80002f0a:	8082                	ret

0000000080002f0c <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80002f0c:	457c                	lw	a5,76(a0)
    80002f0e:	0ed7e963          	bltu	a5,a3,80003000 <readi+0xf4>
{
    80002f12:	7159                	addi	sp,sp,-112
    80002f14:	f486                	sd	ra,104(sp)
    80002f16:	f0a2                	sd	s0,96(sp)
    80002f18:	eca6                	sd	s1,88(sp)
    80002f1a:	e8ca                	sd	s2,80(sp)
    80002f1c:	e4ce                	sd	s3,72(sp)
    80002f1e:	e0d2                	sd	s4,64(sp)
    80002f20:	fc56                	sd	s5,56(sp)
    80002f22:	f85a                	sd	s6,48(sp)
    80002f24:	f45e                	sd	s7,40(sp)
    80002f26:	f062                	sd	s8,32(sp)
    80002f28:	ec66                	sd	s9,24(sp)
    80002f2a:	e86a                	sd	s10,16(sp)
    80002f2c:	e46e                	sd	s11,8(sp)
    80002f2e:	1880                	addi	s0,sp,112
    80002f30:	8baa                	mv	s7,a0
    80002f32:	8c2e                	mv	s8,a1
    80002f34:	8ab2                	mv	s5,a2
    80002f36:	84b6                	mv	s1,a3
    80002f38:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80002f3a:	9f35                	addw	a4,a4,a3
    return 0;
    80002f3c:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80002f3e:	0ad76063          	bltu	a4,a3,80002fde <readi+0xd2>
  if(off + n > ip->size)
    80002f42:	00e7f463          	bgeu	a5,a4,80002f4a <readi+0x3e>
    n = ip->size - off;
    80002f46:	40d78b3b          	subw	s6,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002f4a:	0a0b0963          	beqz	s6,80002ffc <readi+0xf0>
    80002f4e:	4981                	li	s3,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80002f50:	40000d13          	li	s10,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80002f54:	5cfd                	li	s9,-1
    80002f56:	a82d                	j	80002f90 <readi+0x84>
    80002f58:	020a1d93          	slli	s11,s4,0x20
    80002f5c:	020ddd93          	srli	s11,s11,0x20
    80002f60:	05890613          	addi	a2,s2,88
    80002f64:	86ee                	mv	a3,s11
    80002f66:	963a                	add	a2,a2,a4
    80002f68:	85d6                	mv	a1,s5
    80002f6a:	8562                	mv	a0,s8
    80002f6c:	fffff097          	auipc	ra,0xfffff
    80002f70:	ae4080e7          	jalr	-1308(ra) # 80001a50 <either_copyout>
    80002f74:	05950d63          	beq	a0,s9,80002fce <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80002f78:	854a                	mv	a0,s2
    80002f7a:	fffff097          	auipc	ra,0xfffff
    80002f7e:	60c080e7          	jalr	1548(ra) # 80002586 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002f82:	013a09bb          	addw	s3,s4,s3
    80002f86:	009a04bb          	addw	s1,s4,s1
    80002f8a:	9aee                	add	s5,s5,s11
    80002f8c:	0569f763          	bgeu	s3,s6,80002fda <readi+0xce>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80002f90:	000ba903          	lw	s2,0(s7)
    80002f94:	00a4d59b          	srliw	a1,s1,0xa
    80002f98:	855e                	mv	a0,s7
    80002f9a:	00000097          	auipc	ra,0x0
    80002f9e:	8ac080e7          	jalr	-1876(ra) # 80002846 <bmap>
    80002fa2:	0005059b          	sext.w	a1,a0
    80002fa6:	854a                	mv	a0,s2
    80002fa8:	fffff097          	auipc	ra,0xfffff
    80002fac:	4ae080e7          	jalr	1198(ra) # 80002456 <bread>
    80002fb0:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80002fb2:	3ff4f713          	andi	a4,s1,1023
    80002fb6:	40ed07bb          	subw	a5,s10,a4
    80002fba:	413b06bb          	subw	a3,s6,s3
    80002fbe:	8a3e                	mv	s4,a5
    80002fc0:	2781                	sext.w	a5,a5
    80002fc2:	0006861b          	sext.w	a2,a3
    80002fc6:	f8f679e3          	bgeu	a2,a5,80002f58 <readi+0x4c>
    80002fca:	8a36                	mv	s4,a3
    80002fcc:	b771                	j	80002f58 <readi+0x4c>
      brelse(bp);
    80002fce:	854a                	mv	a0,s2
    80002fd0:	fffff097          	auipc	ra,0xfffff
    80002fd4:	5b6080e7          	jalr	1462(ra) # 80002586 <brelse>
      tot = -1;
    80002fd8:	59fd                	li	s3,-1
  }
  return tot;
    80002fda:	0009851b          	sext.w	a0,s3
}
    80002fde:	70a6                	ld	ra,104(sp)
    80002fe0:	7406                	ld	s0,96(sp)
    80002fe2:	64e6                	ld	s1,88(sp)
    80002fe4:	6946                	ld	s2,80(sp)
    80002fe6:	69a6                	ld	s3,72(sp)
    80002fe8:	6a06                	ld	s4,64(sp)
    80002fea:	7ae2                	ld	s5,56(sp)
    80002fec:	7b42                	ld	s6,48(sp)
    80002fee:	7ba2                	ld	s7,40(sp)
    80002ff0:	7c02                	ld	s8,32(sp)
    80002ff2:	6ce2                	ld	s9,24(sp)
    80002ff4:	6d42                	ld	s10,16(sp)
    80002ff6:	6da2                	ld	s11,8(sp)
    80002ff8:	6165                	addi	sp,sp,112
    80002ffa:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002ffc:	89da                	mv	s3,s6
    80002ffe:	bff1                	j	80002fda <readi+0xce>
    return 0;
    80003000:	4501                	li	a0,0
}
    80003002:	8082                	ret

0000000080003004 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003004:	457c                	lw	a5,76(a0)
    80003006:	10d7e863          	bltu	a5,a3,80003116 <writei+0x112>
{
    8000300a:	7159                	addi	sp,sp,-112
    8000300c:	f486                	sd	ra,104(sp)
    8000300e:	f0a2                	sd	s0,96(sp)
    80003010:	eca6                	sd	s1,88(sp)
    80003012:	e8ca                	sd	s2,80(sp)
    80003014:	e4ce                	sd	s3,72(sp)
    80003016:	e0d2                	sd	s4,64(sp)
    80003018:	fc56                	sd	s5,56(sp)
    8000301a:	f85a                	sd	s6,48(sp)
    8000301c:	f45e                	sd	s7,40(sp)
    8000301e:	f062                	sd	s8,32(sp)
    80003020:	ec66                	sd	s9,24(sp)
    80003022:	e86a                	sd	s10,16(sp)
    80003024:	e46e                	sd	s11,8(sp)
    80003026:	1880                	addi	s0,sp,112
    80003028:	8b2a                	mv	s6,a0
    8000302a:	8c2e                	mv	s8,a1
    8000302c:	8ab2                	mv	s5,a2
    8000302e:	8936                	mv	s2,a3
    80003030:	8bba                	mv	s7,a4
  if(off > ip->size || off + n < off)
    80003032:	00e687bb          	addw	a5,a3,a4
    80003036:	0ed7e263          	bltu	a5,a3,8000311a <writei+0x116>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    8000303a:	00043737          	lui	a4,0x43
    8000303e:	0ef76063          	bltu	a4,a5,8000311e <writei+0x11a>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003042:	0c0b8863          	beqz	s7,80003112 <writei+0x10e>
    80003046:	4a01                	li	s4,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003048:	40000d13          	li	s10,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    8000304c:	5cfd                	li	s9,-1
    8000304e:	a091                	j	80003092 <writei+0x8e>
    80003050:	02099d93          	slli	s11,s3,0x20
    80003054:	020ddd93          	srli	s11,s11,0x20
    80003058:	05848513          	addi	a0,s1,88
    8000305c:	86ee                	mv	a3,s11
    8000305e:	8656                	mv	a2,s5
    80003060:	85e2                	mv	a1,s8
    80003062:	953a                	add	a0,a0,a4
    80003064:	fffff097          	auipc	ra,0xfffff
    80003068:	a42080e7          	jalr	-1470(ra) # 80001aa6 <either_copyin>
    8000306c:	07950263          	beq	a0,s9,800030d0 <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003070:	8526                	mv	a0,s1
    80003072:	00000097          	auipc	ra,0x0
    80003076:	798080e7          	jalr	1944(ra) # 8000380a <log_write>
    brelse(bp);
    8000307a:	8526                	mv	a0,s1
    8000307c:	fffff097          	auipc	ra,0xfffff
    80003080:	50a080e7          	jalr	1290(ra) # 80002586 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003084:	01498a3b          	addw	s4,s3,s4
    80003088:	0129893b          	addw	s2,s3,s2
    8000308c:	9aee                	add	s5,s5,s11
    8000308e:	057a7663          	bgeu	s4,s7,800030da <writei+0xd6>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003092:	000b2483          	lw	s1,0(s6)
    80003096:	00a9559b          	srliw	a1,s2,0xa
    8000309a:	855a                	mv	a0,s6
    8000309c:	fffff097          	auipc	ra,0xfffff
    800030a0:	7aa080e7          	jalr	1962(ra) # 80002846 <bmap>
    800030a4:	0005059b          	sext.w	a1,a0
    800030a8:	8526                	mv	a0,s1
    800030aa:	fffff097          	auipc	ra,0xfffff
    800030ae:	3ac080e7          	jalr	940(ra) # 80002456 <bread>
    800030b2:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800030b4:	3ff97713          	andi	a4,s2,1023
    800030b8:	40ed07bb          	subw	a5,s10,a4
    800030bc:	414b86bb          	subw	a3,s7,s4
    800030c0:	89be                	mv	s3,a5
    800030c2:	2781                	sext.w	a5,a5
    800030c4:	0006861b          	sext.w	a2,a3
    800030c8:	f8f674e3          	bgeu	a2,a5,80003050 <writei+0x4c>
    800030cc:	89b6                	mv	s3,a3
    800030ce:	b749                	j	80003050 <writei+0x4c>
      brelse(bp);
    800030d0:	8526                	mv	a0,s1
    800030d2:	fffff097          	auipc	ra,0xfffff
    800030d6:	4b4080e7          	jalr	1204(ra) # 80002586 <brelse>
  }

  if(off > ip->size)
    800030da:	04cb2783          	lw	a5,76(s6)
    800030de:	0127f463          	bgeu	a5,s2,800030e6 <writei+0xe2>
    ip->size = off;
    800030e2:	052b2623          	sw	s2,76(s6)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800030e6:	855a                	mv	a0,s6
    800030e8:	00000097          	auipc	ra,0x0
    800030ec:	aa4080e7          	jalr	-1372(ra) # 80002b8c <iupdate>

  return tot;
    800030f0:	000a051b          	sext.w	a0,s4
}
    800030f4:	70a6                	ld	ra,104(sp)
    800030f6:	7406                	ld	s0,96(sp)
    800030f8:	64e6                	ld	s1,88(sp)
    800030fa:	6946                	ld	s2,80(sp)
    800030fc:	69a6                	ld	s3,72(sp)
    800030fe:	6a06                	ld	s4,64(sp)
    80003100:	7ae2                	ld	s5,56(sp)
    80003102:	7b42                	ld	s6,48(sp)
    80003104:	7ba2                	ld	s7,40(sp)
    80003106:	7c02                	ld	s8,32(sp)
    80003108:	6ce2                	ld	s9,24(sp)
    8000310a:	6d42                	ld	s10,16(sp)
    8000310c:	6da2                	ld	s11,8(sp)
    8000310e:	6165                	addi	sp,sp,112
    80003110:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003112:	8a5e                	mv	s4,s7
    80003114:	bfc9                	j	800030e6 <writei+0xe2>
    return -1;
    80003116:	557d                	li	a0,-1
}
    80003118:	8082                	ret
    return -1;
    8000311a:	557d                	li	a0,-1
    8000311c:	bfe1                	j	800030f4 <writei+0xf0>
    return -1;
    8000311e:	557d                	li	a0,-1
    80003120:	bfd1                	j	800030f4 <writei+0xf0>

0000000080003122 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003122:	1141                	addi	sp,sp,-16
    80003124:	e406                	sd	ra,8(sp)
    80003126:	e022                	sd	s0,0(sp)
    80003128:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000312a:	4639                	li	a2,14
    8000312c:	ffffd097          	auipc	ra,0xffffd
    80003130:	29e080e7          	jalr	670(ra) # 800003ca <strncmp>
}
    80003134:	60a2                	ld	ra,8(sp)
    80003136:	6402                	ld	s0,0(sp)
    80003138:	0141                	addi	sp,sp,16
    8000313a:	8082                	ret

000000008000313c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    8000313c:	7139                	addi	sp,sp,-64
    8000313e:	fc06                	sd	ra,56(sp)
    80003140:	f822                	sd	s0,48(sp)
    80003142:	f426                	sd	s1,40(sp)
    80003144:	f04a                	sd	s2,32(sp)
    80003146:	ec4e                	sd	s3,24(sp)
    80003148:	e852                	sd	s4,16(sp)
    8000314a:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    8000314c:	04451703          	lh	a4,68(a0)
    80003150:	4785                	li	a5,1
    80003152:	00f71a63          	bne	a4,a5,80003166 <dirlookup+0x2a>
    80003156:	892a                	mv	s2,a0
    80003158:	89ae                	mv	s3,a1
    8000315a:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    8000315c:	457c                	lw	a5,76(a0)
    8000315e:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003160:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003162:	e79d                	bnez	a5,80003190 <dirlookup+0x54>
    80003164:	a8a5                	j	800031dc <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80003166:	00005517          	auipc	a0,0x5
    8000316a:	40250513          	addi	a0,a0,1026 # 80008568 <syscalls+0x1a0>
    8000316e:	00003097          	auipc	ra,0x3
    80003172:	b62080e7          	jalr	-1182(ra) # 80005cd0 <panic>
      panic("dirlookup read");
    80003176:	00005517          	auipc	a0,0x5
    8000317a:	40a50513          	addi	a0,a0,1034 # 80008580 <syscalls+0x1b8>
    8000317e:	00003097          	auipc	ra,0x3
    80003182:	b52080e7          	jalr	-1198(ra) # 80005cd0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003186:	24c1                	addiw	s1,s1,16
    80003188:	04c92783          	lw	a5,76(s2)
    8000318c:	04f4f763          	bgeu	s1,a5,800031da <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003190:	4741                	li	a4,16
    80003192:	86a6                	mv	a3,s1
    80003194:	fc040613          	addi	a2,s0,-64
    80003198:	4581                	li	a1,0
    8000319a:	854a                	mv	a0,s2
    8000319c:	00000097          	auipc	ra,0x0
    800031a0:	d70080e7          	jalr	-656(ra) # 80002f0c <readi>
    800031a4:	47c1                	li	a5,16
    800031a6:	fcf518e3          	bne	a0,a5,80003176 <dirlookup+0x3a>
    if(de.inum == 0)
    800031aa:	fc045783          	lhu	a5,-64(s0)
    800031ae:	dfe1                	beqz	a5,80003186 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    800031b0:	fc240593          	addi	a1,s0,-62
    800031b4:	854e                	mv	a0,s3
    800031b6:	00000097          	auipc	ra,0x0
    800031ba:	f6c080e7          	jalr	-148(ra) # 80003122 <namecmp>
    800031be:	f561                	bnez	a0,80003186 <dirlookup+0x4a>
      if(poff)
    800031c0:	000a0463          	beqz	s4,800031c8 <dirlookup+0x8c>
        *poff = off;
    800031c4:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800031c8:	fc045583          	lhu	a1,-64(s0)
    800031cc:	00092503          	lw	a0,0(s2)
    800031d0:	fffff097          	auipc	ra,0xfffff
    800031d4:	752080e7          	jalr	1874(ra) # 80002922 <iget>
    800031d8:	a011                	j	800031dc <dirlookup+0xa0>
  return 0;
    800031da:	4501                	li	a0,0
}
    800031dc:	70e2                	ld	ra,56(sp)
    800031de:	7442                	ld	s0,48(sp)
    800031e0:	74a2                	ld	s1,40(sp)
    800031e2:	7902                	ld	s2,32(sp)
    800031e4:	69e2                	ld	s3,24(sp)
    800031e6:	6a42                	ld	s4,16(sp)
    800031e8:	6121                	addi	sp,sp,64
    800031ea:	8082                	ret

00000000800031ec <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    800031ec:	711d                	addi	sp,sp,-96
    800031ee:	ec86                	sd	ra,88(sp)
    800031f0:	e8a2                	sd	s0,80(sp)
    800031f2:	e4a6                	sd	s1,72(sp)
    800031f4:	e0ca                	sd	s2,64(sp)
    800031f6:	fc4e                	sd	s3,56(sp)
    800031f8:	f852                	sd	s4,48(sp)
    800031fa:	f456                	sd	s5,40(sp)
    800031fc:	f05a                	sd	s6,32(sp)
    800031fe:	ec5e                	sd	s7,24(sp)
    80003200:	e862                	sd	s8,16(sp)
    80003202:	e466                	sd	s9,8(sp)
    80003204:	e06a                	sd	s10,0(sp)
    80003206:	1080                	addi	s0,sp,96
    80003208:	84aa                	mv	s1,a0
    8000320a:	8b2e                	mv	s6,a1
    8000320c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    8000320e:	00054703          	lbu	a4,0(a0)
    80003212:	02f00793          	li	a5,47
    80003216:	02f70363          	beq	a4,a5,8000323c <namex+0x50>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    8000321a:	ffffe097          	auipc	ra,0xffffe
    8000321e:	dce080e7          	jalr	-562(ra) # 80000fe8 <myproc>
    80003222:	15053503          	ld	a0,336(a0)
    80003226:	00000097          	auipc	ra,0x0
    8000322a:	9f4080e7          	jalr	-1548(ra) # 80002c1a <idup>
    8000322e:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003230:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003234:	4cb5                	li	s9,13
  len = path - s;
    80003236:	4b81                	li	s7,0

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003238:	4c05                	li	s8,1
    8000323a:	a87d                	j	800032f8 <namex+0x10c>
    ip = iget(ROOTDEV, ROOTINO);
    8000323c:	4585                	li	a1,1
    8000323e:	4505                	li	a0,1
    80003240:	fffff097          	auipc	ra,0xfffff
    80003244:	6e2080e7          	jalr	1762(ra) # 80002922 <iget>
    80003248:	8a2a                	mv	s4,a0
    8000324a:	b7dd                	j	80003230 <namex+0x44>
      iunlockput(ip);
    8000324c:	8552                	mv	a0,s4
    8000324e:	00000097          	auipc	ra,0x0
    80003252:	c6c080e7          	jalr	-916(ra) # 80002eba <iunlockput>
      return 0;
    80003256:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003258:	8552                	mv	a0,s4
    8000325a:	60e6                	ld	ra,88(sp)
    8000325c:	6446                	ld	s0,80(sp)
    8000325e:	64a6                	ld	s1,72(sp)
    80003260:	6906                	ld	s2,64(sp)
    80003262:	79e2                	ld	s3,56(sp)
    80003264:	7a42                	ld	s4,48(sp)
    80003266:	7aa2                	ld	s5,40(sp)
    80003268:	7b02                	ld	s6,32(sp)
    8000326a:	6be2                	ld	s7,24(sp)
    8000326c:	6c42                	ld	s8,16(sp)
    8000326e:	6ca2                	ld	s9,8(sp)
    80003270:	6d02                	ld	s10,0(sp)
    80003272:	6125                	addi	sp,sp,96
    80003274:	8082                	ret
      iunlock(ip);
    80003276:	8552                	mv	a0,s4
    80003278:	00000097          	auipc	ra,0x0
    8000327c:	aa2080e7          	jalr	-1374(ra) # 80002d1a <iunlock>
      return ip;
    80003280:	bfe1                	j	80003258 <namex+0x6c>
      iunlockput(ip);
    80003282:	8552                	mv	a0,s4
    80003284:	00000097          	auipc	ra,0x0
    80003288:	c36080e7          	jalr	-970(ra) # 80002eba <iunlockput>
      return 0;
    8000328c:	8a4e                	mv	s4,s3
    8000328e:	b7e9                	j	80003258 <namex+0x6c>
  len = path - s;
    80003290:	40998633          	sub	a2,s3,s1
    80003294:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003298:	09acd863          	bge	s9,s10,80003328 <namex+0x13c>
    memmove(name, s, DIRSIZ);
    8000329c:	4639                	li	a2,14
    8000329e:	85a6                	mv	a1,s1
    800032a0:	8556                	mv	a0,s5
    800032a2:	ffffd097          	auipc	ra,0xffffd
    800032a6:	0b4080e7          	jalr	180(ra) # 80000356 <memmove>
    800032aa:	84ce                	mv	s1,s3
  while(*path == '/')
    800032ac:	0004c783          	lbu	a5,0(s1)
    800032b0:	01279763          	bne	a5,s2,800032be <namex+0xd2>
    path++;
    800032b4:	0485                	addi	s1,s1,1
  while(*path == '/')
    800032b6:	0004c783          	lbu	a5,0(s1)
    800032ba:	ff278de3          	beq	a5,s2,800032b4 <namex+0xc8>
    ilock(ip);
    800032be:	8552                	mv	a0,s4
    800032c0:	00000097          	auipc	ra,0x0
    800032c4:	998080e7          	jalr	-1640(ra) # 80002c58 <ilock>
    if(ip->type != T_DIR){
    800032c8:	044a1783          	lh	a5,68(s4)
    800032cc:	f98790e3          	bne	a5,s8,8000324c <namex+0x60>
    if(nameiparent && *path == '\0'){
    800032d0:	000b0563          	beqz	s6,800032da <namex+0xee>
    800032d4:	0004c783          	lbu	a5,0(s1)
    800032d8:	dfd9                	beqz	a5,80003276 <namex+0x8a>
    if((next = dirlookup(ip, name, 0)) == 0){
    800032da:	865e                	mv	a2,s7
    800032dc:	85d6                	mv	a1,s5
    800032de:	8552                	mv	a0,s4
    800032e0:	00000097          	auipc	ra,0x0
    800032e4:	e5c080e7          	jalr	-420(ra) # 8000313c <dirlookup>
    800032e8:	89aa                	mv	s3,a0
    800032ea:	dd41                	beqz	a0,80003282 <namex+0x96>
    iunlockput(ip);
    800032ec:	8552                	mv	a0,s4
    800032ee:	00000097          	auipc	ra,0x0
    800032f2:	bcc080e7          	jalr	-1076(ra) # 80002eba <iunlockput>
    ip = next;
    800032f6:	8a4e                	mv	s4,s3
  while(*path == '/')
    800032f8:	0004c783          	lbu	a5,0(s1)
    800032fc:	01279763          	bne	a5,s2,8000330a <namex+0x11e>
    path++;
    80003300:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003302:	0004c783          	lbu	a5,0(s1)
    80003306:	ff278de3          	beq	a5,s2,80003300 <namex+0x114>
  if(*path == 0)
    8000330a:	cb9d                	beqz	a5,80003340 <namex+0x154>
  while(*path != '/' && *path != 0)
    8000330c:	0004c783          	lbu	a5,0(s1)
    80003310:	89a6                	mv	s3,s1
  len = path - s;
    80003312:	8d5e                	mv	s10,s7
    80003314:	865e                	mv	a2,s7
  while(*path != '/' && *path != 0)
    80003316:	01278963          	beq	a5,s2,80003328 <namex+0x13c>
    8000331a:	dbbd                	beqz	a5,80003290 <namex+0xa4>
    path++;
    8000331c:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    8000331e:	0009c783          	lbu	a5,0(s3)
    80003322:	ff279ce3          	bne	a5,s2,8000331a <namex+0x12e>
    80003326:	b7ad                	j	80003290 <namex+0xa4>
    memmove(name, s, len);
    80003328:	2601                	sext.w	a2,a2
    8000332a:	85a6                	mv	a1,s1
    8000332c:	8556                	mv	a0,s5
    8000332e:	ffffd097          	auipc	ra,0xffffd
    80003332:	028080e7          	jalr	40(ra) # 80000356 <memmove>
    name[len] = 0;
    80003336:	9d56                	add	s10,s10,s5
    80003338:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7fdb8dc0>
    8000333c:	84ce                	mv	s1,s3
    8000333e:	b7bd                	j	800032ac <namex+0xc0>
  if(nameiparent){
    80003340:	f00b0ce3          	beqz	s6,80003258 <namex+0x6c>
    iput(ip);
    80003344:	8552                	mv	a0,s4
    80003346:	00000097          	auipc	ra,0x0
    8000334a:	acc080e7          	jalr	-1332(ra) # 80002e12 <iput>
    return 0;
    8000334e:	4a01                	li	s4,0
    80003350:	b721                	j	80003258 <namex+0x6c>

0000000080003352 <dirlink>:
{
    80003352:	7139                	addi	sp,sp,-64
    80003354:	fc06                	sd	ra,56(sp)
    80003356:	f822                	sd	s0,48(sp)
    80003358:	f426                	sd	s1,40(sp)
    8000335a:	f04a                	sd	s2,32(sp)
    8000335c:	ec4e                	sd	s3,24(sp)
    8000335e:	e852                	sd	s4,16(sp)
    80003360:	0080                	addi	s0,sp,64
    80003362:	892a                	mv	s2,a0
    80003364:	8a2e                	mv	s4,a1
    80003366:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003368:	4601                	li	a2,0
    8000336a:	00000097          	auipc	ra,0x0
    8000336e:	dd2080e7          	jalr	-558(ra) # 8000313c <dirlookup>
    80003372:	e93d                	bnez	a0,800033e8 <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003374:	04c92483          	lw	s1,76(s2)
    80003378:	c49d                	beqz	s1,800033a6 <dirlink+0x54>
    8000337a:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000337c:	4741                	li	a4,16
    8000337e:	86a6                	mv	a3,s1
    80003380:	fc040613          	addi	a2,s0,-64
    80003384:	4581                	li	a1,0
    80003386:	854a                	mv	a0,s2
    80003388:	00000097          	auipc	ra,0x0
    8000338c:	b84080e7          	jalr	-1148(ra) # 80002f0c <readi>
    80003390:	47c1                	li	a5,16
    80003392:	06f51163          	bne	a0,a5,800033f4 <dirlink+0xa2>
    if(de.inum == 0)
    80003396:	fc045783          	lhu	a5,-64(s0)
    8000339a:	c791                	beqz	a5,800033a6 <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000339c:	24c1                	addiw	s1,s1,16
    8000339e:	04c92783          	lw	a5,76(s2)
    800033a2:	fcf4ede3          	bltu	s1,a5,8000337c <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    800033a6:	4639                	li	a2,14
    800033a8:	85d2                	mv	a1,s4
    800033aa:	fc240513          	addi	a0,s0,-62
    800033ae:	ffffd097          	auipc	ra,0xffffd
    800033b2:	058080e7          	jalr	88(ra) # 80000406 <strncpy>
  de.inum = inum;
    800033b6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800033ba:	4741                	li	a4,16
    800033bc:	86a6                	mv	a3,s1
    800033be:	fc040613          	addi	a2,s0,-64
    800033c2:	4581                	li	a1,0
    800033c4:	854a                	mv	a0,s2
    800033c6:	00000097          	auipc	ra,0x0
    800033ca:	c3e080e7          	jalr	-962(ra) # 80003004 <writei>
    800033ce:	872a                	mv	a4,a0
    800033d0:	47c1                	li	a5,16
  return 0;
    800033d2:	4501                	li	a0,0
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800033d4:	02f71863          	bne	a4,a5,80003404 <dirlink+0xb2>
}
    800033d8:	70e2                	ld	ra,56(sp)
    800033da:	7442                	ld	s0,48(sp)
    800033dc:	74a2                	ld	s1,40(sp)
    800033de:	7902                	ld	s2,32(sp)
    800033e0:	69e2                	ld	s3,24(sp)
    800033e2:	6a42                	ld	s4,16(sp)
    800033e4:	6121                	addi	sp,sp,64
    800033e6:	8082                	ret
    iput(ip);
    800033e8:	00000097          	auipc	ra,0x0
    800033ec:	a2a080e7          	jalr	-1494(ra) # 80002e12 <iput>
    return -1;
    800033f0:	557d                	li	a0,-1
    800033f2:	b7dd                	j	800033d8 <dirlink+0x86>
      panic("dirlink read");
    800033f4:	00005517          	auipc	a0,0x5
    800033f8:	19c50513          	addi	a0,a0,412 # 80008590 <syscalls+0x1c8>
    800033fc:	00003097          	auipc	ra,0x3
    80003400:	8d4080e7          	jalr	-1836(ra) # 80005cd0 <panic>
    panic("dirlink");
    80003404:	00005517          	auipc	a0,0x5
    80003408:	29c50513          	addi	a0,a0,668 # 800086a0 <syscalls+0x2d8>
    8000340c:	00003097          	auipc	ra,0x3
    80003410:	8c4080e7          	jalr	-1852(ra) # 80005cd0 <panic>

0000000080003414 <namei>:

struct inode*
namei(char *path)
{
    80003414:	1101                	addi	sp,sp,-32
    80003416:	ec06                	sd	ra,24(sp)
    80003418:	e822                	sd	s0,16(sp)
    8000341a:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    8000341c:	fe040613          	addi	a2,s0,-32
    80003420:	4581                	li	a1,0
    80003422:	00000097          	auipc	ra,0x0
    80003426:	dca080e7          	jalr	-566(ra) # 800031ec <namex>
}
    8000342a:	60e2                	ld	ra,24(sp)
    8000342c:	6442                	ld	s0,16(sp)
    8000342e:	6105                	addi	sp,sp,32
    80003430:	8082                	ret

0000000080003432 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003432:	1141                	addi	sp,sp,-16
    80003434:	e406                	sd	ra,8(sp)
    80003436:	e022                	sd	s0,0(sp)
    80003438:	0800                	addi	s0,sp,16
    8000343a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    8000343c:	4585                	li	a1,1
    8000343e:	00000097          	auipc	ra,0x0
    80003442:	dae080e7          	jalr	-594(ra) # 800031ec <namex>
}
    80003446:	60a2                	ld	ra,8(sp)
    80003448:	6402                	ld	s0,0(sp)
    8000344a:	0141                	addi	sp,sp,16
    8000344c:	8082                	ret

000000008000344e <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    8000344e:	1101                	addi	sp,sp,-32
    80003450:	ec06                	sd	ra,24(sp)
    80003452:	e822                	sd	s0,16(sp)
    80003454:	e426                	sd	s1,8(sp)
    80003456:	e04a                	sd	s2,0(sp)
    80003458:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    8000345a:	00236917          	auipc	s2,0x236
    8000345e:	bc690913          	addi	s2,s2,-1082 # 80239020 <log>
    80003462:	01892583          	lw	a1,24(s2)
    80003466:	02892503          	lw	a0,40(s2)
    8000346a:	fffff097          	auipc	ra,0xfffff
    8000346e:	fec080e7          	jalr	-20(ra) # 80002456 <bread>
    80003472:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003474:	02c92683          	lw	a3,44(s2)
    80003478:	cd34                	sw	a3,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    8000347a:	02d05863          	blez	a3,800034aa <write_head+0x5c>
    8000347e:	00236797          	auipc	a5,0x236
    80003482:	bd278793          	addi	a5,a5,-1070 # 80239050 <log+0x30>
    80003486:	05c50713          	addi	a4,a0,92
    8000348a:	36fd                	addiw	a3,a3,-1
    8000348c:	02069613          	slli	a2,a3,0x20
    80003490:	01e65693          	srli	a3,a2,0x1e
    80003494:	00236617          	auipc	a2,0x236
    80003498:	bc060613          	addi	a2,a2,-1088 # 80239054 <log+0x34>
    8000349c:	96b2                	add	a3,a3,a2
    hb->block[i] = log.lh.block[i];
    8000349e:	4390                	lw	a2,0(a5)
    800034a0:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800034a2:	0791                	addi	a5,a5,4
    800034a4:	0711                	addi	a4,a4,4 # 43004 <_entry-0x7ffbcffc>
    800034a6:	fed79ce3          	bne	a5,a3,8000349e <write_head+0x50>
  }
  bwrite(buf);
    800034aa:	8526                	mv	a0,s1
    800034ac:	fffff097          	auipc	ra,0xfffff
    800034b0:	09c080e7          	jalr	156(ra) # 80002548 <bwrite>
  brelse(buf);
    800034b4:	8526                	mv	a0,s1
    800034b6:	fffff097          	auipc	ra,0xfffff
    800034ba:	0d0080e7          	jalr	208(ra) # 80002586 <brelse>
}
    800034be:	60e2                	ld	ra,24(sp)
    800034c0:	6442                	ld	s0,16(sp)
    800034c2:	64a2                	ld	s1,8(sp)
    800034c4:	6902                	ld	s2,0(sp)
    800034c6:	6105                	addi	sp,sp,32
    800034c8:	8082                	ret

00000000800034ca <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800034ca:	00236797          	auipc	a5,0x236
    800034ce:	b827a783          	lw	a5,-1150(a5) # 8023904c <log+0x2c>
    800034d2:	0af05d63          	blez	a5,8000358c <install_trans+0xc2>
{
    800034d6:	7139                	addi	sp,sp,-64
    800034d8:	fc06                	sd	ra,56(sp)
    800034da:	f822                	sd	s0,48(sp)
    800034dc:	f426                	sd	s1,40(sp)
    800034de:	f04a                	sd	s2,32(sp)
    800034e0:	ec4e                	sd	s3,24(sp)
    800034e2:	e852                	sd	s4,16(sp)
    800034e4:	e456                	sd	s5,8(sp)
    800034e6:	e05a                	sd	s6,0(sp)
    800034e8:	0080                	addi	s0,sp,64
    800034ea:	8b2a                	mv	s6,a0
    800034ec:	00236a97          	auipc	s5,0x236
    800034f0:	b64a8a93          	addi	s5,s5,-1180 # 80239050 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800034f4:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800034f6:	00236997          	auipc	s3,0x236
    800034fa:	b2a98993          	addi	s3,s3,-1238 # 80239020 <log>
    800034fe:	a00d                	j	80003520 <install_trans+0x56>
    brelse(lbuf);
    80003500:	854a                	mv	a0,s2
    80003502:	fffff097          	auipc	ra,0xfffff
    80003506:	084080e7          	jalr	132(ra) # 80002586 <brelse>
    brelse(dbuf);
    8000350a:	8526                	mv	a0,s1
    8000350c:	fffff097          	auipc	ra,0xfffff
    80003510:	07a080e7          	jalr	122(ra) # 80002586 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003514:	2a05                	addiw	s4,s4,1
    80003516:	0a91                	addi	s5,s5,4
    80003518:	02c9a783          	lw	a5,44(s3)
    8000351c:	04fa5e63          	bge	s4,a5,80003578 <install_trans+0xae>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003520:	0189a583          	lw	a1,24(s3)
    80003524:	014585bb          	addw	a1,a1,s4
    80003528:	2585                	addiw	a1,a1,1
    8000352a:	0289a503          	lw	a0,40(s3)
    8000352e:	fffff097          	auipc	ra,0xfffff
    80003532:	f28080e7          	jalr	-216(ra) # 80002456 <bread>
    80003536:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003538:	000aa583          	lw	a1,0(s5)
    8000353c:	0289a503          	lw	a0,40(s3)
    80003540:	fffff097          	auipc	ra,0xfffff
    80003544:	f16080e7          	jalr	-234(ra) # 80002456 <bread>
    80003548:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    8000354a:	40000613          	li	a2,1024
    8000354e:	05890593          	addi	a1,s2,88
    80003552:	05850513          	addi	a0,a0,88
    80003556:	ffffd097          	auipc	ra,0xffffd
    8000355a:	e00080e7          	jalr	-512(ra) # 80000356 <memmove>
    bwrite(dbuf);  // write dst to disk
    8000355e:	8526                	mv	a0,s1
    80003560:	fffff097          	auipc	ra,0xfffff
    80003564:	fe8080e7          	jalr	-24(ra) # 80002548 <bwrite>
    if(recovering == 0)
    80003568:	f80b1ce3          	bnez	s6,80003500 <install_trans+0x36>
      bunpin(dbuf);
    8000356c:	8526                	mv	a0,s1
    8000356e:	fffff097          	auipc	ra,0xfffff
    80003572:	0f2080e7          	jalr	242(ra) # 80002660 <bunpin>
    80003576:	b769                	j	80003500 <install_trans+0x36>
}
    80003578:	70e2                	ld	ra,56(sp)
    8000357a:	7442                	ld	s0,48(sp)
    8000357c:	74a2                	ld	s1,40(sp)
    8000357e:	7902                	ld	s2,32(sp)
    80003580:	69e2                	ld	s3,24(sp)
    80003582:	6a42                	ld	s4,16(sp)
    80003584:	6aa2                	ld	s5,8(sp)
    80003586:	6b02                	ld	s6,0(sp)
    80003588:	6121                	addi	sp,sp,64
    8000358a:	8082                	ret
    8000358c:	8082                	ret

000000008000358e <initlog>:
{
    8000358e:	7179                	addi	sp,sp,-48
    80003590:	f406                	sd	ra,40(sp)
    80003592:	f022                	sd	s0,32(sp)
    80003594:	ec26                	sd	s1,24(sp)
    80003596:	e84a                	sd	s2,16(sp)
    80003598:	e44e                	sd	s3,8(sp)
    8000359a:	1800                	addi	s0,sp,48
    8000359c:	892a                	mv	s2,a0
    8000359e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800035a0:	00236497          	auipc	s1,0x236
    800035a4:	a8048493          	addi	s1,s1,-1408 # 80239020 <log>
    800035a8:	00005597          	auipc	a1,0x5
    800035ac:	ff858593          	addi	a1,a1,-8 # 800085a0 <syscalls+0x1d8>
    800035b0:	8526                	mv	a0,s1
    800035b2:	00003097          	auipc	ra,0x3
    800035b6:	bc6080e7          	jalr	-1082(ra) # 80006178 <initlock>
  log.start = sb->logstart;
    800035ba:	0149a583          	lw	a1,20(s3)
    800035be:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    800035c0:	0109a783          	lw	a5,16(s3)
    800035c4:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    800035c6:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    800035ca:	854a                	mv	a0,s2
    800035cc:	fffff097          	auipc	ra,0xfffff
    800035d0:	e8a080e7          	jalr	-374(ra) # 80002456 <bread>
  log.lh.n = lh->n;
    800035d4:	4d34                	lw	a3,88(a0)
    800035d6:	d4d4                	sw	a3,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    800035d8:	02d05663          	blez	a3,80003604 <initlog+0x76>
    800035dc:	05c50793          	addi	a5,a0,92
    800035e0:	00236717          	auipc	a4,0x236
    800035e4:	a7070713          	addi	a4,a4,-1424 # 80239050 <log+0x30>
    800035e8:	36fd                	addiw	a3,a3,-1
    800035ea:	02069613          	slli	a2,a3,0x20
    800035ee:	01e65693          	srli	a3,a2,0x1e
    800035f2:	06050613          	addi	a2,a0,96
    800035f6:	96b2                	add	a3,a3,a2
    log.lh.block[i] = lh->block[i];
    800035f8:	4390                	lw	a2,0(a5)
    800035fa:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800035fc:	0791                	addi	a5,a5,4
    800035fe:	0711                	addi	a4,a4,4
    80003600:	fed79ce3          	bne	a5,a3,800035f8 <initlog+0x6a>
  brelse(buf);
    80003604:	fffff097          	auipc	ra,0xfffff
    80003608:	f82080e7          	jalr	-126(ra) # 80002586 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    8000360c:	4505                	li	a0,1
    8000360e:	00000097          	auipc	ra,0x0
    80003612:	ebc080e7          	jalr	-324(ra) # 800034ca <install_trans>
  log.lh.n = 0;
    80003616:	00236797          	auipc	a5,0x236
    8000361a:	a207ab23          	sw	zero,-1482(a5) # 8023904c <log+0x2c>
  write_head(); // clear the log
    8000361e:	00000097          	auipc	ra,0x0
    80003622:	e30080e7          	jalr	-464(ra) # 8000344e <write_head>
}
    80003626:	70a2                	ld	ra,40(sp)
    80003628:	7402                	ld	s0,32(sp)
    8000362a:	64e2                	ld	s1,24(sp)
    8000362c:	6942                	ld	s2,16(sp)
    8000362e:	69a2                	ld	s3,8(sp)
    80003630:	6145                	addi	sp,sp,48
    80003632:	8082                	ret

0000000080003634 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003634:	1101                	addi	sp,sp,-32
    80003636:	ec06                	sd	ra,24(sp)
    80003638:	e822                	sd	s0,16(sp)
    8000363a:	e426                	sd	s1,8(sp)
    8000363c:	e04a                	sd	s2,0(sp)
    8000363e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003640:	00236517          	auipc	a0,0x236
    80003644:	9e050513          	addi	a0,a0,-1568 # 80239020 <log>
    80003648:	00003097          	auipc	ra,0x3
    8000364c:	bc0080e7          	jalr	-1088(ra) # 80006208 <acquire>
  while(1){
    if(log.committing){
    80003650:	00236497          	auipc	s1,0x236
    80003654:	9d048493          	addi	s1,s1,-1584 # 80239020 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003658:	4979                	li	s2,30
    8000365a:	a039                	j	80003668 <begin_op+0x34>
      sleep(&log, &log.lock);
    8000365c:	85a6                	mv	a1,s1
    8000365e:	8526                	mv	a0,s1
    80003660:	ffffe097          	auipc	ra,0xffffe
    80003664:	04c080e7          	jalr	76(ra) # 800016ac <sleep>
    if(log.committing){
    80003668:	50dc                	lw	a5,36(s1)
    8000366a:	fbed                	bnez	a5,8000365c <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    8000366c:	5098                	lw	a4,32(s1)
    8000366e:	2705                	addiw	a4,a4,1
    80003670:	0007069b          	sext.w	a3,a4
    80003674:	0027179b          	slliw	a5,a4,0x2
    80003678:	9fb9                	addw	a5,a5,a4
    8000367a:	0017979b          	slliw	a5,a5,0x1
    8000367e:	54d8                	lw	a4,44(s1)
    80003680:	9fb9                	addw	a5,a5,a4
    80003682:	00f95963          	bge	s2,a5,80003694 <begin_op+0x60>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003686:	85a6                	mv	a1,s1
    80003688:	8526                	mv	a0,s1
    8000368a:	ffffe097          	auipc	ra,0xffffe
    8000368e:	022080e7          	jalr	34(ra) # 800016ac <sleep>
    80003692:	bfd9                	j	80003668 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    80003694:	00236517          	auipc	a0,0x236
    80003698:	98c50513          	addi	a0,a0,-1652 # 80239020 <log>
    8000369c:	d114                	sw	a3,32(a0)
      release(&log.lock);
    8000369e:	00003097          	auipc	ra,0x3
    800036a2:	c1e080e7          	jalr	-994(ra) # 800062bc <release>
      break;
    }
  }
}
    800036a6:	60e2                	ld	ra,24(sp)
    800036a8:	6442                	ld	s0,16(sp)
    800036aa:	64a2                	ld	s1,8(sp)
    800036ac:	6902                	ld	s2,0(sp)
    800036ae:	6105                	addi	sp,sp,32
    800036b0:	8082                	ret

00000000800036b2 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800036b2:	7139                	addi	sp,sp,-64
    800036b4:	fc06                	sd	ra,56(sp)
    800036b6:	f822                	sd	s0,48(sp)
    800036b8:	f426                	sd	s1,40(sp)
    800036ba:	f04a                	sd	s2,32(sp)
    800036bc:	ec4e                	sd	s3,24(sp)
    800036be:	e852                	sd	s4,16(sp)
    800036c0:	e456                	sd	s5,8(sp)
    800036c2:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800036c4:	00236497          	auipc	s1,0x236
    800036c8:	95c48493          	addi	s1,s1,-1700 # 80239020 <log>
    800036cc:	8526                	mv	a0,s1
    800036ce:	00003097          	auipc	ra,0x3
    800036d2:	b3a080e7          	jalr	-1222(ra) # 80006208 <acquire>
  log.outstanding -= 1;
    800036d6:	509c                	lw	a5,32(s1)
    800036d8:	37fd                	addiw	a5,a5,-1
    800036da:	0007891b          	sext.w	s2,a5
    800036de:	d09c                	sw	a5,32(s1)
  if(log.committing)
    800036e0:	50dc                	lw	a5,36(s1)
    800036e2:	e7b9                	bnez	a5,80003730 <end_op+0x7e>
    panic("log.committing");
  if(log.outstanding == 0){
    800036e4:	04091e63          	bnez	s2,80003740 <end_op+0x8e>
    do_commit = 1;
    log.committing = 1;
    800036e8:	00236497          	auipc	s1,0x236
    800036ec:	93848493          	addi	s1,s1,-1736 # 80239020 <log>
    800036f0:	4785                	li	a5,1
    800036f2:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800036f4:	8526                	mv	a0,s1
    800036f6:	00003097          	auipc	ra,0x3
    800036fa:	bc6080e7          	jalr	-1082(ra) # 800062bc <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800036fe:	54dc                	lw	a5,44(s1)
    80003700:	06f04763          	bgtz	a5,8000376e <end_op+0xbc>
    acquire(&log.lock);
    80003704:	00236497          	auipc	s1,0x236
    80003708:	91c48493          	addi	s1,s1,-1764 # 80239020 <log>
    8000370c:	8526                	mv	a0,s1
    8000370e:	00003097          	auipc	ra,0x3
    80003712:	afa080e7          	jalr	-1286(ra) # 80006208 <acquire>
    log.committing = 0;
    80003716:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    8000371a:	8526                	mv	a0,s1
    8000371c:	ffffe097          	auipc	ra,0xffffe
    80003720:	11c080e7          	jalr	284(ra) # 80001838 <wakeup>
    release(&log.lock);
    80003724:	8526                	mv	a0,s1
    80003726:	00003097          	auipc	ra,0x3
    8000372a:	b96080e7          	jalr	-1130(ra) # 800062bc <release>
}
    8000372e:	a03d                	j	8000375c <end_op+0xaa>
    panic("log.committing");
    80003730:	00005517          	auipc	a0,0x5
    80003734:	e7850513          	addi	a0,a0,-392 # 800085a8 <syscalls+0x1e0>
    80003738:	00002097          	auipc	ra,0x2
    8000373c:	598080e7          	jalr	1432(ra) # 80005cd0 <panic>
    wakeup(&log);
    80003740:	00236497          	auipc	s1,0x236
    80003744:	8e048493          	addi	s1,s1,-1824 # 80239020 <log>
    80003748:	8526                	mv	a0,s1
    8000374a:	ffffe097          	auipc	ra,0xffffe
    8000374e:	0ee080e7          	jalr	238(ra) # 80001838 <wakeup>
  release(&log.lock);
    80003752:	8526                	mv	a0,s1
    80003754:	00003097          	auipc	ra,0x3
    80003758:	b68080e7          	jalr	-1176(ra) # 800062bc <release>
}
    8000375c:	70e2                	ld	ra,56(sp)
    8000375e:	7442                	ld	s0,48(sp)
    80003760:	74a2                	ld	s1,40(sp)
    80003762:	7902                	ld	s2,32(sp)
    80003764:	69e2                	ld	s3,24(sp)
    80003766:	6a42                	ld	s4,16(sp)
    80003768:	6aa2                	ld	s5,8(sp)
    8000376a:	6121                	addi	sp,sp,64
    8000376c:	8082                	ret
  for (tail = 0; tail < log.lh.n; tail++) {
    8000376e:	00236a97          	auipc	s5,0x236
    80003772:	8e2a8a93          	addi	s5,s5,-1822 # 80239050 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003776:	00236a17          	auipc	s4,0x236
    8000377a:	8aaa0a13          	addi	s4,s4,-1878 # 80239020 <log>
    8000377e:	018a2583          	lw	a1,24(s4)
    80003782:	012585bb          	addw	a1,a1,s2
    80003786:	2585                	addiw	a1,a1,1
    80003788:	028a2503          	lw	a0,40(s4)
    8000378c:	fffff097          	auipc	ra,0xfffff
    80003790:	cca080e7          	jalr	-822(ra) # 80002456 <bread>
    80003794:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003796:	000aa583          	lw	a1,0(s5)
    8000379a:	028a2503          	lw	a0,40(s4)
    8000379e:	fffff097          	auipc	ra,0xfffff
    800037a2:	cb8080e7          	jalr	-840(ra) # 80002456 <bread>
    800037a6:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800037a8:	40000613          	li	a2,1024
    800037ac:	05850593          	addi	a1,a0,88
    800037b0:	05848513          	addi	a0,s1,88
    800037b4:	ffffd097          	auipc	ra,0xffffd
    800037b8:	ba2080e7          	jalr	-1118(ra) # 80000356 <memmove>
    bwrite(to);  // write the log
    800037bc:	8526                	mv	a0,s1
    800037be:	fffff097          	auipc	ra,0xfffff
    800037c2:	d8a080e7          	jalr	-630(ra) # 80002548 <bwrite>
    brelse(from);
    800037c6:	854e                	mv	a0,s3
    800037c8:	fffff097          	auipc	ra,0xfffff
    800037cc:	dbe080e7          	jalr	-578(ra) # 80002586 <brelse>
    brelse(to);
    800037d0:	8526                	mv	a0,s1
    800037d2:	fffff097          	auipc	ra,0xfffff
    800037d6:	db4080e7          	jalr	-588(ra) # 80002586 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800037da:	2905                	addiw	s2,s2,1
    800037dc:	0a91                	addi	s5,s5,4
    800037de:	02ca2783          	lw	a5,44(s4)
    800037e2:	f8f94ee3          	blt	s2,a5,8000377e <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800037e6:	00000097          	auipc	ra,0x0
    800037ea:	c68080e7          	jalr	-920(ra) # 8000344e <write_head>
    install_trans(0); // Now install writes to home locations
    800037ee:	4501                	li	a0,0
    800037f0:	00000097          	auipc	ra,0x0
    800037f4:	cda080e7          	jalr	-806(ra) # 800034ca <install_trans>
    log.lh.n = 0;
    800037f8:	00236797          	auipc	a5,0x236
    800037fc:	8407aa23          	sw	zero,-1964(a5) # 8023904c <log+0x2c>
    write_head();    // Erase the transaction from the log
    80003800:	00000097          	auipc	ra,0x0
    80003804:	c4e080e7          	jalr	-946(ra) # 8000344e <write_head>
    80003808:	bdf5                	j	80003704 <end_op+0x52>

000000008000380a <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    8000380a:	1101                	addi	sp,sp,-32
    8000380c:	ec06                	sd	ra,24(sp)
    8000380e:	e822                	sd	s0,16(sp)
    80003810:	e426                	sd	s1,8(sp)
    80003812:	e04a                	sd	s2,0(sp)
    80003814:	1000                	addi	s0,sp,32
    80003816:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003818:	00236917          	auipc	s2,0x236
    8000381c:	80890913          	addi	s2,s2,-2040 # 80239020 <log>
    80003820:	854a                	mv	a0,s2
    80003822:	00003097          	auipc	ra,0x3
    80003826:	9e6080e7          	jalr	-1562(ra) # 80006208 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    8000382a:	02c92603          	lw	a2,44(s2)
    8000382e:	47f5                	li	a5,29
    80003830:	06c7c563          	blt	a5,a2,8000389a <log_write+0x90>
    80003834:	00236797          	auipc	a5,0x236
    80003838:	8087a783          	lw	a5,-2040(a5) # 8023903c <log+0x1c>
    8000383c:	37fd                	addiw	a5,a5,-1
    8000383e:	04f65e63          	bge	a2,a5,8000389a <log_write+0x90>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003842:	00235797          	auipc	a5,0x235
    80003846:	7fe7a783          	lw	a5,2046(a5) # 80239040 <log+0x20>
    8000384a:	06f05063          	blez	a5,800038aa <log_write+0xa0>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    8000384e:	4781                	li	a5,0
    80003850:	06c05563          	blez	a2,800038ba <log_write+0xb0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003854:	44cc                	lw	a1,12(s1)
    80003856:	00235717          	auipc	a4,0x235
    8000385a:	7fa70713          	addi	a4,a4,2042 # 80239050 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    8000385e:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003860:	4314                	lw	a3,0(a4)
    80003862:	04b68c63          	beq	a3,a1,800038ba <log_write+0xb0>
  for (i = 0; i < log.lh.n; i++) {
    80003866:	2785                	addiw	a5,a5,1
    80003868:	0711                	addi	a4,a4,4
    8000386a:	fef61be3          	bne	a2,a5,80003860 <log_write+0x56>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000386e:	0621                	addi	a2,a2,8
    80003870:	060a                	slli	a2,a2,0x2
    80003872:	00235797          	auipc	a5,0x235
    80003876:	7ae78793          	addi	a5,a5,1966 # 80239020 <log>
    8000387a:	97b2                	add	a5,a5,a2
    8000387c:	44d8                	lw	a4,12(s1)
    8000387e:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003880:	8526                	mv	a0,s1
    80003882:	fffff097          	auipc	ra,0xfffff
    80003886:	da2080e7          	jalr	-606(ra) # 80002624 <bpin>
    log.lh.n++;
    8000388a:	00235717          	auipc	a4,0x235
    8000388e:	79670713          	addi	a4,a4,1942 # 80239020 <log>
    80003892:	575c                	lw	a5,44(a4)
    80003894:	2785                	addiw	a5,a5,1
    80003896:	d75c                	sw	a5,44(a4)
    80003898:	a82d                	j	800038d2 <log_write+0xc8>
    panic("too big a transaction");
    8000389a:	00005517          	auipc	a0,0x5
    8000389e:	d1e50513          	addi	a0,a0,-738 # 800085b8 <syscalls+0x1f0>
    800038a2:	00002097          	auipc	ra,0x2
    800038a6:	42e080e7          	jalr	1070(ra) # 80005cd0 <panic>
    panic("log_write outside of trans");
    800038aa:	00005517          	auipc	a0,0x5
    800038ae:	d2650513          	addi	a0,a0,-730 # 800085d0 <syscalls+0x208>
    800038b2:	00002097          	auipc	ra,0x2
    800038b6:	41e080e7          	jalr	1054(ra) # 80005cd0 <panic>
  log.lh.block[i] = b->blockno;
    800038ba:	00878693          	addi	a3,a5,8
    800038be:	068a                	slli	a3,a3,0x2
    800038c0:	00235717          	auipc	a4,0x235
    800038c4:	76070713          	addi	a4,a4,1888 # 80239020 <log>
    800038c8:	9736                	add	a4,a4,a3
    800038ca:	44d4                	lw	a3,12(s1)
    800038cc:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800038ce:	faf609e3          	beq	a2,a5,80003880 <log_write+0x76>
  }
  release(&log.lock);
    800038d2:	00235517          	auipc	a0,0x235
    800038d6:	74e50513          	addi	a0,a0,1870 # 80239020 <log>
    800038da:	00003097          	auipc	ra,0x3
    800038de:	9e2080e7          	jalr	-1566(ra) # 800062bc <release>
}
    800038e2:	60e2                	ld	ra,24(sp)
    800038e4:	6442                	ld	s0,16(sp)
    800038e6:	64a2                	ld	s1,8(sp)
    800038e8:	6902                	ld	s2,0(sp)
    800038ea:	6105                	addi	sp,sp,32
    800038ec:	8082                	ret

00000000800038ee <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800038ee:	1101                	addi	sp,sp,-32
    800038f0:	ec06                	sd	ra,24(sp)
    800038f2:	e822                	sd	s0,16(sp)
    800038f4:	e426                	sd	s1,8(sp)
    800038f6:	e04a                	sd	s2,0(sp)
    800038f8:	1000                	addi	s0,sp,32
    800038fa:	84aa                	mv	s1,a0
    800038fc:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800038fe:	00005597          	auipc	a1,0x5
    80003902:	cf258593          	addi	a1,a1,-782 # 800085f0 <syscalls+0x228>
    80003906:	0521                	addi	a0,a0,8
    80003908:	00003097          	auipc	ra,0x3
    8000390c:	870080e7          	jalr	-1936(ra) # 80006178 <initlock>
  lk->name = name;
    80003910:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003914:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003918:	0204a423          	sw	zero,40(s1)
}
    8000391c:	60e2                	ld	ra,24(sp)
    8000391e:	6442                	ld	s0,16(sp)
    80003920:	64a2                	ld	s1,8(sp)
    80003922:	6902                	ld	s2,0(sp)
    80003924:	6105                	addi	sp,sp,32
    80003926:	8082                	ret

0000000080003928 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003928:	1101                	addi	sp,sp,-32
    8000392a:	ec06                	sd	ra,24(sp)
    8000392c:	e822                	sd	s0,16(sp)
    8000392e:	e426                	sd	s1,8(sp)
    80003930:	e04a                	sd	s2,0(sp)
    80003932:	1000                	addi	s0,sp,32
    80003934:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003936:	00850913          	addi	s2,a0,8
    8000393a:	854a                	mv	a0,s2
    8000393c:	00003097          	auipc	ra,0x3
    80003940:	8cc080e7          	jalr	-1844(ra) # 80006208 <acquire>
  while (lk->locked) {
    80003944:	409c                	lw	a5,0(s1)
    80003946:	cb89                	beqz	a5,80003958 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    80003948:	85ca                	mv	a1,s2
    8000394a:	8526                	mv	a0,s1
    8000394c:	ffffe097          	auipc	ra,0xffffe
    80003950:	d60080e7          	jalr	-672(ra) # 800016ac <sleep>
  while (lk->locked) {
    80003954:	409c                	lw	a5,0(s1)
    80003956:	fbed                	bnez	a5,80003948 <acquiresleep+0x20>
  }
  lk->locked = 1;
    80003958:	4785                	li	a5,1
    8000395a:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    8000395c:	ffffd097          	auipc	ra,0xffffd
    80003960:	68c080e7          	jalr	1676(ra) # 80000fe8 <myproc>
    80003964:	591c                	lw	a5,48(a0)
    80003966:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003968:	854a                	mv	a0,s2
    8000396a:	00003097          	auipc	ra,0x3
    8000396e:	952080e7          	jalr	-1710(ra) # 800062bc <release>
}
    80003972:	60e2                	ld	ra,24(sp)
    80003974:	6442                	ld	s0,16(sp)
    80003976:	64a2                	ld	s1,8(sp)
    80003978:	6902                	ld	s2,0(sp)
    8000397a:	6105                	addi	sp,sp,32
    8000397c:	8082                	ret

000000008000397e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000397e:	1101                	addi	sp,sp,-32
    80003980:	ec06                	sd	ra,24(sp)
    80003982:	e822                	sd	s0,16(sp)
    80003984:	e426                	sd	s1,8(sp)
    80003986:	e04a                	sd	s2,0(sp)
    80003988:	1000                	addi	s0,sp,32
    8000398a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000398c:	00850913          	addi	s2,a0,8
    80003990:	854a                	mv	a0,s2
    80003992:	00003097          	auipc	ra,0x3
    80003996:	876080e7          	jalr	-1930(ra) # 80006208 <acquire>
  lk->locked = 0;
    8000399a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000399e:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800039a2:	8526                	mv	a0,s1
    800039a4:	ffffe097          	auipc	ra,0xffffe
    800039a8:	e94080e7          	jalr	-364(ra) # 80001838 <wakeup>
  release(&lk->lk);
    800039ac:	854a                	mv	a0,s2
    800039ae:	00003097          	auipc	ra,0x3
    800039b2:	90e080e7          	jalr	-1778(ra) # 800062bc <release>
}
    800039b6:	60e2                	ld	ra,24(sp)
    800039b8:	6442                	ld	s0,16(sp)
    800039ba:	64a2                	ld	s1,8(sp)
    800039bc:	6902                	ld	s2,0(sp)
    800039be:	6105                	addi	sp,sp,32
    800039c0:	8082                	ret

00000000800039c2 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800039c2:	7179                	addi	sp,sp,-48
    800039c4:	f406                	sd	ra,40(sp)
    800039c6:	f022                	sd	s0,32(sp)
    800039c8:	ec26                	sd	s1,24(sp)
    800039ca:	e84a                	sd	s2,16(sp)
    800039cc:	e44e                	sd	s3,8(sp)
    800039ce:	1800                	addi	s0,sp,48
    800039d0:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800039d2:	00850913          	addi	s2,a0,8
    800039d6:	854a                	mv	a0,s2
    800039d8:	00003097          	auipc	ra,0x3
    800039dc:	830080e7          	jalr	-2000(ra) # 80006208 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800039e0:	409c                	lw	a5,0(s1)
    800039e2:	ef99                	bnez	a5,80003a00 <holdingsleep+0x3e>
    800039e4:	4481                	li	s1,0
  release(&lk->lk);
    800039e6:	854a                	mv	a0,s2
    800039e8:	00003097          	auipc	ra,0x3
    800039ec:	8d4080e7          	jalr	-1836(ra) # 800062bc <release>
  return r;
}
    800039f0:	8526                	mv	a0,s1
    800039f2:	70a2                	ld	ra,40(sp)
    800039f4:	7402                	ld	s0,32(sp)
    800039f6:	64e2                	ld	s1,24(sp)
    800039f8:	6942                	ld	s2,16(sp)
    800039fa:	69a2                	ld	s3,8(sp)
    800039fc:	6145                	addi	sp,sp,48
    800039fe:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    80003a00:	0284a983          	lw	s3,40(s1)
    80003a04:	ffffd097          	auipc	ra,0xffffd
    80003a08:	5e4080e7          	jalr	1508(ra) # 80000fe8 <myproc>
    80003a0c:	5904                	lw	s1,48(a0)
    80003a0e:	413484b3          	sub	s1,s1,s3
    80003a12:	0014b493          	seqz	s1,s1
    80003a16:	bfc1                	j	800039e6 <holdingsleep+0x24>

0000000080003a18 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80003a18:	1141                	addi	sp,sp,-16
    80003a1a:	e406                	sd	ra,8(sp)
    80003a1c:	e022                	sd	s0,0(sp)
    80003a1e:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80003a20:	00005597          	auipc	a1,0x5
    80003a24:	be058593          	addi	a1,a1,-1056 # 80008600 <syscalls+0x238>
    80003a28:	00235517          	auipc	a0,0x235
    80003a2c:	74050513          	addi	a0,a0,1856 # 80239168 <ftable>
    80003a30:	00002097          	auipc	ra,0x2
    80003a34:	748080e7          	jalr	1864(ra) # 80006178 <initlock>
}
    80003a38:	60a2                	ld	ra,8(sp)
    80003a3a:	6402                	ld	s0,0(sp)
    80003a3c:	0141                	addi	sp,sp,16
    80003a3e:	8082                	ret

0000000080003a40 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80003a40:	1101                	addi	sp,sp,-32
    80003a42:	ec06                	sd	ra,24(sp)
    80003a44:	e822                	sd	s0,16(sp)
    80003a46:	e426                	sd	s1,8(sp)
    80003a48:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003a4a:	00235517          	auipc	a0,0x235
    80003a4e:	71e50513          	addi	a0,a0,1822 # 80239168 <ftable>
    80003a52:	00002097          	auipc	ra,0x2
    80003a56:	7b6080e7          	jalr	1974(ra) # 80006208 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003a5a:	00235497          	auipc	s1,0x235
    80003a5e:	72648493          	addi	s1,s1,1830 # 80239180 <ftable+0x18>
    80003a62:	00236717          	auipc	a4,0x236
    80003a66:	6be70713          	addi	a4,a4,1726 # 8023a120 <ftable+0xfb8>
    if(f->ref == 0){
    80003a6a:	40dc                	lw	a5,4(s1)
    80003a6c:	cf99                	beqz	a5,80003a8a <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003a6e:	02848493          	addi	s1,s1,40
    80003a72:	fee49ce3          	bne	s1,a4,80003a6a <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003a76:	00235517          	auipc	a0,0x235
    80003a7a:	6f250513          	addi	a0,a0,1778 # 80239168 <ftable>
    80003a7e:	00003097          	auipc	ra,0x3
    80003a82:	83e080e7          	jalr	-1986(ra) # 800062bc <release>
  return 0;
    80003a86:	4481                	li	s1,0
    80003a88:	a819                	j	80003a9e <filealloc+0x5e>
      f->ref = 1;
    80003a8a:	4785                	li	a5,1
    80003a8c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80003a8e:	00235517          	auipc	a0,0x235
    80003a92:	6da50513          	addi	a0,a0,1754 # 80239168 <ftable>
    80003a96:	00003097          	auipc	ra,0x3
    80003a9a:	826080e7          	jalr	-2010(ra) # 800062bc <release>
}
    80003a9e:	8526                	mv	a0,s1
    80003aa0:	60e2                	ld	ra,24(sp)
    80003aa2:	6442                	ld	s0,16(sp)
    80003aa4:	64a2                	ld	s1,8(sp)
    80003aa6:	6105                	addi	sp,sp,32
    80003aa8:	8082                	ret

0000000080003aaa <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80003aaa:	1101                	addi	sp,sp,-32
    80003aac:	ec06                	sd	ra,24(sp)
    80003aae:	e822                	sd	s0,16(sp)
    80003ab0:	e426                	sd	s1,8(sp)
    80003ab2:	1000                	addi	s0,sp,32
    80003ab4:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80003ab6:	00235517          	auipc	a0,0x235
    80003aba:	6b250513          	addi	a0,a0,1714 # 80239168 <ftable>
    80003abe:	00002097          	auipc	ra,0x2
    80003ac2:	74a080e7          	jalr	1866(ra) # 80006208 <acquire>
  if(f->ref < 1)
    80003ac6:	40dc                	lw	a5,4(s1)
    80003ac8:	02f05263          	blez	a5,80003aec <filedup+0x42>
    panic("filedup");
  f->ref++;
    80003acc:	2785                	addiw	a5,a5,1
    80003ace:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80003ad0:	00235517          	auipc	a0,0x235
    80003ad4:	69850513          	addi	a0,a0,1688 # 80239168 <ftable>
    80003ad8:	00002097          	auipc	ra,0x2
    80003adc:	7e4080e7          	jalr	2020(ra) # 800062bc <release>
  return f;
}
    80003ae0:	8526                	mv	a0,s1
    80003ae2:	60e2                	ld	ra,24(sp)
    80003ae4:	6442                	ld	s0,16(sp)
    80003ae6:	64a2                	ld	s1,8(sp)
    80003ae8:	6105                	addi	sp,sp,32
    80003aea:	8082                	ret
    panic("filedup");
    80003aec:	00005517          	auipc	a0,0x5
    80003af0:	b1c50513          	addi	a0,a0,-1252 # 80008608 <syscalls+0x240>
    80003af4:	00002097          	auipc	ra,0x2
    80003af8:	1dc080e7          	jalr	476(ra) # 80005cd0 <panic>

0000000080003afc <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80003afc:	7139                	addi	sp,sp,-64
    80003afe:	fc06                	sd	ra,56(sp)
    80003b00:	f822                	sd	s0,48(sp)
    80003b02:	f426                	sd	s1,40(sp)
    80003b04:	f04a                	sd	s2,32(sp)
    80003b06:	ec4e                	sd	s3,24(sp)
    80003b08:	e852                	sd	s4,16(sp)
    80003b0a:	e456                	sd	s5,8(sp)
    80003b0c:	0080                	addi	s0,sp,64
    80003b0e:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80003b10:	00235517          	auipc	a0,0x235
    80003b14:	65850513          	addi	a0,a0,1624 # 80239168 <ftable>
    80003b18:	00002097          	auipc	ra,0x2
    80003b1c:	6f0080e7          	jalr	1776(ra) # 80006208 <acquire>
  if(f->ref < 1)
    80003b20:	40dc                	lw	a5,4(s1)
    80003b22:	06f05163          	blez	a5,80003b84 <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    80003b26:	37fd                	addiw	a5,a5,-1
    80003b28:	0007871b          	sext.w	a4,a5
    80003b2c:	c0dc                	sw	a5,4(s1)
    80003b2e:	06e04363          	bgtz	a4,80003b94 <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80003b32:	0004a903          	lw	s2,0(s1)
    80003b36:	0094ca83          	lbu	s5,9(s1)
    80003b3a:	0104ba03          	ld	s4,16(s1)
    80003b3e:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80003b42:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80003b46:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80003b4a:	00235517          	auipc	a0,0x235
    80003b4e:	61e50513          	addi	a0,a0,1566 # 80239168 <ftable>
    80003b52:	00002097          	auipc	ra,0x2
    80003b56:	76a080e7          	jalr	1898(ra) # 800062bc <release>

  if(ff.type == FD_PIPE){
    80003b5a:	4785                	li	a5,1
    80003b5c:	04f90d63          	beq	s2,a5,80003bb6 <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80003b60:	3979                	addiw	s2,s2,-2
    80003b62:	4785                	li	a5,1
    80003b64:	0527e063          	bltu	a5,s2,80003ba4 <fileclose+0xa8>
    begin_op();
    80003b68:	00000097          	auipc	ra,0x0
    80003b6c:	acc080e7          	jalr	-1332(ra) # 80003634 <begin_op>
    iput(ff.ip);
    80003b70:	854e                	mv	a0,s3
    80003b72:	fffff097          	auipc	ra,0xfffff
    80003b76:	2a0080e7          	jalr	672(ra) # 80002e12 <iput>
    end_op();
    80003b7a:	00000097          	auipc	ra,0x0
    80003b7e:	b38080e7          	jalr	-1224(ra) # 800036b2 <end_op>
    80003b82:	a00d                	j	80003ba4 <fileclose+0xa8>
    panic("fileclose");
    80003b84:	00005517          	auipc	a0,0x5
    80003b88:	a8c50513          	addi	a0,a0,-1396 # 80008610 <syscalls+0x248>
    80003b8c:	00002097          	auipc	ra,0x2
    80003b90:	144080e7          	jalr	324(ra) # 80005cd0 <panic>
    release(&ftable.lock);
    80003b94:	00235517          	auipc	a0,0x235
    80003b98:	5d450513          	addi	a0,a0,1492 # 80239168 <ftable>
    80003b9c:	00002097          	auipc	ra,0x2
    80003ba0:	720080e7          	jalr	1824(ra) # 800062bc <release>
  }
}
    80003ba4:	70e2                	ld	ra,56(sp)
    80003ba6:	7442                	ld	s0,48(sp)
    80003ba8:	74a2                	ld	s1,40(sp)
    80003baa:	7902                	ld	s2,32(sp)
    80003bac:	69e2                	ld	s3,24(sp)
    80003bae:	6a42                	ld	s4,16(sp)
    80003bb0:	6aa2                	ld	s5,8(sp)
    80003bb2:	6121                	addi	sp,sp,64
    80003bb4:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003bb6:	85d6                	mv	a1,s5
    80003bb8:	8552                	mv	a0,s4
    80003bba:	00000097          	auipc	ra,0x0
    80003bbe:	34c080e7          	jalr	844(ra) # 80003f06 <pipeclose>
    80003bc2:	b7cd                	j	80003ba4 <fileclose+0xa8>

0000000080003bc4 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80003bc4:	715d                	addi	sp,sp,-80
    80003bc6:	e486                	sd	ra,72(sp)
    80003bc8:	e0a2                	sd	s0,64(sp)
    80003bca:	fc26                	sd	s1,56(sp)
    80003bcc:	f84a                	sd	s2,48(sp)
    80003bce:	f44e                	sd	s3,40(sp)
    80003bd0:	0880                	addi	s0,sp,80
    80003bd2:	84aa                	mv	s1,a0
    80003bd4:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80003bd6:	ffffd097          	auipc	ra,0xffffd
    80003bda:	412080e7          	jalr	1042(ra) # 80000fe8 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80003bde:	409c                	lw	a5,0(s1)
    80003be0:	37f9                	addiw	a5,a5,-2
    80003be2:	4705                	li	a4,1
    80003be4:	04f76763          	bltu	a4,a5,80003c32 <filestat+0x6e>
    80003be8:	892a                	mv	s2,a0
    ilock(f->ip);
    80003bea:	6c88                	ld	a0,24(s1)
    80003bec:	fffff097          	auipc	ra,0xfffff
    80003bf0:	06c080e7          	jalr	108(ra) # 80002c58 <ilock>
    stati(f->ip, &st);
    80003bf4:	fb840593          	addi	a1,s0,-72
    80003bf8:	6c88                	ld	a0,24(s1)
    80003bfa:	fffff097          	auipc	ra,0xfffff
    80003bfe:	2e8080e7          	jalr	744(ra) # 80002ee2 <stati>
    iunlock(f->ip);
    80003c02:	6c88                	ld	a0,24(s1)
    80003c04:	fffff097          	auipc	ra,0xfffff
    80003c08:	116080e7          	jalr	278(ra) # 80002d1a <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80003c0c:	46e1                	li	a3,24
    80003c0e:	fb840613          	addi	a2,s0,-72
    80003c12:	85ce                	mv	a1,s3
    80003c14:	05093503          	ld	a0,80(s2)
    80003c18:	ffffd097          	auipc	ra,0xffffd
    80003c1c:	07e080e7          	jalr	126(ra) # 80000c96 <copyout>
    80003c20:	41f5551b          	sraiw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80003c24:	60a6                	ld	ra,72(sp)
    80003c26:	6406                	ld	s0,64(sp)
    80003c28:	74e2                	ld	s1,56(sp)
    80003c2a:	7942                	ld	s2,48(sp)
    80003c2c:	79a2                	ld	s3,40(sp)
    80003c2e:	6161                	addi	sp,sp,80
    80003c30:	8082                	ret
  return -1;
    80003c32:	557d                	li	a0,-1
    80003c34:	bfc5                	j	80003c24 <filestat+0x60>

0000000080003c36 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80003c36:	7179                	addi	sp,sp,-48
    80003c38:	f406                	sd	ra,40(sp)
    80003c3a:	f022                	sd	s0,32(sp)
    80003c3c:	ec26                	sd	s1,24(sp)
    80003c3e:	e84a                	sd	s2,16(sp)
    80003c40:	e44e                	sd	s3,8(sp)
    80003c42:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80003c44:	00854783          	lbu	a5,8(a0)
    80003c48:	c3d5                	beqz	a5,80003cec <fileread+0xb6>
    80003c4a:	84aa                	mv	s1,a0
    80003c4c:	89ae                	mv	s3,a1
    80003c4e:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80003c50:	411c                	lw	a5,0(a0)
    80003c52:	4705                	li	a4,1
    80003c54:	04e78963          	beq	a5,a4,80003ca6 <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003c58:	470d                	li	a4,3
    80003c5a:	04e78d63          	beq	a5,a4,80003cb4 <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80003c5e:	4709                	li	a4,2
    80003c60:	06e79e63          	bne	a5,a4,80003cdc <fileread+0xa6>
    ilock(f->ip);
    80003c64:	6d08                	ld	a0,24(a0)
    80003c66:	fffff097          	auipc	ra,0xfffff
    80003c6a:	ff2080e7          	jalr	-14(ra) # 80002c58 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003c6e:	874a                	mv	a4,s2
    80003c70:	5094                	lw	a3,32(s1)
    80003c72:	864e                	mv	a2,s3
    80003c74:	4585                	li	a1,1
    80003c76:	6c88                	ld	a0,24(s1)
    80003c78:	fffff097          	auipc	ra,0xfffff
    80003c7c:	294080e7          	jalr	660(ra) # 80002f0c <readi>
    80003c80:	892a                	mv	s2,a0
    80003c82:	00a05563          	blez	a0,80003c8c <fileread+0x56>
      f->off += r;
    80003c86:	509c                	lw	a5,32(s1)
    80003c88:	9fa9                	addw	a5,a5,a0
    80003c8a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80003c8c:	6c88                	ld	a0,24(s1)
    80003c8e:	fffff097          	auipc	ra,0xfffff
    80003c92:	08c080e7          	jalr	140(ra) # 80002d1a <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80003c96:	854a                	mv	a0,s2
    80003c98:	70a2                	ld	ra,40(sp)
    80003c9a:	7402                	ld	s0,32(sp)
    80003c9c:	64e2                	ld	s1,24(sp)
    80003c9e:	6942                	ld	s2,16(sp)
    80003ca0:	69a2                	ld	s3,8(sp)
    80003ca2:	6145                	addi	sp,sp,48
    80003ca4:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003ca6:	6908                	ld	a0,16(a0)
    80003ca8:	00000097          	auipc	ra,0x0
    80003cac:	3c0080e7          	jalr	960(ra) # 80004068 <piperead>
    80003cb0:	892a                	mv	s2,a0
    80003cb2:	b7d5                	j	80003c96 <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80003cb4:	02451783          	lh	a5,36(a0)
    80003cb8:	03079693          	slli	a3,a5,0x30
    80003cbc:	92c1                	srli	a3,a3,0x30
    80003cbe:	4725                	li	a4,9
    80003cc0:	02d76863          	bltu	a4,a3,80003cf0 <fileread+0xba>
    80003cc4:	0792                	slli	a5,a5,0x4
    80003cc6:	00235717          	auipc	a4,0x235
    80003cca:	40270713          	addi	a4,a4,1026 # 802390c8 <devsw>
    80003cce:	97ba                	add	a5,a5,a4
    80003cd0:	639c                	ld	a5,0(a5)
    80003cd2:	c38d                	beqz	a5,80003cf4 <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    80003cd4:	4505                	li	a0,1
    80003cd6:	9782                	jalr	a5
    80003cd8:	892a                	mv	s2,a0
    80003cda:	bf75                	j	80003c96 <fileread+0x60>
    panic("fileread");
    80003cdc:	00005517          	auipc	a0,0x5
    80003ce0:	94450513          	addi	a0,a0,-1724 # 80008620 <syscalls+0x258>
    80003ce4:	00002097          	auipc	ra,0x2
    80003ce8:	fec080e7          	jalr	-20(ra) # 80005cd0 <panic>
    return -1;
    80003cec:	597d                	li	s2,-1
    80003cee:	b765                	j	80003c96 <fileread+0x60>
      return -1;
    80003cf0:	597d                	li	s2,-1
    80003cf2:	b755                	j	80003c96 <fileread+0x60>
    80003cf4:	597d                	li	s2,-1
    80003cf6:	b745                	j	80003c96 <fileread+0x60>

0000000080003cf8 <filewrite>:

// Write to file f.
// addr is a user virtual address.
int
filewrite(struct file *f, uint64 addr, int n)
{
    80003cf8:	715d                	addi	sp,sp,-80
    80003cfa:	e486                	sd	ra,72(sp)
    80003cfc:	e0a2                	sd	s0,64(sp)
    80003cfe:	fc26                	sd	s1,56(sp)
    80003d00:	f84a                	sd	s2,48(sp)
    80003d02:	f44e                	sd	s3,40(sp)
    80003d04:	f052                	sd	s4,32(sp)
    80003d06:	ec56                	sd	s5,24(sp)
    80003d08:	e85a                	sd	s6,16(sp)
    80003d0a:	e45e                	sd	s7,8(sp)
    80003d0c:	e062                	sd	s8,0(sp)
    80003d0e:	0880                	addi	s0,sp,80
  int r, ret = 0;

  if(f->writable == 0)
    80003d10:	00954783          	lbu	a5,9(a0)
    80003d14:	10078663          	beqz	a5,80003e20 <filewrite+0x128>
    80003d18:	892a                	mv	s2,a0
    80003d1a:	8b2e                	mv	s6,a1
    80003d1c:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80003d1e:	411c                	lw	a5,0(a0)
    80003d20:	4705                	li	a4,1
    80003d22:	02e78263          	beq	a5,a4,80003d46 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003d26:	470d                	li	a4,3
    80003d28:	02e78663          	beq	a5,a4,80003d54 <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80003d2c:	4709                	li	a4,2
    80003d2e:	0ee79163          	bne	a5,a4,80003e10 <filewrite+0x118>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80003d32:	0ac05d63          	blez	a2,80003dec <filewrite+0xf4>
    int i = 0;
    80003d36:	4981                	li	s3,0
    80003d38:	6b85                	lui	s7,0x1
    80003d3a:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80003d3e:	6c05                	lui	s8,0x1
    80003d40:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80003d44:	a861                	j	80003ddc <filewrite+0xe4>
    ret = pipewrite(f->pipe, addr, n);
    80003d46:	6908                	ld	a0,16(a0)
    80003d48:	00000097          	auipc	ra,0x0
    80003d4c:	22e080e7          	jalr	558(ra) # 80003f76 <pipewrite>
    80003d50:	8a2a                	mv	s4,a0
    80003d52:	a045                	j	80003df2 <filewrite+0xfa>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80003d54:	02451783          	lh	a5,36(a0)
    80003d58:	03079693          	slli	a3,a5,0x30
    80003d5c:	92c1                	srli	a3,a3,0x30
    80003d5e:	4725                	li	a4,9
    80003d60:	0cd76263          	bltu	a4,a3,80003e24 <filewrite+0x12c>
    80003d64:	0792                	slli	a5,a5,0x4
    80003d66:	00235717          	auipc	a4,0x235
    80003d6a:	36270713          	addi	a4,a4,866 # 802390c8 <devsw>
    80003d6e:	97ba                	add	a5,a5,a4
    80003d70:	679c                	ld	a5,8(a5)
    80003d72:	cbdd                	beqz	a5,80003e28 <filewrite+0x130>
    ret = devsw[f->major].write(1, addr, n);
    80003d74:	4505                	li	a0,1
    80003d76:	9782                	jalr	a5
    80003d78:	8a2a                	mv	s4,a0
    80003d7a:	a8a5                	j	80003df2 <filewrite+0xfa>
    80003d7c:	00048a9b          	sext.w	s5,s1
      int n1 = n - i;
      if(n1 > max)
        n1 = max;

      begin_op();
    80003d80:	00000097          	auipc	ra,0x0
    80003d84:	8b4080e7          	jalr	-1868(ra) # 80003634 <begin_op>
      ilock(f->ip);
    80003d88:	01893503          	ld	a0,24(s2)
    80003d8c:	fffff097          	auipc	ra,0xfffff
    80003d90:	ecc080e7          	jalr	-308(ra) # 80002c58 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80003d94:	8756                	mv	a4,s5
    80003d96:	02092683          	lw	a3,32(s2)
    80003d9a:	01698633          	add	a2,s3,s6
    80003d9e:	4585                	li	a1,1
    80003da0:	01893503          	ld	a0,24(s2)
    80003da4:	fffff097          	auipc	ra,0xfffff
    80003da8:	260080e7          	jalr	608(ra) # 80003004 <writei>
    80003dac:	84aa                	mv	s1,a0
    80003dae:	00a05763          	blez	a0,80003dbc <filewrite+0xc4>
        f->off += r;
    80003db2:	02092783          	lw	a5,32(s2)
    80003db6:	9fa9                	addw	a5,a5,a0
    80003db8:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80003dbc:	01893503          	ld	a0,24(s2)
    80003dc0:	fffff097          	auipc	ra,0xfffff
    80003dc4:	f5a080e7          	jalr	-166(ra) # 80002d1a <iunlock>
      end_op();
    80003dc8:	00000097          	auipc	ra,0x0
    80003dcc:	8ea080e7          	jalr	-1814(ra) # 800036b2 <end_op>

      if(r != n1){
    80003dd0:	009a9f63          	bne	s5,s1,80003dee <filewrite+0xf6>
        // error from writei
        break;
      }
      i += r;
    80003dd4:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80003dd8:	0149db63          	bge	s3,s4,80003dee <filewrite+0xf6>
      int n1 = n - i;
    80003ddc:	413a04bb          	subw	s1,s4,s3
    80003de0:	0004879b          	sext.w	a5,s1
    80003de4:	f8fbdce3          	bge	s7,a5,80003d7c <filewrite+0x84>
    80003de8:	84e2                	mv	s1,s8
    80003dea:	bf49                	j	80003d7c <filewrite+0x84>
    int i = 0;
    80003dec:	4981                	li	s3,0
    }
    ret = (i == n ? n : -1);
    80003dee:	013a1f63          	bne	s4,s3,80003e0c <filewrite+0x114>
  } else {
    panic("filewrite");
  }

  return ret;
}
    80003df2:	8552                	mv	a0,s4
    80003df4:	60a6                	ld	ra,72(sp)
    80003df6:	6406                	ld	s0,64(sp)
    80003df8:	74e2                	ld	s1,56(sp)
    80003dfa:	7942                	ld	s2,48(sp)
    80003dfc:	79a2                	ld	s3,40(sp)
    80003dfe:	7a02                	ld	s4,32(sp)
    80003e00:	6ae2                	ld	s5,24(sp)
    80003e02:	6b42                	ld	s6,16(sp)
    80003e04:	6ba2                	ld	s7,8(sp)
    80003e06:	6c02                	ld	s8,0(sp)
    80003e08:	6161                	addi	sp,sp,80
    80003e0a:	8082                	ret
    ret = (i == n ? n : -1);
    80003e0c:	5a7d                	li	s4,-1
    80003e0e:	b7d5                	j	80003df2 <filewrite+0xfa>
    panic("filewrite");
    80003e10:	00005517          	auipc	a0,0x5
    80003e14:	82050513          	addi	a0,a0,-2016 # 80008630 <syscalls+0x268>
    80003e18:	00002097          	auipc	ra,0x2
    80003e1c:	eb8080e7          	jalr	-328(ra) # 80005cd0 <panic>
    return -1;
    80003e20:	5a7d                	li	s4,-1
    80003e22:	bfc1                	j	80003df2 <filewrite+0xfa>
      return -1;
    80003e24:	5a7d                	li	s4,-1
    80003e26:	b7f1                	j	80003df2 <filewrite+0xfa>
    80003e28:	5a7d                	li	s4,-1
    80003e2a:	b7e1                	j	80003df2 <filewrite+0xfa>

0000000080003e2c <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80003e2c:	7179                	addi	sp,sp,-48
    80003e2e:	f406                	sd	ra,40(sp)
    80003e30:	f022                	sd	s0,32(sp)
    80003e32:	ec26                	sd	s1,24(sp)
    80003e34:	e84a                	sd	s2,16(sp)
    80003e36:	e44e                	sd	s3,8(sp)
    80003e38:	e052                	sd	s4,0(sp)
    80003e3a:	1800                	addi	s0,sp,48
    80003e3c:	84aa                	mv	s1,a0
    80003e3e:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80003e40:	0005b023          	sd	zero,0(a1)
    80003e44:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80003e48:	00000097          	auipc	ra,0x0
    80003e4c:	bf8080e7          	jalr	-1032(ra) # 80003a40 <filealloc>
    80003e50:	e088                	sd	a0,0(s1)
    80003e52:	c551                	beqz	a0,80003ede <pipealloc+0xb2>
    80003e54:	00000097          	auipc	ra,0x0
    80003e58:	bec080e7          	jalr	-1044(ra) # 80003a40 <filealloc>
    80003e5c:	00aa3023          	sd	a0,0(s4)
    80003e60:	c92d                	beqz	a0,80003ed2 <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80003e62:	ffffc097          	auipc	ra,0xffffc
    80003e66:	2f6080e7          	jalr	758(ra) # 80000158 <kalloc>
    80003e6a:	892a                	mv	s2,a0
    80003e6c:	c125                	beqz	a0,80003ecc <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    80003e6e:	4985                	li	s3,1
    80003e70:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80003e74:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80003e78:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80003e7c:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80003e80:	00004597          	auipc	a1,0x4
    80003e84:	7c058593          	addi	a1,a1,1984 # 80008640 <syscalls+0x278>
    80003e88:	00002097          	auipc	ra,0x2
    80003e8c:	2f0080e7          	jalr	752(ra) # 80006178 <initlock>
  (*f0)->type = FD_PIPE;
    80003e90:	609c                	ld	a5,0(s1)
    80003e92:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80003e96:	609c                	ld	a5,0(s1)
    80003e98:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80003e9c:	609c                	ld	a5,0(s1)
    80003e9e:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80003ea2:	609c                	ld	a5,0(s1)
    80003ea4:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80003ea8:	000a3783          	ld	a5,0(s4)
    80003eac:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80003eb0:	000a3783          	ld	a5,0(s4)
    80003eb4:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80003eb8:	000a3783          	ld	a5,0(s4)
    80003ebc:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80003ec0:	000a3783          	ld	a5,0(s4)
    80003ec4:	0127b823          	sd	s2,16(a5)
  return 0;
    80003ec8:	4501                	li	a0,0
    80003eca:	a025                	j	80003ef2 <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80003ecc:	6088                	ld	a0,0(s1)
    80003ece:	e501                	bnez	a0,80003ed6 <pipealloc+0xaa>
    80003ed0:	a039                	j	80003ede <pipealloc+0xb2>
    80003ed2:	6088                	ld	a0,0(s1)
    80003ed4:	c51d                	beqz	a0,80003f02 <pipealloc+0xd6>
    fileclose(*f0);
    80003ed6:	00000097          	auipc	ra,0x0
    80003eda:	c26080e7          	jalr	-986(ra) # 80003afc <fileclose>
  if(*f1)
    80003ede:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80003ee2:	557d                	li	a0,-1
  if(*f1)
    80003ee4:	c799                	beqz	a5,80003ef2 <pipealloc+0xc6>
    fileclose(*f1);
    80003ee6:	853e                	mv	a0,a5
    80003ee8:	00000097          	auipc	ra,0x0
    80003eec:	c14080e7          	jalr	-1004(ra) # 80003afc <fileclose>
  return -1;
    80003ef0:	557d                	li	a0,-1
}
    80003ef2:	70a2                	ld	ra,40(sp)
    80003ef4:	7402                	ld	s0,32(sp)
    80003ef6:	64e2                	ld	s1,24(sp)
    80003ef8:	6942                	ld	s2,16(sp)
    80003efa:	69a2                	ld	s3,8(sp)
    80003efc:	6a02                	ld	s4,0(sp)
    80003efe:	6145                	addi	sp,sp,48
    80003f00:	8082                	ret
  return -1;
    80003f02:	557d                	li	a0,-1
    80003f04:	b7fd                	j	80003ef2 <pipealloc+0xc6>

0000000080003f06 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80003f06:	1101                	addi	sp,sp,-32
    80003f08:	ec06                	sd	ra,24(sp)
    80003f0a:	e822                	sd	s0,16(sp)
    80003f0c:	e426                	sd	s1,8(sp)
    80003f0e:	e04a                	sd	s2,0(sp)
    80003f10:	1000                	addi	s0,sp,32
    80003f12:	84aa                	mv	s1,a0
    80003f14:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80003f16:	00002097          	auipc	ra,0x2
    80003f1a:	2f2080e7          	jalr	754(ra) # 80006208 <acquire>
  if(writable){
    80003f1e:	02090d63          	beqz	s2,80003f58 <pipeclose+0x52>
    pi->writeopen = 0;
    80003f22:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80003f26:	21848513          	addi	a0,s1,536
    80003f2a:	ffffe097          	auipc	ra,0xffffe
    80003f2e:	90e080e7          	jalr	-1778(ra) # 80001838 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80003f32:	2204b783          	ld	a5,544(s1)
    80003f36:	eb95                	bnez	a5,80003f6a <pipeclose+0x64>
    release(&pi->lock);
    80003f38:	8526                	mv	a0,s1
    80003f3a:	00002097          	auipc	ra,0x2
    80003f3e:	382080e7          	jalr	898(ra) # 800062bc <release>
    kfree((char*)pi);
    80003f42:	8526                	mv	a0,s1
    80003f44:	ffffc097          	auipc	ra,0xffffc
    80003f48:	0d8080e7          	jalr	216(ra) # 8000001c <kfree>
  } else
    release(&pi->lock);
}
    80003f4c:	60e2                	ld	ra,24(sp)
    80003f4e:	6442                	ld	s0,16(sp)
    80003f50:	64a2                	ld	s1,8(sp)
    80003f52:	6902                	ld	s2,0(sp)
    80003f54:	6105                	addi	sp,sp,32
    80003f56:	8082                	ret
    pi->readopen = 0;
    80003f58:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80003f5c:	21c48513          	addi	a0,s1,540
    80003f60:	ffffe097          	auipc	ra,0xffffe
    80003f64:	8d8080e7          	jalr	-1832(ra) # 80001838 <wakeup>
    80003f68:	b7e9                	j	80003f32 <pipeclose+0x2c>
    release(&pi->lock);
    80003f6a:	8526                	mv	a0,s1
    80003f6c:	00002097          	auipc	ra,0x2
    80003f70:	350080e7          	jalr	848(ra) # 800062bc <release>
}
    80003f74:	bfe1                	j	80003f4c <pipeclose+0x46>

0000000080003f76 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80003f76:	711d                	addi	sp,sp,-96
    80003f78:	ec86                	sd	ra,88(sp)
    80003f7a:	e8a2                	sd	s0,80(sp)
    80003f7c:	e4a6                	sd	s1,72(sp)
    80003f7e:	e0ca                	sd	s2,64(sp)
    80003f80:	fc4e                	sd	s3,56(sp)
    80003f82:	f852                	sd	s4,48(sp)
    80003f84:	f456                	sd	s5,40(sp)
    80003f86:	f05a                	sd	s6,32(sp)
    80003f88:	ec5e                	sd	s7,24(sp)
    80003f8a:	e862                	sd	s8,16(sp)
    80003f8c:	1080                	addi	s0,sp,96
    80003f8e:	84aa                	mv	s1,a0
    80003f90:	8aae                	mv	s5,a1
    80003f92:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80003f94:	ffffd097          	auipc	ra,0xffffd
    80003f98:	054080e7          	jalr	84(ra) # 80000fe8 <myproc>
    80003f9c:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80003f9e:	8526                	mv	a0,s1
    80003fa0:	00002097          	auipc	ra,0x2
    80003fa4:	268080e7          	jalr	616(ra) # 80006208 <acquire>
  while(i < n){
    80003fa8:	0b405363          	blez	s4,8000404e <pipewrite+0xd8>
  int i = 0;
    80003fac:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80003fae:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80003fb0:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80003fb4:	21c48b93          	addi	s7,s1,540
    80003fb8:	a089                	j	80003ffa <pipewrite+0x84>
      release(&pi->lock);
    80003fba:	8526                	mv	a0,s1
    80003fbc:	00002097          	auipc	ra,0x2
    80003fc0:	300080e7          	jalr	768(ra) # 800062bc <release>
      return -1;
    80003fc4:	597d                	li	s2,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80003fc6:	854a                	mv	a0,s2
    80003fc8:	60e6                	ld	ra,88(sp)
    80003fca:	6446                	ld	s0,80(sp)
    80003fcc:	64a6                	ld	s1,72(sp)
    80003fce:	6906                	ld	s2,64(sp)
    80003fd0:	79e2                	ld	s3,56(sp)
    80003fd2:	7a42                	ld	s4,48(sp)
    80003fd4:	7aa2                	ld	s5,40(sp)
    80003fd6:	7b02                	ld	s6,32(sp)
    80003fd8:	6be2                	ld	s7,24(sp)
    80003fda:	6c42                	ld	s8,16(sp)
    80003fdc:	6125                	addi	sp,sp,96
    80003fde:	8082                	ret
      wakeup(&pi->nread);
    80003fe0:	8562                	mv	a0,s8
    80003fe2:	ffffe097          	auipc	ra,0xffffe
    80003fe6:	856080e7          	jalr	-1962(ra) # 80001838 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80003fea:	85a6                	mv	a1,s1
    80003fec:	855e                	mv	a0,s7
    80003fee:	ffffd097          	auipc	ra,0xffffd
    80003ff2:	6be080e7          	jalr	1726(ra) # 800016ac <sleep>
  while(i < n){
    80003ff6:	05495d63          	bge	s2,s4,80004050 <pipewrite+0xda>
    if(pi->readopen == 0 || pr->killed){
    80003ffa:	2204a783          	lw	a5,544(s1)
    80003ffe:	dfd5                	beqz	a5,80003fba <pipewrite+0x44>
    80004000:	0289a783          	lw	a5,40(s3)
    80004004:	fbdd                	bnez	a5,80003fba <pipewrite+0x44>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004006:	2184a783          	lw	a5,536(s1)
    8000400a:	21c4a703          	lw	a4,540(s1)
    8000400e:	2007879b          	addiw	a5,a5,512
    80004012:	fcf707e3          	beq	a4,a5,80003fe0 <pipewrite+0x6a>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004016:	4685                	li	a3,1
    80004018:	01590633          	add	a2,s2,s5
    8000401c:	faf40593          	addi	a1,s0,-81
    80004020:	0509b503          	ld	a0,80(s3)
    80004024:	ffffd097          	auipc	ra,0xffffd
    80004028:	d14080e7          	jalr	-748(ra) # 80000d38 <copyin>
    8000402c:	03650263          	beq	a0,s6,80004050 <pipewrite+0xda>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004030:	21c4a783          	lw	a5,540(s1)
    80004034:	0017871b          	addiw	a4,a5,1
    80004038:	20e4ae23          	sw	a4,540(s1)
    8000403c:	1ff7f793          	andi	a5,a5,511
    80004040:	97a6                	add	a5,a5,s1
    80004042:	faf44703          	lbu	a4,-81(s0)
    80004046:	00e78c23          	sb	a4,24(a5)
      i++;
    8000404a:	2905                	addiw	s2,s2,1
    8000404c:	b76d                	j	80003ff6 <pipewrite+0x80>
  int i = 0;
    8000404e:	4901                	li	s2,0
  wakeup(&pi->nread);
    80004050:	21848513          	addi	a0,s1,536
    80004054:	ffffd097          	auipc	ra,0xffffd
    80004058:	7e4080e7          	jalr	2020(ra) # 80001838 <wakeup>
  release(&pi->lock);
    8000405c:	8526                	mv	a0,s1
    8000405e:	00002097          	auipc	ra,0x2
    80004062:	25e080e7          	jalr	606(ra) # 800062bc <release>
  return i;
    80004066:	b785                	j	80003fc6 <pipewrite+0x50>

0000000080004068 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004068:	715d                	addi	sp,sp,-80
    8000406a:	e486                	sd	ra,72(sp)
    8000406c:	e0a2                	sd	s0,64(sp)
    8000406e:	fc26                	sd	s1,56(sp)
    80004070:	f84a                	sd	s2,48(sp)
    80004072:	f44e                	sd	s3,40(sp)
    80004074:	f052                	sd	s4,32(sp)
    80004076:	ec56                	sd	s5,24(sp)
    80004078:	e85a                	sd	s6,16(sp)
    8000407a:	0880                	addi	s0,sp,80
    8000407c:	84aa                	mv	s1,a0
    8000407e:	892e                	mv	s2,a1
    80004080:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004082:	ffffd097          	auipc	ra,0xffffd
    80004086:	f66080e7          	jalr	-154(ra) # 80000fe8 <myproc>
    8000408a:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    8000408c:	8526                	mv	a0,s1
    8000408e:	00002097          	auipc	ra,0x2
    80004092:	17a080e7          	jalr	378(ra) # 80006208 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004096:	2184a703          	lw	a4,536(s1)
    8000409a:	21c4a783          	lw	a5,540(s1)
    if(pr->killed){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000409e:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800040a2:	02f71463          	bne	a4,a5,800040ca <piperead+0x62>
    800040a6:	2244a783          	lw	a5,548(s1)
    800040aa:	c385                	beqz	a5,800040ca <piperead+0x62>
    if(pr->killed){
    800040ac:	028a2783          	lw	a5,40(s4)
    800040b0:	ebc9                	bnez	a5,80004142 <piperead+0xda>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800040b2:	85a6                	mv	a1,s1
    800040b4:	854e                	mv	a0,s3
    800040b6:	ffffd097          	auipc	ra,0xffffd
    800040ba:	5f6080e7          	jalr	1526(ra) # 800016ac <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800040be:	2184a703          	lw	a4,536(s1)
    800040c2:	21c4a783          	lw	a5,540(s1)
    800040c6:	fef700e3          	beq	a4,a5,800040a6 <piperead+0x3e>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800040ca:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800040cc:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800040ce:	05505463          	blez	s5,80004116 <piperead+0xae>
    if(pi->nread == pi->nwrite)
    800040d2:	2184a783          	lw	a5,536(s1)
    800040d6:	21c4a703          	lw	a4,540(s1)
    800040da:	02f70e63          	beq	a4,a5,80004116 <piperead+0xae>
    ch = pi->data[pi->nread++ % PIPESIZE];
    800040de:	0017871b          	addiw	a4,a5,1
    800040e2:	20e4ac23          	sw	a4,536(s1)
    800040e6:	1ff7f793          	andi	a5,a5,511
    800040ea:	97a6                	add	a5,a5,s1
    800040ec:	0187c783          	lbu	a5,24(a5)
    800040f0:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800040f4:	4685                	li	a3,1
    800040f6:	fbf40613          	addi	a2,s0,-65
    800040fa:	85ca                	mv	a1,s2
    800040fc:	050a3503          	ld	a0,80(s4)
    80004100:	ffffd097          	auipc	ra,0xffffd
    80004104:	b96080e7          	jalr	-1130(ra) # 80000c96 <copyout>
    80004108:	01650763          	beq	a0,s6,80004116 <piperead+0xae>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000410c:	2985                	addiw	s3,s3,1
    8000410e:	0905                	addi	s2,s2,1
    80004110:	fd3a91e3          	bne	s5,s3,800040d2 <piperead+0x6a>
    80004114:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004116:	21c48513          	addi	a0,s1,540
    8000411a:	ffffd097          	auipc	ra,0xffffd
    8000411e:	71e080e7          	jalr	1822(ra) # 80001838 <wakeup>
  release(&pi->lock);
    80004122:	8526                	mv	a0,s1
    80004124:	00002097          	auipc	ra,0x2
    80004128:	198080e7          	jalr	408(ra) # 800062bc <release>
  return i;
}
    8000412c:	854e                	mv	a0,s3
    8000412e:	60a6                	ld	ra,72(sp)
    80004130:	6406                	ld	s0,64(sp)
    80004132:	74e2                	ld	s1,56(sp)
    80004134:	7942                	ld	s2,48(sp)
    80004136:	79a2                	ld	s3,40(sp)
    80004138:	7a02                	ld	s4,32(sp)
    8000413a:	6ae2                	ld	s5,24(sp)
    8000413c:	6b42                	ld	s6,16(sp)
    8000413e:	6161                	addi	sp,sp,80
    80004140:	8082                	ret
      release(&pi->lock);
    80004142:	8526                	mv	a0,s1
    80004144:	00002097          	auipc	ra,0x2
    80004148:	178080e7          	jalr	376(ra) # 800062bc <release>
      return -1;
    8000414c:	59fd                	li	s3,-1
    8000414e:	bff9                	j	8000412c <piperead+0xc4>

0000000080004150 <exec>:

static int loadseg(pde_t *pgdir, uint64 addr, struct inode *ip, uint offset, uint sz);

int
exec(char *path, char **argv)
{
    80004150:	de010113          	addi	sp,sp,-544
    80004154:	20113c23          	sd	ra,536(sp)
    80004158:	20813823          	sd	s0,528(sp)
    8000415c:	20913423          	sd	s1,520(sp)
    80004160:	21213023          	sd	s2,512(sp)
    80004164:	ffce                	sd	s3,504(sp)
    80004166:	fbd2                	sd	s4,496(sp)
    80004168:	f7d6                	sd	s5,488(sp)
    8000416a:	f3da                	sd	s6,480(sp)
    8000416c:	efde                	sd	s7,472(sp)
    8000416e:	ebe2                	sd	s8,464(sp)
    80004170:	e7e6                	sd	s9,456(sp)
    80004172:	e3ea                	sd	s10,448(sp)
    80004174:	ff6e                	sd	s11,440(sp)
    80004176:	1400                	addi	s0,sp,544
    80004178:	892a                	mv	s2,a0
    8000417a:	dea43423          	sd	a0,-536(s0)
    8000417e:	deb43823          	sd	a1,-528(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004182:	ffffd097          	auipc	ra,0xffffd
    80004186:	e66080e7          	jalr	-410(ra) # 80000fe8 <myproc>
    8000418a:	84aa                	mv	s1,a0

  begin_op();
    8000418c:	fffff097          	auipc	ra,0xfffff
    80004190:	4a8080e7          	jalr	1192(ra) # 80003634 <begin_op>

  if((ip = namei(path)) == 0){
    80004194:	854a                	mv	a0,s2
    80004196:	fffff097          	auipc	ra,0xfffff
    8000419a:	27e080e7          	jalr	638(ra) # 80003414 <namei>
    8000419e:	c93d                	beqz	a0,80004214 <exec+0xc4>
    800041a0:	8aaa                	mv	s5,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800041a2:	fffff097          	auipc	ra,0xfffff
    800041a6:	ab6080e7          	jalr	-1354(ra) # 80002c58 <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800041aa:	04000713          	li	a4,64
    800041ae:	4681                	li	a3,0
    800041b0:	e5040613          	addi	a2,s0,-432
    800041b4:	4581                	li	a1,0
    800041b6:	8556                	mv	a0,s5
    800041b8:	fffff097          	auipc	ra,0xfffff
    800041bc:	d54080e7          	jalr	-684(ra) # 80002f0c <readi>
    800041c0:	04000793          	li	a5,64
    800041c4:	00f51a63          	bne	a0,a5,800041d8 <exec+0x88>
    goto bad;
  if(elf.magic != ELF_MAGIC)
    800041c8:	e5042703          	lw	a4,-432(s0)
    800041cc:	464c47b7          	lui	a5,0x464c4
    800041d0:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    800041d4:	04f70663          	beq	a4,a5,80004220 <exec+0xd0>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    800041d8:	8556                	mv	a0,s5
    800041da:	fffff097          	auipc	ra,0xfffff
    800041de:	ce0080e7          	jalr	-800(ra) # 80002eba <iunlockput>
    end_op();
    800041e2:	fffff097          	auipc	ra,0xfffff
    800041e6:	4d0080e7          	jalr	1232(ra) # 800036b2 <end_op>
  }
  return -1;
    800041ea:	557d                	li	a0,-1
}
    800041ec:	21813083          	ld	ra,536(sp)
    800041f0:	21013403          	ld	s0,528(sp)
    800041f4:	20813483          	ld	s1,520(sp)
    800041f8:	20013903          	ld	s2,512(sp)
    800041fc:	79fe                	ld	s3,504(sp)
    800041fe:	7a5e                	ld	s4,496(sp)
    80004200:	7abe                	ld	s5,488(sp)
    80004202:	7b1e                	ld	s6,480(sp)
    80004204:	6bfe                	ld	s7,472(sp)
    80004206:	6c5e                	ld	s8,464(sp)
    80004208:	6cbe                	ld	s9,456(sp)
    8000420a:	6d1e                	ld	s10,448(sp)
    8000420c:	7dfa                	ld	s11,440(sp)
    8000420e:	22010113          	addi	sp,sp,544
    80004212:	8082                	ret
    end_op();
    80004214:	fffff097          	auipc	ra,0xfffff
    80004218:	49e080e7          	jalr	1182(ra) # 800036b2 <end_op>
    return -1;
    8000421c:	557d                	li	a0,-1
    8000421e:	b7f9                	j	800041ec <exec+0x9c>
  if((pagetable = proc_pagetable(p)) == 0)
    80004220:	8526                	mv	a0,s1
    80004222:	ffffd097          	auipc	ra,0xffffd
    80004226:	e8a080e7          	jalr	-374(ra) # 800010ac <proc_pagetable>
    8000422a:	8b2a                	mv	s6,a0
    8000422c:	d555                	beqz	a0,800041d8 <exec+0x88>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000422e:	e7042783          	lw	a5,-400(s0)
    80004232:	e8845703          	lhu	a4,-376(s0)
    80004236:	c735                	beqz	a4,800042a2 <exec+0x152>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004238:	4481                	li	s1,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000423a:	e0043423          	sd	zero,-504(s0)
    if((ph.vaddr % PGSIZE) != 0)
    8000423e:	6a05                	lui	s4,0x1
    80004240:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80004244:	dee43023          	sd	a4,-544(s0)
loadseg(pagetable_t pagetable, uint64 va, struct inode *ip, uint offset, uint sz)
{
  uint i, n;
  uint64 pa;

  for(i = 0; i < sz; i += PGSIZE){
    80004248:	6d85                	lui	s11,0x1
    8000424a:	7d7d                	lui	s10,0xfffff
    8000424c:	ac1d                	j	80004482 <exec+0x332>
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    8000424e:	00004517          	auipc	a0,0x4
    80004252:	3fa50513          	addi	a0,a0,1018 # 80008648 <syscalls+0x280>
    80004256:	00002097          	auipc	ra,0x2
    8000425a:	a7a080e7          	jalr	-1414(ra) # 80005cd0 <panic>
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    8000425e:	874a                	mv	a4,s2
    80004260:	009c86bb          	addw	a3,s9,s1
    80004264:	4581                	li	a1,0
    80004266:	8556                	mv	a0,s5
    80004268:	fffff097          	auipc	ra,0xfffff
    8000426c:	ca4080e7          	jalr	-860(ra) # 80002f0c <readi>
    80004270:	2501                	sext.w	a0,a0
    80004272:	1aa91863          	bne	s2,a0,80004422 <exec+0x2d2>
  for(i = 0; i < sz; i += PGSIZE){
    80004276:	009d84bb          	addw	s1,s11,s1
    8000427a:	013d09bb          	addw	s3,s10,s3
    8000427e:	1f74f263          	bgeu	s1,s7,80004462 <exec+0x312>
    pa = walkaddr(pagetable, va + i);
    80004282:	02049593          	slli	a1,s1,0x20
    80004286:	9181                	srli	a1,a1,0x20
    80004288:	95e2                	add	a1,a1,s8
    8000428a:	855a                	mv	a0,s6
    8000428c:	ffffc097          	auipc	ra,0xffffc
    80004290:	3f4080e7          	jalr	1012(ra) # 80000680 <walkaddr>
    80004294:	862a                	mv	a2,a0
    if(pa == 0)
    80004296:	dd45                	beqz	a0,8000424e <exec+0xfe>
      n = PGSIZE;
    80004298:	8952                	mv	s2,s4
    if(sz - i < PGSIZE)
    8000429a:	fd49f2e3          	bgeu	s3,s4,8000425e <exec+0x10e>
      n = sz - i;
    8000429e:	894e                	mv	s2,s3
    800042a0:	bf7d                	j	8000425e <exec+0x10e>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800042a2:	4481                	li	s1,0
  iunlockput(ip);
    800042a4:	8556                	mv	a0,s5
    800042a6:	fffff097          	auipc	ra,0xfffff
    800042aa:	c14080e7          	jalr	-1004(ra) # 80002eba <iunlockput>
  end_op();
    800042ae:	fffff097          	auipc	ra,0xfffff
    800042b2:	404080e7          	jalr	1028(ra) # 800036b2 <end_op>
  p = myproc();
    800042b6:	ffffd097          	auipc	ra,0xffffd
    800042ba:	d32080e7          	jalr	-718(ra) # 80000fe8 <myproc>
    800042be:	8baa                	mv	s7,a0
  uint64 oldsz = p->sz;
    800042c0:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    800042c4:	6785                	lui	a5,0x1
    800042c6:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800042c8:	97a6                	add	a5,a5,s1
    800042ca:	777d                	lui	a4,0xfffff
    800042cc:	8ff9                	and	a5,a5,a4
    800042ce:	def43c23          	sd	a5,-520(s0)
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    800042d2:	6609                	lui	a2,0x2
    800042d4:	963e                	add	a2,a2,a5
    800042d6:	85be                	mv	a1,a5
    800042d8:	855a                	mv	a0,s6
    800042da:	ffffc097          	auipc	ra,0xffffc
    800042de:	75a080e7          	jalr	1882(ra) # 80000a34 <uvmalloc>
    800042e2:	8c2a                	mv	s8,a0
  ip = 0;
    800042e4:	4a81                	li	s5,0
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    800042e6:	12050e63          	beqz	a0,80004422 <exec+0x2d2>
  uvmclear(pagetable, sz-2*PGSIZE);
    800042ea:	75f9                	lui	a1,0xffffe
    800042ec:	95aa                	add	a1,a1,a0
    800042ee:	855a                	mv	a0,s6
    800042f0:	ffffd097          	auipc	ra,0xffffd
    800042f4:	974080e7          	jalr	-1676(ra) # 80000c64 <uvmclear>
  stackbase = sp - PGSIZE;
    800042f8:	7afd                	lui	s5,0xfffff
    800042fa:	9ae2                	add	s5,s5,s8
  for(argc = 0; argv[argc]; argc++) {
    800042fc:	df043783          	ld	a5,-528(s0)
    80004300:	6388                	ld	a0,0(a5)
    80004302:	c925                	beqz	a0,80004372 <exec+0x222>
    80004304:	e9040993          	addi	s3,s0,-368
    80004308:	f9040c93          	addi	s9,s0,-112
  sp = sz;
    8000430c:	8962                	mv	s2,s8
  for(argc = 0; argv[argc]; argc++) {
    8000430e:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004310:	ffffc097          	auipc	ra,0xffffc
    80004314:	166080e7          	jalr	358(ra) # 80000476 <strlen>
    80004318:	0015079b          	addiw	a5,a0,1
    8000431c:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004320:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004324:	13596363          	bltu	s2,s5,8000444a <exec+0x2fa>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004328:	df043d83          	ld	s11,-528(s0)
    8000432c:	000dba03          	ld	s4,0(s11) # 1000 <_entry-0x7ffff000>
    80004330:	8552                	mv	a0,s4
    80004332:	ffffc097          	auipc	ra,0xffffc
    80004336:	144080e7          	jalr	324(ra) # 80000476 <strlen>
    8000433a:	0015069b          	addiw	a3,a0,1
    8000433e:	8652                	mv	a2,s4
    80004340:	85ca                	mv	a1,s2
    80004342:	855a                	mv	a0,s6
    80004344:	ffffd097          	auipc	ra,0xffffd
    80004348:	952080e7          	jalr	-1710(ra) # 80000c96 <copyout>
    8000434c:	10054363          	bltz	a0,80004452 <exec+0x302>
    ustack[argc] = sp;
    80004350:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004354:	0485                	addi	s1,s1,1
    80004356:	008d8793          	addi	a5,s11,8
    8000435a:	def43823          	sd	a5,-528(s0)
    8000435e:	008db503          	ld	a0,8(s11)
    80004362:	c911                	beqz	a0,80004376 <exec+0x226>
    if(argc >= MAXARG)
    80004364:	09a1                	addi	s3,s3,8
    80004366:	fb3c95e3          	bne	s9,s3,80004310 <exec+0x1c0>
  sz = sz1;
    8000436a:	df843c23          	sd	s8,-520(s0)
  ip = 0;
    8000436e:	4a81                	li	s5,0
    80004370:	a84d                	j	80004422 <exec+0x2d2>
  sp = sz;
    80004372:	8962                	mv	s2,s8
  for(argc = 0; argv[argc]; argc++) {
    80004374:	4481                	li	s1,0
  ustack[argc] = 0;
    80004376:	00349793          	slli	a5,s1,0x3
    8000437a:	f9078793          	addi	a5,a5,-112
    8000437e:	97a2                	add	a5,a5,s0
    80004380:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004384:	00148693          	addi	a3,s1,1
    80004388:	068e                	slli	a3,a3,0x3
    8000438a:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    8000438e:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    80004392:	01597663          	bgeu	s2,s5,8000439e <exec+0x24e>
  sz = sz1;
    80004396:	df843c23          	sd	s8,-520(s0)
  ip = 0;
    8000439a:	4a81                	li	s5,0
    8000439c:	a059                	j	80004422 <exec+0x2d2>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    8000439e:	e9040613          	addi	a2,s0,-368
    800043a2:	85ca                	mv	a1,s2
    800043a4:	855a                	mv	a0,s6
    800043a6:	ffffd097          	auipc	ra,0xffffd
    800043aa:	8f0080e7          	jalr	-1808(ra) # 80000c96 <copyout>
    800043ae:	0a054663          	bltz	a0,8000445a <exec+0x30a>
  p->trapframe->a1 = sp;
    800043b2:	058bb783          	ld	a5,88(s7)
    800043b6:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800043ba:	de843783          	ld	a5,-536(s0)
    800043be:	0007c703          	lbu	a4,0(a5)
    800043c2:	cf11                	beqz	a4,800043de <exec+0x28e>
    800043c4:	0785                	addi	a5,a5,1
    if(*s == '/')
    800043c6:	02f00693          	li	a3,47
    800043ca:	a039                	j	800043d8 <exec+0x288>
      last = s+1;
    800043cc:	def43423          	sd	a5,-536(s0)
  for(last=s=path; *s; s++)
    800043d0:	0785                	addi	a5,a5,1
    800043d2:	fff7c703          	lbu	a4,-1(a5)
    800043d6:	c701                	beqz	a4,800043de <exec+0x28e>
    if(*s == '/')
    800043d8:	fed71ce3          	bne	a4,a3,800043d0 <exec+0x280>
    800043dc:	bfc5                	j	800043cc <exec+0x27c>
  safestrcpy(p->name, last, sizeof(p->name));
    800043de:	4641                	li	a2,16
    800043e0:	de843583          	ld	a1,-536(s0)
    800043e4:	158b8513          	addi	a0,s7,344
    800043e8:	ffffc097          	auipc	ra,0xffffc
    800043ec:	05c080e7          	jalr	92(ra) # 80000444 <safestrcpy>
  oldpagetable = p->pagetable;
    800043f0:	050bb503          	ld	a0,80(s7)
  p->pagetable = pagetable;
    800043f4:	056bb823          	sd	s6,80(s7)
  p->sz = sz;
    800043f8:	058bb423          	sd	s8,72(s7)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    800043fc:	058bb783          	ld	a5,88(s7)
    80004400:	e6843703          	ld	a4,-408(s0)
    80004404:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004406:	058bb783          	ld	a5,88(s7)
    8000440a:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000440e:	85ea                	mv	a1,s10
    80004410:	ffffd097          	auipc	ra,0xffffd
    80004414:	d38080e7          	jalr	-712(ra) # 80001148 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004418:	0004851b          	sext.w	a0,s1
    8000441c:	bbc1                	j	800041ec <exec+0x9c>
    8000441e:	de943c23          	sd	s1,-520(s0)
    proc_freepagetable(pagetable, sz);
    80004422:	df843583          	ld	a1,-520(s0)
    80004426:	855a                	mv	a0,s6
    80004428:	ffffd097          	auipc	ra,0xffffd
    8000442c:	d20080e7          	jalr	-736(ra) # 80001148 <proc_freepagetable>
  if(ip){
    80004430:	da0a94e3          	bnez	s5,800041d8 <exec+0x88>
  return -1;
    80004434:	557d                	li	a0,-1
    80004436:	bb5d                	j	800041ec <exec+0x9c>
    80004438:	de943c23          	sd	s1,-520(s0)
    8000443c:	b7dd                	j	80004422 <exec+0x2d2>
    8000443e:	de943c23          	sd	s1,-520(s0)
    80004442:	b7c5                	j	80004422 <exec+0x2d2>
    80004444:	de943c23          	sd	s1,-520(s0)
    80004448:	bfe9                	j	80004422 <exec+0x2d2>
  sz = sz1;
    8000444a:	df843c23          	sd	s8,-520(s0)
  ip = 0;
    8000444e:	4a81                	li	s5,0
    80004450:	bfc9                	j	80004422 <exec+0x2d2>
  sz = sz1;
    80004452:	df843c23          	sd	s8,-520(s0)
  ip = 0;
    80004456:	4a81                	li	s5,0
    80004458:	b7e9                	j	80004422 <exec+0x2d2>
  sz = sz1;
    8000445a:	df843c23          	sd	s8,-520(s0)
  ip = 0;
    8000445e:	4a81                	li	s5,0
    80004460:	b7c9                	j	80004422 <exec+0x2d2>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    80004462:	df843483          	ld	s1,-520(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004466:	e0843783          	ld	a5,-504(s0)
    8000446a:	0017869b          	addiw	a3,a5,1
    8000446e:	e0d43423          	sd	a3,-504(s0)
    80004472:	e0043783          	ld	a5,-512(s0)
    80004476:	0387879b          	addiw	a5,a5,56
    8000447a:	e8845703          	lhu	a4,-376(s0)
    8000447e:	e2e6d3e3          	bge	a3,a4,800042a4 <exec+0x154>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004482:	2781                	sext.w	a5,a5
    80004484:	e0f43023          	sd	a5,-512(s0)
    80004488:	03800713          	li	a4,56
    8000448c:	86be                	mv	a3,a5
    8000448e:	e1840613          	addi	a2,s0,-488
    80004492:	4581                	li	a1,0
    80004494:	8556                	mv	a0,s5
    80004496:	fffff097          	auipc	ra,0xfffff
    8000449a:	a76080e7          	jalr	-1418(ra) # 80002f0c <readi>
    8000449e:	03800793          	li	a5,56
    800044a2:	f6f51ee3          	bne	a0,a5,8000441e <exec+0x2ce>
    if(ph.type != ELF_PROG_LOAD)
    800044a6:	e1842783          	lw	a5,-488(s0)
    800044aa:	4705                	li	a4,1
    800044ac:	fae79de3          	bne	a5,a4,80004466 <exec+0x316>
    if(ph.memsz < ph.filesz)
    800044b0:	e4043603          	ld	a2,-448(s0)
    800044b4:	e3843783          	ld	a5,-456(s0)
    800044b8:	f8f660e3          	bltu	a2,a5,80004438 <exec+0x2e8>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    800044bc:	e2843783          	ld	a5,-472(s0)
    800044c0:	963e                	add	a2,a2,a5
    800044c2:	f6f66ee3          	bltu	a2,a5,8000443e <exec+0x2ee>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    800044c6:	85a6                	mv	a1,s1
    800044c8:	855a                	mv	a0,s6
    800044ca:	ffffc097          	auipc	ra,0xffffc
    800044ce:	56a080e7          	jalr	1386(ra) # 80000a34 <uvmalloc>
    800044d2:	dea43c23          	sd	a0,-520(s0)
    800044d6:	d53d                	beqz	a0,80004444 <exec+0x2f4>
    if((ph.vaddr % PGSIZE) != 0)
    800044d8:	e2843c03          	ld	s8,-472(s0)
    800044dc:	de043783          	ld	a5,-544(s0)
    800044e0:	00fc77b3          	and	a5,s8,a5
    800044e4:	ff9d                	bnez	a5,80004422 <exec+0x2d2>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800044e6:	e2042c83          	lw	s9,-480(s0)
    800044ea:	e3842b83          	lw	s7,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    800044ee:	f60b8ae3          	beqz	s7,80004462 <exec+0x312>
    800044f2:	89de                	mv	s3,s7
    800044f4:	4481                	li	s1,0
    800044f6:	b371                	j	80004282 <exec+0x132>

00000000800044f8 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800044f8:	7179                	addi	sp,sp,-48
    800044fa:	f406                	sd	ra,40(sp)
    800044fc:	f022                	sd	s0,32(sp)
    800044fe:	ec26                	sd	s1,24(sp)
    80004500:	e84a                	sd	s2,16(sp)
    80004502:	1800                	addi	s0,sp,48
    80004504:	892e                	mv	s2,a1
    80004506:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
    80004508:	fdc40593          	addi	a1,s0,-36
    8000450c:	ffffe097          	auipc	ra,0xffffe
    80004510:	bda080e7          	jalr	-1062(ra) # 800020e6 <argint>
    80004514:	04054063          	bltz	a0,80004554 <argfd+0x5c>
    return -1;
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004518:	fdc42703          	lw	a4,-36(s0)
    8000451c:	47bd                	li	a5,15
    8000451e:	02e7ed63          	bltu	a5,a4,80004558 <argfd+0x60>
    80004522:	ffffd097          	auipc	ra,0xffffd
    80004526:	ac6080e7          	jalr	-1338(ra) # 80000fe8 <myproc>
    8000452a:	fdc42703          	lw	a4,-36(s0)
    8000452e:	01a70793          	addi	a5,a4,26 # fffffffffffff01a <end+0xffffffff7fdb8dda>
    80004532:	078e                	slli	a5,a5,0x3
    80004534:	953e                	add	a0,a0,a5
    80004536:	611c                	ld	a5,0(a0)
    80004538:	c395                	beqz	a5,8000455c <argfd+0x64>
    return -1;
  if(pfd)
    8000453a:	00090463          	beqz	s2,80004542 <argfd+0x4a>
    *pfd = fd;
    8000453e:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004542:	4501                	li	a0,0
  if(pf)
    80004544:	c091                	beqz	s1,80004548 <argfd+0x50>
    *pf = f;
    80004546:	e09c                	sd	a5,0(s1)
}
    80004548:	70a2                	ld	ra,40(sp)
    8000454a:	7402                	ld	s0,32(sp)
    8000454c:	64e2                	ld	s1,24(sp)
    8000454e:	6942                	ld	s2,16(sp)
    80004550:	6145                	addi	sp,sp,48
    80004552:	8082                	ret
    return -1;
    80004554:	557d                	li	a0,-1
    80004556:	bfcd                	j	80004548 <argfd+0x50>
    return -1;
    80004558:	557d                	li	a0,-1
    8000455a:	b7fd                	j	80004548 <argfd+0x50>
    8000455c:	557d                	li	a0,-1
    8000455e:	b7ed                	j	80004548 <argfd+0x50>

0000000080004560 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004560:	1101                	addi	sp,sp,-32
    80004562:	ec06                	sd	ra,24(sp)
    80004564:	e822                	sd	s0,16(sp)
    80004566:	e426                	sd	s1,8(sp)
    80004568:	1000                	addi	s0,sp,32
    8000456a:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000456c:	ffffd097          	auipc	ra,0xffffd
    80004570:	a7c080e7          	jalr	-1412(ra) # 80000fe8 <myproc>
    80004574:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004576:	0d050793          	addi	a5,a0,208
    8000457a:	4501                	li	a0,0
    8000457c:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    8000457e:	6398                	ld	a4,0(a5)
    80004580:	cb19                	beqz	a4,80004596 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    80004582:	2505                	addiw	a0,a0,1
    80004584:	07a1                	addi	a5,a5,8
    80004586:	fed51ce3          	bne	a0,a3,8000457e <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    8000458a:	557d                	li	a0,-1
}
    8000458c:	60e2                	ld	ra,24(sp)
    8000458e:	6442                	ld	s0,16(sp)
    80004590:	64a2                	ld	s1,8(sp)
    80004592:	6105                	addi	sp,sp,32
    80004594:	8082                	ret
      p->ofile[fd] = f;
    80004596:	01a50793          	addi	a5,a0,26
    8000459a:	078e                	slli	a5,a5,0x3
    8000459c:	963e                	add	a2,a2,a5
    8000459e:	e204                	sd	s1,0(a2)
      return fd;
    800045a0:	b7f5                	j	8000458c <fdalloc+0x2c>

00000000800045a2 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    800045a2:	715d                	addi	sp,sp,-80
    800045a4:	e486                	sd	ra,72(sp)
    800045a6:	e0a2                	sd	s0,64(sp)
    800045a8:	fc26                	sd	s1,56(sp)
    800045aa:	f84a                	sd	s2,48(sp)
    800045ac:	f44e                	sd	s3,40(sp)
    800045ae:	f052                	sd	s4,32(sp)
    800045b0:	ec56                	sd	s5,24(sp)
    800045b2:	0880                	addi	s0,sp,80
    800045b4:	89ae                	mv	s3,a1
    800045b6:	8ab2                	mv	s5,a2
    800045b8:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    800045ba:	fb040593          	addi	a1,s0,-80
    800045be:	fffff097          	auipc	ra,0xfffff
    800045c2:	e74080e7          	jalr	-396(ra) # 80003432 <nameiparent>
    800045c6:	892a                	mv	s2,a0
    800045c8:	12050e63          	beqz	a0,80004704 <create+0x162>
    return 0;

  ilock(dp);
    800045cc:	ffffe097          	auipc	ra,0xffffe
    800045d0:	68c080e7          	jalr	1676(ra) # 80002c58 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    800045d4:	4601                	li	a2,0
    800045d6:	fb040593          	addi	a1,s0,-80
    800045da:	854a                	mv	a0,s2
    800045dc:	fffff097          	auipc	ra,0xfffff
    800045e0:	b60080e7          	jalr	-1184(ra) # 8000313c <dirlookup>
    800045e4:	84aa                	mv	s1,a0
    800045e6:	c921                	beqz	a0,80004636 <create+0x94>
    iunlockput(dp);
    800045e8:	854a                	mv	a0,s2
    800045ea:	fffff097          	auipc	ra,0xfffff
    800045ee:	8d0080e7          	jalr	-1840(ra) # 80002eba <iunlockput>
    ilock(ip);
    800045f2:	8526                	mv	a0,s1
    800045f4:	ffffe097          	auipc	ra,0xffffe
    800045f8:	664080e7          	jalr	1636(ra) # 80002c58 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800045fc:	2981                	sext.w	s3,s3
    800045fe:	4789                	li	a5,2
    80004600:	02f99463          	bne	s3,a5,80004628 <create+0x86>
    80004604:	0444d783          	lhu	a5,68(s1)
    80004608:	37f9                	addiw	a5,a5,-2
    8000460a:	17c2                	slli	a5,a5,0x30
    8000460c:	93c1                	srli	a5,a5,0x30
    8000460e:	4705                	li	a4,1
    80004610:	00f76c63          	bltu	a4,a5,80004628 <create+0x86>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
    80004614:	8526                	mv	a0,s1
    80004616:	60a6                	ld	ra,72(sp)
    80004618:	6406                	ld	s0,64(sp)
    8000461a:	74e2                	ld	s1,56(sp)
    8000461c:	7942                	ld	s2,48(sp)
    8000461e:	79a2                	ld	s3,40(sp)
    80004620:	7a02                	ld	s4,32(sp)
    80004622:	6ae2                	ld	s5,24(sp)
    80004624:	6161                	addi	sp,sp,80
    80004626:	8082                	ret
    iunlockput(ip);
    80004628:	8526                	mv	a0,s1
    8000462a:	fffff097          	auipc	ra,0xfffff
    8000462e:	890080e7          	jalr	-1904(ra) # 80002eba <iunlockput>
    return 0;
    80004632:	4481                	li	s1,0
    80004634:	b7c5                	j	80004614 <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0)
    80004636:	85ce                	mv	a1,s3
    80004638:	00092503          	lw	a0,0(s2)
    8000463c:	ffffe097          	auipc	ra,0xffffe
    80004640:	482080e7          	jalr	1154(ra) # 80002abe <ialloc>
    80004644:	84aa                	mv	s1,a0
    80004646:	c521                	beqz	a0,8000468e <create+0xec>
  ilock(ip);
    80004648:	ffffe097          	auipc	ra,0xffffe
    8000464c:	610080e7          	jalr	1552(ra) # 80002c58 <ilock>
  ip->major = major;
    80004650:	05549323          	sh	s5,70(s1)
  ip->minor = minor;
    80004654:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004658:	4a05                	li	s4,1
    8000465a:	05449523          	sh	s4,74(s1)
  iupdate(ip);
    8000465e:	8526                	mv	a0,s1
    80004660:	ffffe097          	auipc	ra,0xffffe
    80004664:	52c080e7          	jalr	1324(ra) # 80002b8c <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004668:	2981                	sext.w	s3,s3
    8000466a:	03498a63          	beq	s3,s4,8000469e <create+0xfc>
  if(dirlink(dp, name, ip->inum) < 0)
    8000466e:	40d0                	lw	a2,4(s1)
    80004670:	fb040593          	addi	a1,s0,-80
    80004674:	854a                	mv	a0,s2
    80004676:	fffff097          	auipc	ra,0xfffff
    8000467a:	cdc080e7          	jalr	-804(ra) # 80003352 <dirlink>
    8000467e:	06054b63          	bltz	a0,800046f4 <create+0x152>
  iunlockput(dp);
    80004682:	854a                	mv	a0,s2
    80004684:	fffff097          	auipc	ra,0xfffff
    80004688:	836080e7          	jalr	-1994(ra) # 80002eba <iunlockput>
  return ip;
    8000468c:	b761                	j	80004614 <create+0x72>
    panic("create: ialloc");
    8000468e:	00004517          	auipc	a0,0x4
    80004692:	fda50513          	addi	a0,a0,-38 # 80008668 <syscalls+0x2a0>
    80004696:	00001097          	auipc	ra,0x1
    8000469a:	63a080e7          	jalr	1594(ra) # 80005cd0 <panic>
    dp->nlink++;  // for ".."
    8000469e:	04a95783          	lhu	a5,74(s2)
    800046a2:	2785                	addiw	a5,a5,1
    800046a4:	04f91523          	sh	a5,74(s2)
    iupdate(dp);
    800046a8:	854a                	mv	a0,s2
    800046aa:	ffffe097          	auipc	ra,0xffffe
    800046ae:	4e2080e7          	jalr	1250(ra) # 80002b8c <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800046b2:	40d0                	lw	a2,4(s1)
    800046b4:	00004597          	auipc	a1,0x4
    800046b8:	fc458593          	addi	a1,a1,-60 # 80008678 <syscalls+0x2b0>
    800046bc:	8526                	mv	a0,s1
    800046be:	fffff097          	auipc	ra,0xfffff
    800046c2:	c94080e7          	jalr	-876(ra) # 80003352 <dirlink>
    800046c6:	00054f63          	bltz	a0,800046e4 <create+0x142>
    800046ca:	00492603          	lw	a2,4(s2)
    800046ce:	00004597          	auipc	a1,0x4
    800046d2:	fb258593          	addi	a1,a1,-78 # 80008680 <syscalls+0x2b8>
    800046d6:	8526                	mv	a0,s1
    800046d8:	fffff097          	auipc	ra,0xfffff
    800046dc:	c7a080e7          	jalr	-902(ra) # 80003352 <dirlink>
    800046e0:	f80557e3          	bgez	a0,8000466e <create+0xcc>
      panic("create dots");
    800046e4:	00004517          	auipc	a0,0x4
    800046e8:	fa450513          	addi	a0,a0,-92 # 80008688 <syscalls+0x2c0>
    800046ec:	00001097          	auipc	ra,0x1
    800046f0:	5e4080e7          	jalr	1508(ra) # 80005cd0 <panic>
    panic("create: dirlink");
    800046f4:	00004517          	auipc	a0,0x4
    800046f8:	fa450513          	addi	a0,a0,-92 # 80008698 <syscalls+0x2d0>
    800046fc:	00001097          	auipc	ra,0x1
    80004700:	5d4080e7          	jalr	1492(ra) # 80005cd0 <panic>
    return 0;
    80004704:	84aa                	mv	s1,a0
    80004706:	b739                	j	80004614 <create+0x72>

0000000080004708 <sys_dup>:
{
    80004708:	7179                	addi	sp,sp,-48
    8000470a:	f406                	sd	ra,40(sp)
    8000470c:	f022                	sd	s0,32(sp)
    8000470e:	ec26                	sd	s1,24(sp)
    80004710:	e84a                	sd	s2,16(sp)
    80004712:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004714:	fd840613          	addi	a2,s0,-40
    80004718:	4581                	li	a1,0
    8000471a:	4501                	li	a0,0
    8000471c:	00000097          	auipc	ra,0x0
    80004720:	ddc080e7          	jalr	-548(ra) # 800044f8 <argfd>
    return -1;
    80004724:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004726:	02054363          	bltz	a0,8000474c <sys_dup+0x44>
  if((fd=fdalloc(f)) < 0)
    8000472a:	fd843903          	ld	s2,-40(s0)
    8000472e:	854a                	mv	a0,s2
    80004730:	00000097          	auipc	ra,0x0
    80004734:	e30080e7          	jalr	-464(ra) # 80004560 <fdalloc>
    80004738:	84aa                	mv	s1,a0
    return -1;
    8000473a:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    8000473c:	00054863          	bltz	a0,8000474c <sys_dup+0x44>
  filedup(f);
    80004740:	854a                	mv	a0,s2
    80004742:	fffff097          	auipc	ra,0xfffff
    80004746:	368080e7          	jalr	872(ra) # 80003aaa <filedup>
  return fd;
    8000474a:	87a6                	mv	a5,s1
}
    8000474c:	853e                	mv	a0,a5
    8000474e:	70a2                	ld	ra,40(sp)
    80004750:	7402                	ld	s0,32(sp)
    80004752:	64e2                	ld	s1,24(sp)
    80004754:	6942                	ld	s2,16(sp)
    80004756:	6145                	addi	sp,sp,48
    80004758:	8082                	ret

000000008000475a <sys_read>:
{
    8000475a:	7179                	addi	sp,sp,-48
    8000475c:	f406                	sd	ra,40(sp)
    8000475e:	f022                	sd	s0,32(sp)
    80004760:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80004762:	fe840613          	addi	a2,s0,-24
    80004766:	4581                	li	a1,0
    80004768:	4501                	li	a0,0
    8000476a:	00000097          	auipc	ra,0x0
    8000476e:	d8e080e7          	jalr	-626(ra) # 800044f8 <argfd>
    return -1;
    80004772:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80004774:	04054163          	bltz	a0,800047b6 <sys_read+0x5c>
    80004778:	fe440593          	addi	a1,s0,-28
    8000477c:	4509                	li	a0,2
    8000477e:	ffffe097          	auipc	ra,0xffffe
    80004782:	968080e7          	jalr	-1688(ra) # 800020e6 <argint>
    return -1;
    80004786:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80004788:	02054763          	bltz	a0,800047b6 <sys_read+0x5c>
    8000478c:	fd840593          	addi	a1,s0,-40
    80004790:	4505                	li	a0,1
    80004792:	ffffe097          	auipc	ra,0xffffe
    80004796:	976080e7          	jalr	-1674(ra) # 80002108 <argaddr>
    return -1;
    8000479a:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000479c:	00054d63          	bltz	a0,800047b6 <sys_read+0x5c>
  return fileread(f, p, n);
    800047a0:	fe442603          	lw	a2,-28(s0)
    800047a4:	fd843583          	ld	a1,-40(s0)
    800047a8:	fe843503          	ld	a0,-24(s0)
    800047ac:	fffff097          	auipc	ra,0xfffff
    800047b0:	48a080e7          	jalr	1162(ra) # 80003c36 <fileread>
    800047b4:	87aa                	mv	a5,a0
}
    800047b6:	853e                	mv	a0,a5
    800047b8:	70a2                	ld	ra,40(sp)
    800047ba:	7402                	ld	s0,32(sp)
    800047bc:	6145                	addi	sp,sp,48
    800047be:	8082                	ret

00000000800047c0 <sys_write>:
{
    800047c0:	7179                	addi	sp,sp,-48
    800047c2:	f406                	sd	ra,40(sp)
    800047c4:	f022                	sd	s0,32(sp)
    800047c6:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800047c8:	fe840613          	addi	a2,s0,-24
    800047cc:	4581                	li	a1,0
    800047ce:	4501                	li	a0,0
    800047d0:	00000097          	auipc	ra,0x0
    800047d4:	d28080e7          	jalr	-728(ra) # 800044f8 <argfd>
    return -1;
    800047d8:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800047da:	04054163          	bltz	a0,8000481c <sys_write+0x5c>
    800047de:	fe440593          	addi	a1,s0,-28
    800047e2:	4509                	li	a0,2
    800047e4:	ffffe097          	auipc	ra,0xffffe
    800047e8:	902080e7          	jalr	-1790(ra) # 800020e6 <argint>
    return -1;
    800047ec:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800047ee:	02054763          	bltz	a0,8000481c <sys_write+0x5c>
    800047f2:	fd840593          	addi	a1,s0,-40
    800047f6:	4505                	li	a0,1
    800047f8:	ffffe097          	auipc	ra,0xffffe
    800047fc:	910080e7          	jalr	-1776(ra) # 80002108 <argaddr>
    return -1;
    80004800:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80004802:	00054d63          	bltz	a0,8000481c <sys_write+0x5c>
  return filewrite(f, p, n);
    80004806:	fe442603          	lw	a2,-28(s0)
    8000480a:	fd843583          	ld	a1,-40(s0)
    8000480e:	fe843503          	ld	a0,-24(s0)
    80004812:	fffff097          	auipc	ra,0xfffff
    80004816:	4e6080e7          	jalr	1254(ra) # 80003cf8 <filewrite>
    8000481a:	87aa                	mv	a5,a0
}
    8000481c:	853e                	mv	a0,a5
    8000481e:	70a2                	ld	ra,40(sp)
    80004820:	7402                	ld	s0,32(sp)
    80004822:	6145                	addi	sp,sp,48
    80004824:	8082                	ret

0000000080004826 <sys_close>:
{
    80004826:	1101                	addi	sp,sp,-32
    80004828:	ec06                	sd	ra,24(sp)
    8000482a:	e822                	sd	s0,16(sp)
    8000482c:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    8000482e:	fe040613          	addi	a2,s0,-32
    80004832:	fec40593          	addi	a1,s0,-20
    80004836:	4501                	li	a0,0
    80004838:	00000097          	auipc	ra,0x0
    8000483c:	cc0080e7          	jalr	-832(ra) # 800044f8 <argfd>
    return -1;
    80004840:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004842:	02054463          	bltz	a0,8000486a <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    80004846:	ffffc097          	auipc	ra,0xffffc
    8000484a:	7a2080e7          	jalr	1954(ra) # 80000fe8 <myproc>
    8000484e:	fec42783          	lw	a5,-20(s0)
    80004852:	07e9                	addi	a5,a5,26
    80004854:	078e                	slli	a5,a5,0x3
    80004856:	953e                	add	a0,a0,a5
    80004858:	00053023          	sd	zero,0(a0)
  fileclose(f);
    8000485c:	fe043503          	ld	a0,-32(s0)
    80004860:	fffff097          	auipc	ra,0xfffff
    80004864:	29c080e7          	jalr	668(ra) # 80003afc <fileclose>
  return 0;
    80004868:	4781                	li	a5,0
}
    8000486a:	853e                	mv	a0,a5
    8000486c:	60e2                	ld	ra,24(sp)
    8000486e:	6442                	ld	s0,16(sp)
    80004870:	6105                	addi	sp,sp,32
    80004872:	8082                	ret

0000000080004874 <sys_fstat>:
{
    80004874:	1101                	addi	sp,sp,-32
    80004876:	ec06                	sd	ra,24(sp)
    80004878:	e822                	sd	s0,16(sp)
    8000487a:	1000                	addi	s0,sp,32
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    8000487c:	fe840613          	addi	a2,s0,-24
    80004880:	4581                	li	a1,0
    80004882:	4501                	li	a0,0
    80004884:	00000097          	auipc	ra,0x0
    80004888:	c74080e7          	jalr	-908(ra) # 800044f8 <argfd>
    return -1;
    8000488c:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    8000488e:	02054563          	bltz	a0,800048b8 <sys_fstat+0x44>
    80004892:	fe040593          	addi	a1,s0,-32
    80004896:	4505                	li	a0,1
    80004898:	ffffe097          	auipc	ra,0xffffe
    8000489c:	870080e7          	jalr	-1936(ra) # 80002108 <argaddr>
    return -1;
    800048a0:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800048a2:	00054b63          	bltz	a0,800048b8 <sys_fstat+0x44>
  return filestat(f, st);
    800048a6:	fe043583          	ld	a1,-32(s0)
    800048aa:	fe843503          	ld	a0,-24(s0)
    800048ae:	fffff097          	auipc	ra,0xfffff
    800048b2:	316080e7          	jalr	790(ra) # 80003bc4 <filestat>
    800048b6:	87aa                	mv	a5,a0
}
    800048b8:	853e                	mv	a0,a5
    800048ba:	60e2                	ld	ra,24(sp)
    800048bc:	6442                	ld	s0,16(sp)
    800048be:	6105                	addi	sp,sp,32
    800048c0:	8082                	ret

00000000800048c2 <sys_link>:
{
    800048c2:	7169                	addi	sp,sp,-304
    800048c4:	f606                	sd	ra,296(sp)
    800048c6:	f222                	sd	s0,288(sp)
    800048c8:	ee26                	sd	s1,280(sp)
    800048ca:	ea4a                	sd	s2,272(sp)
    800048cc:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800048ce:	08000613          	li	a2,128
    800048d2:	ed040593          	addi	a1,s0,-304
    800048d6:	4501                	li	a0,0
    800048d8:	ffffe097          	auipc	ra,0xffffe
    800048dc:	852080e7          	jalr	-1966(ra) # 8000212a <argstr>
    return -1;
    800048e0:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800048e2:	10054e63          	bltz	a0,800049fe <sys_link+0x13c>
    800048e6:	08000613          	li	a2,128
    800048ea:	f5040593          	addi	a1,s0,-176
    800048ee:	4505                	li	a0,1
    800048f0:	ffffe097          	auipc	ra,0xffffe
    800048f4:	83a080e7          	jalr	-1990(ra) # 8000212a <argstr>
    return -1;
    800048f8:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800048fa:	10054263          	bltz	a0,800049fe <sys_link+0x13c>
  begin_op();
    800048fe:	fffff097          	auipc	ra,0xfffff
    80004902:	d36080e7          	jalr	-714(ra) # 80003634 <begin_op>
  if((ip = namei(old)) == 0){
    80004906:	ed040513          	addi	a0,s0,-304
    8000490a:	fffff097          	auipc	ra,0xfffff
    8000490e:	b0a080e7          	jalr	-1270(ra) # 80003414 <namei>
    80004912:	84aa                	mv	s1,a0
    80004914:	c551                	beqz	a0,800049a0 <sys_link+0xde>
  ilock(ip);
    80004916:	ffffe097          	auipc	ra,0xffffe
    8000491a:	342080e7          	jalr	834(ra) # 80002c58 <ilock>
  if(ip->type == T_DIR){
    8000491e:	04449703          	lh	a4,68(s1)
    80004922:	4785                	li	a5,1
    80004924:	08f70463          	beq	a4,a5,800049ac <sys_link+0xea>
  ip->nlink++;
    80004928:	04a4d783          	lhu	a5,74(s1)
    8000492c:	2785                	addiw	a5,a5,1
    8000492e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004932:	8526                	mv	a0,s1
    80004934:	ffffe097          	auipc	ra,0xffffe
    80004938:	258080e7          	jalr	600(ra) # 80002b8c <iupdate>
  iunlock(ip);
    8000493c:	8526                	mv	a0,s1
    8000493e:	ffffe097          	auipc	ra,0xffffe
    80004942:	3dc080e7          	jalr	988(ra) # 80002d1a <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004946:	fd040593          	addi	a1,s0,-48
    8000494a:	f5040513          	addi	a0,s0,-176
    8000494e:	fffff097          	auipc	ra,0xfffff
    80004952:	ae4080e7          	jalr	-1308(ra) # 80003432 <nameiparent>
    80004956:	892a                	mv	s2,a0
    80004958:	c935                	beqz	a0,800049cc <sys_link+0x10a>
  ilock(dp);
    8000495a:	ffffe097          	auipc	ra,0xffffe
    8000495e:	2fe080e7          	jalr	766(ra) # 80002c58 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004962:	00092703          	lw	a4,0(s2)
    80004966:	409c                	lw	a5,0(s1)
    80004968:	04f71d63          	bne	a4,a5,800049c2 <sys_link+0x100>
    8000496c:	40d0                	lw	a2,4(s1)
    8000496e:	fd040593          	addi	a1,s0,-48
    80004972:	854a                	mv	a0,s2
    80004974:	fffff097          	auipc	ra,0xfffff
    80004978:	9de080e7          	jalr	-1570(ra) # 80003352 <dirlink>
    8000497c:	04054363          	bltz	a0,800049c2 <sys_link+0x100>
  iunlockput(dp);
    80004980:	854a                	mv	a0,s2
    80004982:	ffffe097          	auipc	ra,0xffffe
    80004986:	538080e7          	jalr	1336(ra) # 80002eba <iunlockput>
  iput(ip);
    8000498a:	8526                	mv	a0,s1
    8000498c:	ffffe097          	auipc	ra,0xffffe
    80004990:	486080e7          	jalr	1158(ra) # 80002e12 <iput>
  end_op();
    80004994:	fffff097          	auipc	ra,0xfffff
    80004998:	d1e080e7          	jalr	-738(ra) # 800036b2 <end_op>
  return 0;
    8000499c:	4781                	li	a5,0
    8000499e:	a085                	j	800049fe <sys_link+0x13c>
    end_op();
    800049a0:	fffff097          	auipc	ra,0xfffff
    800049a4:	d12080e7          	jalr	-750(ra) # 800036b2 <end_op>
    return -1;
    800049a8:	57fd                	li	a5,-1
    800049aa:	a891                	j	800049fe <sys_link+0x13c>
    iunlockput(ip);
    800049ac:	8526                	mv	a0,s1
    800049ae:	ffffe097          	auipc	ra,0xffffe
    800049b2:	50c080e7          	jalr	1292(ra) # 80002eba <iunlockput>
    end_op();
    800049b6:	fffff097          	auipc	ra,0xfffff
    800049ba:	cfc080e7          	jalr	-772(ra) # 800036b2 <end_op>
    return -1;
    800049be:	57fd                	li	a5,-1
    800049c0:	a83d                	j	800049fe <sys_link+0x13c>
    iunlockput(dp);
    800049c2:	854a                	mv	a0,s2
    800049c4:	ffffe097          	auipc	ra,0xffffe
    800049c8:	4f6080e7          	jalr	1270(ra) # 80002eba <iunlockput>
  ilock(ip);
    800049cc:	8526                	mv	a0,s1
    800049ce:	ffffe097          	auipc	ra,0xffffe
    800049d2:	28a080e7          	jalr	650(ra) # 80002c58 <ilock>
  ip->nlink--;
    800049d6:	04a4d783          	lhu	a5,74(s1)
    800049da:	37fd                	addiw	a5,a5,-1
    800049dc:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800049e0:	8526                	mv	a0,s1
    800049e2:	ffffe097          	auipc	ra,0xffffe
    800049e6:	1aa080e7          	jalr	426(ra) # 80002b8c <iupdate>
  iunlockput(ip);
    800049ea:	8526                	mv	a0,s1
    800049ec:	ffffe097          	auipc	ra,0xffffe
    800049f0:	4ce080e7          	jalr	1230(ra) # 80002eba <iunlockput>
  end_op();
    800049f4:	fffff097          	auipc	ra,0xfffff
    800049f8:	cbe080e7          	jalr	-834(ra) # 800036b2 <end_op>
  return -1;
    800049fc:	57fd                	li	a5,-1
}
    800049fe:	853e                	mv	a0,a5
    80004a00:	70b2                	ld	ra,296(sp)
    80004a02:	7412                	ld	s0,288(sp)
    80004a04:	64f2                	ld	s1,280(sp)
    80004a06:	6952                	ld	s2,272(sp)
    80004a08:	6155                	addi	sp,sp,304
    80004a0a:	8082                	ret

0000000080004a0c <sys_unlink>:
{
    80004a0c:	7151                	addi	sp,sp,-240
    80004a0e:	f586                	sd	ra,232(sp)
    80004a10:	f1a2                	sd	s0,224(sp)
    80004a12:	eda6                	sd	s1,216(sp)
    80004a14:	e9ca                	sd	s2,208(sp)
    80004a16:	e5ce                	sd	s3,200(sp)
    80004a18:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004a1a:	08000613          	li	a2,128
    80004a1e:	f3040593          	addi	a1,s0,-208
    80004a22:	4501                	li	a0,0
    80004a24:	ffffd097          	auipc	ra,0xffffd
    80004a28:	706080e7          	jalr	1798(ra) # 8000212a <argstr>
    80004a2c:	18054163          	bltz	a0,80004bae <sys_unlink+0x1a2>
  begin_op();
    80004a30:	fffff097          	auipc	ra,0xfffff
    80004a34:	c04080e7          	jalr	-1020(ra) # 80003634 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004a38:	fb040593          	addi	a1,s0,-80
    80004a3c:	f3040513          	addi	a0,s0,-208
    80004a40:	fffff097          	auipc	ra,0xfffff
    80004a44:	9f2080e7          	jalr	-1550(ra) # 80003432 <nameiparent>
    80004a48:	84aa                	mv	s1,a0
    80004a4a:	c979                	beqz	a0,80004b20 <sys_unlink+0x114>
  ilock(dp);
    80004a4c:	ffffe097          	auipc	ra,0xffffe
    80004a50:	20c080e7          	jalr	524(ra) # 80002c58 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004a54:	00004597          	auipc	a1,0x4
    80004a58:	c2458593          	addi	a1,a1,-988 # 80008678 <syscalls+0x2b0>
    80004a5c:	fb040513          	addi	a0,s0,-80
    80004a60:	ffffe097          	auipc	ra,0xffffe
    80004a64:	6c2080e7          	jalr	1730(ra) # 80003122 <namecmp>
    80004a68:	14050a63          	beqz	a0,80004bbc <sys_unlink+0x1b0>
    80004a6c:	00004597          	auipc	a1,0x4
    80004a70:	c1458593          	addi	a1,a1,-1004 # 80008680 <syscalls+0x2b8>
    80004a74:	fb040513          	addi	a0,s0,-80
    80004a78:	ffffe097          	auipc	ra,0xffffe
    80004a7c:	6aa080e7          	jalr	1706(ra) # 80003122 <namecmp>
    80004a80:	12050e63          	beqz	a0,80004bbc <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004a84:	f2c40613          	addi	a2,s0,-212
    80004a88:	fb040593          	addi	a1,s0,-80
    80004a8c:	8526                	mv	a0,s1
    80004a8e:	ffffe097          	auipc	ra,0xffffe
    80004a92:	6ae080e7          	jalr	1710(ra) # 8000313c <dirlookup>
    80004a96:	892a                	mv	s2,a0
    80004a98:	12050263          	beqz	a0,80004bbc <sys_unlink+0x1b0>
  ilock(ip);
    80004a9c:	ffffe097          	auipc	ra,0xffffe
    80004aa0:	1bc080e7          	jalr	444(ra) # 80002c58 <ilock>
  if(ip->nlink < 1)
    80004aa4:	04a91783          	lh	a5,74(s2)
    80004aa8:	08f05263          	blez	a5,80004b2c <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004aac:	04491703          	lh	a4,68(s2)
    80004ab0:	4785                	li	a5,1
    80004ab2:	08f70563          	beq	a4,a5,80004b3c <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    80004ab6:	4641                	li	a2,16
    80004ab8:	4581                	li	a1,0
    80004aba:	fc040513          	addi	a0,s0,-64
    80004abe:	ffffc097          	auipc	ra,0xffffc
    80004ac2:	83c080e7          	jalr	-1988(ra) # 800002fa <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004ac6:	4741                	li	a4,16
    80004ac8:	f2c42683          	lw	a3,-212(s0)
    80004acc:	fc040613          	addi	a2,s0,-64
    80004ad0:	4581                	li	a1,0
    80004ad2:	8526                	mv	a0,s1
    80004ad4:	ffffe097          	auipc	ra,0xffffe
    80004ad8:	530080e7          	jalr	1328(ra) # 80003004 <writei>
    80004adc:	47c1                	li	a5,16
    80004ade:	0af51563          	bne	a0,a5,80004b88 <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    80004ae2:	04491703          	lh	a4,68(s2)
    80004ae6:	4785                	li	a5,1
    80004ae8:	0af70863          	beq	a4,a5,80004b98 <sys_unlink+0x18c>
  iunlockput(dp);
    80004aec:	8526                	mv	a0,s1
    80004aee:	ffffe097          	auipc	ra,0xffffe
    80004af2:	3cc080e7          	jalr	972(ra) # 80002eba <iunlockput>
  ip->nlink--;
    80004af6:	04a95783          	lhu	a5,74(s2)
    80004afa:	37fd                	addiw	a5,a5,-1
    80004afc:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004b00:	854a                	mv	a0,s2
    80004b02:	ffffe097          	auipc	ra,0xffffe
    80004b06:	08a080e7          	jalr	138(ra) # 80002b8c <iupdate>
  iunlockput(ip);
    80004b0a:	854a                	mv	a0,s2
    80004b0c:	ffffe097          	auipc	ra,0xffffe
    80004b10:	3ae080e7          	jalr	942(ra) # 80002eba <iunlockput>
  end_op();
    80004b14:	fffff097          	auipc	ra,0xfffff
    80004b18:	b9e080e7          	jalr	-1122(ra) # 800036b2 <end_op>
  return 0;
    80004b1c:	4501                	li	a0,0
    80004b1e:	a84d                	j	80004bd0 <sys_unlink+0x1c4>
    end_op();
    80004b20:	fffff097          	auipc	ra,0xfffff
    80004b24:	b92080e7          	jalr	-1134(ra) # 800036b2 <end_op>
    return -1;
    80004b28:	557d                	li	a0,-1
    80004b2a:	a05d                	j	80004bd0 <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    80004b2c:	00004517          	auipc	a0,0x4
    80004b30:	b7c50513          	addi	a0,a0,-1156 # 800086a8 <syscalls+0x2e0>
    80004b34:	00001097          	auipc	ra,0x1
    80004b38:	19c080e7          	jalr	412(ra) # 80005cd0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004b3c:	04c92703          	lw	a4,76(s2)
    80004b40:	02000793          	li	a5,32
    80004b44:	f6e7f9e3          	bgeu	a5,a4,80004ab6 <sys_unlink+0xaa>
    80004b48:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004b4c:	4741                	li	a4,16
    80004b4e:	86ce                	mv	a3,s3
    80004b50:	f1840613          	addi	a2,s0,-232
    80004b54:	4581                	li	a1,0
    80004b56:	854a                	mv	a0,s2
    80004b58:	ffffe097          	auipc	ra,0xffffe
    80004b5c:	3b4080e7          	jalr	948(ra) # 80002f0c <readi>
    80004b60:	47c1                	li	a5,16
    80004b62:	00f51b63          	bne	a0,a5,80004b78 <sys_unlink+0x16c>
    if(de.inum != 0)
    80004b66:	f1845783          	lhu	a5,-232(s0)
    80004b6a:	e7a1                	bnez	a5,80004bb2 <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004b6c:	29c1                	addiw	s3,s3,16
    80004b6e:	04c92783          	lw	a5,76(s2)
    80004b72:	fcf9ede3          	bltu	s3,a5,80004b4c <sys_unlink+0x140>
    80004b76:	b781                	j	80004ab6 <sys_unlink+0xaa>
      panic("isdirempty: readi");
    80004b78:	00004517          	auipc	a0,0x4
    80004b7c:	b4850513          	addi	a0,a0,-1208 # 800086c0 <syscalls+0x2f8>
    80004b80:	00001097          	auipc	ra,0x1
    80004b84:	150080e7          	jalr	336(ra) # 80005cd0 <panic>
    panic("unlink: writei");
    80004b88:	00004517          	auipc	a0,0x4
    80004b8c:	b5050513          	addi	a0,a0,-1200 # 800086d8 <syscalls+0x310>
    80004b90:	00001097          	auipc	ra,0x1
    80004b94:	140080e7          	jalr	320(ra) # 80005cd0 <panic>
    dp->nlink--;
    80004b98:	04a4d783          	lhu	a5,74(s1)
    80004b9c:	37fd                	addiw	a5,a5,-1
    80004b9e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004ba2:	8526                	mv	a0,s1
    80004ba4:	ffffe097          	auipc	ra,0xffffe
    80004ba8:	fe8080e7          	jalr	-24(ra) # 80002b8c <iupdate>
    80004bac:	b781                	j	80004aec <sys_unlink+0xe0>
    return -1;
    80004bae:	557d                	li	a0,-1
    80004bb0:	a005                	j	80004bd0 <sys_unlink+0x1c4>
    iunlockput(ip);
    80004bb2:	854a                	mv	a0,s2
    80004bb4:	ffffe097          	auipc	ra,0xffffe
    80004bb8:	306080e7          	jalr	774(ra) # 80002eba <iunlockput>
  iunlockput(dp);
    80004bbc:	8526                	mv	a0,s1
    80004bbe:	ffffe097          	auipc	ra,0xffffe
    80004bc2:	2fc080e7          	jalr	764(ra) # 80002eba <iunlockput>
  end_op();
    80004bc6:	fffff097          	auipc	ra,0xfffff
    80004bca:	aec080e7          	jalr	-1300(ra) # 800036b2 <end_op>
  return -1;
    80004bce:	557d                	li	a0,-1
}
    80004bd0:	70ae                	ld	ra,232(sp)
    80004bd2:	740e                	ld	s0,224(sp)
    80004bd4:	64ee                	ld	s1,216(sp)
    80004bd6:	694e                	ld	s2,208(sp)
    80004bd8:	69ae                	ld	s3,200(sp)
    80004bda:	616d                	addi	sp,sp,240
    80004bdc:	8082                	ret

0000000080004bde <sys_open>:

uint64
sys_open(void)
{
    80004bde:	7131                	addi	sp,sp,-192
    80004be0:	fd06                	sd	ra,184(sp)
    80004be2:	f922                	sd	s0,176(sp)
    80004be4:	f526                	sd	s1,168(sp)
    80004be6:	f14a                	sd	s2,160(sp)
    80004be8:	ed4e                	sd	s3,152(sp)
    80004bea:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80004bec:	08000613          	li	a2,128
    80004bf0:	f5040593          	addi	a1,s0,-176
    80004bf4:	4501                	li	a0,0
    80004bf6:	ffffd097          	auipc	ra,0xffffd
    80004bfa:	534080e7          	jalr	1332(ra) # 8000212a <argstr>
    return -1;
    80004bfe:	54fd                	li	s1,-1
  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80004c00:	0c054163          	bltz	a0,80004cc2 <sys_open+0xe4>
    80004c04:	f4c40593          	addi	a1,s0,-180
    80004c08:	4505                	li	a0,1
    80004c0a:	ffffd097          	auipc	ra,0xffffd
    80004c0e:	4dc080e7          	jalr	1244(ra) # 800020e6 <argint>
    80004c12:	0a054863          	bltz	a0,80004cc2 <sys_open+0xe4>

  begin_op();
    80004c16:	fffff097          	auipc	ra,0xfffff
    80004c1a:	a1e080e7          	jalr	-1506(ra) # 80003634 <begin_op>

  if(omode & O_CREATE){
    80004c1e:	f4c42783          	lw	a5,-180(s0)
    80004c22:	2007f793          	andi	a5,a5,512
    80004c26:	cbdd                	beqz	a5,80004cdc <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    80004c28:	4681                	li	a3,0
    80004c2a:	4601                	li	a2,0
    80004c2c:	4589                	li	a1,2
    80004c2e:	f5040513          	addi	a0,s0,-176
    80004c32:	00000097          	auipc	ra,0x0
    80004c36:	970080e7          	jalr	-1680(ra) # 800045a2 <create>
    80004c3a:	892a                	mv	s2,a0
    if(ip == 0){
    80004c3c:	c959                	beqz	a0,80004cd2 <sys_open+0xf4>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80004c3e:	04491703          	lh	a4,68(s2)
    80004c42:	478d                	li	a5,3
    80004c44:	00f71763          	bne	a4,a5,80004c52 <sys_open+0x74>
    80004c48:	04695703          	lhu	a4,70(s2)
    80004c4c:	47a5                	li	a5,9
    80004c4e:	0ce7ec63          	bltu	a5,a4,80004d26 <sys_open+0x148>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004c52:	fffff097          	auipc	ra,0xfffff
    80004c56:	dee080e7          	jalr	-530(ra) # 80003a40 <filealloc>
    80004c5a:	89aa                	mv	s3,a0
    80004c5c:	10050263          	beqz	a0,80004d60 <sys_open+0x182>
    80004c60:	00000097          	auipc	ra,0x0
    80004c64:	900080e7          	jalr	-1792(ra) # 80004560 <fdalloc>
    80004c68:	84aa                	mv	s1,a0
    80004c6a:	0e054663          	bltz	a0,80004d56 <sys_open+0x178>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80004c6e:	04491703          	lh	a4,68(s2)
    80004c72:	478d                	li	a5,3
    80004c74:	0cf70463          	beq	a4,a5,80004d3c <sys_open+0x15e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004c78:	4789                	li	a5,2
    80004c7a:	00f9a023          	sw	a5,0(s3)
    f->off = 0;
    80004c7e:	0209a023          	sw	zero,32(s3)
  }
  f->ip = ip;
    80004c82:	0129bc23          	sd	s2,24(s3)
  f->readable = !(omode & O_WRONLY);
    80004c86:	f4c42783          	lw	a5,-180(s0)
    80004c8a:	0017c713          	xori	a4,a5,1
    80004c8e:	8b05                	andi	a4,a4,1
    80004c90:	00e98423          	sb	a4,8(s3)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80004c94:	0037f713          	andi	a4,a5,3
    80004c98:	00e03733          	snez	a4,a4
    80004c9c:	00e984a3          	sb	a4,9(s3)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80004ca0:	4007f793          	andi	a5,a5,1024
    80004ca4:	c791                	beqz	a5,80004cb0 <sys_open+0xd2>
    80004ca6:	04491703          	lh	a4,68(s2)
    80004caa:	4789                	li	a5,2
    80004cac:	08f70f63          	beq	a4,a5,80004d4a <sys_open+0x16c>
    itrunc(ip);
  }

  iunlock(ip);
    80004cb0:	854a                	mv	a0,s2
    80004cb2:	ffffe097          	auipc	ra,0xffffe
    80004cb6:	068080e7          	jalr	104(ra) # 80002d1a <iunlock>
  end_op();
    80004cba:	fffff097          	auipc	ra,0xfffff
    80004cbe:	9f8080e7          	jalr	-1544(ra) # 800036b2 <end_op>

  return fd;
}
    80004cc2:	8526                	mv	a0,s1
    80004cc4:	70ea                	ld	ra,184(sp)
    80004cc6:	744a                	ld	s0,176(sp)
    80004cc8:	74aa                	ld	s1,168(sp)
    80004cca:	790a                	ld	s2,160(sp)
    80004ccc:	69ea                	ld	s3,152(sp)
    80004cce:	6129                	addi	sp,sp,192
    80004cd0:	8082                	ret
      end_op();
    80004cd2:	fffff097          	auipc	ra,0xfffff
    80004cd6:	9e0080e7          	jalr	-1568(ra) # 800036b2 <end_op>
      return -1;
    80004cda:	b7e5                	j	80004cc2 <sys_open+0xe4>
    if((ip = namei(path)) == 0){
    80004cdc:	f5040513          	addi	a0,s0,-176
    80004ce0:	ffffe097          	auipc	ra,0xffffe
    80004ce4:	734080e7          	jalr	1844(ra) # 80003414 <namei>
    80004ce8:	892a                	mv	s2,a0
    80004cea:	c905                	beqz	a0,80004d1a <sys_open+0x13c>
    ilock(ip);
    80004cec:	ffffe097          	auipc	ra,0xffffe
    80004cf0:	f6c080e7          	jalr	-148(ra) # 80002c58 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80004cf4:	04491703          	lh	a4,68(s2)
    80004cf8:	4785                	li	a5,1
    80004cfa:	f4f712e3          	bne	a4,a5,80004c3e <sys_open+0x60>
    80004cfe:	f4c42783          	lw	a5,-180(s0)
    80004d02:	dba1                	beqz	a5,80004c52 <sys_open+0x74>
      iunlockput(ip);
    80004d04:	854a                	mv	a0,s2
    80004d06:	ffffe097          	auipc	ra,0xffffe
    80004d0a:	1b4080e7          	jalr	436(ra) # 80002eba <iunlockput>
      end_op();
    80004d0e:	fffff097          	auipc	ra,0xfffff
    80004d12:	9a4080e7          	jalr	-1628(ra) # 800036b2 <end_op>
      return -1;
    80004d16:	54fd                	li	s1,-1
    80004d18:	b76d                	j	80004cc2 <sys_open+0xe4>
      end_op();
    80004d1a:	fffff097          	auipc	ra,0xfffff
    80004d1e:	998080e7          	jalr	-1640(ra) # 800036b2 <end_op>
      return -1;
    80004d22:	54fd                	li	s1,-1
    80004d24:	bf79                	j	80004cc2 <sys_open+0xe4>
    iunlockput(ip);
    80004d26:	854a                	mv	a0,s2
    80004d28:	ffffe097          	auipc	ra,0xffffe
    80004d2c:	192080e7          	jalr	402(ra) # 80002eba <iunlockput>
    end_op();
    80004d30:	fffff097          	auipc	ra,0xfffff
    80004d34:	982080e7          	jalr	-1662(ra) # 800036b2 <end_op>
    return -1;
    80004d38:	54fd                	li	s1,-1
    80004d3a:	b761                	j	80004cc2 <sys_open+0xe4>
    f->type = FD_DEVICE;
    80004d3c:	00f9a023          	sw	a5,0(s3)
    f->major = ip->major;
    80004d40:	04691783          	lh	a5,70(s2)
    80004d44:	02f99223          	sh	a5,36(s3)
    80004d48:	bf2d                	j	80004c82 <sys_open+0xa4>
    itrunc(ip);
    80004d4a:	854a                	mv	a0,s2
    80004d4c:	ffffe097          	auipc	ra,0xffffe
    80004d50:	01a080e7          	jalr	26(ra) # 80002d66 <itrunc>
    80004d54:	bfb1                	j	80004cb0 <sys_open+0xd2>
      fileclose(f);
    80004d56:	854e                	mv	a0,s3
    80004d58:	fffff097          	auipc	ra,0xfffff
    80004d5c:	da4080e7          	jalr	-604(ra) # 80003afc <fileclose>
    iunlockput(ip);
    80004d60:	854a                	mv	a0,s2
    80004d62:	ffffe097          	auipc	ra,0xffffe
    80004d66:	158080e7          	jalr	344(ra) # 80002eba <iunlockput>
    end_op();
    80004d6a:	fffff097          	auipc	ra,0xfffff
    80004d6e:	948080e7          	jalr	-1720(ra) # 800036b2 <end_op>
    return -1;
    80004d72:	54fd                	li	s1,-1
    80004d74:	b7b9                	j	80004cc2 <sys_open+0xe4>

0000000080004d76 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004d76:	7175                	addi	sp,sp,-144
    80004d78:	e506                	sd	ra,136(sp)
    80004d7a:	e122                	sd	s0,128(sp)
    80004d7c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004d7e:	fffff097          	auipc	ra,0xfffff
    80004d82:	8b6080e7          	jalr	-1866(ra) # 80003634 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80004d86:	08000613          	li	a2,128
    80004d8a:	f7040593          	addi	a1,s0,-144
    80004d8e:	4501                	li	a0,0
    80004d90:	ffffd097          	auipc	ra,0xffffd
    80004d94:	39a080e7          	jalr	922(ra) # 8000212a <argstr>
    80004d98:	02054963          	bltz	a0,80004dca <sys_mkdir+0x54>
    80004d9c:	4681                	li	a3,0
    80004d9e:	4601                	li	a2,0
    80004da0:	4585                	li	a1,1
    80004da2:	f7040513          	addi	a0,s0,-144
    80004da6:	fffff097          	auipc	ra,0xfffff
    80004daa:	7fc080e7          	jalr	2044(ra) # 800045a2 <create>
    80004dae:	cd11                	beqz	a0,80004dca <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004db0:	ffffe097          	auipc	ra,0xffffe
    80004db4:	10a080e7          	jalr	266(ra) # 80002eba <iunlockput>
  end_op();
    80004db8:	fffff097          	auipc	ra,0xfffff
    80004dbc:	8fa080e7          	jalr	-1798(ra) # 800036b2 <end_op>
  return 0;
    80004dc0:	4501                	li	a0,0
}
    80004dc2:	60aa                	ld	ra,136(sp)
    80004dc4:	640a                	ld	s0,128(sp)
    80004dc6:	6149                	addi	sp,sp,144
    80004dc8:	8082                	ret
    end_op();
    80004dca:	fffff097          	auipc	ra,0xfffff
    80004dce:	8e8080e7          	jalr	-1816(ra) # 800036b2 <end_op>
    return -1;
    80004dd2:	557d                	li	a0,-1
    80004dd4:	b7fd                	j	80004dc2 <sys_mkdir+0x4c>

0000000080004dd6 <sys_mknod>:

uint64
sys_mknod(void)
{
    80004dd6:	7135                	addi	sp,sp,-160
    80004dd8:	ed06                	sd	ra,152(sp)
    80004dda:	e922                	sd	s0,144(sp)
    80004ddc:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80004dde:	fffff097          	auipc	ra,0xfffff
    80004de2:	856080e7          	jalr	-1962(ra) # 80003634 <begin_op>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004de6:	08000613          	li	a2,128
    80004dea:	f7040593          	addi	a1,s0,-144
    80004dee:	4501                	li	a0,0
    80004df0:	ffffd097          	auipc	ra,0xffffd
    80004df4:	33a080e7          	jalr	826(ra) # 8000212a <argstr>
    80004df8:	04054a63          	bltz	a0,80004e4c <sys_mknod+0x76>
     argint(1, &major) < 0 ||
    80004dfc:	f6c40593          	addi	a1,s0,-148
    80004e00:	4505                	li	a0,1
    80004e02:	ffffd097          	auipc	ra,0xffffd
    80004e06:	2e4080e7          	jalr	740(ra) # 800020e6 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004e0a:	04054163          	bltz	a0,80004e4c <sys_mknod+0x76>
     argint(2, &minor) < 0 ||
    80004e0e:	f6840593          	addi	a1,s0,-152
    80004e12:	4509                	li	a0,2
    80004e14:	ffffd097          	auipc	ra,0xffffd
    80004e18:	2d2080e7          	jalr	722(ra) # 800020e6 <argint>
     argint(1, &major) < 0 ||
    80004e1c:	02054863          	bltz	a0,80004e4c <sys_mknod+0x76>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80004e20:	f6841683          	lh	a3,-152(s0)
    80004e24:	f6c41603          	lh	a2,-148(s0)
    80004e28:	458d                	li	a1,3
    80004e2a:	f7040513          	addi	a0,s0,-144
    80004e2e:	fffff097          	auipc	ra,0xfffff
    80004e32:	774080e7          	jalr	1908(ra) # 800045a2 <create>
     argint(2, &minor) < 0 ||
    80004e36:	c919                	beqz	a0,80004e4c <sys_mknod+0x76>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004e38:	ffffe097          	auipc	ra,0xffffe
    80004e3c:	082080e7          	jalr	130(ra) # 80002eba <iunlockput>
  end_op();
    80004e40:	fffff097          	auipc	ra,0xfffff
    80004e44:	872080e7          	jalr	-1934(ra) # 800036b2 <end_op>
  return 0;
    80004e48:	4501                	li	a0,0
    80004e4a:	a031                	j	80004e56 <sys_mknod+0x80>
    end_op();
    80004e4c:	fffff097          	auipc	ra,0xfffff
    80004e50:	866080e7          	jalr	-1946(ra) # 800036b2 <end_op>
    return -1;
    80004e54:	557d                	li	a0,-1
}
    80004e56:	60ea                	ld	ra,152(sp)
    80004e58:	644a                	ld	s0,144(sp)
    80004e5a:	610d                	addi	sp,sp,160
    80004e5c:	8082                	ret

0000000080004e5e <sys_chdir>:

uint64
sys_chdir(void)
{
    80004e5e:	7135                	addi	sp,sp,-160
    80004e60:	ed06                	sd	ra,152(sp)
    80004e62:	e922                	sd	s0,144(sp)
    80004e64:	e526                	sd	s1,136(sp)
    80004e66:	e14a                	sd	s2,128(sp)
    80004e68:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004e6a:	ffffc097          	auipc	ra,0xffffc
    80004e6e:	17e080e7          	jalr	382(ra) # 80000fe8 <myproc>
    80004e72:	892a                	mv	s2,a0
  
  begin_op();
    80004e74:	ffffe097          	auipc	ra,0xffffe
    80004e78:	7c0080e7          	jalr	1984(ra) # 80003634 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80004e7c:	08000613          	li	a2,128
    80004e80:	f6040593          	addi	a1,s0,-160
    80004e84:	4501                	li	a0,0
    80004e86:	ffffd097          	auipc	ra,0xffffd
    80004e8a:	2a4080e7          	jalr	676(ra) # 8000212a <argstr>
    80004e8e:	04054b63          	bltz	a0,80004ee4 <sys_chdir+0x86>
    80004e92:	f6040513          	addi	a0,s0,-160
    80004e96:	ffffe097          	auipc	ra,0xffffe
    80004e9a:	57e080e7          	jalr	1406(ra) # 80003414 <namei>
    80004e9e:	84aa                	mv	s1,a0
    80004ea0:	c131                	beqz	a0,80004ee4 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80004ea2:	ffffe097          	auipc	ra,0xffffe
    80004ea6:	db6080e7          	jalr	-586(ra) # 80002c58 <ilock>
  if(ip->type != T_DIR){
    80004eaa:	04449703          	lh	a4,68(s1)
    80004eae:	4785                	li	a5,1
    80004eb0:	04f71063          	bne	a4,a5,80004ef0 <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004eb4:	8526                	mv	a0,s1
    80004eb6:	ffffe097          	auipc	ra,0xffffe
    80004eba:	e64080e7          	jalr	-412(ra) # 80002d1a <iunlock>
  iput(p->cwd);
    80004ebe:	15093503          	ld	a0,336(s2)
    80004ec2:	ffffe097          	auipc	ra,0xffffe
    80004ec6:	f50080e7          	jalr	-176(ra) # 80002e12 <iput>
  end_op();
    80004eca:	ffffe097          	auipc	ra,0xffffe
    80004ece:	7e8080e7          	jalr	2024(ra) # 800036b2 <end_op>
  p->cwd = ip;
    80004ed2:	14993823          	sd	s1,336(s2)
  return 0;
    80004ed6:	4501                	li	a0,0
}
    80004ed8:	60ea                	ld	ra,152(sp)
    80004eda:	644a                	ld	s0,144(sp)
    80004edc:	64aa                	ld	s1,136(sp)
    80004ede:	690a                	ld	s2,128(sp)
    80004ee0:	610d                	addi	sp,sp,160
    80004ee2:	8082                	ret
    end_op();
    80004ee4:	ffffe097          	auipc	ra,0xffffe
    80004ee8:	7ce080e7          	jalr	1998(ra) # 800036b2 <end_op>
    return -1;
    80004eec:	557d                	li	a0,-1
    80004eee:	b7ed                	j	80004ed8 <sys_chdir+0x7a>
    iunlockput(ip);
    80004ef0:	8526                	mv	a0,s1
    80004ef2:	ffffe097          	auipc	ra,0xffffe
    80004ef6:	fc8080e7          	jalr	-56(ra) # 80002eba <iunlockput>
    end_op();
    80004efa:	ffffe097          	auipc	ra,0xffffe
    80004efe:	7b8080e7          	jalr	1976(ra) # 800036b2 <end_op>
    return -1;
    80004f02:	557d                	li	a0,-1
    80004f04:	bfd1                	j	80004ed8 <sys_chdir+0x7a>

0000000080004f06 <sys_exec>:

uint64
sys_exec(void)
{
    80004f06:	7145                	addi	sp,sp,-464
    80004f08:	e786                	sd	ra,456(sp)
    80004f0a:	e3a2                	sd	s0,448(sp)
    80004f0c:	ff26                	sd	s1,440(sp)
    80004f0e:	fb4a                	sd	s2,432(sp)
    80004f10:	f74e                	sd	s3,424(sp)
    80004f12:	f352                	sd	s4,416(sp)
    80004f14:	ef56                	sd	s5,408(sp)
    80004f16:	0b80                	addi	s0,sp,464
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80004f18:	08000613          	li	a2,128
    80004f1c:	f4040593          	addi	a1,s0,-192
    80004f20:	4501                	li	a0,0
    80004f22:	ffffd097          	auipc	ra,0xffffd
    80004f26:	208080e7          	jalr	520(ra) # 8000212a <argstr>
    return -1;
    80004f2a:	597d                	li	s2,-1
  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80004f2c:	0c054b63          	bltz	a0,80005002 <sys_exec+0xfc>
    80004f30:	e3840593          	addi	a1,s0,-456
    80004f34:	4505                	li	a0,1
    80004f36:	ffffd097          	auipc	ra,0xffffd
    80004f3a:	1d2080e7          	jalr	466(ra) # 80002108 <argaddr>
    80004f3e:	0c054263          	bltz	a0,80005002 <sys_exec+0xfc>
  }
  memset(argv, 0, sizeof(argv));
    80004f42:	10000613          	li	a2,256
    80004f46:	4581                	li	a1,0
    80004f48:	e4040513          	addi	a0,s0,-448
    80004f4c:	ffffb097          	auipc	ra,0xffffb
    80004f50:	3ae080e7          	jalr	942(ra) # 800002fa <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80004f54:	e4040493          	addi	s1,s0,-448
  memset(argv, 0, sizeof(argv));
    80004f58:	89a6                	mv	s3,s1
    80004f5a:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80004f5c:	02000a13          	li	s4,32
    80004f60:	00090a9b          	sext.w	s5,s2
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80004f64:	00391513          	slli	a0,s2,0x3
    80004f68:	e3040593          	addi	a1,s0,-464
    80004f6c:	e3843783          	ld	a5,-456(s0)
    80004f70:	953e                	add	a0,a0,a5
    80004f72:	ffffd097          	auipc	ra,0xffffd
    80004f76:	0da080e7          	jalr	218(ra) # 8000204c <fetchaddr>
    80004f7a:	02054a63          	bltz	a0,80004fae <sys_exec+0xa8>
      goto bad;
    }
    if(uarg == 0){
    80004f7e:	e3043783          	ld	a5,-464(s0)
    80004f82:	c3b9                	beqz	a5,80004fc8 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80004f84:	ffffb097          	auipc	ra,0xffffb
    80004f88:	1d4080e7          	jalr	468(ra) # 80000158 <kalloc>
    80004f8c:	85aa                	mv	a1,a0
    80004f8e:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80004f92:	cd11                	beqz	a0,80004fae <sys_exec+0xa8>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80004f94:	6605                	lui	a2,0x1
    80004f96:	e3043503          	ld	a0,-464(s0)
    80004f9a:	ffffd097          	auipc	ra,0xffffd
    80004f9e:	104080e7          	jalr	260(ra) # 8000209e <fetchstr>
    80004fa2:	00054663          	bltz	a0,80004fae <sys_exec+0xa8>
    if(i >= NELEM(argv)){
    80004fa6:	0905                	addi	s2,s2,1
    80004fa8:	09a1                	addi	s3,s3,8
    80004faa:	fb491be3          	bne	s2,s4,80004f60 <sys_exec+0x5a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004fae:	f4040913          	addi	s2,s0,-192
    80004fb2:	6088                	ld	a0,0(s1)
    80004fb4:	c531                	beqz	a0,80005000 <sys_exec+0xfa>
    kfree(argv[i]);
    80004fb6:	ffffb097          	auipc	ra,0xffffb
    80004fba:	066080e7          	jalr	102(ra) # 8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004fbe:	04a1                	addi	s1,s1,8
    80004fc0:	ff2499e3          	bne	s1,s2,80004fb2 <sys_exec+0xac>
  return -1;
    80004fc4:	597d                	li	s2,-1
    80004fc6:	a835                	j	80005002 <sys_exec+0xfc>
      argv[i] = 0;
    80004fc8:	0a8e                	slli	s5,s5,0x3
    80004fca:	fc0a8793          	addi	a5,s5,-64 # ffffffffffffefc0 <end+0xffffffff7fdb8d80>
    80004fce:	00878ab3          	add	s5,a5,s0
    80004fd2:	e80ab023          	sd	zero,-384(s5)
  int ret = exec(path, argv);
    80004fd6:	e4040593          	addi	a1,s0,-448
    80004fda:	f4040513          	addi	a0,s0,-192
    80004fde:	fffff097          	auipc	ra,0xfffff
    80004fe2:	172080e7          	jalr	370(ra) # 80004150 <exec>
    80004fe6:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004fe8:	f4040993          	addi	s3,s0,-192
    80004fec:	6088                	ld	a0,0(s1)
    80004fee:	c911                	beqz	a0,80005002 <sys_exec+0xfc>
    kfree(argv[i]);
    80004ff0:	ffffb097          	auipc	ra,0xffffb
    80004ff4:	02c080e7          	jalr	44(ra) # 8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004ff8:	04a1                	addi	s1,s1,8
    80004ffa:	ff3499e3          	bne	s1,s3,80004fec <sys_exec+0xe6>
    80004ffe:	a011                	j	80005002 <sys_exec+0xfc>
  return -1;
    80005000:	597d                	li	s2,-1
}
    80005002:	854a                	mv	a0,s2
    80005004:	60be                	ld	ra,456(sp)
    80005006:	641e                	ld	s0,448(sp)
    80005008:	74fa                	ld	s1,440(sp)
    8000500a:	795a                	ld	s2,432(sp)
    8000500c:	79ba                	ld	s3,424(sp)
    8000500e:	7a1a                	ld	s4,416(sp)
    80005010:	6afa                	ld	s5,408(sp)
    80005012:	6179                	addi	sp,sp,464
    80005014:	8082                	ret

0000000080005016 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005016:	7139                	addi	sp,sp,-64
    80005018:	fc06                	sd	ra,56(sp)
    8000501a:	f822                	sd	s0,48(sp)
    8000501c:	f426                	sd	s1,40(sp)
    8000501e:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005020:	ffffc097          	auipc	ra,0xffffc
    80005024:	fc8080e7          	jalr	-56(ra) # 80000fe8 <myproc>
    80005028:	84aa                	mv	s1,a0

  if(argaddr(0, &fdarray) < 0)
    8000502a:	fd840593          	addi	a1,s0,-40
    8000502e:	4501                	li	a0,0
    80005030:	ffffd097          	auipc	ra,0xffffd
    80005034:	0d8080e7          	jalr	216(ra) # 80002108 <argaddr>
    return -1;
    80005038:	57fd                	li	a5,-1
  if(argaddr(0, &fdarray) < 0)
    8000503a:	0e054063          	bltz	a0,8000511a <sys_pipe+0x104>
  if(pipealloc(&rf, &wf) < 0)
    8000503e:	fc840593          	addi	a1,s0,-56
    80005042:	fd040513          	addi	a0,s0,-48
    80005046:	fffff097          	auipc	ra,0xfffff
    8000504a:	de6080e7          	jalr	-538(ra) # 80003e2c <pipealloc>
    return -1;
    8000504e:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005050:	0c054563          	bltz	a0,8000511a <sys_pipe+0x104>
  fd0 = -1;
    80005054:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005058:	fd043503          	ld	a0,-48(s0)
    8000505c:	fffff097          	auipc	ra,0xfffff
    80005060:	504080e7          	jalr	1284(ra) # 80004560 <fdalloc>
    80005064:	fca42223          	sw	a0,-60(s0)
    80005068:	08054c63          	bltz	a0,80005100 <sys_pipe+0xea>
    8000506c:	fc843503          	ld	a0,-56(s0)
    80005070:	fffff097          	auipc	ra,0xfffff
    80005074:	4f0080e7          	jalr	1264(ra) # 80004560 <fdalloc>
    80005078:	fca42023          	sw	a0,-64(s0)
    8000507c:	06054963          	bltz	a0,800050ee <sys_pipe+0xd8>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005080:	4691                	li	a3,4
    80005082:	fc440613          	addi	a2,s0,-60
    80005086:	fd843583          	ld	a1,-40(s0)
    8000508a:	68a8                	ld	a0,80(s1)
    8000508c:	ffffc097          	auipc	ra,0xffffc
    80005090:	c0a080e7          	jalr	-1014(ra) # 80000c96 <copyout>
    80005094:	02054063          	bltz	a0,800050b4 <sys_pipe+0x9e>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005098:	4691                	li	a3,4
    8000509a:	fc040613          	addi	a2,s0,-64
    8000509e:	fd843583          	ld	a1,-40(s0)
    800050a2:	0591                	addi	a1,a1,4
    800050a4:	68a8                	ld	a0,80(s1)
    800050a6:	ffffc097          	auipc	ra,0xffffc
    800050aa:	bf0080e7          	jalr	-1040(ra) # 80000c96 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800050ae:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800050b0:	06055563          	bgez	a0,8000511a <sys_pipe+0x104>
    p->ofile[fd0] = 0;
    800050b4:	fc442783          	lw	a5,-60(s0)
    800050b8:	07e9                	addi	a5,a5,26
    800050ba:	078e                	slli	a5,a5,0x3
    800050bc:	97a6                	add	a5,a5,s1
    800050be:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800050c2:	fc042783          	lw	a5,-64(s0)
    800050c6:	07e9                	addi	a5,a5,26
    800050c8:	078e                	slli	a5,a5,0x3
    800050ca:	00f48533          	add	a0,s1,a5
    800050ce:	00053023          	sd	zero,0(a0)
    fileclose(rf);
    800050d2:	fd043503          	ld	a0,-48(s0)
    800050d6:	fffff097          	auipc	ra,0xfffff
    800050da:	a26080e7          	jalr	-1498(ra) # 80003afc <fileclose>
    fileclose(wf);
    800050de:	fc843503          	ld	a0,-56(s0)
    800050e2:	fffff097          	auipc	ra,0xfffff
    800050e6:	a1a080e7          	jalr	-1510(ra) # 80003afc <fileclose>
    return -1;
    800050ea:	57fd                	li	a5,-1
    800050ec:	a03d                	j	8000511a <sys_pipe+0x104>
    if(fd0 >= 0)
    800050ee:	fc442783          	lw	a5,-60(s0)
    800050f2:	0007c763          	bltz	a5,80005100 <sys_pipe+0xea>
      p->ofile[fd0] = 0;
    800050f6:	07e9                	addi	a5,a5,26
    800050f8:	078e                	slli	a5,a5,0x3
    800050fa:	97a6                	add	a5,a5,s1
    800050fc:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005100:	fd043503          	ld	a0,-48(s0)
    80005104:	fffff097          	auipc	ra,0xfffff
    80005108:	9f8080e7          	jalr	-1544(ra) # 80003afc <fileclose>
    fileclose(wf);
    8000510c:	fc843503          	ld	a0,-56(s0)
    80005110:	fffff097          	auipc	ra,0xfffff
    80005114:	9ec080e7          	jalr	-1556(ra) # 80003afc <fileclose>
    return -1;
    80005118:	57fd                	li	a5,-1
}
    8000511a:	853e                	mv	a0,a5
    8000511c:	70e2                	ld	ra,56(sp)
    8000511e:	7442                	ld	s0,48(sp)
    80005120:	74a2                	ld	s1,40(sp)
    80005122:	6121                	addi	sp,sp,64
    80005124:	8082                	ret
	...

0000000080005130 <kernelvec>:
    80005130:	7111                	addi	sp,sp,-256
    80005132:	e006                	sd	ra,0(sp)
    80005134:	e40a                	sd	sp,8(sp)
    80005136:	e80e                	sd	gp,16(sp)
    80005138:	ec12                	sd	tp,24(sp)
    8000513a:	f016                	sd	t0,32(sp)
    8000513c:	f41a                	sd	t1,40(sp)
    8000513e:	f81e                	sd	t2,48(sp)
    80005140:	fc22                	sd	s0,56(sp)
    80005142:	e0a6                	sd	s1,64(sp)
    80005144:	e4aa                	sd	a0,72(sp)
    80005146:	e8ae                	sd	a1,80(sp)
    80005148:	ecb2                	sd	a2,88(sp)
    8000514a:	f0b6                	sd	a3,96(sp)
    8000514c:	f4ba                	sd	a4,104(sp)
    8000514e:	f8be                	sd	a5,112(sp)
    80005150:	fcc2                	sd	a6,120(sp)
    80005152:	e146                	sd	a7,128(sp)
    80005154:	e54a                	sd	s2,136(sp)
    80005156:	e94e                	sd	s3,144(sp)
    80005158:	ed52                	sd	s4,152(sp)
    8000515a:	f156                	sd	s5,160(sp)
    8000515c:	f55a                	sd	s6,168(sp)
    8000515e:	f95e                	sd	s7,176(sp)
    80005160:	fd62                	sd	s8,184(sp)
    80005162:	e1e6                	sd	s9,192(sp)
    80005164:	e5ea                	sd	s10,200(sp)
    80005166:	e9ee                	sd	s11,208(sp)
    80005168:	edf2                	sd	t3,216(sp)
    8000516a:	f1f6                	sd	t4,224(sp)
    8000516c:	f5fa                	sd	t5,232(sp)
    8000516e:	f9fe                	sd	t6,240(sp)
    80005170:	da9fc0ef          	jal	ra,80001f18 <kerneltrap>
    80005174:	6082                	ld	ra,0(sp)
    80005176:	6122                	ld	sp,8(sp)
    80005178:	61c2                	ld	gp,16(sp)
    8000517a:	7282                	ld	t0,32(sp)
    8000517c:	7322                	ld	t1,40(sp)
    8000517e:	73c2                	ld	t2,48(sp)
    80005180:	7462                	ld	s0,56(sp)
    80005182:	6486                	ld	s1,64(sp)
    80005184:	6526                	ld	a0,72(sp)
    80005186:	65c6                	ld	a1,80(sp)
    80005188:	6666                	ld	a2,88(sp)
    8000518a:	7686                	ld	a3,96(sp)
    8000518c:	7726                	ld	a4,104(sp)
    8000518e:	77c6                	ld	a5,112(sp)
    80005190:	7866                	ld	a6,120(sp)
    80005192:	688a                	ld	a7,128(sp)
    80005194:	692a                	ld	s2,136(sp)
    80005196:	69ca                	ld	s3,144(sp)
    80005198:	6a6a                	ld	s4,152(sp)
    8000519a:	7a8a                	ld	s5,160(sp)
    8000519c:	7b2a                	ld	s6,168(sp)
    8000519e:	7bca                	ld	s7,176(sp)
    800051a0:	7c6a                	ld	s8,184(sp)
    800051a2:	6c8e                	ld	s9,192(sp)
    800051a4:	6d2e                	ld	s10,200(sp)
    800051a6:	6dce                	ld	s11,208(sp)
    800051a8:	6e6e                	ld	t3,216(sp)
    800051aa:	7e8e                	ld	t4,224(sp)
    800051ac:	7f2e                	ld	t5,232(sp)
    800051ae:	7fce                	ld	t6,240(sp)
    800051b0:	6111                	addi	sp,sp,256
    800051b2:	10200073          	sret
    800051b6:	00000013          	nop
    800051ba:	00000013          	nop
    800051be:	0001                	nop

00000000800051c0 <timervec>:
    800051c0:	34051573          	csrrw	a0,mscratch,a0
    800051c4:	e10c                	sd	a1,0(a0)
    800051c6:	e510                	sd	a2,8(a0)
    800051c8:	e914                	sd	a3,16(a0)
    800051ca:	6d0c                	ld	a1,24(a0)
    800051cc:	7110                	ld	a2,32(a0)
    800051ce:	6194                	ld	a3,0(a1)
    800051d0:	96b2                	add	a3,a3,a2
    800051d2:	e194                	sd	a3,0(a1)
    800051d4:	4589                	li	a1,2
    800051d6:	14459073          	csrw	sip,a1
    800051da:	6914                	ld	a3,16(a0)
    800051dc:	6510                	ld	a2,8(a0)
    800051de:	610c                	ld	a1,0(a0)
    800051e0:	34051573          	csrrw	a0,mscratch,a0
    800051e4:	30200073          	mret
	...

00000000800051ea <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800051ea:	1141                	addi	sp,sp,-16
    800051ec:	e422                	sd	s0,8(sp)
    800051ee:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800051f0:	0c0007b7          	lui	a5,0xc000
    800051f4:	4705                	li	a4,1
    800051f6:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800051f8:	c3d8                	sw	a4,4(a5)
}
    800051fa:	6422                	ld	s0,8(sp)
    800051fc:	0141                	addi	sp,sp,16
    800051fe:	8082                	ret

0000000080005200 <plicinithart>:

void
plicinithart(void)
{
    80005200:	1141                	addi	sp,sp,-16
    80005202:	e406                	sd	ra,8(sp)
    80005204:	e022                	sd	s0,0(sp)
    80005206:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005208:	ffffc097          	auipc	ra,0xffffc
    8000520c:	db4080e7          	jalr	-588(ra) # 80000fbc <cpuid>
  
  // set uart's enable bit for this hart's S-mode. 
  *(uint32*)PLIC_SENABLE(hart)= (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005210:	0085171b          	slliw	a4,a0,0x8
    80005214:	0c0027b7          	lui	a5,0xc002
    80005218:	97ba                	add	a5,a5,a4
    8000521a:	40200713          	li	a4,1026
    8000521e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005222:	00d5151b          	slliw	a0,a0,0xd
    80005226:	0c2017b7          	lui	a5,0xc201
    8000522a:	97aa                	add	a5,a5,a0
    8000522c:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005230:	60a2                	ld	ra,8(sp)
    80005232:	6402                	ld	s0,0(sp)
    80005234:	0141                	addi	sp,sp,16
    80005236:	8082                	ret

0000000080005238 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005238:	1141                	addi	sp,sp,-16
    8000523a:	e406                	sd	ra,8(sp)
    8000523c:	e022                	sd	s0,0(sp)
    8000523e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005240:	ffffc097          	auipc	ra,0xffffc
    80005244:	d7c080e7          	jalr	-644(ra) # 80000fbc <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005248:	00d5151b          	slliw	a0,a0,0xd
    8000524c:	0c2017b7          	lui	a5,0xc201
    80005250:	97aa                	add	a5,a5,a0
  return irq;
}
    80005252:	43c8                	lw	a0,4(a5)
    80005254:	60a2                	ld	ra,8(sp)
    80005256:	6402                	ld	s0,0(sp)
    80005258:	0141                	addi	sp,sp,16
    8000525a:	8082                	ret

000000008000525c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000525c:	1101                	addi	sp,sp,-32
    8000525e:	ec06                	sd	ra,24(sp)
    80005260:	e822                	sd	s0,16(sp)
    80005262:	e426                	sd	s1,8(sp)
    80005264:	1000                	addi	s0,sp,32
    80005266:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005268:	ffffc097          	auipc	ra,0xffffc
    8000526c:	d54080e7          	jalr	-684(ra) # 80000fbc <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005270:	00d5151b          	slliw	a0,a0,0xd
    80005274:	0c2017b7          	lui	a5,0xc201
    80005278:	97aa                	add	a5,a5,a0
    8000527a:	c3c4                	sw	s1,4(a5)
}
    8000527c:	60e2                	ld	ra,24(sp)
    8000527e:	6442                	ld	s0,16(sp)
    80005280:	64a2                	ld	s1,8(sp)
    80005282:	6105                	addi	sp,sp,32
    80005284:	8082                	ret

0000000080005286 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005286:	1141                	addi	sp,sp,-16
    80005288:	e406                	sd	ra,8(sp)
    8000528a:	e022                	sd	s0,0(sp)
    8000528c:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000528e:	479d                	li	a5,7
    80005290:	06a7c863          	blt	a5,a0,80005300 <free_desc+0x7a>
    panic("free_desc 1");
  if(disk.free[i])
    80005294:	00236717          	auipc	a4,0x236
    80005298:	d6c70713          	addi	a4,a4,-660 # 8023b000 <disk>
    8000529c:	972a                	add	a4,a4,a0
    8000529e:	6789                	lui	a5,0x2
    800052a0:	97ba                	add	a5,a5,a4
    800052a2:	0187c783          	lbu	a5,24(a5) # 2018 <_entry-0x7fffdfe8>
    800052a6:	e7ad                	bnez	a5,80005310 <free_desc+0x8a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    800052a8:	00451793          	slli	a5,a0,0x4
    800052ac:	00238717          	auipc	a4,0x238
    800052b0:	d5470713          	addi	a4,a4,-684 # 8023d000 <disk+0x2000>
    800052b4:	6314                	ld	a3,0(a4)
    800052b6:	96be                	add	a3,a3,a5
    800052b8:	0006b023          	sd	zero,0(a3)
  disk.desc[i].len = 0;
    800052bc:	6314                	ld	a3,0(a4)
    800052be:	96be                	add	a3,a3,a5
    800052c0:	0006a423          	sw	zero,8(a3)
  disk.desc[i].flags = 0;
    800052c4:	6314                	ld	a3,0(a4)
    800052c6:	96be                	add	a3,a3,a5
    800052c8:	00069623          	sh	zero,12(a3)
  disk.desc[i].next = 0;
    800052cc:	6318                	ld	a4,0(a4)
    800052ce:	97ba                	add	a5,a5,a4
    800052d0:	00079723          	sh	zero,14(a5)
  disk.free[i] = 1;
    800052d4:	00236717          	auipc	a4,0x236
    800052d8:	d2c70713          	addi	a4,a4,-724 # 8023b000 <disk>
    800052dc:	972a                	add	a4,a4,a0
    800052de:	6789                	lui	a5,0x2
    800052e0:	97ba                	add	a5,a5,a4
    800052e2:	4705                	li	a4,1
    800052e4:	00e78c23          	sb	a4,24(a5) # 2018 <_entry-0x7fffdfe8>
  wakeup(&disk.free[0]);
    800052e8:	00238517          	auipc	a0,0x238
    800052ec:	d3050513          	addi	a0,a0,-720 # 8023d018 <disk+0x2018>
    800052f0:	ffffc097          	auipc	ra,0xffffc
    800052f4:	548080e7          	jalr	1352(ra) # 80001838 <wakeup>
}
    800052f8:	60a2                	ld	ra,8(sp)
    800052fa:	6402                	ld	s0,0(sp)
    800052fc:	0141                	addi	sp,sp,16
    800052fe:	8082                	ret
    panic("free_desc 1");
    80005300:	00003517          	auipc	a0,0x3
    80005304:	3e850513          	addi	a0,a0,1000 # 800086e8 <syscalls+0x320>
    80005308:	00001097          	auipc	ra,0x1
    8000530c:	9c8080e7          	jalr	-1592(ra) # 80005cd0 <panic>
    panic("free_desc 2");
    80005310:	00003517          	auipc	a0,0x3
    80005314:	3e850513          	addi	a0,a0,1000 # 800086f8 <syscalls+0x330>
    80005318:	00001097          	auipc	ra,0x1
    8000531c:	9b8080e7          	jalr	-1608(ra) # 80005cd0 <panic>

0000000080005320 <virtio_disk_init>:
{
    80005320:	1101                	addi	sp,sp,-32
    80005322:	ec06                	sd	ra,24(sp)
    80005324:	e822                	sd	s0,16(sp)
    80005326:	e426                	sd	s1,8(sp)
    80005328:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    8000532a:	00003597          	auipc	a1,0x3
    8000532e:	3de58593          	addi	a1,a1,990 # 80008708 <syscalls+0x340>
    80005332:	00238517          	auipc	a0,0x238
    80005336:	df650513          	addi	a0,a0,-522 # 8023d128 <disk+0x2128>
    8000533a:	00001097          	auipc	ra,0x1
    8000533e:	e3e080e7          	jalr	-450(ra) # 80006178 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005342:	100017b7          	lui	a5,0x10001
    80005346:	4398                	lw	a4,0(a5)
    80005348:	2701                	sext.w	a4,a4
    8000534a:	747277b7          	lui	a5,0x74727
    8000534e:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005352:	0ef71063          	bne	a4,a5,80005432 <virtio_disk_init+0x112>
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80005356:	100017b7          	lui	a5,0x10001
    8000535a:	43dc                	lw	a5,4(a5)
    8000535c:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000535e:	4705                	li	a4,1
    80005360:	0ce79963          	bne	a5,a4,80005432 <virtio_disk_init+0x112>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005364:	100017b7          	lui	a5,0x10001
    80005368:	479c                	lw	a5,8(a5)
    8000536a:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    8000536c:	4709                	li	a4,2
    8000536e:	0ce79263          	bne	a5,a4,80005432 <virtio_disk_init+0x112>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005372:	100017b7          	lui	a5,0x10001
    80005376:	47d8                	lw	a4,12(a5)
    80005378:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000537a:	554d47b7          	lui	a5,0x554d4
    8000537e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005382:	0af71863          	bne	a4,a5,80005432 <virtio_disk_init+0x112>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005386:	100017b7          	lui	a5,0x10001
    8000538a:	4705                	li	a4,1
    8000538c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000538e:	470d                	li	a4,3
    80005390:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005392:	4b98                	lw	a4,16(a5)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005394:	c7ffe6b7          	lui	a3,0xc7ffe
    80005398:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47db851f>
    8000539c:	8f75                	and	a4,a4,a3
    8000539e:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800053a0:	472d                	li	a4,11
    800053a2:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800053a4:	473d                	li	a4,15
    800053a6:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_GUEST_PAGE_SIZE) = PGSIZE;
    800053a8:	6705                	lui	a4,0x1
    800053aa:	d798                	sw	a4,40(a5)
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800053ac:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800053b0:	5bdc                	lw	a5,52(a5)
    800053b2:	2781                	sext.w	a5,a5
  if(max == 0)
    800053b4:	c7d9                	beqz	a5,80005442 <virtio_disk_init+0x122>
  if(max < NUM)
    800053b6:	471d                	li	a4,7
    800053b8:	08f77d63          	bgeu	a4,a5,80005452 <virtio_disk_init+0x132>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800053bc:	100014b7          	lui	s1,0x10001
    800053c0:	47a1                	li	a5,8
    800053c2:	dc9c                	sw	a5,56(s1)
  memset(disk.pages, 0, sizeof(disk.pages));
    800053c4:	6609                	lui	a2,0x2
    800053c6:	4581                	li	a1,0
    800053c8:	00236517          	auipc	a0,0x236
    800053cc:	c3850513          	addi	a0,a0,-968 # 8023b000 <disk>
    800053d0:	ffffb097          	auipc	ra,0xffffb
    800053d4:	f2a080e7          	jalr	-214(ra) # 800002fa <memset>
  *R(VIRTIO_MMIO_QUEUE_PFN) = ((uint64)disk.pages) >> PGSHIFT;
    800053d8:	00236717          	auipc	a4,0x236
    800053dc:	c2870713          	addi	a4,a4,-984 # 8023b000 <disk>
    800053e0:	00c75793          	srli	a5,a4,0xc
    800053e4:	2781                	sext.w	a5,a5
    800053e6:	c0bc                	sw	a5,64(s1)
  disk.desc = (struct virtq_desc *) disk.pages;
    800053e8:	00238797          	auipc	a5,0x238
    800053ec:	c1878793          	addi	a5,a5,-1000 # 8023d000 <disk+0x2000>
    800053f0:	e398                	sd	a4,0(a5)
  disk.avail = (struct virtq_avail *)(disk.pages + NUM*sizeof(struct virtq_desc));
    800053f2:	00236717          	auipc	a4,0x236
    800053f6:	c8e70713          	addi	a4,a4,-882 # 8023b080 <disk+0x80>
    800053fa:	e798                	sd	a4,8(a5)
  disk.used = (struct virtq_used *) (disk.pages + PGSIZE);
    800053fc:	00237717          	auipc	a4,0x237
    80005400:	c0470713          	addi	a4,a4,-1020 # 8023c000 <disk+0x1000>
    80005404:	eb98                	sd	a4,16(a5)
    disk.free[i] = 1;
    80005406:	4705                	li	a4,1
    80005408:	00e78c23          	sb	a4,24(a5)
    8000540c:	00e78ca3          	sb	a4,25(a5)
    80005410:	00e78d23          	sb	a4,26(a5)
    80005414:	00e78da3          	sb	a4,27(a5)
    80005418:	00e78e23          	sb	a4,28(a5)
    8000541c:	00e78ea3          	sb	a4,29(a5)
    80005420:	00e78f23          	sb	a4,30(a5)
    80005424:	00e78fa3          	sb	a4,31(a5)
}
    80005428:	60e2                	ld	ra,24(sp)
    8000542a:	6442                	ld	s0,16(sp)
    8000542c:	64a2                	ld	s1,8(sp)
    8000542e:	6105                	addi	sp,sp,32
    80005430:	8082                	ret
    panic("could not find virtio disk");
    80005432:	00003517          	auipc	a0,0x3
    80005436:	2e650513          	addi	a0,a0,742 # 80008718 <syscalls+0x350>
    8000543a:	00001097          	auipc	ra,0x1
    8000543e:	896080e7          	jalr	-1898(ra) # 80005cd0 <panic>
    panic("virtio disk has no queue 0");
    80005442:	00003517          	auipc	a0,0x3
    80005446:	2f650513          	addi	a0,a0,758 # 80008738 <syscalls+0x370>
    8000544a:	00001097          	auipc	ra,0x1
    8000544e:	886080e7          	jalr	-1914(ra) # 80005cd0 <panic>
    panic("virtio disk max queue too short");
    80005452:	00003517          	auipc	a0,0x3
    80005456:	30650513          	addi	a0,a0,774 # 80008758 <syscalls+0x390>
    8000545a:	00001097          	auipc	ra,0x1
    8000545e:	876080e7          	jalr	-1930(ra) # 80005cd0 <panic>

0000000080005462 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005462:	7119                	addi	sp,sp,-128
    80005464:	fc86                	sd	ra,120(sp)
    80005466:	f8a2                	sd	s0,112(sp)
    80005468:	f4a6                	sd	s1,104(sp)
    8000546a:	f0ca                	sd	s2,96(sp)
    8000546c:	ecce                	sd	s3,88(sp)
    8000546e:	e8d2                	sd	s4,80(sp)
    80005470:	e4d6                	sd	s5,72(sp)
    80005472:	e0da                	sd	s6,64(sp)
    80005474:	fc5e                	sd	s7,56(sp)
    80005476:	f862                	sd	s8,48(sp)
    80005478:	f466                	sd	s9,40(sp)
    8000547a:	f06a                	sd	s10,32(sp)
    8000547c:	ec6e                	sd	s11,24(sp)
    8000547e:	0100                	addi	s0,sp,128
    80005480:	8aaa                	mv	s5,a0
    80005482:	8d2e                	mv	s10,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005484:	00c52c83          	lw	s9,12(a0)
    80005488:	001c9c9b          	slliw	s9,s9,0x1
    8000548c:	1c82                	slli	s9,s9,0x20
    8000548e:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80005492:	00238517          	auipc	a0,0x238
    80005496:	c9650513          	addi	a0,a0,-874 # 8023d128 <disk+0x2128>
    8000549a:	00001097          	auipc	ra,0x1
    8000549e:	d6e080e7          	jalr	-658(ra) # 80006208 <acquire>
  for(int i = 0; i < 3; i++){
    800054a2:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    800054a4:	44a1                	li	s1,8
      disk.free[i] = 0;
    800054a6:	00236c17          	auipc	s8,0x236
    800054aa:	b5ac0c13          	addi	s8,s8,-1190 # 8023b000 <disk>
    800054ae:	6b89                	lui	s7,0x2
  for(int i = 0; i < 3; i++){
    800054b0:	4b0d                	li	s6,3
    800054b2:	a0ad                	j	8000551c <virtio_disk_rw+0xba>
      disk.free[i] = 0;
    800054b4:	00fc0733          	add	a4,s8,a5
    800054b8:	975e                	add	a4,a4,s7
    800054ba:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800054be:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800054c0:	0207c563          	bltz	a5,800054ea <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    800054c4:	2905                	addiw	s2,s2,1
    800054c6:	0611                	addi	a2,a2,4 # 2004 <_entry-0x7fffdffc>
    800054c8:	19690c63          	beq	s2,s6,80005660 <virtio_disk_rw+0x1fe>
    idx[i] = alloc_desc();
    800054cc:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800054ce:	00238717          	auipc	a4,0x238
    800054d2:	b4a70713          	addi	a4,a4,-1206 # 8023d018 <disk+0x2018>
    800054d6:	87ce                	mv	a5,s3
    if(disk.free[i]){
    800054d8:	00074683          	lbu	a3,0(a4)
    800054dc:	fee1                	bnez	a3,800054b4 <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    800054de:	2785                	addiw	a5,a5,1
    800054e0:	0705                	addi	a4,a4,1
    800054e2:	fe979be3          	bne	a5,s1,800054d8 <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    800054e6:	57fd                	li	a5,-1
    800054e8:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    800054ea:	01205d63          	blez	s2,80005504 <virtio_disk_rw+0xa2>
    800054ee:	8dce                	mv	s11,s3
        free_desc(idx[j]);
    800054f0:	000a2503          	lw	a0,0(s4)
    800054f4:	00000097          	auipc	ra,0x0
    800054f8:	d92080e7          	jalr	-622(ra) # 80005286 <free_desc>
      for(int j = 0; j < i; j++)
    800054fc:	2d85                	addiw	s11,s11,1
    800054fe:	0a11                	addi	s4,s4,4
    80005500:	ff2d98e3          	bne	s11,s2,800054f0 <virtio_disk_rw+0x8e>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005504:	00238597          	auipc	a1,0x238
    80005508:	c2458593          	addi	a1,a1,-988 # 8023d128 <disk+0x2128>
    8000550c:	00238517          	auipc	a0,0x238
    80005510:	b0c50513          	addi	a0,a0,-1268 # 8023d018 <disk+0x2018>
    80005514:	ffffc097          	auipc	ra,0xffffc
    80005518:	198080e7          	jalr	408(ra) # 800016ac <sleep>
  for(int i = 0; i < 3; i++){
    8000551c:	f8040a13          	addi	s4,s0,-128
{
    80005520:	8652                	mv	a2,s4
  for(int i = 0; i < 3; i++){
    80005522:	894e                	mv	s2,s3
    80005524:	b765                	j	800054cc <virtio_disk_rw+0x6a>
  disk.desc[idx[0]].next = idx[1];

  disk.desc[idx[1]].addr = (uint64) b->data;
  disk.desc[idx[1]].len = BSIZE;
  if(write)
    disk.desc[idx[1]].flags = 0; // device reads b->data
    80005526:	00238697          	auipc	a3,0x238
    8000552a:	ada6b683          	ld	a3,-1318(a3) # 8023d000 <disk+0x2000>
    8000552e:	96ba                	add	a3,a3,a4
    80005530:	00069623          	sh	zero,12(a3)
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005534:	00236817          	auipc	a6,0x236
    80005538:	acc80813          	addi	a6,a6,-1332 # 8023b000 <disk>
    8000553c:	00238697          	auipc	a3,0x238
    80005540:	ac468693          	addi	a3,a3,-1340 # 8023d000 <disk+0x2000>
    80005544:	6290                	ld	a2,0(a3)
    80005546:	963a                	add	a2,a2,a4
    80005548:	00c65583          	lhu	a1,12(a2)
    8000554c:	0015e593          	ori	a1,a1,1
    80005550:	00b61623          	sh	a1,12(a2)
  disk.desc[idx[1]].next = idx[2];
    80005554:	f8842603          	lw	a2,-120(s0)
    80005558:	628c                	ld	a1,0(a3)
    8000555a:	972e                	add	a4,a4,a1
    8000555c:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005560:	20050593          	addi	a1,a0,512
    80005564:	0592                	slli	a1,a1,0x4
    80005566:	95c2                	add	a1,a1,a6
    80005568:	577d                	li	a4,-1
    8000556a:	02e58823          	sb	a4,48(a1)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    8000556e:	00461713          	slli	a4,a2,0x4
    80005572:	6290                	ld	a2,0(a3)
    80005574:	963a                	add	a2,a2,a4
    80005576:	03078793          	addi	a5,a5,48
    8000557a:	97c2                	add	a5,a5,a6
    8000557c:	e21c                	sd	a5,0(a2)
  disk.desc[idx[2]].len = 1;
    8000557e:	629c                	ld	a5,0(a3)
    80005580:	97ba                	add	a5,a5,a4
    80005582:	4605                	li	a2,1
    80005584:	c790                	sw	a2,8(a5)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005586:	629c                	ld	a5,0(a3)
    80005588:	97ba                	add	a5,a5,a4
    8000558a:	4809                	li	a6,2
    8000558c:	01079623          	sh	a6,12(a5)
  disk.desc[idx[2]].next = 0;
    80005590:	629c                	ld	a5,0(a3)
    80005592:	97ba                	add	a5,a5,a4
    80005594:	00079723          	sh	zero,14(a5)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005598:	00caa223          	sw	a2,4(s5)
  disk.info[idx[0]].b = b;
    8000559c:	0355b423          	sd	s5,40(a1)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800055a0:	6698                	ld	a4,8(a3)
    800055a2:	00275783          	lhu	a5,2(a4)
    800055a6:	8b9d                	andi	a5,a5,7
    800055a8:	0786                	slli	a5,a5,0x1
    800055aa:	973e                	add	a4,a4,a5
    800055ac:	00a71223          	sh	a0,4(a4)

  __sync_synchronize();
    800055b0:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800055b4:	6698                	ld	a4,8(a3)
    800055b6:	00275783          	lhu	a5,2(a4)
    800055ba:	2785                	addiw	a5,a5,1
    800055bc:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    800055c0:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800055c4:	100017b7          	lui	a5,0x10001
    800055c8:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800055cc:	004aa783          	lw	a5,4(s5)
    800055d0:	02c79163          	bne	a5,a2,800055f2 <virtio_disk_rw+0x190>
    sleep(b, &disk.vdisk_lock);
    800055d4:	00238917          	auipc	s2,0x238
    800055d8:	b5490913          	addi	s2,s2,-1196 # 8023d128 <disk+0x2128>
  while(b->disk == 1) {
    800055dc:	4485                	li	s1,1
    sleep(b, &disk.vdisk_lock);
    800055de:	85ca                	mv	a1,s2
    800055e0:	8556                	mv	a0,s5
    800055e2:	ffffc097          	auipc	ra,0xffffc
    800055e6:	0ca080e7          	jalr	202(ra) # 800016ac <sleep>
  while(b->disk == 1) {
    800055ea:	004aa783          	lw	a5,4(s5)
    800055ee:	fe9788e3          	beq	a5,s1,800055de <virtio_disk_rw+0x17c>
  }

  disk.info[idx[0]].b = 0;
    800055f2:	f8042903          	lw	s2,-128(s0)
    800055f6:	20090713          	addi	a4,s2,512
    800055fa:	0712                	slli	a4,a4,0x4
    800055fc:	00236797          	auipc	a5,0x236
    80005600:	a0478793          	addi	a5,a5,-1532 # 8023b000 <disk>
    80005604:	97ba                	add	a5,a5,a4
    80005606:	0207b423          	sd	zero,40(a5)
    int flag = disk.desc[i].flags;
    8000560a:	00238997          	auipc	s3,0x238
    8000560e:	9f698993          	addi	s3,s3,-1546 # 8023d000 <disk+0x2000>
    80005612:	00491713          	slli	a4,s2,0x4
    80005616:	0009b783          	ld	a5,0(s3)
    8000561a:	97ba                	add	a5,a5,a4
    8000561c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005620:	854a                	mv	a0,s2
    80005622:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005626:	00000097          	auipc	ra,0x0
    8000562a:	c60080e7          	jalr	-928(ra) # 80005286 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    8000562e:	8885                	andi	s1,s1,1
    80005630:	f0ed                	bnez	s1,80005612 <virtio_disk_rw+0x1b0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005632:	00238517          	auipc	a0,0x238
    80005636:	af650513          	addi	a0,a0,-1290 # 8023d128 <disk+0x2128>
    8000563a:	00001097          	auipc	ra,0x1
    8000563e:	c82080e7          	jalr	-894(ra) # 800062bc <release>
}
    80005642:	70e6                	ld	ra,120(sp)
    80005644:	7446                	ld	s0,112(sp)
    80005646:	74a6                	ld	s1,104(sp)
    80005648:	7906                	ld	s2,96(sp)
    8000564a:	69e6                	ld	s3,88(sp)
    8000564c:	6a46                	ld	s4,80(sp)
    8000564e:	6aa6                	ld	s5,72(sp)
    80005650:	6b06                	ld	s6,64(sp)
    80005652:	7be2                	ld	s7,56(sp)
    80005654:	7c42                	ld	s8,48(sp)
    80005656:	7ca2                	ld	s9,40(sp)
    80005658:	7d02                	ld	s10,32(sp)
    8000565a:	6de2                	ld	s11,24(sp)
    8000565c:	6109                	addi	sp,sp,128
    8000565e:	8082                	ret
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005660:	f8042503          	lw	a0,-128(s0)
    80005664:	20050793          	addi	a5,a0,512
    80005668:	0792                	slli	a5,a5,0x4
  if(write)
    8000566a:	00236817          	auipc	a6,0x236
    8000566e:	99680813          	addi	a6,a6,-1642 # 8023b000 <disk>
    80005672:	00f80733          	add	a4,a6,a5
    80005676:	01a036b3          	snez	a3,s10
    8000567a:	0ad72423          	sw	a3,168(a4)
  buf0->reserved = 0;
    8000567e:	0a072623          	sw	zero,172(a4)
  buf0->sector = sector;
    80005682:	0b973823          	sd	s9,176(a4)
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005686:	7679                	lui	a2,0xffffe
    80005688:	963e                	add	a2,a2,a5
    8000568a:	00238697          	auipc	a3,0x238
    8000568e:	97668693          	addi	a3,a3,-1674 # 8023d000 <disk+0x2000>
    80005692:	6298                	ld	a4,0(a3)
    80005694:	9732                	add	a4,a4,a2
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005696:	0a878593          	addi	a1,a5,168
    8000569a:	95c2                	add	a1,a1,a6
  disk.desc[idx[0]].addr = (uint64) buf0;
    8000569c:	e30c                	sd	a1,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000569e:	6298                	ld	a4,0(a3)
    800056a0:	9732                	add	a4,a4,a2
    800056a2:	45c1                	li	a1,16
    800056a4:	c70c                	sw	a1,8(a4)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800056a6:	6298                	ld	a4,0(a3)
    800056a8:	9732                	add	a4,a4,a2
    800056aa:	4585                	li	a1,1
    800056ac:	00b71623          	sh	a1,12(a4)
  disk.desc[idx[0]].next = idx[1];
    800056b0:	f8442703          	lw	a4,-124(s0)
    800056b4:	628c                	ld	a1,0(a3)
    800056b6:	962e                	add	a2,a2,a1
    800056b8:	00e61723          	sh	a4,14(a2) # ffffffffffffe00e <end+0xffffffff7fdb7dce>
  disk.desc[idx[1]].addr = (uint64) b->data;
    800056bc:	0712                	slli	a4,a4,0x4
    800056be:	6290                	ld	a2,0(a3)
    800056c0:	963a                	add	a2,a2,a4
    800056c2:	058a8593          	addi	a1,s5,88
    800056c6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800056c8:	6294                	ld	a3,0(a3)
    800056ca:	96ba                	add	a3,a3,a4
    800056cc:	40000613          	li	a2,1024
    800056d0:	c690                	sw	a2,8(a3)
  if(write)
    800056d2:	e40d1ae3          	bnez	s10,80005526 <virtio_disk_rw+0xc4>
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
    800056d6:	00238697          	auipc	a3,0x238
    800056da:	92a6b683          	ld	a3,-1750(a3) # 8023d000 <disk+0x2000>
    800056de:	96ba                	add	a3,a3,a4
    800056e0:	4609                	li	a2,2
    800056e2:	00c69623          	sh	a2,12(a3)
    800056e6:	b5b9                	j	80005534 <virtio_disk_rw+0xd2>

00000000800056e8 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800056e8:	1101                	addi	sp,sp,-32
    800056ea:	ec06                	sd	ra,24(sp)
    800056ec:	e822                	sd	s0,16(sp)
    800056ee:	e426                	sd	s1,8(sp)
    800056f0:	e04a                	sd	s2,0(sp)
    800056f2:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    800056f4:	00238517          	auipc	a0,0x238
    800056f8:	a3450513          	addi	a0,a0,-1484 # 8023d128 <disk+0x2128>
    800056fc:	00001097          	auipc	ra,0x1
    80005700:	b0c080e7          	jalr	-1268(ra) # 80006208 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005704:	10001737          	lui	a4,0x10001
    80005708:	533c                	lw	a5,96(a4)
    8000570a:	8b8d                	andi	a5,a5,3
    8000570c:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    8000570e:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005712:	00238797          	auipc	a5,0x238
    80005716:	8ee78793          	addi	a5,a5,-1810 # 8023d000 <disk+0x2000>
    8000571a:	6b94                	ld	a3,16(a5)
    8000571c:	0207d703          	lhu	a4,32(a5)
    80005720:	0026d783          	lhu	a5,2(a3)
    80005724:	06f70163          	beq	a4,a5,80005786 <virtio_disk_intr+0x9e>
    __sync_synchronize();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005728:	00236917          	auipc	s2,0x236
    8000572c:	8d890913          	addi	s2,s2,-1832 # 8023b000 <disk>
    80005730:	00238497          	auipc	s1,0x238
    80005734:	8d048493          	addi	s1,s1,-1840 # 8023d000 <disk+0x2000>
    __sync_synchronize();
    80005738:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    8000573c:	6898                	ld	a4,16(s1)
    8000573e:	0204d783          	lhu	a5,32(s1)
    80005742:	8b9d                	andi	a5,a5,7
    80005744:	078e                	slli	a5,a5,0x3
    80005746:	97ba                	add	a5,a5,a4
    80005748:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    8000574a:	20078713          	addi	a4,a5,512
    8000574e:	0712                	slli	a4,a4,0x4
    80005750:	974a                	add	a4,a4,s2
    80005752:	03074703          	lbu	a4,48(a4) # 10001030 <_entry-0x6fffefd0>
    80005756:	e731                	bnez	a4,800057a2 <virtio_disk_intr+0xba>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005758:	20078793          	addi	a5,a5,512
    8000575c:	0792                	slli	a5,a5,0x4
    8000575e:	97ca                	add	a5,a5,s2
    80005760:	7788                	ld	a0,40(a5)
    b->disk = 0;   // disk is done with buf
    80005762:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005766:	ffffc097          	auipc	ra,0xffffc
    8000576a:	0d2080e7          	jalr	210(ra) # 80001838 <wakeup>

    disk.used_idx += 1;
    8000576e:	0204d783          	lhu	a5,32(s1)
    80005772:	2785                	addiw	a5,a5,1
    80005774:	17c2                	slli	a5,a5,0x30
    80005776:	93c1                	srli	a5,a5,0x30
    80005778:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    8000577c:	6898                	ld	a4,16(s1)
    8000577e:	00275703          	lhu	a4,2(a4)
    80005782:	faf71be3          	bne	a4,a5,80005738 <virtio_disk_intr+0x50>
  }

  release(&disk.vdisk_lock);
    80005786:	00238517          	auipc	a0,0x238
    8000578a:	9a250513          	addi	a0,a0,-1630 # 8023d128 <disk+0x2128>
    8000578e:	00001097          	auipc	ra,0x1
    80005792:	b2e080e7          	jalr	-1234(ra) # 800062bc <release>
}
    80005796:	60e2                	ld	ra,24(sp)
    80005798:	6442                	ld	s0,16(sp)
    8000579a:	64a2                	ld	s1,8(sp)
    8000579c:	6902                	ld	s2,0(sp)
    8000579e:	6105                	addi	sp,sp,32
    800057a0:	8082                	ret
      panic("virtio_disk_intr status");
    800057a2:	00003517          	auipc	a0,0x3
    800057a6:	fd650513          	addi	a0,a0,-42 # 80008778 <syscalls+0x3b0>
    800057aa:	00000097          	auipc	ra,0x0
    800057ae:	526080e7          	jalr	1318(ra) # 80005cd0 <panic>

00000000800057b2 <timerinit>:
// which arrive at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    800057b2:	1141                	addi	sp,sp,-16
    800057b4:	e422                	sd	s0,8(sp)
    800057b6:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800057b8:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();
    800057bc:	0007859b          	sext.w	a1,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    800057c0:	0037979b          	slliw	a5,a5,0x3
    800057c4:	02004737          	lui	a4,0x2004
    800057c8:	97ba                	add	a5,a5,a4
    800057ca:	0200c737          	lui	a4,0x200c
    800057ce:	ff873703          	ld	a4,-8(a4) # 200bff8 <_entry-0x7dff4008>
    800057d2:	000f4637          	lui	a2,0xf4
    800057d6:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    800057da:	9732                	add	a4,a4,a2
    800057dc:	e398                	sd	a4,0(a5)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    800057de:	00259693          	slli	a3,a1,0x2
    800057e2:	96ae                	add	a3,a3,a1
    800057e4:	068e                	slli	a3,a3,0x3
    800057e6:	00239717          	auipc	a4,0x239
    800057ea:	81a70713          	addi	a4,a4,-2022 # 8023e000 <timer_scratch>
    800057ee:	9736                	add	a4,a4,a3
  scratch[3] = CLINT_MTIMECMP(id);
    800057f0:	ef1c                	sd	a5,24(a4)
  scratch[4] = interval;
    800057f2:	f310                	sd	a2,32(a4)
  asm volatile("csrw mscratch, %0" : : "r" (x));
    800057f4:	34071073          	csrw	mscratch,a4
  asm volatile("csrw mtvec, %0" : : "r" (x));
    800057f8:	00000797          	auipc	a5,0x0
    800057fc:	9c878793          	addi	a5,a5,-1592 # 800051c0 <timervec>
    80005800:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80005804:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80005808:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000580c:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    80005810:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    80005814:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80005818:	30479073          	csrw	mie,a5
}
    8000581c:	6422                	ld	s0,8(sp)
    8000581e:	0141                	addi	sp,sp,16
    80005820:	8082                	ret

0000000080005822 <start>:
{
    80005822:	1141                	addi	sp,sp,-16
    80005824:	e406                	sd	ra,8(sp)
    80005826:	e022                	sd	s0,0(sp)
    80005828:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000582a:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000582e:	7779                	lui	a4,0xffffe
    80005830:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7fdb85bf>
    80005834:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80005836:	6705                	lui	a4,0x1
    80005838:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000583c:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000583e:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80005842:	ffffb797          	auipc	a5,0xffffb
    80005846:	c5e78793          	addi	a5,a5,-930 # 800004a0 <main>
    8000584a:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000584e:	4781                	li	a5,0
    80005850:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80005854:	67c1                	lui	a5,0x10
    80005856:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80005858:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000585c:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    80005860:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    80005864:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    80005868:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    8000586c:	57fd                	li	a5,-1
    8000586e:	83a9                	srli	a5,a5,0xa
    80005870:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    80005874:	47bd                	li	a5,15
    80005876:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    8000587a:	00000097          	auipc	ra,0x0
    8000587e:	f38080e7          	jalr	-200(ra) # 800057b2 <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80005882:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    80005886:	2781                	sext.w	a5,a5
  asm volatile("mv tp, %0" : : "r" (x));
    80005888:	823e                	mv	tp,a5
  asm volatile("mret");
    8000588a:	30200073          	mret
}
    8000588e:	60a2                	ld	ra,8(sp)
    80005890:	6402                	ld	s0,0(sp)
    80005892:	0141                	addi	sp,sp,16
    80005894:	8082                	ret

0000000080005896 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80005896:	715d                	addi	sp,sp,-80
    80005898:	e486                	sd	ra,72(sp)
    8000589a:	e0a2                	sd	s0,64(sp)
    8000589c:	fc26                	sd	s1,56(sp)
    8000589e:	f84a                	sd	s2,48(sp)
    800058a0:	f44e                	sd	s3,40(sp)
    800058a2:	f052                	sd	s4,32(sp)
    800058a4:	ec56                	sd	s5,24(sp)
    800058a6:	0880                	addi	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    800058a8:	04c05763          	blez	a2,800058f6 <consolewrite+0x60>
    800058ac:	8a2a                	mv	s4,a0
    800058ae:	84ae                	mv	s1,a1
    800058b0:	89b2                	mv	s3,a2
    800058b2:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    800058b4:	5afd                	li	s5,-1
    800058b6:	4685                	li	a3,1
    800058b8:	8626                	mv	a2,s1
    800058ba:	85d2                	mv	a1,s4
    800058bc:	fbf40513          	addi	a0,s0,-65
    800058c0:	ffffc097          	auipc	ra,0xffffc
    800058c4:	1e6080e7          	jalr	486(ra) # 80001aa6 <either_copyin>
    800058c8:	01550d63          	beq	a0,s5,800058e2 <consolewrite+0x4c>
      break;
    uartputc(c);
    800058cc:	fbf44503          	lbu	a0,-65(s0)
    800058d0:	00000097          	auipc	ra,0x0
    800058d4:	77e080e7          	jalr	1918(ra) # 8000604e <uartputc>
  for(i = 0; i < n; i++){
    800058d8:	2905                	addiw	s2,s2,1
    800058da:	0485                	addi	s1,s1,1
    800058dc:	fd299de3          	bne	s3,s2,800058b6 <consolewrite+0x20>
    800058e0:	894e                	mv	s2,s3
  }

  return i;
}
    800058e2:	854a                	mv	a0,s2
    800058e4:	60a6                	ld	ra,72(sp)
    800058e6:	6406                	ld	s0,64(sp)
    800058e8:	74e2                	ld	s1,56(sp)
    800058ea:	7942                	ld	s2,48(sp)
    800058ec:	79a2                	ld	s3,40(sp)
    800058ee:	7a02                	ld	s4,32(sp)
    800058f0:	6ae2                	ld	s5,24(sp)
    800058f2:	6161                	addi	sp,sp,80
    800058f4:	8082                	ret
  for(i = 0; i < n; i++){
    800058f6:	4901                	li	s2,0
    800058f8:	b7ed                	j	800058e2 <consolewrite+0x4c>

00000000800058fa <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    800058fa:	7159                	addi	sp,sp,-112
    800058fc:	f486                	sd	ra,104(sp)
    800058fe:	f0a2                	sd	s0,96(sp)
    80005900:	eca6                	sd	s1,88(sp)
    80005902:	e8ca                	sd	s2,80(sp)
    80005904:	e4ce                	sd	s3,72(sp)
    80005906:	e0d2                	sd	s4,64(sp)
    80005908:	fc56                	sd	s5,56(sp)
    8000590a:	f85a                	sd	s6,48(sp)
    8000590c:	f45e                	sd	s7,40(sp)
    8000590e:	f062                	sd	s8,32(sp)
    80005910:	ec66                	sd	s9,24(sp)
    80005912:	e86a                	sd	s10,16(sp)
    80005914:	1880                	addi	s0,sp,112
    80005916:	8aaa                	mv	s5,a0
    80005918:	8a2e                	mv	s4,a1
    8000591a:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000591c:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    80005920:	00241517          	auipc	a0,0x241
    80005924:	82050513          	addi	a0,a0,-2016 # 80246140 <cons>
    80005928:	00001097          	auipc	ra,0x1
    8000592c:	8e0080e7          	jalr	-1824(ra) # 80006208 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80005930:	00241497          	auipc	s1,0x241
    80005934:	81048493          	addi	s1,s1,-2032 # 80246140 <cons>
      if(myproc()->killed){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    80005938:	00241917          	auipc	s2,0x241
    8000593c:	8a090913          	addi	s2,s2,-1888 # 802461d8 <cons+0x98>
    }

    c = cons.buf[cons.r++ % INPUT_BUF];

    if(c == C('D')){  // end-of-file
    80005940:	4b91                	li	s7,4
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80005942:	5c7d                	li	s8,-1
      break;

    dst++;
    --n;

    if(c == '\n'){
    80005944:	4ca9                	li	s9,10
  while(n > 0){
    80005946:	07305863          	blez	s3,800059b6 <consoleread+0xbc>
    while(cons.r == cons.w){
    8000594a:	0984a783          	lw	a5,152(s1)
    8000594e:	09c4a703          	lw	a4,156(s1)
    80005952:	02f71463          	bne	a4,a5,8000597a <consoleread+0x80>
      if(myproc()->killed){
    80005956:	ffffb097          	auipc	ra,0xffffb
    8000595a:	692080e7          	jalr	1682(ra) # 80000fe8 <myproc>
    8000595e:	551c                	lw	a5,40(a0)
    80005960:	e7b5                	bnez	a5,800059cc <consoleread+0xd2>
      sleep(&cons.r, &cons.lock);
    80005962:	85a6                	mv	a1,s1
    80005964:	854a                	mv	a0,s2
    80005966:	ffffc097          	auipc	ra,0xffffc
    8000596a:	d46080e7          	jalr	-698(ra) # 800016ac <sleep>
    while(cons.r == cons.w){
    8000596e:	0984a783          	lw	a5,152(s1)
    80005972:	09c4a703          	lw	a4,156(s1)
    80005976:	fef700e3          	beq	a4,a5,80005956 <consoleread+0x5c>
    c = cons.buf[cons.r++ % INPUT_BUF];
    8000597a:	0017871b          	addiw	a4,a5,1
    8000597e:	08e4ac23          	sw	a4,152(s1)
    80005982:	07f7f713          	andi	a4,a5,127
    80005986:	9726                	add	a4,a4,s1
    80005988:	01874703          	lbu	a4,24(a4)
    8000598c:	00070d1b          	sext.w	s10,a4
    if(c == C('D')){  // end-of-file
    80005990:	077d0563          	beq	s10,s7,800059fa <consoleread+0x100>
    cbuf = c;
    80005994:	f8e40fa3          	sb	a4,-97(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80005998:	4685                	li	a3,1
    8000599a:	f9f40613          	addi	a2,s0,-97
    8000599e:	85d2                	mv	a1,s4
    800059a0:	8556                	mv	a0,s5
    800059a2:	ffffc097          	auipc	ra,0xffffc
    800059a6:	0ae080e7          	jalr	174(ra) # 80001a50 <either_copyout>
    800059aa:	01850663          	beq	a0,s8,800059b6 <consoleread+0xbc>
    dst++;
    800059ae:	0a05                	addi	s4,s4,1
    --n;
    800059b0:	39fd                	addiw	s3,s3,-1
    if(c == '\n'){
    800059b2:	f99d1ae3          	bne	s10,s9,80005946 <consoleread+0x4c>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    800059b6:	00240517          	auipc	a0,0x240
    800059ba:	78a50513          	addi	a0,a0,1930 # 80246140 <cons>
    800059be:	00001097          	auipc	ra,0x1
    800059c2:	8fe080e7          	jalr	-1794(ra) # 800062bc <release>

  return target - n;
    800059c6:	413b053b          	subw	a0,s6,s3
    800059ca:	a811                	j	800059de <consoleread+0xe4>
        release(&cons.lock);
    800059cc:	00240517          	auipc	a0,0x240
    800059d0:	77450513          	addi	a0,a0,1908 # 80246140 <cons>
    800059d4:	00001097          	auipc	ra,0x1
    800059d8:	8e8080e7          	jalr	-1816(ra) # 800062bc <release>
        return -1;
    800059dc:	557d                	li	a0,-1
}
    800059de:	70a6                	ld	ra,104(sp)
    800059e0:	7406                	ld	s0,96(sp)
    800059e2:	64e6                	ld	s1,88(sp)
    800059e4:	6946                	ld	s2,80(sp)
    800059e6:	69a6                	ld	s3,72(sp)
    800059e8:	6a06                	ld	s4,64(sp)
    800059ea:	7ae2                	ld	s5,56(sp)
    800059ec:	7b42                	ld	s6,48(sp)
    800059ee:	7ba2                	ld	s7,40(sp)
    800059f0:	7c02                	ld	s8,32(sp)
    800059f2:	6ce2                	ld	s9,24(sp)
    800059f4:	6d42                	ld	s10,16(sp)
    800059f6:	6165                	addi	sp,sp,112
    800059f8:	8082                	ret
      if(n < target){
    800059fa:	0009871b          	sext.w	a4,s3
    800059fe:	fb677ce3          	bgeu	a4,s6,800059b6 <consoleread+0xbc>
        cons.r--;
    80005a02:	00240717          	auipc	a4,0x240
    80005a06:	7cf72b23          	sw	a5,2006(a4) # 802461d8 <cons+0x98>
    80005a0a:	b775                	j	800059b6 <consoleread+0xbc>

0000000080005a0c <consputc>:
{
    80005a0c:	1141                	addi	sp,sp,-16
    80005a0e:	e406                	sd	ra,8(sp)
    80005a10:	e022                	sd	s0,0(sp)
    80005a12:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80005a14:	10000793          	li	a5,256
    80005a18:	00f50a63          	beq	a0,a5,80005a2c <consputc+0x20>
    uartputc_sync(c);
    80005a1c:	00000097          	auipc	ra,0x0
    80005a20:	560080e7          	jalr	1376(ra) # 80005f7c <uartputc_sync>
}
    80005a24:	60a2                	ld	ra,8(sp)
    80005a26:	6402                	ld	s0,0(sp)
    80005a28:	0141                	addi	sp,sp,16
    80005a2a:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80005a2c:	4521                	li	a0,8
    80005a2e:	00000097          	auipc	ra,0x0
    80005a32:	54e080e7          	jalr	1358(ra) # 80005f7c <uartputc_sync>
    80005a36:	02000513          	li	a0,32
    80005a3a:	00000097          	auipc	ra,0x0
    80005a3e:	542080e7          	jalr	1346(ra) # 80005f7c <uartputc_sync>
    80005a42:	4521                	li	a0,8
    80005a44:	00000097          	auipc	ra,0x0
    80005a48:	538080e7          	jalr	1336(ra) # 80005f7c <uartputc_sync>
    80005a4c:	bfe1                	j	80005a24 <consputc+0x18>

0000000080005a4e <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    80005a4e:	1101                	addi	sp,sp,-32
    80005a50:	ec06                	sd	ra,24(sp)
    80005a52:	e822                	sd	s0,16(sp)
    80005a54:	e426                	sd	s1,8(sp)
    80005a56:	e04a                	sd	s2,0(sp)
    80005a58:	1000                	addi	s0,sp,32
    80005a5a:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    80005a5c:	00240517          	auipc	a0,0x240
    80005a60:	6e450513          	addi	a0,a0,1764 # 80246140 <cons>
    80005a64:	00000097          	auipc	ra,0x0
    80005a68:	7a4080e7          	jalr	1956(ra) # 80006208 <acquire>

  switch(c){
    80005a6c:	47d5                	li	a5,21
    80005a6e:	0af48663          	beq	s1,a5,80005b1a <consoleintr+0xcc>
    80005a72:	0297ca63          	blt	a5,s1,80005aa6 <consoleintr+0x58>
    80005a76:	47a1                	li	a5,8
    80005a78:	0ef48763          	beq	s1,a5,80005b66 <consoleintr+0x118>
    80005a7c:	47c1                	li	a5,16
    80005a7e:	10f49a63          	bne	s1,a5,80005b92 <consoleintr+0x144>
  case C('P'):  // Print process list.
    procdump();
    80005a82:	ffffc097          	auipc	ra,0xffffc
    80005a86:	07a080e7          	jalr	122(ra) # 80001afc <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80005a8a:	00240517          	auipc	a0,0x240
    80005a8e:	6b650513          	addi	a0,a0,1718 # 80246140 <cons>
    80005a92:	00001097          	auipc	ra,0x1
    80005a96:	82a080e7          	jalr	-2006(ra) # 800062bc <release>
}
    80005a9a:	60e2                	ld	ra,24(sp)
    80005a9c:	6442                	ld	s0,16(sp)
    80005a9e:	64a2                	ld	s1,8(sp)
    80005aa0:	6902                	ld	s2,0(sp)
    80005aa2:	6105                	addi	sp,sp,32
    80005aa4:	8082                	ret
  switch(c){
    80005aa6:	07f00793          	li	a5,127
    80005aaa:	0af48e63          	beq	s1,a5,80005b66 <consoleintr+0x118>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    80005aae:	00240717          	auipc	a4,0x240
    80005ab2:	69270713          	addi	a4,a4,1682 # 80246140 <cons>
    80005ab6:	0a072783          	lw	a5,160(a4)
    80005aba:	09872703          	lw	a4,152(a4)
    80005abe:	9f99                	subw	a5,a5,a4
    80005ac0:	07f00713          	li	a4,127
    80005ac4:	fcf763e3          	bltu	a4,a5,80005a8a <consoleintr+0x3c>
      c = (c == '\r') ? '\n' : c;
    80005ac8:	47b5                	li	a5,13
    80005aca:	0cf48763          	beq	s1,a5,80005b98 <consoleintr+0x14a>
      consputc(c);
    80005ace:	8526                	mv	a0,s1
    80005ad0:	00000097          	auipc	ra,0x0
    80005ad4:	f3c080e7          	jalr	-196(ra) # 80005a0c <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80005ad8:	00240797          	auipc	a5,0x240
    80005adc:	66878793          	addi	a5,a5,1640 # 80246140 <cons>
    80005ae0:	0a07a703          	lw	a4,160(a5)
    80005ae4:	0017069b          	addiw	a3,a4,1
    80005ae8:	0006861b          	sext.w	a2,a3
    80005aec:	0ad7a023          	sw	a3,160(a5)
    80005af0:	07f77713          	andi	a4,a4,127
    80005af4:	97ba                	add	a5,a5,a4
    80005af6:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e == cons.r+INPUT_BUF){
    80005afa:	47a9                	li	a5,10
    80005afc:	0cf48563          	beq	s1,a5,80005bc6 <consoleintr+0x178>
    80005b00:	4791                	li	a5,4
    80005b02:	0cf48263          	beq	s1,a5,80005bc6 <consoleintr+0x178>
    80005b06:	00240797          	auipc	a5,0x240
    80005b0a:	6d27a783          	lw	a5,1746(a5) # 802461d8 <cons+0x98>
    80005b0e:	0807879b          	addiw	a5,a5,128
    80005b12:	f6f61ce3          	bne	a2,a5,80005a8a <consoleintr+0x3c>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80005b16:	863e                	mv	a2,a5
    80005b18:	a07d                	j	80005bc6 <consoleintr+0x178>
    while(cons.e != cons.w &&
    80005b1a:	00240717          	auipc	a4,0x240
    80005b1e:	62670713          	addi	a4,a4,1574 # 80246140 <cons>
    80005b22:	0a072783          	lw	a5,160(a4)
    80005b26:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    80005b2a:	00240497          	auipc	s1,0x240
    80005b2e:	61648493          	addi	s1,s1,1558 # 80246140 <cons>
    while(cons.e != cons.w &&
    80005b32:	4929                	li	s2,10
    80005b34:	f4f70be3          	beq	a4,a5,80005a8a <consoleintr+0x3c>
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    80005b38:	37fd                	addiw	a5,a5,-1
    80005b3a:	07f7f713          	andi	a4,a5,127
    80005b3e:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80005b40:	01874703          	lbu	a4,24(a4)
    80005b44:	f52703e3          	beq	a4,s2,80005a8a <consoleintr+0x3c>
      cons.e--;
    80005b48:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80005b4c:	10000513          	li	a0,256
    80005b50:	00000097          	auipc	ra,0x0
    80005b54:	ebc080e7          	jalr	-324(ra) # 80005a0c <consputc>
    while(cons.e != cons.w &&
    80005b58:	0a04a783          	lw	a5,160(s1)
    80005b5c:	09c4a703          	lw	a4,156(s1)
    80005b60:	fcf71ce3          	bne	a4,a5,80005b38 <consoleintr+0xea>
    80005b64:	b71d                	j	80005a8a <consoleintr+0x3c>
    if(cons.e != cons.w){
    80005b66:	00240717          	auipc	a4,0x240
    80005b6a:	5da70713          	addi	a4,a4,1498 # 80246140 <cons>
    80005b6e:	0a072783          	lw	a5,160(a4)
    80005b72:	09c72703          	lw	a4,156(a4)
    80005b76:	f0f70ae3          	beq	a4,a5,80005a8a <consoleintr+0x3c>
      cons.e--;
    80005b7a:	37fd                	addiw	a5,a5,-1
    80005b7c:	00240717          	auipc	a4,0x240
    80005b80:	66f72223          	sw	a5,1636(a4) # 802461e0 <cons+0xa0>
      consputc(BACKSPACE);
    80005b84:	10000513          	li	a0,256
    80005b88:	00000097          	auipc	ra,0x0
    80005b8c:	e84080e7          	jalr	-380(ra) # 80005a0c <consputc>
    80005b90:	bded                	j	80005a8a <consoleintr+0x3c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    80005b92:	ee048ce3          	beqz	s1,80005a8a <consoleintr+0x3c>
    80005b96:	bf21                	j	80005aae <consoleintr+0x60>
      consputc(c);
    80005b98:	4529                	li	a0,10
    80005b9a:	00000097          	auipc	ra,0x0
    80005b9e:	e72080e7          	jalr	-398(ra) # 80005a0c <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80005ba2:	00240797          	auipc	a5,0x240
    80005ba6:	59e78793          	addi	a5,a5,1438 # 80246140 <cons>
    80005baa:	0a07a703          	lw	a4,160(a5)
    80005bae:	0017069b          	addiw	a3,a4,1
    80005bb2:	0006861b          	sext.w	a2,a3
    80005bb6:	0ad7a023          	sw	a3,160(a5)
    80005bba:	07f77713          	andi	a4,a4,127
    80005bbe:	97ba                	add	a5,a5,a4
    80005bc0:	4729                	li	a4,10
    80005bc2:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80005bc6:	00240797          	auipc	a5,0x240
    80005bca:	60c7ab23          	sw	a2,1558(a5) # 802461dc <cons+0x9c>
        wakeup(&cons.r);
    80005bce:	00240517          	auipc	a0,0x240
    80005bd2:	60a50513          	addi	a0,a0,1546 # 802461d8 <cons+0x98>
    80005bd6:	ffffc097          	auipc	ra,0xffffc
    80005bda:	c62080e7          	jalr	-926(ra) # 80001838 <wakeup>
    80005bde:	b575                	j	80005a8a <consoleintr+0x3c>

0000000080005be0 <consoleinit>:

void
consoleinit(void)
{
    80005be0:	1141                	addi	sp,sp,-16
    80005be2:	e406                	sd	ra,8(sp)
    80005be4:	e022                	sd	s0,0(sp)
    80005be6:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80005be8:	00003597          	auipc	a1,0x3
    80005bec:	ba858593          	addi	a1,a1,-1112 # 80008790 <syscalls+0x3c8>
    80005bf0:	00240517          	auipc	a0,0x240
    80005bf4:	55050513          	addi	a0,a0,1360 # 80246140 <cons>
    80005bf8:	00000097          	auipc	ra,0x0
    80005bfc:	580080e7          	jalr	1408(ra) # 80006178 <initlock>

  uartinit();
    80005c00:	00000097          	auipc	ra,0x0
    80005c04:	32c080e7          	jalr	812(ra) # 80005f2c <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80005c08:	00233797          	auipc	a5,0x233
    80005c0c:	4c078793          	addi	a5,a5,1216 # 802390c8 <devsw>
    80005c10:	00000717          	auipc	a4,0x0
    80005c14:	cea70713          	addi	a4,a4,-790 # 800058fa <consoleread>
    80005c18:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80005c1a:	00000717          	auipc	a4,0x0
    80005c1e:	c7c70713          	addi	a4,a4,-900 # 80005896 <consolewrite>
    80005c22:	ef98                	sd	a4,24(a5)
}
    80005c24:	60a2                	ld	ra,8(sp)
    80005c26:	6402                	ld	s0,0(sp)
    80005c28:	0141                	addi	sp,sp,16
    80005c2a:	8082                	ret

0000000080005c2c <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    80005c2c:	7179                	addi	sp,sp,-48
    80005c2e:	f406                	sd	ra,40(sp)
    80005c30:	f022                	sd	s0,32(sp)
    80005c32:	ec26                	sd	s1,24(sp)
    80005c34:	e84a                	sd	s2,16(sp)
    80005c36:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    80005c38:	c219                	beqz	a2,80005c3e <printint+0x12>
    80005c3a:	08054763          	bltz	a0,80005cc8 <printint+0x9c>
    x = -xx;
  else
    x = xx;
    80005c3e:	2501                	sext.w	a0,a0
    80005c40:	4881                	li	a7,0
    80005c42:	fd040693          	addi	a3,s0,-48

  i = 0;
    80005c46:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    80005c48:	2581                	sext.w	a1,a1
    80005c4a:	00003617          	auipc	a2,0x3
    80005c4e:	b7660613          	addi	a2,a2,-1162 # 800087c0 <digits>
    80005c52:	883a                	mv	a6,a4
    80005c54:	2705                	addiw	a4,a4,1
    80005c56:	02b577bb          	remuw	a5,a0,a1
    80005c5a:	1782                	slli	a5,a5,0x20
    80005c5c:	9381                	srli	a5,a5,0x20
    80005c5e:	97b2                	add	a5,a5,a2
    80005c60:	0007c783          	lbu	a5,0(a5)
    80005c64:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    80005c68:	0005079b          	sext.w	a5,a0
    80005c6c:	02b5553b          	divuw	a0,a0,a1
    80005c70:	0685                	addi	a3,a3,1
    80005c72:	feb7f0e3          	bgeu	a5,a1,80005c52 <printint+0x26>

  if(sign)
    80005c76:	00088c63          	beqz	a7,80005c8e <printint+0x62>
    buf[i++] = '-';
    80005c7a:	fe070793          	addi	a5,a4,-32
    80005c7e:	00878733          	add	a4,a5,s0
    80005c82:	02d00793          	li	a5,45
    80005c86:	fef70823          	sb	a5,-16(a4)
    80005c8a:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
    80005c8e:	02e05763          	blez	a4,80005cbc <printint+0x90>
    80005c92:	fd040793          	addi	a5,s0,-48
    80005c96:	00e784b3          	add	s1,a5,a4
    80005c9a:	fff78913          	addi	s2,a5,-1
    80005c9e:	993a                	add	s2,s2,a4
    80005ca0:	377d                	addiw	a4,a4,-1
    80005ca2:	1702                	slli	a4,a4,0x20
    80005ca4:	9301                	srli	a4,a4,0x20
    80005ca6:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    80005caa:	fff4c503          	lbu	a0,-1(s1)
    80005cae:	00000097          	auipc	ra,0x0
    80005cb2:	d5e080e7          	jalr	-674(ra) # 80005a0c <consputc>
  while(--i >= 0)
    80005cb6:	14fd                	addi	s1,s1,-1
    80005cb8:	ff2499e3          	bne	s1,s2,80005caa <printint+0x7e>
}
    80005cbc:	70a2                	ld	ra,40(sp)
    80005cbe:	7402                	ld	s0,32(sp)
    80005cc0:	64e2                	ld	s1,24(sp)
    80005cc2:	6942                	ld	s2,16(sp)
    80005cc4:	6145                	addi	sp,sp,48
    80005cc6:	8082                	ret
    x = -xx;
    80005cc8:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    80005ccc:	4885                	li	a7,1
    x = -xx;
    80005cce:	bf95                	j	80005c42 <printint+0x16>

0000000080005cd0 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80005cd0:	1101                	addi	sp,sp,-32
    80005cd2:	ec06                	sd	ra,24(sp)
    80005cd4:	e822                	sd	s0,16(sp)
    80005cd6:	e426                	sd	s1,8(sp)
    80005cd8:	1000                	addi	s0,sp,32
    80005cda:	84aa                	mv	s1,a0
  pr.locking = 0;
    80005cdc:	00240797          	auipc	a5,0x240
    80005ce0:	5207a223          	sw	zero,1316(a5) # 80246200 <pr+0x18>
  printf("panic: ");
    80005ce4:	00003517          	auipc	a0,0x3
    80005ce8:	ab450513          	addi	a0,a0,-1356 # 80008798 <syscalls+0x3d0>
    80005cec:	00000097          	auipc	ra,0x0
    80005cf0:	02e080e7          	jalr	46(ra) # 80005d1a <printf>
  printf(s);
    80005cf4:	8526                	mv	a0,s1
    80005cf6:	00000097          	auipc	ra,0x0
    80005cfa:	024080e7          	jalr	36(ra) # 80005d1a <printf>
  printf("\n");
    80005cfe:	00002517          	auipc	a0,0x2
    80005d02:	34a50513          	addi	a0,a0,842 # 80008048 <etext+0x48>
    80005d06:	00000097          	auipc	ra,0x0
    80005d0a:	014080e7          	jalr	20(ra) # 80005d1a <printf>
  panicked = 1; // freeze uart output from other CPUs
    80005d0e:	4785                	li	a5,1
    80005d10:	00003717          	auipc	a4,0x3
    80005d14:	30f72623          	sw	a5,780(a4) # 8000901c <panicked>
  for(;;)
    80005d18:	a001                	j	80005d18 <panic+0x48>

0000000080005d1a <printf>:
{
    80005d1a:	7131                	addi	sp,sp,-192
    80005d1c:	fc86                	sd	ra,120(sp)
    80005d1e:	f8a2                	sd	s0,112(sp)
    80005d20:	f4a6                	sd	s1,104(sp)
    80005d22:	f0ca                	sd	s2,96(sp)
    80005d24:	ecce                	sd	s3,88(sp)
    80005d26:	e8d2                	sd	s4,80(sp)
    80005d28:	e4d6                	sd	s5,72(sp)
    80005d2a:	e0da                	sd	s6,64(sp)
    80005d2c:	fc5e                	sd	s7,56(sp)
    80005d2e:	f862                	sd	s8,48(sp)
    80005d30:	f466                	sd	s9,40(sp)
    80005d32:	f06a                	sd	s10,32(sp)
    80005d34:	ec6e                	sd	s11,24(sp)
    80005d36:	0100                	addi	s0,sp,128
    80005d38:	8a2a                	mv	s4,a0
    80005d3a:	e40c                	sd	a1,8(s0)
    80005d3c:	e810                	sd	a2,16(s0)
    80005d3e:	ec14                	sd	a3,24(s0)
    80005d40:	f018                	sd	a4,32(s0)
    80005d42:	f41c                	sd	a5,40(s0)
    80005d44:	03043823          	sd	a6,48(s0)
    80005d48:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    80005d4c:	00240d97          	auipc	s11,0x240
    80005d50:	4b4dad83          	lw	s11,1204(s11) # 80246200 <pr+0x18>
  if(locking)
    80005d54:	020d9b63          	bnez	s11,80005d8a <printf+0x70>
  if (fmt == 0)
    80005d58:	040a0263          	beqz	s4,80005d9c <printf+0x82>
  va_start(ap, fmt);
    80005d5c:	00840793          	addi	a5,s0,8
    80005d60:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80005d64:	000a4503          	lbu	a0,0(s4)
    80005d68:	14050f63          	beqz	a0,80005ec6 <printf+0x1ac>
    80005d6c:	4981                	li	s3,0
    if(c != '%'){
    80005d6e:	02500a93          	li	s5,37
    switch(c){
    80005d72:	07000b93          	li	s7,112
  consputc('x');
    80005d76:	4d41                	li	s10,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80005d78:	00003b17          	auipc	s6,0x3
    80005d7c:	a48b0b13          	addi	s6,s6,-1464 # 800087c0 <digits>
    switch(c){
    80005d80:	07300c93          	li	s9,115
    80005d84:	06400c13          	li	s8,100
    80005d88:	a82d                	j	80005dc2 <printf+0xa8>
    acquire(&pr.lock);
    80005d8a:	00240517          	auipc	a0,0x240
    80005d8e:	45e50513          	addi	a0,a0,1118 # 802461e8 <pr>
    80005d92:	00000097          	auipc	ra,0x0
    80005d96:	476080e7          	jalr	1142(ra) # 80006208 <acquire>
    80005d9a:	bf7d                	j	80005d58 <printf+0x3e>
    panic("null fmt");
    80005d9c:	00003517          	auipc	a0,0x3
    80005da0:	a0c50513          	addi	a0,a0,-1524 # 800087a8 <syscalls+0x3e0>
    80005da4:	00000097          	auipc	ra,0x0
    80005da8:	f2c080e7          	jalr	-212(ra) # 80005cd0 <panic>
      consputc(c);
    80005dac:	00000097          	auipc	ra,0x0
    80005db0:	c60080e7          	jalr	-928(ra) # 80005a0c <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80005db4:	2985                	addiw	s3,s3,1
    80005db6:	013a07b3          	add	a5,s4,s3
    80005dba:	0007c503          	lbu	a0,0(a5)
    80005dbe:	10050463          	beqz	a0,80005ec6 <printf+0x1ac>
    if(c != '%'){
    80005dc2:	ff5515e3          	bne	a0,s5,80005dac <printf+0x92>
    c = fmt[++i] & 0xff;
    80005dc6:	2985                	addiw	s3,s3,1
    80005dc8:	013a07b3          	add	a5,s4,s3
    80005dcc:	0007c783          	lbu	a5,0(a5)
    80005dd0:	0007849b          	sext.w	s1,a5
    if(c == 0)
    80005dd4:	cbed                	beqz	a5,80005ec6 <printf+0x1ac>
    switch(c){
    80005dd6:	05778a63          	beq	a5,s7,80005e2a <printf+0x110>
    80005dda:	02fbf663          	bgeu	s7,a5,80005e06 <printf+0xec>
    80005dde:	09978863          	beq	a5,s9,80005e6e <printf+0x154>
    80005de2:	07800713          	li	a4,120
    80005de6:	0ce79563          	bne	a5,a4,80005eb0 <printf+0x196>
      printint(va_arg(ap, int), 16, 1);
    80005dea:	f8843783          	ld	a5,-120(s0)
    80005dee:	00878713          	addi	a4,a5,8
    80005df2:	f8e43423          	sd	a4,-120(s0)
    80005df6:	4605                	li	a2,1
    80005df8:	85ea                	mv	a1,s10
    80005dfa:	4388                	lw	a0,0(a5)
    80005dfc:	00000097          	auipc	ra,0x0
    80005e00:	e30080e7          	jalr	-464(ra) # 80005c2c <printint>
      break;
    80005e04:	bf45                	j	80005db4 <printf+0x9a>
    switch(c){
    80005e06:	09578f63          	beq	a5,s5,80005ea4 <printf+0x18a>
    80005e0a:	0b879363          	bne	a5,s8,80005eb0 <printf+0x196>
      printint(va_arg(ap, int), 10, 1);
    80005e0e:	f8843783          	ld	a5,-120(s0)
    80005e12:	00878713          	addi	a4,a5,8
    80005e16:	f8e43423          	sd	a4,-120(s0)
    80005e1a:	4605                	li	a2,1
    80005e1c:	45a9                	li	a1,10
    80005e1e:	4388                	lw	a0,0(a5)
    80005e20:	00000097          	auipc	ra,0x0
    80005e24:	e0c080e7          	jalr	-500(ra) # 80005c2c <printint>
      break;
    80005e28:	b771                	j	80005db4 <printf+0x9a>
      printptr(va_arg(ap, uint64));
    80005e2a:	f8843783          	ld	a5,-120(s0)
    80005e2e:	00878713          	addi	a4,a5,8
    80005e32:	f8e43423          	sd	a4,-120(s0)
    80005e36:	0007b903          	ld	s2,0(a5)
  consputc('0');
    80005e3a:	03000513          	li	a0,48
    80005e3e:	00000097          	auipc	ra,0x0
    80005e42:	bce080e7          	jalr	-1074(ra) # 80005a0c <consputc>
  consputc('x');
    80005e46:	07800513          	li	a0,120
    80005e4a:	00000097          	auipc	ra,0x0
    80005e4e:	bc2080e7          	jalr	-1086(ra) # 80005a0c <consputc>
    80005e52:	84ea                	mv	s1,s10
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80005e54:	03c95793          	srli	a5,s2,0x3c
    80005e58:	97da                	add	a5,a5,s6
    80005e5a:	0007c503          	lbu	a0,0(a5)
    80005e5e:	00000097          	auipc	ra,0x0
    80005e62:	bae080e7          	jalr	-1106(ra) # 80005a0c <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    80005e66:	0912                	slli	s2,s2,0x4
    80005e68:	34fd                	addiw	s1,s1,-1
    80005e6a:	f4ed                	bnez	s1,80005e54 <printf+0x13a>
    80005e6c:	b7a1                	j	80005db4 <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    80005e6e:	f8843783          	ld	a5,-120(s0)
    80005e72:	00878713          	addi	a4,a5,8
    80005e76:	f8e43423          	sd	a4,-120(s0)
    80005e7a:	6384                	ld	s1,0(a5)
    80005e7c:	cc89                	beqz	s1,80005e96 <printf+0x17c>
      for(; *s; s++)
    80005e7e:	0004c503          	lbu	a0,0(s1)
    80005e82:	d90d                	beqz	a0,80005db4 <printf+0x9a>
        consputc(*s);
    80005e84:	00000097          	auipc	ra,0x0
    80005e88:	b88080e7          	jalr	-1144(ra) # 80005a0c <consputc>
      for(; *s; s++)
    80005e8c:	0485                	addi	s1,s1,1
    80005e8e:	0004c503          	lbu	a0,0(s1)
    80005e92:	f96d                	bnez	a0,80005e84 <printf+0x16a>
    80005e94:	b705                	j	80005db4 <printf+0x9a>
        s = "(null)";
    80005e96:	00003497          	auipc	s1,0x3
    80005e9a:	90a48493          	addi	s1,s1,-1782 # 800087a0 <syscalls+0x3d8>
      for(; *s; s++)
    80005e9e:	02800513          	li	a0,40
    80005ea2:	b7cd                	j	80005e84 <printf+0x16a>
      consputc('%');
    80005ea4:	8556                	mv	a0,s5
    80005ea6:	00000097          	auipc	ra,0x0
    80005eaa:	b66080e7          	jalr	-1178(ra) # 80005a0c <consputc>
      break;
    80005eae:	b719                	j	80005db4 <printf+0x9a>
      consputc('%');
    80005eb0:	8556                	mv	a0,s5
    80005eb2:	00000097          	auipc	ra,0x0
    80005eb6:	b5a080e7          	jalr	-1190(ra) # 80005a0c <consputc>
      consputc(c);
    80005eba:	8526                	mv	a0,s1
    80005ebc:	00000097          	auipc	ra,0x0
    80005ec0:	b50080e7          	jalr	-1200(ra) # 80005a0c <consputc>
      break;
    80005ec4:	bdc5                	j	80005db4 <printf+0x9a>
  if(locking)
    80005ec6:	020d9163          	bnez	s11,80005ee8 <printf+0x1ce>
}
    80005eca:	70e6                	ld	ra,120(sp)
    80005ecc:	7446                	ld	s0,112(sp)
    80005ece:	74a6                	ld	s1,104(sp)
    80005ed0:	7906                	ld	s2,96(sp)
    80005ed2:	69e6                	ld	s3,88(sp)
    80005ed4:	6a46                	ld	s4,80(sp)
    80005ed6:	6aa6                	ld	s5,72(sp)
    80005ed8:	6b06                	ld	s6,64(sp)
    80005eda:	7be2                	ld	s7,56(sp)
    80005edc:	7c42                	ld	s8,48(sp)
    80005ede:	7ca2                	ld	s9,40(sp)
    80005ee0:	7d02                	ld	s10,32(sp)
    80005ee2:	6de2                	ld	s11,24(sp)
    80005ee4:	6129                	addi	sp,sp,192
    80005ee6:	8082                	ret
    release(&pr.lock);
    80005ee8:	00240517          	auipc	a0,0x240
    80005eec:	30050513          	addi	a0,a0,768 # 802461e8 <pr>
    80005ef0:	00000097          	auipc	ra,0x0
    80005ef4:	3cc080e7          	jalr	972(ra) # 800062bc <release>
}
    80005ef8:	bfc9                	j	80005eca <printf+0x1b0>

0000000080005efa <printfinit>:
    ;
}

void
printfinit(void)
{
    80005efa:	1101                	addi	sp,sp,-32
    80005efc:	ec06                	sd	ra,24(sp)
    80005efe:	e822                	sd	s0,16(sp)
    80005f00:	e426                	sd	s1,8(sp)
    80005f02:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    80005f04:	00240497          	auipc	s1,0x240
    80005f08:	2e448493          	addi	s1,s1,740 # 802461e8 <pr>
    80005f0c:	00003597          	auipc	a1,0x3
    80005f10:	8ac58593          	addi	a1,a1,-1876 # 800087b8 <syscalls+0x3f0>
    80005f14:	8526                	mv	a0,s1
    80005f16:	00000097          	auipc	ra,0x0
    80005f1a:	262080e7          	jalr	610(ra) # 80006178 <initlock>
  pr.locking = 1;
    80005f1e:	4785                	li	a5,1
    80005f20:	cc9c                	sw	a5,24(s1)
}
    80005f22:	60e2                	ld	ra,24(sp)
    80005f24:	6442                	ld	s0,16(sp)
    80005f26:	64a2                	ld	s1,8(sp)
    80005f28:	6105                	addi	sp,sp,32
    80005f2a:	8082                	ret

0000000080005f2c <uartinit>:

void uartstart();

void
uartinit(void)
{
    80005f2c:	1141                	addi	sp,sp,-16
    80005f2e:	e406                	sd	ra,8(sp)
    80005f30:	e022                	sd	s0,0(sp)
    80005f32:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80005f34:	100007b7          	lui	a5,0x10000
    80005f38:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80005f3c:	f8000713          	li	a4,-128
    80005f40:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80005f44:	470d                	li	a4,3
    80005f46:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80005f4a:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    80005f4e:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80005f52:	469d                	li	a3,7
    80005f54:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80005f58:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    80005f5c:	00003597          	auipc	a1,0x3
    80005f60:	87c58593          	addi	a1,a1,-1924 # 800087d8 <digits+0x18>
    80005f64:	00240517          	auipc	a0,0x240
    80005f68:	2a450513          	addi	a0,a0,676 # 80246208 <uart_tx_lock>
    80005f6c:	00000097          	auipc	ra,0x0
    80005f70:	20c080e7          	jalr	524(ra) # 80006178 <initlock>
}
    80005f74:	60a2                	ld	ra,8(sp)
    80005f76:	6402                	ld	s0,0(sp)
    80005f78:	0141                	addi	sp,sp,16
    80005f7a:	8082                	ret

0000000080005f7c <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80005f7c:	1101                	addi	sp,sp,-32
    80005f7e:	ec06                	sd	ra,24(sp)
    80005f80:	e822                	sd	s0,16(sp)
    80005f82:	e426                	sd	s1,8(sp)
    80005f84:	1000                	addi	s0,sp,32
    80005f86:	84aa                	mv	s1,a0
  push_off();
    80005f88:	00000097          	auipc	ra,0x0
    80005f8c:	234080e7          	jalr	564(ra) # 800061bc <push_off>

  if(panicked){
    80005f90:	00003797          	auipc	a5,0x3
    80005f94:	08c7a783          	lw	a5,140(a5) # 8000901c <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005f98:	10000737          	lui	a4,0x10000
  if(panicked){
    80005f9c:	c391                	beqz	a5,80005fa0 <uartputc_sync+0x24>
    for(;;)
    80005f9e:	a001                	j	80005f9e <uartputc_sync+0x22>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005fa0:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    80005fa4:	0207f793          	andi	a5,a5,32
    80005fa8:	dfe5                	beqz	a5,80005fa0 <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    80005faa:	0ff4f513          	zext.b	a0,s1
    80005fae:	100007b7          	lui	a5,0x10000
    80005fb2:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    80005fb6:	00000097          	auipc	ra,0x0
    80005fba:	2a6080e7          	jalr	678(ra) # 8000625c <pop_off>
}
    80005fbe:	60e2                	ld	ra,24(sp)
    80005fc0:	6442                	ld	s0,16(sp)
    80005fc2:	64a2                	ld	s1,8(sp)
    80005fc4:	6105                	addi	sp,sp,32
    80005fc6:	8082                	ret

0000000080005fc8 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    80005fc8:	00003797          	auipc	a5,0x3
    80005fcc:	0587b783          	ld	a5,88(a5) # 80009020 <uart_tx_r>
    80005fd0:	00003717          	auipc	a4,0x3
    80005fd4:	05873703          	ld	a4,88(a4) # 80009028 <uart_tx_w>
    80005fd8:	06f70a63          	beq	a4,a5,8000604c <uartstart+0x84>
{
    80005fdc:	7139                	addi	sp,sp,-64
    80005fde:	fc06                	sd	ra,56(sp)
    80005fe0:	f822                	sd	s0,48(sp)
    80005fe2:	f426                	sd	s1,40(sp)
    80005fe4:	f04a                	sd	s2,32(sp)
    80005fe6:	ec4e                	sd	s3,24(sp)
    80005fe8:	e852                	sd	s4,16(sp)
    80005fea:	e456                	sd	s5,8(sp)
    80005fec:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80005fee:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    80005ff2:	00240a17          	auipc	s4,0x240
    80005ff6:	216a0a13          	addi	s4,s4,534 # 80246208 <uart_tx_lock>
    uart_tx_r += 1;
    80005ffa:	00003497          	auipc	s1,0x3
    80005ffe:	02648493          	addi	s1,s1,38 # 80009020 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    80006002:	00003997          	auipc	s3,0x3
    80006006:	02698993          	addi	s3,s3,38 # 80009028 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000600a:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    8000600e:	02077713          	andi	a4,a4,32
    80006012:	c705                	beqz	a4,8000603a <uartstart+0x72>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    80006014:	01f7f713          	andi	a4,a5,31
    80006018:	9752                	add	a4,a4,s4
    8000601a:	01874a83          	lbu	s5,24(a4)
    uart_tx_r += 1;
    8000601e:	0785                	addi	a5,a5,1
    80006020:	e09c                	sd	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    80006022:	8526                	mv	a0,s1
    80006024:	ffffc097          	auipc	ra,0xffffc
    80006028:	814080e7          	jalr	-2028(ra) # 80001838 <wakeup>
    
    WriteReg(THR, c);
    8000602c:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    80006030:	609c                	ld	a5,0(s1)
    80006032:	0009b703          	ld	a4,0(s3)
    80006036:	fcf71ae3          	bne	a4,a5,8000600a <uartstart+0x42>
  }
}
    8000603a:	70e2                	ld	ra,56(sp)
    8000603c:	7442                	ld	s0,48(sp)
    8000603e:	74a2                	ld	s1,40(sp)
    80006040:	7902                	ld	s2,32(sp)
    80006042:	69e2                	ld	s3,24(sp)
    80006044:	6a42                	ld	s4,16(sp)
    80006046:	6aa2                	ld	s5,8(sp)
    80006048:	6121                	addi	sp,sp,64
    8000604a:	8082                	ret
    8000604c:	8082                	ret

000000008000604e <uartputc>:
{
    8000604e:	7179                	addi	sp,sp,-48
    80006050:	f406                	sd	ra,40(sp)
    80006052:	f022                	sd	s0,32(sp)
    80006054:	ec26                	sd	s1,24(sp)
    80006056:	e84a                	sd	s2,16(sp)
    80006058:	e44e                	sd	s3,8(sp)
    8000605a:	e052                	sd	s4,0(sp)
    8000605c:	1800                	addi	s0,sp,48
    8000605e:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    80006060:	00240517          	auipc	a0,0x240
    80006064:	1a850513          	addi	a0,a0,424 # 80246208 <uart_tx_lock>
    80006068:	00000097          	auipc	ra,0x0
    8000606c:	1a0080e7          	jalr	416(ra) # 80006208 <acquire>
  if(panicked){
    80006070:	00003797          	auipc	a5,0x3
    80006074:	fac7a783          	lw	a5,-84(a5) # 8000901c <panicked>
    80006078:	c391                	beqz	a5,8000607c <uartputc+0x2e>
    for(;;)
    8000607a:	a001                	j	8000607a <uartputc+0x2c>
    if(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000607c:	00003717          	auipc	a4,0x3
    80006080:	fac73703          	ld	a4,-84(a4) # 80009028 <uart_tx_w>
    80006084:	00003797          	auipc	a5,0x3
    80006088:	f9c7b783          	ld	a5,-100(a5) # 80009020 <uart_tx_r>
    8000608c:	02078793          	addi	a5,a5,32
    80006090:	02e79b63          	bne	a5,a4,800060c6 <uartputc+0x78>
      sleep(&uart_tx_r, &uart_tx_lock);
    80006094:	00240997          	auipc	s3,0x240
    80006098:	17498993          	addi	s3,s3,372 # 80246208 <uart_tx_lock>
    8000609c:	00003497          	auipc	s1,0x3
    800060a0:	f8448493          	addi	s1,s1,-124 # 80009020 <uart_tx_r>
    if(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    800060a4:	00003917          	auipc	s2,0x3
    800060a8:	f8490913          	addi	s2,s2,-124 # 80009028 <uart_tx_w>
      sleep(&uart_tx_r, &uart_tx_lock);
    800060ac:	85ce                	mv	a1,s3
    800060ae:	8526                	mv	a0,s1
    800060b0:	ffffb097          	auipc	ra,0xffffb
    800060b4:	5fc080e7          	jalr	1532(ra) # 800016ac <sleep>
    if(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    800060b8:	00093703          	ld	a4,0(s2)
    800060bc:	609c                	ld	a5,0(s1)
    800060be:	02078793          	addi	a5,a5,32
    800060c2:	fee785e3          	beq	a5,a4,800060ac <uartputc+0x5e>
      uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    800060c6:	00240497          	auipc	s1,0x240
    800060ca:	14248493          	addi	s1,s1,322 # 80246208 <uart_tx_lock>
    800060ce:	01f77793          	andi	a5,a4,31
    800060d2:	97a6                	add	a5,a5,s1
    800060d4:	01478c23          	sb	s4,24(a5)
      uart_tx_w += 1;
    800060d8:	0705                	addi	a4,a4,1
    800060da:	00003797          	auipc	a5,0x3
    800060de:	f4e7b723          	sd	a4,-178(a5) # 80009028 <uart_tx_w>
      uartstart();
    800060e2:	00000097          	auipc	ra,0x0
    800060e6:	ee6080e7          	jalr	-282(ra) # 80005fc8 <uartstart>
      release(&uart_tx_lock);
    800060ea:	8526                	mv	a0,s1
    800060ec:	00000097          	auipc	ra,0x0
    800060f0:	1d0080e7          	jalr	464(ra) # 800062bc <release>
}
    800060f4:	70a2                	ld	ra,40(sp)
    800060f6:	7402                	ld	s0,32(sp)
    800060f8:	64e2                	ld	s1,24(sp)
    800060fa:	6942                	ld	s2,16(sp)
    800060fc:	69a2                	ld	s3,8(sp)
    800060fe:	6a02                	ld	s4,0(sp)
    80006100:	6145                	addi	sp,sp,48
    80006102:	8082                	ret

0000000080006104 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    80006104:	1141                	addi	sp,sp,-16
    80006106:	e422                	sd	s0,8(sp)
    80006108:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    8000610a:	100007b7          	lui	a5,0x10000
    8000610e:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80006112:	8b85                	andi	a5,a5,1
    80006114:	cb81                	beqz	a5,80006124 <uartgetc+0x20>
    // input data is ready.
    return ReadReg(RHR);
    80006116:	100007b7          	lui	a5,0x10000
    8000611a:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    8000611e:	6422                	ld	s0,8(sp)
    80006120:	0141                	addi	sp,sp,16
    80006122:	8082                	ret
    return -1;
    80006124:	557d                	li	a0,-1
    80006126:	bfe5                	j	8000611e <uartgetc+0x1a>

0000000080006128 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from trap.c.
void
uartintr(void)
{
    80006128:	1101                	addi	sp,sp,-32
    8000612a:	ec06                	sd	ra,24(sp)
    8000612c:	e822                	sd	s0,16(sp)
    8000612e:	e426                	sd	s1,8(sp)
    80006130:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80006132:	54fd                	li	s1,-1
    80006134:	a029                	j	8000613e <uartintr+0x16>
      break;
    consoleintr(c);
    80006136:	00000097          	auipc	ra,0x0
    8000613a:	918080e7          	jalr	-1768(ra) # 80005a4e <consoleintr>
    int c = uartgetc();
    8000613e:	00000097          	auipc	ra,0x0
    80006142:	fc6080e7          	jalr	-58(ra) # 80006104 <uartgetc>
    if(c == -1)
    80006146:	fe9518e3          	bne	a0,s1,80006136 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    8000614a:	00240497          	auipc	s1,0x240
    8000614e:	0be48493          	addi	s1,s1,190 # 80246208 <uart_tx_lock>
    80006152:	8526                	mv	a0,s1
    80006154:	00000097          	auipc	ra,0x0
    80006158:	0b4080e7          	jalr	180(ra) # 80006208 <acquire>
  uartstart();
    8000615c:	00000097          	auipc	ra,0x0
    80006160:	e6c080e7          	jalr	-404(ra) # 80005fc8 <uartstart>
  release(&uart_tx_lock);
    80006164:	8526                	mv	a0,s1
    80006166:	00000097          	auipc	ra,0x0
    8000616a:	156080e7          	jalr	342(ra) # 800062bc <release>
}
    8000616e:	60e2                	ld	ra,24(sp)
    80006170:	6442                	ld	s0,16(sp)
    80006172:	64a2                	ld	s1,8(sp)
    80006174:	6105                	addi	sp,sp,32
    80006176:	8082                	ret

0000000080006178 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80006178:	1141                	addi	sp,sp,-16
    8000617a:	e422                	sd	s0,8(sp)
    8000617c:	0800                	addi	s0,sp,16
  lk->name = name;
    8000617e:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80006180:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80006184:	00053823          	sd	zero,16(a0)
}
    80006188:	6422                	ld	s0,8(sp)
    8000618a:	0141                	addi	sp,sp,16
    8000618c:	8082                	ret

000000008000618e <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    8000618e:	411c                	lw	a5,0(a0)
    80006190:	e399                	bnez	a5,80006196 <holding+0x8>
    80006192:	4501                	li	a0,0
  return r;
}
    80006194:	8082                	ret
{
    80006196:	1101                	addi	sp,sp,-32
    80006198:	ec06                	sd	ra,24(sp)
    8000619a:	e822                	sd	s0,16(sp)
    8000619c:	e426                	sd	s1,8(sp)
    8000619e:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    800061a0:	6904                	ld	s1,16(a0)
    800061a2:	ffffb097          	auipc	ra,0xffffb
    800061a6:	e2a080e7          	jalr	-470(ra) # 80000fcc <mycpu>
    800061aa:	40a48533          	sub	a0,s1,a0
    800061ae:	00153513          	seqz	a0,a0
}
    800061b2:	60e2                	ld	ra,24(sp)
    800061b4:	6442                	ld	s0,16(sp)
    800061b6:	64a2                	ld	s1,8(sp)
    800061b8:	6105                	addi	sp,sp,32
    800061ba:	8082                	ret

00000000800061bc <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    800061bc:	1101                	addi	sp,sp,-32
    800061be:	ec06                	sd	ra,24(sp)
    800061c0:	e822                	sd	s0,16(sp)
    800061c2:	e426                	sd	s1,8(sp)
    800061c4:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800061c6:	100024f3          	csrr	s1,sstatus
    800061ca:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800061ce:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800061d0:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    800061d4:	ffffb097          	auipc	ra,0xffffb
    800061d8:	df8080e7          	jalr	-520(ra) # 80000fcc <mycpu>
    800061dc:	5d3c                	lw	a5,120(a0)
    800061de:	cf89                	beqz	a5,800061f8 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    800061e0:	ffffb097          	auipc	ra,0xffffb
    800061e4:	dec080e7          	jalr	-532(ra) # 80000fcc <mycpu>
    800061e8:	5d3c                	lw	a5,120(a0)
    800061ea:	2785                	addiw	a5,a5,1
    800061ec:	dd3c                	sw	a5,120(a0)
}
    800061ee:	60e2                	ld	ra,24(sp)
    800061f0:	6442                	ld	s0,16(sp)
    800061f2:	64a2                	ld	s1,8(sp)
    800061f4:	6105                	addi	sp,sp,32
    800061f6:	8082                	ret
    mycpu()->intena = old;
    800061f8:	ffffb097          	auipc	ra,0xffffb
    800061fc:	dd4080e7          	jalr	-556(ra) # 80000fcc <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80006200:	8085                	srli	s1,s1,0x1
    80006202:	8885                	andi	s1,s1,1
    80006204:	dd64                	sw	s1,124(a0)
    80006206:	bfe9                	j	800061e0 <push_off+0x24>

0000000080006208 <acquire>:
{
    80006208:	1101                	addi	sp,sp,-32
    8000620a:	ec06                	sd	ra,24(sp)
    8000620c:	e822                	sd	s0,16(sp)
    8000620e:	e426                	sd	s1,8(sp)
    80006210:	1000                	addi	s0,sp,32
    80006212:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80006214:	00000097          	auipc	ra,0x0
    80006218:	fa8080e7          	jalr	-88(ra) # 800061bc <push_off>
  if(holding(lk))
    8000621c:	8526                	mv	a0,s1
    8000621e:	00000097          	auipc	ra,0x0
    80006222:	f70080e7          	jalr	-144(ra) # 8000618e <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80006226:	4705                	li	a4,1
  if(holding(lk))
    80006228:	e115                	bnez	a0,8000624c <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    8000622a:	87ba                	mv	a5,a4
    8000622c:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80006230:	2781                	sext.w	a5,a5
    80006232:	ffe5                	bnez	a5,8000622a <acquire+0x22>
  __sync_synchronize();
    80006234:	0ff0000f          	fence
  lk->cpu = mycpu();
    80006238:	ffffb097          	auipc	ra,0xffffb
    8000623c:	d94080e7          	jalr	-620(ra) # 80000fcc <mycpu>
    80006240:	e888                	sd	a0,16(s1)
}
    80006242:	60e2                	ld	ra,24(sp)
    80006244:	6442                	ld	s0,16(sp)
    80006246:	64a2                	ld	s1,8(sp)
    80006248:	6105                	addi	sp,sp,32
    8000624a:	8082                	ret
    panic("acquire");
    8000624c:	00002517          	auipc	a0,0x2
    80006250:	59450513          	addi	a0,a0,1428 # 800087e0 <digits+0x20>
    80006254:	00000097          	auipc	ra,0x0
    80006258:	a7c080e7          	jalr	-1412(ra) # 80005cd0 <panic>

000000008000625c <pop_off>:

void
pop_off(void)
{
    8000625c:	1141                	addi	sp,sp,-16
    8000625e:	e406                	sd	ra,8(sp)
    80006260:	e022                	sd	s0,0(sp)
    80006262:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80006264:	ffffb097          	auipc	ra,0xffffb
    80006268:	d68080e7          	jalr	-664(ra) # 80000fcc <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000626c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80006270:	8b89                	andi	a5,a5,2
  if(intr_get())
    80006272:	e78d                	bnez	a5,8000629c <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80006274:	5d3c                	lw	a5,120(a0)
    80006276:	02f05b63          	blez	a5,800062ac <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    8000627a:	37fd                	addiw	a5,a5,-1
    8000627c:	0007871b          	sext.w	a4,a5
    80006280:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80006282:	eb09                	bnez	a4,80006294 <pop_off+0x38>
    80006284:	5d7c                	lw	a5,124(a0)
    80006286:	c799                	beqz	a5,80006294 <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80006288:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000628c:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80006290:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80006294:	60a2                	ld	ra,8(sp)
    80006296:	6402                	ld	s0,0(sp)
    80006298:	0141                	addi	sp,sp,16
    8000629a:	8082                	ret
    panic("pop_off - interruptible");
    8000629c:	00002517          	auipc	a0,0x2
    800062a0:	54c50513          	addi	a0,a0,1356 # 800087e8 <digits+0x28>
    800062a4:	00000097          	auipc	ra,0x0
    800062a8:	a2c080e7          	jalr	-1492(ra) # 80005cd0 <panic>
    panic("pop_off");
    800062ac:	00002517          	auipc	a0,0x2
    800062b0:	55450513          	addi	a0,a0,1364 # 80008800 <digits+0x40>
    800062b4:	00000097          	auipc	ra,0x0
    800062b8:	a1c080e7          	jalr	-1508(ra) # 80005cd0 <panic>

00000000800062bc <release>:
{
    800062bc:	1101                	addi	sp,sp,-32
    800062be:	ec06                	sd	ra,24(sp)
    800062c0:	e822                	sd	s0,16(sp)
    800062c2:	e426                	sd	s1,8(sp)
    800062c4:	1000                	addi	s0,sp,32
    800062c6:	84aa                	mv	s1,a0
  if(!holding(lk))
    800062c8:	00000097          	auipc	ra,0x0
    800062cc:	ec6080e7          	jalr	-314(ra) # 8000618e <holding>
    800062d0:	c115                	beqz	a0,800062f4 <release+0x38>
  lk->cpu = 0;
    800062d2:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    800062d6:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    800062da:	0f50000f          	fence	iorw,ow
    800062de:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    800062e2:	00000097          	auipc	ra,0x0
    800062e6:	f7a080e7          	jalr	-134(ra) # 8000625c <pop_off>
}
    800062ea:	60e2                	ld	ra,24(sp)
    800062ec:	6442                	ld	s0,16(sp)
    800062ee:	64a2                	ld	s1,8(sp)
    800062f0:	6105                	addi	sp,sp,32
    800062f2:	8082                	ret
    panic("release");
    800062f4:	00002517          	auipc	a0,0x2
    800062f8:	51450513          	addi	a0,a0,1300 # 80008808 <digits+0x48>
    800062fc:	00000097          	auipc	ra,0x0
    80006300:	9d4080e7          	jalr	-1580(ra) # 80005cd0 <panic>
	...

0000000080007000 <_trampoline>:
    80007000:	14051573          	csrrw	a0,sscratch,a0
    80007004:	02153423          	sd	ra,40(a0)
    80007008:	02253823          	sd	sp,48(a0)
    8000700c:	02353c23          	sd	gp,56(a0)
    80007010:	04453023          	sd	tp,64(a0)
    80007014:	04553423          	sd	t0,72(a0)
    80007018:	04653823          	sd	t1,80(a0)
    8000701c:	04753c23          	sd	t2,88(a0)
    80007020:	f120                	sd	s0,96(a0)
    80007022:	f524                	sd	s1,104(a0)
    80007024:	fd2c                	sd	a1,120(a0)
    80007026:	e150                	sd	a2,128(a0)
    80007028:	e554                	sd	a3,136(a0)
    8000702a:	e958                	sd	a4,144(a0)
    8000702c:	ed5c                	sd	a5,152(a0)
    8000702e:	0b053023          	sd	a6,160(a0)
    80007032:	0b153423          	sd	a7,168(a0)
    80007036:	0b253823          	sd	s2,176(a0)
    8000703a:	0b353c23          	sd	s3,184(a0)
    8000703e:	0d453023          	sd	s4,192(a0)
    80007042:	0d553423          	sd	s5,200(a0)
    80007046:	0d653823          	sd	s6,208(a0)
    8000704a:	0d753c23          	sd	s7,216(a0)
    8000704e:	0f853023          	sd	s8,224(a0)
    80007052:	0f953423          	sd	s9,232(a0)
    80007056:	0fa53823          	sd	s10,240(a0)
    8000705a:	0fb53c23          	sd	s11,248(a0)
    8000705e:	11c53023          	sd	t3,256(a0)
    80007062:	11d53423          	sd	t4,264(a0)
    80007066:	11e53823          	sd	t5,272(a0)
    8000706a:	11f53c23          	sd	t6,280(a0)
    8000706e:	140022f3          	csrr	t0,sscratch
    80007072:	06553823          	sd	t0,112(a0)
    80007076:	00853103          	ld	sp,8(a0)
    8000707a:	02053203          	ld	tp,32(a0)
    8000707e:	01053283          	ld	t0,16(a0)
    80007082:	00053303          	ld	t1,0(a0)
    80007086:	18031073          	csrw	satp,t1
    8000708a:	12000073          	sfence.vma
    8000708e:	8282                	jr	t0

0000000080007090 <userret>:
    80007090:	18059073          	csrw	satp,a1
    80007094:	12000073          	sfence.vma
    80007098:	07053283          	ld	t0,112(a0)
    8000709c:	14029073          	csrw	sscratch,t0
    800070a0:	02853083          	ld	ra,40(a0)
    800070a4:	03053103          	ld	sp,48(a0)
    800070a8:	03853183          	ld	gp,56(a0)
    800070ac:	04053203          	ld	tp,64(a0)
    800070b0:	04853283          	ld	t0,72(a0)
    800070b4:	05053303          	ld	t1,80(a0)
    800070b8:	05853383          	ld	t2,88(a0)
    800070bc:	7120                	ld	s0,96(a0)
    800070be:	7524                	ld	s1,104(a0)
    800070c0:	7d2c                	ld	a1,120(a0)
    800070c2:	6150                	ld	a2,128(a0)
    800070c4:	6554                	ld	a3,136(a0)
    800070c6:	6958                	ld	a4,144(a0)
    800070c8:	6d5c                	ld	a5,152(a0)
    800070ca:	0a053803          	ld	a6,160(a0)
    800070ce:	0a853883          	ld	a7,168(a0)
    800070d2:	0b053903          	ld	s2,176(a0)
    800070d6:	0b853983          	ld	s3,184(a0)
    800070da:	0c053a03          	ld	s4,192(a0)
    800070de:	0c853a83          	ld	s5,200(a0)
    800070e2:	0d053b03          	ld	s6,208(a0)
    800070e6:	0d853b83          	ld	s7,216(a0)
    800070ea:	0e053c03          	ld	s8,224(a0)
    800070ee:	0e853c83          	ld	s9,232(a0)
    800070f2:	0f053d03          	ld	s10,240(a0)
    800070f6:	0f853d83          	ld	s11,248(a0)
    800070fa:	10053e03          	ld	t3,256(a0)
    800070fe:	10853e83          	ld	t4,264(a0)
    80007102:	11053f03          	ld	t5,272(a0)
    80007106:	11853f83          	ld	t6,280(a0)
    8000710a:	14051573          	csrrw	a0,sscratch,a0
    8000710e:	10200073          	sret
	...
