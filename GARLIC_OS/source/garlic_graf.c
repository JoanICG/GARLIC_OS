/*------------------------------------------------------------------------------

	"garlic_graf.c" : fase 1 / programador G

	Funciones de gestión de las ventanas de texto (gráficas), para GARLIC 1.0

------------------------------------------------------------------------------*/
#include <nds.h>

#include <garlic_system.h>	// definición de funciones y variables de sistema
#include <garlic_font.h>	// definición gráfica de caracteres

/* definiciones para realizar cálculos relativos a la posición de los caracteres
	dentro de las ventanas gráficas, que pueden ser 4 o 16 */
#define NVENT	4				// número de ventanas totales
#define PPART	2				// número de ventanas horizontales o verticales
								// (particiones de pantalla)
#define VCOLS	32				// columnas y filas de cualquier ventana
#define VFILS	24
#define PCOLS	VCOLS * PPART	// número de columnas totales (en pantalla)
#define PFILS	VFILS * PPART	// número de filas totales (en pantalla)


int bg3A, bg2A;
u16 * mapPtr;
u16* mapPtr2;			// usamos extern para poder usar la variable en la parte de ensamblador
/* _gg_generarMarco: dibuja el marco de la ventana que se indica por parámetro*/
void _gg_generarMarco(int v)
{
	
	int ref = (v / PPART) * PPART * VFILS * VCOLS + (v % PPART) * VCOLS;
	mapPtr[ref] = 103;
	mapPtr[ref + (VCOLS-1)] = 102;
	mapPtr[ref + (VFILS-1)*PCOLS] = 100;
	mapPtr[ref + (VFILS-1)*PCOLS + (VCOLS-1)]=101;
	
	int i;
	
	for(i = ref+1; i<(ref+(VCOLS-1)); i++) {
		mapPtr[i] = 99;
	}
	
	for(i = (ref + (VFILS-1)*PCOLS)+1; i<(ref + (VFILS-1)*PCOLS + (VCOLS-1)); i++) {
		mapPtr[i] = 97;
	}
	
	for(i = ref + PCOLS; i < (ref + (VFILS-1)*PCOLS); i = i+PCOLS) {
		mapPtr[i] = 96;
	}
	
	for(i = (ref + (VCOLS-1)+PCOLS); i < (ref + (VFILS-1)*PCOLS + (VCOLS-1)); i = i+PCOLS) {
		mapPtr[i] = 98;
	}

}


/* _gg_iniGraf: inicializa el procesador gráfico A para GARLIC 1.0 */
void _gg_iniGrafA()
{
	int scale = 1 << 9;				
	
	videoSetMode(MODE_5_2D);
	vramSetBankA(VRAM_A_MAIN_BG_0x06000000);
	bg3A = bgInit(3, BgType_ExRotation, BgSize_ER_512x512, 4, 0);
	bg2A = bgInit(2, BgType_ExRotation, BgSize_ER_512x512, 8, 0);
	
	mapPtr = bgGetMapPtr(bg3A);
	mapPtr2 = bgGetMapPtr(bg2A);
	
	for(int i = 0; i<(PCOLS*PFILS); i++) {
		mapPtr[i] = 0;
	}

	decompress(garlic_fontTiles, bgGetGfxPtr(bg3A), LZ77Vram);
	
	dmaCopy(garlic_fontPal, BG_PALETTE, sizeof(garlic_fontPal));
	
	bgSetPriority(bg2A, 3);
	bgSetPriority(bg3A, 2);
	
	bgSetScale(bg2A, scale, scale);
	bgSetScale(bg3A, scale, scale);
	
	bgUpdate();
	
	for(int i = 0; i<NVENT; i++) {
		_gg_generarMarco(i);
	}

}

void _gg_invertir_str(char *str, int length) {
    int primer_carac = 0;
    int fi = length - 1;
    while (primer_carac < fi) {
        char temp = str[primer_carac];
        str[primer_carac] = str[fi];
        str[fi] = temp;
        primer_carac++;
        fi--;
    }
}

void _gg_long_string(char *str, long long num) {
    int i = 0;
    while (num != 0) {
        int carac = num % 10;
        str[i++] = carac + '0';
        num = num / 10;
    }

    str[i] = '\0'; // Agregamos sentinella al final
    _gg_invertir_str(str, i); // Invertimos la cadena para que esten en el orden que toca
}


/* _gg_procesarFormato: copia los caracteres del string de formato sobre el
					  string resultante, pero identifica los códigos de formato
					  precedidos por '%' e inserta la representación ASCII de
					  los valores indicados por parámetro.
	Parámetros:
		formato	->	string con códigos de formato (ver descripción _gg_escribir);
		val1, val2	->	valores a transcribir, sean número de código ASCII (%c),
					un número natural (%d, %x) o un puntero a string (%s);
		resultado	->	mensaje resultante.
	Observación:
		Se supone que el string resultante tiene reservado espacio de memoria
		suficiente para albergar todo el mensaje, incluyendo los caracteres
		literales del formato y la transcripción a código ASCII de los valores.
*/

