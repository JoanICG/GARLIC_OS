.section .itcm,"ax",%progbits

	.arm
	.align 2



	.global _gm_reubicar
	@; rutina para interpretar los 'relocs' de un fichero ELF y ajustar las
	@; direcciones de memoria correspondientes a las referencias de tipo
	@; R_ARM_ABS32, restando la direcciÃ³n de inicio de segmento y sumando
	@; la direcciÃ³n de destino en la memoria;
	@;ParÃ¡metros:
	@; R0: direcciÃ³n inicial del buffer de fichero (char *fileBuf)
	@; R1: direcciÃ³n de inicio de segmento (unsigned int pAddr)
	@; R2: direcciÃ³n de destino en la memoria (unsigned int *dest)
	@;Resultado:
	@; cambio de las direcciones de memoria que se tienen que ajustar
_gm_reubicar:
	push {r0-r12,lr}
	@; Acceder al offset del buffer(R0) i de ahÃ­ pasar a la tabla de secciones
	mov r10, r0

	ldr r6, [r0, #32] @; acedemos al e_shoff el offset de la tabla de secciones, direcciÃ³n de la primera seccion
	ldrh r5, [r0, #46] @; TamaÃ±o de cada entrada de secciones (e_shentsize)	
	ldrh r9, [r0, #48]	@; Obtener cantidad de secciones
	
	add r6, #4	@; nos posicionamos en el type de la seccion
	
	.ForSecciones:
	cmp r9, #0
	beq .final
	sub r9, #1
	
	ldr r8, [r0, r6]	@; obtenemos el type de la seccion
	cmp r8, #0x9	@; comparamos q sea tipo REL
	addne r6, r5	@; saltamos a la segunda secciÃ³n
	bne .ForSecciones	
	
	add r6, #12	@; dentro de la secciÃ³n nos posicionamos en el offset
	ldr r7, [r0, r6]	@; nos movemos a la zona de relocations r7 = offset relocators
	add r6, #4
	ldr r0, [r0, r6]	@; TamaÃ±o de total recolectores
	
	
	mov r11, r1
	mov r12, r2
	mov r1, #8	@; tamaÃ±o de cada recolector
	ldr r2, =quocient
	ldr r3, =residu
	
	bl _ga_divmod
	ldr r4, [r2]		@; obtenemos el valor de la divisiÃ³n
	
	mov r0, r10
	mov r1, r11
	mov r2, r12
	
	
	
	@; Una vez ya dentro de los relocators
	add r7, #4	@; Saltamos al info para buscar el (0x0202)
	ldr r11, [r0, r7]	@; obtenemos la info del primer relocation
	
	
@; Inicio del 'FOR'
	.ForRelocator:
	cmp r4, #0
	subeq r6, #16
	addeq r6, r5	@; saltamos a la segunda secciÃ³n
	beq .ForSecciones

	and r3, r11, #0xF	@; obtenemos el valor mas bajo del INFO y si es dos lo modificamos 
	cmp r3, #0x2 	@; SOLUCIONAR LA COMPARACIÃ“N DE INFO EN RELOCATORS
	addne r7, #8	@; pasamos a la siguiente seccion
	ldrne r11, [r0, r7]	@; obtenemos el valor del siguiente info
	subne r4, #1
	bne .ForRelocator	@; saltamos a comparar el campo Info

@; Codigo dentro del FOR
	mov r3, r7
	
	@; primera formula
	sub r3, #4
	ldr r3, [r0, r3]
	sub r3, r1
	add r3, r2
	
	@; segunda formula
	ldr r12, [r3]
	sub r12, r1
	add r12, r2
	str r12, [r3]

@; Final del 'FOR'
	add r7, #8	@; pasamos a la siguiente seccion
	ldr r11, [r0, r7]	@; obtenemos el valor del siguiente info
	sub r4, #1	@; restamos un secmento ya actualizado
	bl .ForRelocator
	
	.final:
	
	@; Dentro de la tabla de secciones acceder a la tabla de reolocalizadores
	
	
	
	pop {r0-r12, pc}


.end
