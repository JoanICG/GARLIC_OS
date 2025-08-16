/*
 *  Programa usuario Joan Ignasi Cid Guardia
*  Programa que resuelve el problema de las n reinas
 *  mediante el algoritmo de backtracking
 *  El programa recibe como argumento el número de reinas
 *  y devuelve el tablero con la solución
 *  Las reinas se representan con las Q, y las casillas vacías con .
 *  Debido a la imposibilidad de declarar variables globales para este programa
 *  el numero N correspondrá a el numero de filas. ya que el tablero es NxN
*/
#include <GARLIC_API.h>

//Cabeza de la función

int imprimirTablero(char tablero[10][10], int N);                   //Recibe el tablero y el numero de filas
int esSeguro(char tablero[10][10], int fila, int columna, int N);   //Recibe el tablero, la fila y la columna, y el numero de filas
int resolverNReinas(char tablero[10][10], int columna, int N);      //Recibe el tablero, la columna y el numero de filas


int resolverNReinas(char tablero[10][10], int columna, int N) {
    //Caso base: si todas las reinas están colocadas, devolvemos true
    if (columna >= N) {
        return 1;
    }

    //Para esta columna, probamos a colocar una reina en todas las filas
    for (int i = 0; i < N; i++) {
        //Comprobamos si la reina se puede colocar en la fila i
        if (esSeguro(tablero, i, columna, N)) {
            //Si es seguro, la colocamos
            tablero[i][columna] = 'Q';

            //Y probamos a colocar las reinas restantes
            if (resolverNReinas(tablero, columna + 1, N)) {
                return 1;
            }

            //Si no se puede, la quitamos
            tablero[i][columna] = '.';
        }
    }

    //Si no se ha podido colocar en ninguna fila, devolvemos false
    return 0;
}

int esSeguro(char tablero[10][10], int fila, int columna, int N) {
    int i, j;

    //Comprobamos si hay una reina en la misma fila
    for (i = 0; i < columna; i++) {
        if (tablero[fila][i] == 'Q') {
            return 0;
        }
    }

    //Comprobamos si hay una reina en la diagonal superior
    for (i = fila, j = columna; i >= 0 && j >= 0; i--, j--) {
        if (tablero[i][j] == 'Q') {
            return 0;
        }
    }

    //Comprobamos si hay una reina en la diagonal inferior
    for (i = fila, j = columna; j >= 0 && i < N; i++, j--) {
        if (tablero[i][j] == 'Q') {
            return 0;
        }
    }

    //Si no se cumple ninguna de las condiciones anteriores, devolvemos true
    return 1;
}

int imprimirTablero(char tablero[10][10], int N) {
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
           GARLIC_printf("%c ", tablero[i][j]);
        }
        GARLIC_printf("\n");
    }
    GARLIC_printf("\n");
    return 0;
}

int _start(int arg)
{

    //Comprobar si valor 0<arg<3
    if (arg < 0 || arg > 3)
    {
        GARLIC_printf("Error: el numero de reinas debe estar entre 0y 3\n");
        return 0;
    }
    int nReinas = arg*2+4;
    GARLIC_printf("Evaluando para %d reinas\n", nReinas);

    //Crear tablero de chars
    char tablero[10][10];
    for (int i = 0; i < nReinas; ++i)
    {
        for (int j = 0; j < nReinas; ++j)
        {
            tablero[i][j] = '.';
        }

    }

    //Imprimir tablero
    imprimirTablero(tablero, nReinas);

    //Resolver
    resolverNReinas(tablero, 0, nReinas);
    //Mostar resultado
    imprimirTablero(tablero, nReinas);


    return 0;
}
