# GARLIC Operating System 1.0

A custom operating system implementation for the Nintendo DS platform, developed as part of an Operating Systems Structure course project at the Universitat Rovira i Virgili (URV).

## Project Overview

GARLIC OS is a minimal operating system designed to run on Nintendo DS hardware, featuring:

- **Multi-window text-based interface** with 4 graphical windows
- **Process management** with program loading and execution
- **Custom API** for user program development
- **File system support** for loading ELF executables
- **Font rendering system** with custom character graphics

## Project Structure

```
├── GARLIC_OS/          # Operating system kernel
│   ├── source/         # Core OS source files
│   │   ├── main.c                  # System initialization and main loop
│   │   ├── garlic_graf.c           # Graphics and window management
│   │   ├── garlic_mem.c            # Memory management and ELF loading
│   │   ├── garlic_font.s           # Font rendering routines
│   │   ├── garlic_itcm_proc.s      # Process control functions
│   │   ├── garlic_itcm_sys.s       # System call handlers
│   │   ├── garlic_itcm_mem.s       # Memory management routines
│   │   ├── garlic_itcm_graf.s      # Graphics routines
│   │   ├── garlic_itcm_api.s       # API function implementations
│   │   ├── garlic_dtcm.s           # Data TCM routines
│   │   └── garlic_vectors.s        # Interrupt vectors
│   ├── include/        # System headers
│   │   ├── garlic_system.h         # System function definitions
│   │   └── garlic_font.h           # Font rendering declarations
│   ├── build/          # Compiled object files
│   ├── data/           # Font and graphics data
│   │   ├── garlic_font.gif         # Font bitmap
│   │   └── garlic_font.grit        # Graphics conversion config
│   └── nitrofiles/     # Virtual filesystem content
│       └── Programas/              # User programs directory
├── GARLIC_API/         # System API for user programs
│   ├── GARLIC_API.h                # API function declarations
│   └── GARLIC_API.s                # API implementation
└── GARLIC_Progs/       # User applications
    ├── HOLA/           # "Hello World" demo program
    ├── PALI/           # Palindrome checker
    ├── PRNT/           # Printf functionality test
    ├── QUEN/           # N-Queens solver
    └── SEQR/           # Sequential processing demo
```

## Key Components

### Operating System Core (GARLIC_OS/)

**Main System Files:**
- **main.c** - System initialization, main loop, and program execution management
- **garlic_graf.c** - Graphics and window management for 4-window interface
- **garlic_mem.c** - Memory management and ELF program loading from filesystem
- **garlic_system.h** - Complete system function definitions and data structures

**Assembly Modules (ITCM - Instruction Tightly Coupled Memory):**
- **garlic_itcm_proc.s** - Process control functions including:
  - `_gp_WaitForVBlank` - VBlank interrupt waiting
  - `_gp_IntrMain` - Main interrupt handler
  - `_gp_rsiVBL` - VBlank interrupt service routine
  - `_gp_crearProc` - Process creation
  - `_gp_terminarProc` - Process termination
  - Process context switching and scheduling

- **garlic_itcm_sys.s** - System call handlers and OS services
- **garlic_itcm_mem.s** - Low-level memory management routines
- **garlic_itcm_graf.s** - Graphics rendering and display routines
- **garlic_itcm_api.s** - API function implementations for user programs

### System API (GARLIC_API/)

The GARLIC API provides essential functions for user programs:
- **GARLIC_printf** - Formatted text output with printf-style formatting
- **GARLIC_nice** - Process priority control and scheduling
- Memory allocation and management functions
- File system access routines

### User Programs (GARLIC_Progs/)

**HOLA** - Hello World Program
- Demonstrates basic text output
- Shows random number generation
- Simple system API usage example

**PALI** - Palindrome Checker
- Text processing demonstration
- String manipulation algorithms
- User input handling

**PRNT** - Printf Test Suite
- Comprehensive printf format testing
- Character set validation
- Mixed data type output verification

**QUEN** - N-Queens Solver
- Classic computer science algorithm
- Recursive backtracking implementation
- Performance testing for process scheduling

**SEQR** - Sequential Processing Demo
- Multi-process coordination
- Sequential task execution
- Inter-process communication example

## System Architecture

### Process Management
- **Multi-process execution** with preemptive scheduling
- **Process Control Blocks (PCBs)** for state management
- **Ready queue** for process scheduling
- **Context switching** with full register preservation
- **Priority-based scheduling** with nice values (0-3)

### Memory Management
- **ELF executable loading** with dynamic relocation
- **Virtual filesystem** support via nitrofiles
- **Stack allocation** (512 bytes per process)
- **Heap management** for dynamic memory allocation

### Graphics System
- **4-window text display** using Nintendo DS dual screens
- **Custom font rendering** with bitmap graphics
- **Window border generation** and text scrolling
- **Character-based output** with full ASCII support

