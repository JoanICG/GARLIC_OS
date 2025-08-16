@;==============================================================================
@;
@;	"garlic_dtcm.s":	zona de datos b醩icos del sistema GARLIC 1.0
@;						(ver "garlic_system.h" para descripci髇 de variables)
@;
@;==============================================================================

.section .dtcm,"wa",%progbits

	.align 2

	.global _gd_pidz			@; Identificador de proceso + z贸calo actual
_gd_pidz:	.word 0

	.global _gd_pidCount		@; Contador global de PIDs
_gd_pidCount:	.word 0

	.global _gd_tickCount		@; Contador global de tics
_gd_tickCount:	.word 0

	.global _gd_seed			@; Semilla para generaci贸n de n煤meros aleatorios
_gd_seed:	.word 0xFFFFFFFF

	.global _gd_nReady			@; N煤mero de procesos en la cola de READY
_gd_nReady:	.word 0

	.global _gd_qReady			@; Cola de READY (procesos preparados)
_gd_qReady:	.space 16

	.global _gd_pcbs			@; Vector de PCBs de los procesos activos
_gd_pcbs:	.space 16 * 6 * 4

	.global _gd_wbfs			@; Vector de WBUFs de las ventanas disponibles
_gd_wbfs:	.space 4 * (4 + 32)

	.global _gd_stacks			@; Vector de pilas de los procesos activos
_gd_stacks:	.space 15 * 128 * 4

	.global _gd_amabilidad		@; Vector de amabilidad de todos los procesos
_gd_amabilidad:	.space 16

	.global _gd_amabilidadRestante	@; Vector de amabilidad restante de todos los procesos
_gd_amabilidadRestante: .space 16

	.global _gd_MemLibre		@; Siguiente direcci贸n de memoria libre
_gd_MemLibre: .word 0x1002000

	.global quocient		@; Siguiente direcci贸n de memoria libre
quocient: .word 0

	.global residu		@; Siguiente direcci贸n de memoria libre
residu: .word 0


.end
