	.arch armv5te
	.eabi_attribute 23, 1
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 6
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"SEQR.c"
	.section	.rodata
	.align	2
.LC0:
	.ascii	"Secuencia repetida en posiciones %d y %d.\012\000"
	.align	2
.LC1:
	.ascii	"Los valores repetidos son \000"
	.align	2
.LC2:
	.ascii	"%d \000"
	.align	2
.LC3:
	.ascii	"\012\012\000"
	.text
	.align	2
	.global	_start
	.syntax unified
	.arm
	.fpu softvfp
	.type	_start, %function
_start:
	@ args = 0, pretend = 0, frame = 48
	@ frame_needed = 1, uses_anonymous_args = 0
	push	{r4, r5, r6, fp, lr}
	add	fp, sp, #16
	sub	sp, sp, #52
	str	r0, [fp, #-64]
	mov	r1, sp
	mov	r6, r1
	mov	r1, #100
	str	r1, [fp, #-48]
	ldr	ip, [fp, #-48]
	sub	r1, ip, #1
	str	r1, [fp, #-52]
	mov	r1, ip
	mov	r0, r1
	mov	r1, #0
	lsl	r5, r1, #5
	orr	r5, r5, r0, lsr #27
	lsl	r4, r0, #5
	mov	r1, ip
	mov	r0, r1
	mov	r1, #0
	lsl	r3, r1, #5
	orr	r3, r3, r0, lsr #27
	lsl	r2, r0, #5
	mov	r3, ip
	lsl	r3, r3, #2
	add	r3, r3, #3
	add	r3, r3, #7
	lsr	r3, r3, #3
	lsl	r3, r3, #3
	sub	sp, sp, r3
	mov	r3, sp
	add	r3, r3, #3
	lsr	r3, r3, #2
	lsl	r3, r3, #2
	str	r3, [fp, #-56]
	mov	r3, #0
	str	r3, [fp, #-24]
	b	.L2
.L3:
	bl	GARLIC_random
	mov	r1, r0
	ldr	r3, .L15
	smull	r2, r3, r1, r3
	asr	r2, r3, #2
	asr	r3, r1, #31
	sub	r2, r2, r3
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	sub	r2, r1, r3
	ldr	r3, [fp, #-56]
	ldr	r1, [fp, #-24]
	str	r2, [r3, r1, lsl #2]
	ldr	r3, [fp, #-24]
	add	r3, r3, #1
	str	r3, [fp, #-24]
.L2:
	ldr	r2, [fp, #-24]
	ldr	r3, [fp, #-48]
	cmp	r2, r3
	blt	.L3
	mov	r3, #0
	str	r3, [fp, #-28]
	b	.L4
.L13:
	ldr	r3, [fp, #-28]
	add	r3, r3, #1
	str	r3, [fp, #-32]
	b	.L5
.L12:
	mov	r3, #0
	str	r3, [fp, #-36]
	mov	r3, #0
	str	r3, [fp, #-40]
	b	.L6
.L8:
	ldr	r2, [fp, #-28]
	ldr	r3, [fp, #-40]
	add	r2, r2, r3
	ldr	r3, [fp, #-56]
	ldr	r2, [r3, r2, lsl #2]
	ldr	r1, [fp, #-32]
	ldr	r3, [fp, #-40]
	add	r1, r1, r3
	ldr	r3, [fp, #-56]
	ldr	r3, [r3, r1, lsl #2]
	cmp	r2, r3
	bne	.L7
	ldr	r3, [fp, #-36]
	add	r3, r3, #1
	str	r3, [fp, #-36]
.L7:
	ldr	r3, [fp, #-40]
	add	r3, r3, #1
	str	r3, [fp, #-40]
.L6:
	ldr	r3, [fp, #-64]
	add	r2, r3, #2
	ldr	r3, [fp, #-40]
	cmp	r2, r3
	bgt	.L8
	ldr	r3, [fp, #-64]
	add	r2, r3, #2
	ldr	r3, [fp, #-36]
	cmp	r2, r3
	bne	.L9
	ldr	r2, [fp, #-32]
	ldr	r1, [fp, #-28]
	ldr	r0, .L15+4
	bl	GARLIC_printf
	ldr	r0, .L15+8
	bl	GARLIC_printf
	mov	r3, #0
	str	r3, [fp, #-44]
	b	.L10
.L11:
	ldr	r2, [fp, #-28]
	ldr	r3, [fp, #-44]
	add	r2, r2, r3
	ldr	r3, [fp, #-56]
	ldr	r3, [r3, r2, lsl #2]
	mov	r1, r3
	ldr	r0, .L15+12
	bl	GARLIC_printf
	ldr	r3, [fp, #-44]
	add	r3, r3, #1
	str	r3, [fp, #-44]
.L10:
	ldr	r3, [fp, #-64]
	add	r2, r3, #2
	ldr	r3, [fp, #-44]
	cmp	r2, r3
	bgt	.L11
	ldr	r0, .L15+16
	bl	GARLIC_printf
.L9:
	ldr	r3, [fp, #-32]
	add	r3, r3, #1
	str	r3, [fp, #-32]
.L5:
	ldr	r2, [fp, #-48]
	ldr	r3, [fp, #-64]
	sub	r3, r2, r3
	sub	r2, r3, #1
	ldr	r3, [fp, #-32]
	cmp	r2, r3
	bge	.L12
	ldr	r3, [fp, #-28]
	add	r3, r3, #1
	str	r3, [fp, #-28]
.L4:
	ldr	r2, [fp, #-48]
	ldr	r3, [fp, #-64]
	sub	r3, r2, r3
	sub	r2, r3, #2
	ldr	r3, [fp, #-28]
	cmp	r2, r3
	bge	.L13
	mov	r3, #0
	mov	sp, r6
	mov	r0, r3
	sub	sp, fp, #16
	@ sp needed
	pop	{r4, r5, r6, fp, pc}
.L16:
	.align	2
.L15:
	.word	1717986919
	.word	.LC0
	.word	.LC1
	.word	.LC2
	.word	.LC3
	.size	_start, .-_start
	.ident	"GCC: (devkitARM release 46) 6.3.0"
