@;==============================================================================
@;
@;	"garlic_itcm_graf.s":	código de rutinas de soporte a la gestión de
@;							ventanas gráficas (versión 1.0)
@;
@;==============================================================================


NVENT	= 4					@; número de ventanas totales
PPART	= 2					@; número de ventanas horizontales o verticales
							@; (particiones de pantalla)
L2_PPART = 1				@; log base 2 de PPART

VCOLS	= 32				@; columnas y filas de cualquier ventana
VFILS	= 24
PCOLS	= VCOLS * PPART		@; número de columnas totales (en pantalla)
PFILS	= VFILS * PPART		@; número de filas totales (en pantalla)

WBUFS_LEN = 36				@; longitud de cada buffer de ventana (32+4)

.section .itcm,"ax",%progbits

	.arm
	.align 2


	.global _gg_escribirLinea
	@; Rutina para escribir toda una linea de caracteres almacenada en el
	@; buffer de la ventana especificada;
	@;Parámetros:
	@;	R0: ventana a actualizar (int v)
	@;	R1: fila actual (int f)
	@;	R2: número de caracteres a escribir (int n)
_gg_escribirLinea:
	push {r0-r8, lr}
	
	lsr r3, r0, #L2_PPART				@; numero fila = v/PPART
	and r4, r0, r0, lsl #L2_PPART		@; multiplicamos r0 por L2_PPART y eliminamos con la mascara los bits de r0
										@; menos los que estan en posiciones multiples de L2_PPART
	sub r4, r0, r4						@; finalmente hacemos una resta para dejar el modulo de v respecto L2_PPART = numero columna
	mov r5, #PFILS
	mla r8, r5, r3, r4					@; PFILS * numero_fila + numero_columna
	mov r6, #VCOLS
	mul r7, r8, r6						@; r5 * #VCOLS y tenemos el offset
	lsl r7, #1							@; multiplicamos por 2^1 pq es de halfwords (2 bytes)
	ldr r3, =mapPtr2					@; direccion del fondo 2
	ldr r4, =_gd_wbfs					@; buffer de la ventana
	ldr r5, [r3]						@; cargamos la direccion del mapPtr2
	add r5, r7						@; obtenemos la direccion con el offset
	mov r6, #PCOLS*2
	mul r8, r6, r1						@; #PCOLS*2*r1
	add r8, r8, r5						@; #PCOLS*2*r1 + direccion con offset
	mov r6, #WBUFS_LEN
	mla r4, r0, r6, r4					@; buffer depende de la ventana
	add r4, #4
	mov r0, #0
	mov r1, #0
  .Lmentre:
	cmp r0, r2
	beq .Lfi
	ldrb r6, [r4, r0]					@; cargamos caracter
	sub r6, #32
	strh r6, [r8, r1]					@; guardamos el caracter restando 32 para tener la baldosa
	add r1, #2
	add r0, #1
	b .Lmentre
	
  .Lfi:
	
	pop {r0-r8, pc}


	.global _gg_desplazar
	@; Rutina para desplazar una posición hacia arriba todas las filas de la
	@; ventana (v), y borrar el contenido de la última fila
	@;Parámetros:
	@;	R0: ventana a desplazar (int v)
_gg_desplazar:
	push {r0-r8, lr}
	
	lsr r3, r0, #L2_PPART				@; numero fila = v/PPART
	and r4, r0, r0, lsl #L2_PPART		@; multiplicamos r0 por L2_PPART y eliminamos con la mascara los bits de r0
										@; menos los que estan en posiciones multiples de L2_PPART
	sub r4, r0, r4						@; finalmente hacemos una resta para dejar el modulo de v respecto L2_PPART = numero columna
	mov r5, #PFILS
	mla r8, r5, r3, r4					@; PFILS * numero_fila + numero_columna
	mov r6, #VCOLS
	mul r7, r8, r6						@; r5 * #VCOLS y tenemos el offset
	lsl r7, #1							@; multiplicamos por 2^1 pq es de halfwords (2 bytes)
	ldr r3, =mapPtr2					@; direccion del fondo 2
	ldr r5, [r3]						@; cargamos la direccion del mapPtr2
	add r5, r7							@; obtenemos la direccion con el offset
	mov r6, #PCOLS*2
	mov r1, #0							@; indice
  .LDe2:
	cmp r1, #VFILS						@; comparamos con el numero total de filas
	beq .Lfi2							@; si es igual acabamos
	mla r0, r6, r1, r5					@; calculamos posicion actual (fila)
	mov r7, r1
	add r7, #1
	mla r4, r6, r7, r5					@; calculamos posicion siguiente (fila)
	mov r2, #0
  .LDe:
	cmp r2, #VCOLS*2
	beq .Lfila_seguent					@; si es igual hay que pasar de fila
	ldrh r7, [r4, r2]
	mov r8, #VFILS
	sub r8, #1							@; obtenemos el indice de la ultima fila (#VFILS-1)
	cmp r1, r8
	bne .Lsaltar_ultima					@; si no son iguales saltarse la parte de r7 = 0
	mov r7, #0							@; rellenar de 0 la ultima fila
  .Lsaltar_ultima:
	strh r7, [r0, r2]					@; guardamos el valor r7 (puede ser 0)
	add r2, #2							@; incrementamos en 2 ya que son halfwords
	b .LDe
  .Lfila_seguent:
    add r1, #1							@; pasamos a la siguiente fila
	b .LDe2
  .Lfi2:
  
	pop {r0-r8, pc}

.end
