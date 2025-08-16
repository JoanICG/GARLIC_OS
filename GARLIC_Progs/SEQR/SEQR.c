
#include <GARLIC_API.h>			/* definición de las funciones API de GARLIC */


int _start(int arg) {

    int vector = 100; // Tamaño del vector de números aleatorios

    // Generar vector de numeros aleatorios
    int numeros_aleatorios[vector];
    for (int i = 0; i < vector; i++) {
        numeros_aleatorios[i] = GARLIC_random() % 10;		// asi obtendremos un numero de 1 digito (0 a 9)
    }


    // Detectar secuencias repetidas
    for (int i = 0; i <= vector - arg - 2; i++) {
        for (int j = i + 1; j <= vector - arg - 1; j++) {
            int coincidencias = 0;
            for (int k = 0; k < arg + 2; k++) {
                if (numeros_aleatorios[i + k] == numeros_aleatorios[j + k]) {
                    coincidencias++;
                }
            }
            if (coincidencias == arg + 2) {
                GARLIC_printf("Secuencia repetida en posiciones %d y %d.\n", i, j);
                GARLIC_printf("Los valores repetidos son ");
                for (int k = 0; k < arg + 2; k++) {
                    GARLIC_printf("%d ", numeros_aleatorios[i + k]);
                }

                GARLIC_printf("\n\n");

            }
        }
    }
    return 0;
}
