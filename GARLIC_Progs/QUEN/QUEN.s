	.arch armv5te
	.eabi_attribute 23, 1
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 6
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"QUEN.c"
	.text
	.align	2
	.global	resolverNReinas
	.syntax unified
	.arm
	.fpu softvfp
	.type	resolverNReinas, %function
resolverNReinas:
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 0, uses_anonymous_args = 0
	str	lr, [sp, #-4]!
	sub	sp, sp, #28
	str	r0, [sp, #12]
	str	r1, [sp, #8]
	str	r2, [sp, #4]
	ldr	r2, [sp, #8]
	ldr	r3, [sp, #4]
	cmp	r2, r3
	blt	.L2
	mov	r3, #1
	b	.L3
.L2:
	mov	r3, #0
	str	r3, [sp, #20]
	b	.L4
.L7:
	ldr	r3, [sp, #4]
	ldr	r2, [sp, #8]
	ldr	r1, [sp, #20]
	ldr	r0, [sp, #12]
	bl	esSeguro
	mov	r3, r0
	cmp	r3, #0
	beq	.L5
	ldr	r2, [sp, #20]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #12]
	add	r2, r3, r2
	ldr	r3, [sp, #8]
	add	r3, r2, r3
	mov	r2, #81
	strb	r2, [r3]
	ldr	r3, [sp, #8]
	add	r3, r3, #1
	ldr	r2, [sp, #4]
	mov	r1, r3
	ldr	r0, [sp, #12]
	bl	resolverNReinas
	mov	r3, r0
	cmp	r3, #0
	beq	.L6
	mov	r3, #1
	b	.L3
.L6:
	ldr	r2, [sp, #20]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #12]
	add	r2, r3, r2
	ldr	r3, [sp, #8]
	add	r3, r2, r3
	mov	r2, #46
	strb	r2, [r3]
.L5:
	ldr	r3, [sp, #20]
	add	r3, r3, #1
	str	r3, [sp, #20]
.L4:
	ldr	r2, [sp, #20]
	ldr	r3, [sp, #4]
	cmp	r2, r3
	blt	.L7
	mov	r3, #0
.L3:
	mov	r0, r3
	add	sp, sp, #28
	@ sp needed
	ldr	pc, [sp], #4
	.size	resolverNReinas, .-resolverNReinas
	.align	2
	.global	esSeguro
	.syntax unified
	.arm
	.fpu softvfp
	.type	esSeguro, %function
esSeguro:
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 0, uses_anonymous_args = 0
	@ link register save eliminated.
	sub	sp, sp, #24
	str	r0, [sp, #12]
	str	r1, [sp, #8]
	str	r2, [sp, #4]
	str	r3, [sp]
	mov	r3, #0
	str	r3, [sp, #20]
	b	.L9
.L12:
	ldr	r2, [sp, #8]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #12]
	add	r2, r3, r2
	ldr	r3, [sp, #20]
	add	r3, r2, r3
	ldrb	r3, [r3]	@ zero_extendqisi2
	cmp	r3, #81
	bne	.L10
	mov	r3, #0
	b	.L11
.L10:
	ldr	r3, [sp, #20]
	add	r3, r3, #1
	str	r3, [sp, #20]
.L9:
	ldr	r2, [sp, #20]
	ldr	r3, [sp, #4]
	cmp	r2, r3
	blt	.L12
	ldr	r3, [sp, #8]
	str	r3, [sp, #20]
	ldr	r3, [sp, #4]
	str	r3, [sp, #16]
	b	.L13
.L16:
	ldr	r2, [sp, #20]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #12]
	add	r2, r3, r2
	ldr	r3, [sp, #16]
	add	r3, r2, r3
	ldrb	r3, [r3]	@ zero_extendqisi2
	cmp	r3, #81
	bne	.L14
	mov	r3, #0
	b	.L11
.L14:
	ldr	r3, [sp, #20]
	sub	r3, r3, #1
	str	r3, [sp, #20]
	ldr	r3, [sp, #16]
	sub	r3, r3, #1
	str	r3, [sp, #16]
.L13:
	ldr	r3, [sp, #20]
	cmp	r3, #0
	blt	.L15
	ldr	r3, [sp, #16]
	cmp	r3, #0
	bge	.L16
.L15:
	ldr	r3, [sp, #8]
	str	r3, [sp, #20]
	ldr	r3, [sp, #4]
	str	r3, [sp, #16]
	b	.L17
.L20:
	ldr	r2, [sp, #20]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #12]
	add	r2, r3, r2
	ldr	r3, [sp, #16]
	add	r3, r2, r3
	ldrb	r3, [r3]	@ zero_extendqisi2
	cmp	r3, #81
	bne	.L18
	mov	r3, #0
	b	.L11
.L18:
	ldr	r3, [sp, #20]
	add	r3, r3, #1
	str	r3, [sp, #20]
	ldr	r3, [sp, #16]
	sub	r3, r3, #1
	str	r3, [sp, #16]
.L17:
	ldr	r3, [sp, #16]
	cmp	r3, #0
	blt	.L19
	ldr	r2, [sp, #20]
	ldr	r3, [sp]
	cmp	r2, r3
	blt	.L20
.L19:
	mov	r3, #1
.L11:
	mov	r0, r3
	add	sp, sp, #24
	@ sp needed
	bx	lr
	.size	esSeguro, .-esSeguro
	.section	.rodata
	.align	2
.LC0:
	.ascii	"%c \000"
	.align	2
.LC1:
	.ascii	"\012\000"
	.text
	.align	2
	.global	imprimirTablero
	.syntax unified
	.arm
	.fpu softvfp
	.type	imprimirTablero, %function
imprimirTablero:
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 0, uses_anonymous_args = 0
	str	lr, [sp, #-4]!
	sub	sp, sp, #20
	str	r0, [sp, #4]
	str	r1, [sp]
	mov	r3, #0
	str	r3, [sp, #12]
	b	.L22
.L25:
	mov	r3, #0
	str	r3, [sp, #8]
	b	.L23
.L24:
	ldr	r2, [sp, #12]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	mov	r2, r3
	ldr	r3, [sp, #4]
	add	r2, r3, r2
	ldr	r3, [sp, #8]
	add	r3, r2, r3
	ldrb	r3, [r3]	@ zero_extendqisi2
	mov	r1, r3
	ldr	r0, .L27
	bl	GARLIC_printf
	ldr	r3, [sp, #8]
	add	r3, r3, #1
	str	r3, [sp, #8]
.L23:
	ldr	r2, [sp, #8]
	ldr	r3, [sp]
	cmp	r2, r3
	blt	.L24
	ldr	r0, .L27+4
	bl	GARLIC_printf
	ldr	r3, [sp, #12]
	add	r3, r3, #1
	str	r3, [sp, #12]
.L22:
	ldr	r2, [sp, #12]
	ldr	r3, [sp]
	cmp	r2, r3
	blt	.L25
	ldr	r0, .L27+4
	bl	GARLIC_printf
	mov	r3, #0
	mov	r0, r3
	add	sp, sp, #20
	@ sp needed
	ldr	pc, [sp], #4
.L28:
	.align	2
.L27:
	.word	.LC0
	.word	.LC1
	.size	imprimirTablero, .-imprimirTablero
	.section	.rodata
	.align	2
.LC2:
	.ascii	"Error: el numero de reinas debe estar entre 0y 3\012"
	.ascii	"\000"
	.align	2
.LC3:
	.ascii	"Evaluando para %d reinas\012\000"
	.text
	.align	2
	.global	_start
	.syntax unified
	.arm
	.fpu softvfp
	.type	_start, %function
_start:
	@ args = 0, pretend = 0, frame = 120
	@ frame_needed = 0, uses_anonymous_args = 0
	str	lr, [sp, #-4]!
	sub	sp, sp, #124
	str	r0, [sp, #4]
	ldr	r3, [sp, #4]
	cmp	r3, #0
	blt	.L30
	ldr	r3, [sp, #4]
	cmp	r3, #3
	ble	.L31
.L30:
	ldr	r0, .L38
	bl	GARLIC_printf
	mov	r3, #0
	b	.L37
.L31:
	ldr	r3, [sp, #4]
	add	r3, r3, #2
	lsl	r3, r3, #1
	str	r3, [sp, #108]
	ldr	r1, [sp, #108]
	ldr	r0, .L38+4
	bl	GARLIC_printf
	mov	r3, #0
	str	r3, [sp, #116]
	b	.L33
.L36:
	mov	r3, #0
	str	r3, [sp, #112]
	b	.L34
.L35:
	ldr	r2, [sp, #116]
	mov	r3, r2
	lsl	r3, r3, #2
	add	r3, r3, r2
	lsl	r3, r3, #1
	add	r2, sp, #120
	add	r2, r2, r3
	ldr	r3, [sp, #112]
	add	r3, r2, r3
	sub	r3, r3, #112
	mov	r2, #46
	strb	r2, [r3]
	ldr	r3, [sp, #112]
	add	r3, r3, #1
	str	r3, [sp, #112]
.L34:
	ldr	r2, [sp, #112]
	ldr	r3, [sp, #108]
	cmp	r2, r3
	blt	.L35
	ldr	r3, [sp, #116]
	add	r3, r3, #1
	str	r3, [sp, #116]
.L33:
	ldr	r2, [sp, #116]
	ldr	r3, [sp, #108]
	cmp	r2, r3
	blt	.L36
	add	r3, sp, #8
	ldr	r1, [sp, #108]
	mov	r0, r3
	bl	imprimirTablero
	add	r3, sp, #8
	ldr	r2, [sp, #108]
	mov	r1, #0
	mov	r0, r3
	bl	resolverNReinas
	add	r3, sp, #8
	ldr	r1, [sp, #108]
	mov	r0, r3
	bl	imprimirTablero
	mov	r3, #0
.L37:
	mov	r0, r3
	add	sp, sp, #124
	@ sp needed
	ldr	pc, [sp], #4
.L39:
	.align	2
.L38:
	.word	.LC2
	.word	.LC3
	.size	_start, .-_start
	.ident	"GCC: (devkitARM release 46) 6.3.0"