### Interrupt Handling
- **VBlank interrupt** for display synchronization
- **Timer interrupts** for process scheduling
- **Custom interrupt vectors** for system services
- **IRQ flag management** for interrupt coordination

## Building the Project

### Prerequisites

- **DevkitARM toolchain** - ARM cross-compilation tools
- **DevkitPro libraries** - Nintendo DS development libraries
- **DeSmuME emulator** - For testing and debugging
- **GNU Make** - Build system

### Environment Setup

```bash
export DEVKITARM=/opt/devkitpro/devkitARM
export DEVKITPRO=/opt/devkitpro
export DESMUME=/path/to/desmume
```

### Compilation Process

1. **Build the System API:**
   ```bash
   cd GARLIC_API
   make clean
   make
   ```

2. **Build User Programs:**
   ```bash
   cd GARLIC_Progs/HOLA
   make clean
   make
   
   cd ../PALI
   make clean
   make
   
   # Repeat for PRNT, QUEN, SEQR
   ```

3. **Build the Operating System:**
   ```bash
   cd GARLIC_OS
   make clean
   make
   ```

4. **Run the System:**
   ```bash
   make run
   # This launches DeSmuME with the GARLIC_OS.nds file
   ```

### Build Targets

- `make` - Build the project
- `make clean` - Remove build artifacts
- `make run` - Build and run in emulator
- `make debug` - Build with debug symbols

## System Features

### Advanced Process Control
- **Preemptive multitasking** with time-slice scheduling
- **Process states**: Running, Ready, Terminated
- **Context preservation** for all CPU registers
- **Stack isolation** between processes
- **Priority scheduling** with configurable nice values

### Memory Management
- **ELF format support** for executable loading
- **Dynamic program loading** from virtual filesystem
- **Memory protection** between processes
- **Efficient memory allocation** for small embedded system

### Graphics and Display
- **Dual-screen utilization** of Nintendo DS hardware
- **Text-mode graphics** with 4 independent windows
- **Custom font system** with 8x8 pixel characters
- **Scrolling text support** with automatic line wrapping
- **Border rendering** for window decoration

### File System
- **Virtual filesystem** using nitrofiles
- **Program storage** in filesystem
- **Dynamic loading** of user programs
- **File access API** for user programs

## Technical Specifications

### Hardware Platform
- **Target**: Nintendo DS (ARM9/ARM7 dual processor)
- **Memory**: ITCM/DTCM for critical system code
- **Display**: Dual 256x192 pixel screens
- **Input**: Touchscreen and button controls

### Software Specifications
- **Language**: C and ARM Assembly
- **Architecture**: ARM v5TE instruction set
- **Memory Model**: 32-bit addressing
- **Process Model**: Cooperative and preemptive multitasking

### Performance Characteristics
- **Context Switch Time**: ~100 CPU cycles
- **Maximum Processes**: 15 concurrent processes
- **Stack Size**: 512 bytes per process
- **Scheduling Quantum**: 4 time slices (configurable)

## Development Team

**Course:** Operating Systems Structure (ESO)  
**Institution:** Universitat Rovira i Virgili (URV)  
**Academic Year:** 2024-2025  
**Project Group:** eso_36

### Team Members

- **Programmer M (Memory Management):** ivan.garciap@estudiants.urv.cat
- **Programmer G (Graphics System):** sergi.llobet@estudiants.urv.cat  
- **Programmer P (Process Management):** joanignasi.cid@estudiants.urv.cat

### Course Information

- **Course Instructor:** santiago.romani@urv.cat
- **Department:** Computer Engineering and Mathematics
- **Degree Program:** Computer Engineering

## Documentation

### Code Documentation
- All system functions are documented in `garlic_system.h`
- Assembly code includes comprehensive English comments
- API functions have detailed parameter descriptions

### Academic References
- Based on Operating Systems concepts from Silberschatz, Galvin, and Gagne
- Nintendo DS technical documentation from DevkitPro
- ARM architecture reference manual

## Testing and Validation

### Test Programs
- **HOLA**: Basic system functionality and API usage
- **PRNT**: Printf implementation correctness
- **QUEN**: Algorithm correctness and performance
- **PALI**: String processing and user interaction
- **SEQR**: Process coordination and scheduling

### Validation Criteria
- Correct process scheduling and context switching
- Proper memory management without leaks
- Accurate graphics rendering and display
- Reliable interrupt handling and system calls

## Known Limitations

- Maximum 15 concurrent processes due to memory constraints
- No file write capabilities (read-only filesystem)
- Limited to text-mode graphics
- No networking or advanced I/O support
- Single-user system (no user accounts or permissions)


## License

This project is developed for educational purposes as part of university coursework at URV. The code is provided for academic study and research.

## Contact

For questions about this project, please contact the development team or the course instructor at the email addresses listed above.

---

*GARLIC OS - A minimal but functional operating system for embedded ARM platforms*
