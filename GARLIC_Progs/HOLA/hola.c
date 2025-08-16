/*------------------------------------------------------------------------------

	"HOLA.c" : primer programa de prueba para el sistema operativo GARLIC 1.0;
	
	Imprime el típico mensaje "Hello world!" por una ventana de GARLIC, un
	número aleatorio de veces, dentro de un rango entre 1 y 10 elevado al
	argumento ([0..3]), es decir, hasta 1, 10, 100 o 1000 iteraciones.

------------------------------------------------------------------------------*/

#include <GARLIC_API.h>			/* definición de las funciones API de GARLIC */

void test(){
int i=0;
for (i=0;i<50;i++){
GARLIC_printf("aaaaaaaaaaaaaaaaaaaaaaa\n");
}
}

int _start(int arg)				/* función de inicio : no se usa 'main' */
{
	unsigned int i, j, iter;
	
	if (arg < 0) arg = 0;			// limitar valor máximo y 
	else if (arg > 3) arg = 3;		// valor mínimo del argumento
	
									// esccribir mensaje inicial
	GARLIC_printf("-- Programa HOLA  -  PID (%d) --\n", GARLIC_pid(),2,2,2,2);
	
	test();

	return 0;
}