void _gg_procesarFormato(char *formato, unsigned int val1, unsigned int val2, char *resultado) {
    int i = 0;
    int j = 0;
    char rec;
    int val_var = 2;
    char res[11];
	//char res_long[24];

    while ((rec = formato[i++]) != '\0') {					//mientras no haya sentinella
        if (rec == '%') {
            rec = formato[i++];								//siempre que encontramos % miramos el siguiente valor
            switch (rec) {
				case 'L':
					if (val_var > 0) {
						long long tipus_val = (val_var == 2 ? val1 : val2);
						char num_str[24]; 									// Tamaño suficiente para contener el número como cadena
						_gg_long_string(num_str, tipus_val);
						int num_digits = 0;									// Calcular la longitud de la cadena manualmente
						while (num_str[num_digits] != '\0') {
							num_digits++;
						}
						int count = 0;
						for (int k = num_digits - 1; k >= 0; --k) {
							resultado[j++] = num_str[k];
							count++;
							if (count % 3 == 0 && k > 0) {
								resultado[j++] = '.';
							}
						}
						val_var--;
					}
					break;
				case 'l':
					if (val_var > 0) {
						long long tipus_val = (val_var == 2 ? val1 : val2);
						char num_str[24]; 											// Tamaño suficiente para contener el numero como cadena
						_gg_long_string(num_str, tipus_val);
						int k = 0;
						while (num_str[k] != '\0') {
							resultado[j++] = num_str[k++];
						}
						val_var--;
					}
					break;
                case 'c':
                    if (val_var > 0) {
                        resultado[j++] = (char)(val_var == 2 ? val1 : val2);		//dependiendo del val_var cogemos val1 o val2
                        val_var--;
                    }
                    break;
                case 'x':
                    if (val_var > 0) {
                        unsigned int tipus_val = (val_var == 2 ? val1 : val2);
                        _gs_num2str_hex(res, sizeof(res), tipus_val);				//convertimos valor a hexa
                        int k = 0;
                        while (res[k] != '\0') {
                            if (res[k] != '0') {									//rellenamos con 0 los valores vacios
                                resultado[j++] = res[k];
                            }
                            k++;
                        }
                        val_var--;
                    }
                    break;
                case 'd':
                    if (val_var > 0) {
                        unsigned int tipus_val = (val_var == 2 ? val1 : val2);
                        _gs_num2str_dec(res, sizeof(res), tipus_val);				//convertimos valor a decimal
                        int k = 0;
                        while (res[k] != '\0') {
                            if (res[k] != ' ') {									//rellenamos con espacios los valores vacios
                                resultado[j++] = res[k];
                            }
                            k++;
                        }
                        val_var--;
                    }
                    break;
                case 's':
                    if (val_var > 0) {
                        char *text = (char *)(val_var == 2 ? val1 : val2);
                        int k = 0;
                        while (text[k] != '\0') {
                            resultado[j++] = text[k];
                            k++;
                        }
                        val_var--;
                    }
                    break;
                case '%':									//en caso de que tenga %% se tiene que poner %
                    resultado[j++] = '%';
                    break;
                default:
                    resultado[j++] = '%';
                    resultado[j++] = rec;
                    val_var--;
            }
        } else {
            resultado[j++] = rec;
        }
    }
    resultado[j] = '\0'; // Asegurar que el resultado sea una cadena valida
}

/* _gg_escribir: escribe una cadena de caracteres en la ventana indicada;
	Parámetros:
		formato	->	cadena de formato, terminada con centinela '\0';
					admite '\n' (salto de línea), '\t' (tabulador, 4 espacios)
					y códigos entre 32 y 159 (los 32 últimos son caracteres
					gráficos), además de códigos de formato %c, %d, %x y %s
					(max. 2 códigos por cadena)
		val1	->	valor a sustituir en carac1 código de formato, si existe
		val2	->	valor a sustituir en segundo código de formato, si existe
					- los valores pueden ser un código ASCII (%c), un valor
					  natural de 32 bits (%d, %x) o un puntero a string (%s)
		ventana	->	número de ventana (de 0 a 3)
*/
void _gg_escribir(char *formato, unsigned int val1, unsigned int val2, int ventana)
{
	//pControl tiene en los 16 bits altos la fila actual y en los 16 bits bajos el numero de caracteres almacenados.
	int fila_actual;
	int num_caracter;
	int i = 0;
	int carac1 = 0;
	char caracter;
	
	fila_actual = (_gd_wbfs[ventana].pControl & 0x0FFF0000) >> 16;
	num_caracter = _gd_wbfs[ventana].pControl & 0xFFFF;
	
	char resultado[97]="";			//son 3 lineas por 32 elementos + el sentinella
	
	_gg_procesarFormato(formato, val1, val2, resultado);
	
	fila_actual = (_gd_wbfs[ventana].pControl & 0x0FFF0000) >> 16;
	num_caracter = _gd_wbfs[ventana].pControl & 0xFFFF;
	
	caracter = resultado[i];
	
	while(caracter != '\0')
	{		
		if(caracter == '\n' || num_caracter == VCOLS)
		{
			_gp_WaitForVBlank();
			
            // Si la fila actual alcanza el límite desplazamos la ventana
			if(fila_actual == VFILS)
			{
				_gg_desplazar(ventana);
				fila_actual--;
			}
			
			_gg_escribirLinea(ventana, fila_actual, num_caracter);
			
			//Reseteamos contador de caracteres
			num_caracter=0;
			
			//Comprobacion de que no supere el limite
			if(fila_actual < VFILS)
			{
				fila_actual++;
			}
		}
		
		if(caracter == '\t')
		{
			if (num_caracter % 4 == 0)
				carac1=1;
			while(((num_caracter < VCOLS) && (num_caracter % 4 != 0)) || (carac1==1))
			{
				carac1 = 0;		//Para asi solo hacer una tabulacion (flag)
				_gd_wbfs[ventana].pChars[num_caracter++] = ' ';
			}
		}
		
        // Escribir el carácter actual en la ventana si no es un salto de línea
		if(num_caracter < VCOLS && caracter != '\n' && caracter != '\t')
		{
			_gd_wbfs[ventana].pChars[num_caracter++] = caracter;
		}
		
		// Avanzar al siguiente caracter del resultado y actualizar el control de la ventana
		i++;
		_gd_wbfs[ventana].pControl = ((fila_actual & 0x0FFF) << 16) + num_caracter;
		caracter = resultado[i];
	}
}
