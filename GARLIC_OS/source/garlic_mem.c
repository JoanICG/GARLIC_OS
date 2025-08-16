/*------------------------------------------------------------------------------

	"garlic_mem.c" : fase 1 / programador M

	Funciones de carga de un fichero ejecutable en formato ELF, para GARLIC 1.0

------------------------------------------------------------------------------*/
#include <nds.h>
#include <filesystem.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <garlic_system.h>	// definición de funciones y variables de sistema

#define INI_MEM 0x01002000		// dirección inicial de memoria para programas



/* _gm_initFS: inicializa el sistema de ficheros, devolviendo un valor booleano
					para indiciar si dicha inicialización ha tenido éxito; */
int _gm_initFS()
{
	return nitroFSInit(NULL);	// inicializar sistema de ficheros NITRO
}



/* _gm_cargarPrograma: busca un fichero de nombre "(keyName).elf" dentro del
					directorio "/Programas/" del sistema de ficheros, y
					carga los segmentos de programa a partir de una posición de
					memoria libre, efectuando la reubicación de las referencias
					a los símbolos del programa, según el desplazamiento del
					código en la memoria destino;
	Parámetros:
		keyName ->	vector de 4 caracteres con el nombre en clave del programa
	Resultado:
		!= 0	->	dirección de inicio del programa (intFunc)
		== 0	->	no se ha podido cargar el programa
*/



	//Declaramos los tipos variables del .elf
	typedef unsigned int Elf32_Addr;
	typedef unsigned short Elf32_Half;
	typedef unsigned int Elf32_Off;
	typedef signed int Elf32_Sword;
	typedef unsigned int Elf32_Word;
	// La 'unsigned char' ya se declara en la propia estructura del .elf
	

	
	//Declaramos la estrucura de la cabecera del .elf
	#define EI_NIDENT 16 //vector de 16 carácteres
	typedef struct{		//(Las variables comentadas son las importantes)
	unsigned char e_ident[EI_NIDENT];
	Elf32_Half		e_type;
	Elf32_Half		e_machine;
	Elf32_Word		e_version;
	Elf32_Addr		e_entry;		//punto de entrada del programa(direccion de memoria de la primera instruccion de la rutina _start())
	Elf32_Off		e_phoff;		//desplazamiento de la tabla de segmentos(program header)
	Elf32_Off		e_shoff;		//desplazamiento de la tabla de secciones(section header)
	Elf32_Word		e_flags;
	Elf32_Half		e_ehsize;
	Elf32_Half		e_phentsize;	//tamaño de cada entrada de la tabla de segmentos
	Elf32_Half		e_phnum;		//numero de entradas de la tabla de segmentos
	Elf32_Half		e_shentsize;	//tamaño de cada entrada de la tabla de secciones
	Elf32_Half		e_shnum;		//número de entradas de la tabla de secciones
	Elf32_Half		e_shstrndx;
	} Elf32_Ehdr;


	
	//definimos la estructura de la tabla de segmentos
	typedef struct{		//(Las variables comentadas son las importantes)
	Elf32_Word		p_type;		//tipo de segmento; solo se cargaran lo de tipo 1 (PT_LOAD)
	Elf32_Off		p_offset;	//desplazamiento en el fichero del primer byte del segmento
	Elf32_Addr		p_vaddr;
	Elf32_Addr		p_paddr;	/*direcccion fisica donde se tendría que cargar el segmeto;
	solo referencia ya que el sistema operativo cargará el programa en sus propias direcciones de memoria (reubicación)*/
	Elf32_Word		p_filesz;	//tamaño de segmento dentro del fichero
	Elf32_Word		p_memsz;	//tamaño del segmento dentro de la memoria; podria ser diferente al anterior
	Elf32_Word		p_flags;	//este campo indica si el contenido del segmento es de lectura(R), escritura(W), ejecutable(E)
	Elf32_Word		p_align;	
	} Elf32_Phdr;




intFunc _gm_cargarPrograma(char *keyName)
{
	/*
	1. Puntero del Archivo(para poder leerlo)
	2. Un Buffer del tamaño del archivo para guardarlo (malloc, obtener numero de elementos del archivo(los elementos son char))
	3. Un fread para guardarlo
	*/
	
	
	//Creamos la dirección del archivo
	char completeFile[19];
	sprintf(completeFile, "/Programas/%s.elf", keyName);
	FILE *felf = fopen(completeFile, "r");
	if (felf==NULL){return ((intFunc) 0);}

	
	//Obtenemos el numero de elemntos del archivo con fseek(nos posicionamos al final) y ftell(obtenemos posicion)
	fseek(felf, 0, SEEK_END);
	long nelem = ftell(felf);
	fseek(felf, 0, SEEK_SET);
	
	//Creamos el buffer donde guardaremos el contenido del archivo
	char *buffer = malloc(nelem + 1);
	if(buffer == NULL){return((intFunc) 0);}
	
	//Ahora leemos el archivo y lo metemos en el buffer
	long controlador;
	controlador = fread(buffer, 1, nelem, felf);
	if(controlador < nelem){return((intFunc) 0);}
	
	/*
	1. conseguir e_phoffset
	2. mirar cantidad de segmentos (fase 1: 1 solo segmento)
	3. con el phoffset saltar a la tabla de segments
	4. con la tabla consultar offset y p_paddr de cada segmento y cargarlo ahí
	(fase 2: mirar lo que ocupa el segmento en el fichero y memoria)
	*/
	
	//Creamos el Header y la Tabla de segmentos
	Elf32_Ehdr header;
	Elf32_Phdr tabla_segmentos;	
	
	
	//Leemos el header para obetener los datos
	fseek(felf, 0, SEEK_SET); //antes de leer nos situamos al principio del archivo por si acaso
	fread(&header, 1, sizeof(Elf32_Ehdr), felf);
	
	//Buscamos las variables que queremos del header para facilitar faena
	Elf32_Off offset = header.e_phoff;
	Elf32_Half seg_size = header.e_phentsize; 
	Elf32_Half seg_num = header.e_phnum;	
	
	
	//Vamos moviendonos por la tabla de segmentos para ir cargando los programas
	int j, finAddr=0;
	
	
	Elf32_Off offset2;
	Elf32_Word mem_size;
	Elf32_Addr adresa;
	
	for(j=0;j<seg_num;j++){
		
		//Nos movemos al primer o siguiente segment
		fseek(felf, offset, SEEK_SET);
		fread(&tabla_segmentos, 1, sizeof(Elf32_Phdr), felf);
		
		offset2 = tabla_segmentos.p_offset;
		mem_size = tabla_segmentos.p_memsz;
		adresa = tabla_segmentos.p_paddr;
		
		//Mirar que el segmento sea tipo Load
		if(tabla_segmentos.p_type == 1){
			
			//copiar instrucciones del segmento del buffer a memoria
			_gs_copiaMem((const void *)&buffer[offset2],(void *) _gd_MemLibre, mem_size);
			
			//Reubicar las direcciones de memoria
			_gm_reubicar(buffer, adresa, (unsigned int *)_gd_MemLibre);
			
			//Guardamos la dirección de memoria donde se guarda y la actualizamos a un posible siguiente segmento tipo LOAD
			finAddr=(int)_gd_MemLibre + header.e_entry + tabla_segmentos.p_paddr;			
		}
		_gd_MemLibre = _gd_MemLibre + tabla_segmentos.p_memsz;
		offset = offset + seg_size;
	}	
	
	_gd_MemLibre = _gd_MemLibre - (_gd_MemLibre % 4) + 4;
	
	fclose(felf);
	free(buffer);
	return ((intFunc) finAddr);
}
