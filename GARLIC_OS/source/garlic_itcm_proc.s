
@;==============================================================================
@;
@;	"garlic_itcm_proc.s":	process control functions code (1.0)
@;						(see "garlic_system.h" for function descriptions)
@;
@;==============================================================================

.section .itcm,"ax",%progbits

	.arm
	.align 2
	
	.global _gp_WaitForVBlank
	@; routine to pause the processor while no vertical blanking interrupt
	@; (VBL) occurs; it's a substitute for "swi #5", which avoids
	@; the need to switch to supervisor mode in GARLIC processes
_gp_WaitForVBlank:
	push {r0-r1, lr}
	ldr r0, =__irq_flags
.Lwait_espera:
	mcr p15, 0, lr, c7, c0, 4	@; HALT (suspend until new interrupt)
	ldr r1, [r0]			@; R1 = [__irq_flags]
	tst r1, #1				@; check IRQ_VBL flag
	beq .Lwait_espera		@; repeat loop while IRQ_VBL doesn't exist
	bic r1, #1
	str r1, [r0]			@; clear the IRQ_VBL flag
	pop {r0-r1, pc}


	.global _gp_IntrMain
	@; Main interrupt handler for the Garlic system
_gp_IntrMain:
	mov	r12, #0x4000000
	add	r12, r12, #0x208	@; R12 = interrupt control registers base	
	ldr	r2, [r12, #0x08]	@; R2 = REG_IE (bit mask with allowed interrupts)
	ldr	r1, [r12, #0x0C]	@; R1 = REG_IF (bit mask with active interrupts)
	and r1, r1, r2			@; filter active interrupts with allowed interrupts
	ldr	r2, =irqTable
.Lintr_find:				@; search for specific interrupt handlers
	ldr r0, [r2, #4]		@; R0 = interrupt mask of indexed handler
	cmp	r0, #0				@; if mask = zero, end of handler vector
	beq	.Lintr_setflags		@; (abandon handler search loop)
	ands r0, r0, r1			@; determine if the indexed handler attends to one
	beq	.Lintr_cont1		@; of the active interrupts
	ldr	r3, [r2]			@; R3 = jump address of indexed handler
	cmp	r3, #0
	beq	.Lintr_ret			@; abandon if address = 0
	mov r2, lr				@; save return address
	blx	r3					@; invoke the indexed handler
	mov lr, r2				@; recover return address
	b .Lintr_ret			@; exit the search loop
.Lintr_cont1:	
	add	r2, r2, #8			@; move to the next index of the vector of
	b	.Lintr_find			@; specific interrupt handlers
.Lintr_ret:
	mov r1, r0				@; indicates which interrupt has been served
.Lintr_setflags:
	str	r1, [r12, #0x0C]	@; REG_IF = R1 (communicates served interrupt)
	ldr	r0, =__irq_flags	@; R0 = IRQ flags address for IntrWait management
	ldr	r3, [r0]
	orr	r3, r3, r1			@; activate the flag corresponding to the served
	str	r3, [r0]			@; interrupt (all if the corresponding handler
							@; has not been found)
	mov	pc,lr				@; return to the BIOS IRQ exception handler

	.global _gp_rsiVBL
	@; Garlic VBL (Vertical BLank) interrupt handler:
	@; handles updating ticks, process switching, etc.

_gp_rsiVBL:
	push {r4-r7, lr}
		
	@; Increment the general tick counter _gd_tickCount
		ldr r4, =_gd_tickCount
		ldr r5, [r4]
		add r5, r5, #1
		str r5, [r4]
		
	@; Detect if there's any pending process in the Ready queue, if there isn't, the ISR ends without changing context
		ldr r4, =_gd_nReady
		ldr r5, [r4]
		cmp r5, #0
		beq .Lexit_gp_rsiVBL	
		
	@; If the process to be preempted (replaced) is from the operating system, save the process context
		ldr r6, =_gd_pidz
		ldr r7, [r6]
		cmp r7, #0				@; THEORY, _gd_pidz=0 means current process is from the operating system
		beq .LguardarContext		
	
	@; If it's not, and the PID is 0, it means it's a finished program process, DO NOT save the current process context and jump to next point (PID = 28 high-order bits of _gd_pidz)
		lsr r7, #4		@; Compare _gd_pidz == 0
		cmp r7, #0
		beq .LrestaurarProcesSeguent
		
	@; If the current process hasn't finished its partial quantums, continue with itself
		ldr r7, [r6]
		and r7, #0xf
		ldr r4, =_gd_amabilidadRestante		
		ldrb r5, [r4, r7]					@; Get available quantums from the amabilidadRestante vector	
		cmp r5, #1							@; If it's 0, it will have to change process
		beq .LguardarContext				@; Otherwise, subtract 1 and continue
		sub r5, #1
		strb r5, [r4, r7]
		b .Lexit_gp_rsiVBL
		
.LguardarContext:		
	@; save the current process context
		@; r4 =_gd_nReady
		ldr r4, =_gd_nReady
		@; r5 = _gn_nReady
		ldr r5, [r4]
		@; r6 = _gd_pidz
		ldr r6, =_gd_pidz
	bl _gp_salvarProc
	
.LrestaurarProcesSeguent:
	@; restore the next process from the Ready queue
		@; Same for here
	bl _gp_restaurarProc
	
.Lexit_gp_rsiVBL:
	pop {r4-r7, pc}

	@; Routine to save the state of the interrupted process in the corresponding entry of the _gd_pcbs vector
	
	@;Parameters
		@; R4: _gd_nReady address
		@; R5: number of processes in READY
		@; R6: _gd_pidz address (Where the PID and "socket" of the currently executing process is stored)
	@;Result
		@; R5: new number of processes in READY (+1 (adding the same process))
_gp_salvarProc:
	
	push {r8-r11, lr}
	
	@; Save the socket number of the process to be preempted at the last position of the Ready queue
	ldr r8, =_gd_qReady
	ldr r9, [r6]
	and r9, r9, #0xF		@; Mask to get socket number
	strb r9, [r8, r5]		@; Save to _gd_qReady->nReady positions
	add r5, #1				@; There's one more process in ready
	str r5, [r4]
	
	@; Restore the remaining quantums
	ldr r8, =_gd_amabilidad
	ldr r10, =_gd_amabilidadRestante
	ldrb r8, [r8, r9]
	rsb r8, #4
	strb r8, [r10, r9]
	
	@; Save R15 value of the process to be preempted in the PC of the element in _gd_pcbs[z]
		@; Get memory position _gd_pcbs[z]
	ldr r8, =_gd_pcbs		@; r8 = _gd_pcbs
	mov r10, #0x18			@; To advance one position of _gd_pcbs[n] you need to jump 24 positions (6 ints)
	mla r8, r10, r9, r8		@; r8=gd_pcbs[z]
	
		@; Save pc
	mov r10, sp		@; r9=LR address(ret.Proc) (Manual_Fase_1.pdf page 64 and 65)
	ldr r9, [r10, #60]			@; r9= SP value
	str r9, [r8, #4]		
	
	@; Save the CPSR to the same place as the previous section (spsr because it has changed mode)
	mrs r10, spsr
	str r10, [r8, #0xc]
	
	@; Save SP_irq pointer
	mov r11, sp
	
	@; Change execution mode of the interrupted process (to system mode (page 64))
	mrs r10, cpsr
	orr r10, r10, #0x1f
	msr cpsr, r10
	
	@; Stack the value of registers R0-R12+R14 of the process to be preempted onto its own stack
		
		@; r14
	push {r14}
		
		@; r12	
	ldr r9, [r11, #56]
	push {r9}
		
		@; r11	
	ldr r9, [r11, #12]
	push {r9}
		
		@; r10	
	ldr r9, [r11, #8]
	push {r9}
		
		@; r9	
	ldr r9, [r11, #4]
	push {r9}
		
		@; r8	
	ldr r9, [r11]
	push {r9}
		
		@; r7
	ldr r9, [r11, #32]
	push {r9}
		
		@; r6
	ldr r9, [r11, #28]
	push {r9}
		
		@; r5
	ldr r9, [r11, #24]
	push {r9}
		
		@; r4
	ldr r9, [r11, #20]
	push {r9}
		
		@; r3
	ldr r9, [r11, #52]
	push {r9}
		
		@; r2
	ldr r9, [r11, #48]
	push {r9}
		
		@; r1
	ldr r9, [r11, #44]
	push {r9}
			
		@; r0
	ldr r9, [r11, #40]
	push {r9}
	
	@; Save R13 value of the process to be preempted to the SP of _gd_pcbs[z]
	str r13, [r8, #0x8]
	
	@; Return to IRQ mode and exit _gp_salvarProc()
	mrs r10, cpsr
	bic r10, r10, #0x1f	
	orr r10, r10, #0x12
	msr cpsr, r10
	
	pop {r8-r11, pc}

	@; Routine to restore the state of the next process in the READY queue
	@; Parameters
		@; R4: _gd_nReady address
		@; R5: number of processes in READY
		@; R6: _gd_pidz address (This value is the PID and "socket")
_gp_restaurarProc:
	push {r8-r11, lr}
	
	@; Decrement number of READY processes
	sub r5, #1
	str r5, [r4]
	mov r8, r5

	@; The first process in the queue must go to Run
	@; Recover socket number to restore from the first position of the Ready queue
	ldr r9, =_gd_qReady
	ldrb r10, [r9]			@; it's char type
	
	@; Shift -1 positions to the rest of processes in the gd_qReady queue
	@; While number of remaining processes >0, gd_qReady[n]=gd_qReady[n+1]
.LbucleRestaurarProc:
	cmp r8, #0
	beq .LfiBucleRestaurarProc
	ldrb r11, [r9, #1]
	strb r11, [r9]
	add r9, #1
	sub r8, #1
	b .LbucleRestaurarProc
.LfiBucleRestaurarProc:
	
	@; Save the PID and socket number of the process to restore to the global variable _gd_pidz
	ldr r8, =_gd_pcbs
	mov r9, #0x18			@; Size of each one
	mla r8, r10, r9, r8		@; r8 = position of gd_pcb corresponding to the socket
	ldr r9, [r8]			@; r9=gd_pcb[z]PID
	orr r9, r10, r9, lsl#4	@; orr because the bits will already be at 0 (shifted)
	str r9, [r6]
	
	@; Recover the R15 value of the process to restore
	ldr r9, [r8, #4]
	str r9, [r13, #60]
	
	@; Recover the CPSR of the process to restore
	ldr r9, [r8, #0xc]
	msr spsr, r9
	
	@; change the execution mode of the process to restore
	mov r11, r13		@; save SP_irq for later
	mrs r9, cpsr
	orr r9, #0x1f
	msr cpsr, r9
	
	@; Recover the R13 register value of the process to restore
	ldr r13, [r8, #0x8]		@; The _gd_pcbs[z].SP -> current SP
	
	@; pop the values of registers R0-R12+R14 from the process stack to restore, and copy them to the IRQ mode stack
	pop {r10}			@; r0
	str r10, [r11, #40]	
	pop {r10}			@; r1
	str r10, [r11, #44]
	pop {r10}			@; r2
	str r10, [r11, #48]
	pop {r10}			@; r3
	str r10, [r11, #52]
	pop {r10}			@; r4
	str r10, [r11, #20]
	pop {r10}			@; r5
	str r10, [r11, #24]
	pop {r10}			@; r6
	str r10, [r11, #28]
	pop {r10}			@; r7
	str r10, [r11, #32]
	pop {r10}			@; r8
	str r10, [r11]
	pop {r10}			@; r9
	str r10, [r11, #4]
	pop {r10}			@; r10
	str r10, [r11, #8]
	pop {r10}			@; r11
	str r10, [r11, #12]
	pop {r10}			@; r12
	str r10, [r11, #56]
	pop {r14}			@; r14
	
	@; Return to IRQ execution mode and exit _gp_restaurarProc
	mrs r10, cpsr
	bic r10, #0x1f
	orr r10, #0x12
	msr cpsr, r10
	
	pop {r8-r11, pc}


	.global _gp_numProc
	@;Result
	@; R0: total number of processes (Number of Ready processes + the one in Run)
_gp_numProc:
	push {r1-r2, lr}
		mov r0, #1				@; always count 1 process in RUN
		ldr r1, =_gd_nReady
		ldr r2, [r1]			@; R2 = number of processes in READY queue
		add r0, r2				@; add processes in READY
	pop {r1-r2, pc}



	.global _gp_crearProc
	@; prepares a process to be executed, creating its execution environment and
	@; placing it in the READY queue
	@;Parameters
	@; R0: intFunc function,
	@; R1: int socket,
	@; R2: char *name
	@; R3: int arg
	@;Result
	@; R0: 0 if no problem, >0 if the process cannot be created
_gp_crearProc:
push {r4-r6, lr}

	@; If socket is 0, return
	cmp r1, #0
	beq .LerrorrCrearProc
	
	@; If the socket value is already occupied (the PID field of the _gd_pcbs[z] element is not 0) return
	ldr r4, =_gd_pcbs
	mov r5, #0x18
	mla r4, r1, r5, r4		@; r4 = position of _gd_pcbs[z]
	ldr r5, [r4]
	cmp r5, #0
	bne .LerrorrCrearProc
		
	@; Get a PID for the new process, increment _gd_pidCount and save it to the PID of _gd_pcbs[z]
	ldr r5, =_gd_pidCount
	ldr r6, [r5]
	add r6, #1
	str r6, [r5]
	str r6, [r4]
	
	@; Save the address of the initial routine + 4 to the PC field of the _gd_pcbs[z] element
	add r0, #0x4
	str r0, [r4, #0x4]
	
	@; Save the first 4 characters of the program (third parameter) to the keyName field of _gd_pcbs[z]
	ldr r5, [r2]
	str r5, [r4, #0x10]
	
	@; Calculate the base address of the process stack
	ldr r5, =_gd_stacks
	mov r6, #512		@; (stack size (pdf page 52))
	mla r5, r6, r1, r5
	sub r5, #0x4		@; r5= register stack top.
	
	@; Save to the process stack the initial value of R0-R12+R14 all 0 except:
	@;		R0 -> argument value (4th parameter)
	@;		R14 -> process return address value (_gp_terminarProc() routine)
	ldr r6, =_gp_terminarProc
	str r6, [r5], #-4		@; r14
	
	mov r6, #0
	
	str r6, [r5], #-4		@; r12
	str r6, [r5], #-4		@; r11
	str r6, [r5], #-4		@; r10
	str r6, [r5], #-4		@; r9
	str r6, [r5], #-4		@; r8
	str r6, [r5], #-4		@; r7
	str r6, [r5], #-4		@; r6
	str r6, [r5], #-4		@; r5
	str r6, [r5], #-4		@; r4
	str r6, [r5], #-4		@; r3
	str r6, [r5], #-4		@; r2
	str r6, [r5], #-4		@; r1
	str r3, [r5]			@; r0 

	@; Save the R13 register value of the process to create in SP of _gd_pcbs[z]
	str r5, [r4, #0x8]	@; r5 already points to the stack top
	
	
	@; Save CPSR to the Status field of _gd_pcbs[z] so that execution is in system mode
	mov r5,#0x1f
	str r5, [r4, #0xc]
	
	@; Initialize the other fields of _gd_pcbs[z] (workticks)
	str r6, [r4, #0x14]
	
	@; Save socket number to the last position of Ready queue
	ldr r4, =_gd_qReady
	ldr r5, =_gd_nReady
	ldr r6, [r5]
	strb r1, [r4, r6]
	
	@; Increment the number of pending processes in the _gd_nReady variable
	add r6, #1
	str r6, [r5]
@;	mov r0, #0
	
	
	
	@; ADDITIONAL FUNCTION
	@; Assign nice 3 to the corresponding position of _gd_amabilidad and _gd_amabilidadRestante
	ldr r4, =_gd_amabilidad
	ldr r5, =_gd_amabilidadRestante
	mov r6, #3
	strb r6, [r4, r1]
	rsb r6, r6, #4
	strb r6, [r5, r1]

	b .LsortirCrearProc
	
.LerrorrCrearProc:
	mov r0, #1
	
.LsortirCrearProc:

	pop {r4-r6, pc}

	@; Routine to terminate a user process:
	@; sets the PID field of the PCB of the current socket to 0, to indicate that this
	@; entry of the _gd_pcbs vector is free; also sets the PID of the
	@; _gd_pidz variable to 0 (without modifying the socket number), so that the
	@; process multiplexing code doesn't save the state of the terminated process.
_gp_terminarProc:
	ldr r0, =_gd_pidz
	ldr r1, [r0]			@; R1 = current value of PID + socket
	and r1, r1, #0xf		@; R1 = socket of the preempted process
	str r1, [r0]			@; save socket with PID = 0, to not save state			
	ldr r2, =_gd_pcbs
	mov r10, #24
	mul r11, r1, r10
	add r2, r11				@; R2 = base address _gd_pcbs[socket]
	mov r3, #0
	str r3, [r2]			@; set the process PCB PID field to 0
.LterminarProc_inf:
	bl _gp_WaitForVBlank	@; pause processor
	b .LterminarProc_inf	@; until ensuring context change
	
.end


