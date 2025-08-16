//////////////////////////////////////////////////////////
//        PRACTICA GARLIC OS GRUPO eso_36               //
//        progM:ivan.garciap@estudiants.urv.cat         //
//        progG:sergi.llobet@estudiants.urv.cat         //
//        progP:joanignasi.cid@estudiants.urv.cat       //
//////////////////////////////////////////////////////////

#include <nds.h>
#include <stdio.h>

#include <garlic_system.h>	// definición de funciones y variables de sistema


			// función que simula la ejecución del proceso
extern int prnt(int);		// otra función (externa) de test correspondientestrn
							// a un proceso de usuario
extern int seqr(int);

extern int * punixTime;		// puntero a zona de memoria con el tiempo real




/* Inicializaciones generales del sistema Garlic */
//------------------------------------------------------------------------------
void inicializarSistema() {
//------------------------------------------------------------------------------


	int v;

	_gg_iniGrafA();			// inicializar procesador gráfico A
	for (v = 0; v < 4; v++)	// para todas las ventanas
		_gd_wbfs[v].pControl = 0;		// inicializar los buffers de ventana
	
	consoleDemoInit();		// inicializar consola, sólo para esta simulación
	
	_gd_seed = *punixTime;	// inicializar semilla para números aleatorios con
	_gd_seed <<= 16;		// el valor de tiempo real UNIX, desplazado 16 bits
	
	irqInitHandler(_gp_IntrMain);	// instalar rutina principal interrupciones
	irqSet(IRQ_VBLANK, _gp_rsiVBL);	// instalar RSI de vertical Blank
	irqEnable(IRQ_VBLANK);			// activar interrupciones de vertical Blank
	REG_IME = IME_ENABLE;			// activar las interrupciones en general
	
	_gd_pcbs[0].keyName = 0x4C524147;	// "GARL"

	if (!_gm_initFS())
	{
		_gg_escribir("ERROR: ¡no se puede inicializar el sistema de ficheros!",0,0,0);
		exit(0);
	}

}


//------------------------------------------------------------------------------
int main(int argc, char **argv) 
{
//------------------------------------------------------------------------------

	intFunc start;
	inicializarSistema();

	_gg_escribir("********************************", 0, 0, 0);
	_gg_escribir("*                              *", 0, 0, 0);
	_gg_escribir("* Sistema Operativo GARLIC 1.0 *", 0, 0, 0);
	_gg_escribir("*                              *", 0, 0, 0);
	_gg_escribir("********************************", 0, 0, 0);
	_gg_escribir("*** Inicio fase 1_G\n", 0, 0, 1);
	
	
	start = _gm_cargarPrograma("PALI");
	if (start) _gp_crearProc(start, 9, "PALI", 1);
	else _gg_escribir("* \nPrograma PALI NO cargado\n", 0, 0, 0);
	
	start = _gm_cargarPrograma("SEQR");
	if (start) _gp_crearProc(start, 14, "SEQR", 1);
	else _gg_escribir("* \nPrograma SEQR NO cargado\n", 0, 0, 0);
	
	start = _gm_cargarPrograma("QUEN");
	if (start) _gp_crearProc(start, 7, "QUEN", 3);
	else _gg_escribir("* \nPrograma QUEN NO cargado\n", 0, 0, 0);
	
	
	while (_gp_numProc() > 1)
	{
		_gg_escribir("*** Running\n",0,0,0);
	}						// esperar a que terminen los procesos de usuario

	_gg_escribir("*** Final fase 1_P\n",0,0,0);
	

	while(1){
		_gp_WaitForVBlank();
	}

}


