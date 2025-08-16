	.arch armv5te
	.eabi_attribute 23, 1
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 6
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"HOLA.c"
	.section	.rodata
	.align	2
.LC0:
	.ascii	"aaaaaaaaaaaaaaaaaaaaaaa\012\000"
	.text
	.align	2
	.global	test
	.syntax unified
	.arm
	.fpu softvfp
	.type	test, %function
test:
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 0, uses_anonymous_args = 0
	str	lr, [sp, #-4]!
	sub	sp, sp, #12
	mov	r3, #0
	str	r3, [sp, #4]
	mov	r3, #0
	str	r3, [sp, #4]
	b	.L2
.L3:
	ldr	r0, .L4
	bl	GARLIC_printf
	ldr	r3, [sp, #4]
	add	r3, r3, #1
	str	r3, [sp, #4]
.L2:
	ldr	r3, [sp, #4]
	cmp	r3, #49
	ble	.L3
	nop
	add	sp, sp, #12
	@ sp needed
	ldr	pc, [sp], #4
.L5:
	.align	2
.L4:
	.word	.LC0
	.size	test, .-test
	.section	.rodata
	.align	2
.LC1:
	.ascii	"-- Programa HOLA  -  PID (%d) --\012\000"
	.text
	.align	2
	.global	_start
	.syntax unified
	.arm
	.fpu softvfp
	.type	_start, %function
_start:
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 0, uses_anonymous_args = 0
	str	lr, [sp, #-4]!
	sub	sp, sp, #20
	str	r0, [sp, #12]
	ldr	r3, [sp, #12]
	cmp	r3, #0
	bge	.L7
	mov	r3, #0
	str	r3, [sp, #12]
	b	.L8
.L7:
	ldr	r3, [sp, #12]
	cmp	r3, #3
	ble	.L8
	mov	r3, #3
	str	r3, [sp, #12]
.L8:
	bl	GARLIC_pid
	mov	r1, r0
	mov	r3, #2
	str	r3, [sp, #4]
	mov	r3, #2
	str	r3, [sp]
	mov	r3, #2
	mov	r2, #2
	ldr	r0, .L10
	bl	GARLIC_printf
	bl	test
	mov	r3, #0
	mov	r0, r3
	add	sp, sp, #20
	@ sp needed
	ldr	pc, [sp], #4
.L11:
	.align	2
.L10:
	.word	.LC1
	.size	_start, .-_start
	.ident	"GCC: (devkitARM release 46) 6.3.0"
