# RISC-V Single Cycle Processor with CSR Support

This initiative develops a **RISC-V processor** employing a **single-cycle design**. Every instruction finishes within one clock cycle, incorporating **Control and Status Registers (CSR)** to oversee system-level operations and conditions. The **CSR trap mechanism** is directly implemented to manage exceptions.

## Key Aspects
- **Single-Cycle Design**: Instructions are fully executed in a single clock cycle.
- **Control and Status Registers (CSR)**: Facilitate system-level management, interrupt processing, and exception handling.
- **Direct CSR Trap Implementation**: Manages exceptions and interrupts via the CSR registers.
- **Core RISC-V Elements**: Comprises an ALU, register bank, memory units, and a control module
## Prerequisites
- **SystemVerilog** libraries for constructing the design.
- **VSCode** for code editing and compilation.
- **GTKWave** for waveform analysis (necessitates **Multisim** for GTKWave execution).
- A simulation tool such as **ModelSim** or **Vivado** for design verification.

## Usage Instructions
1. Retrieve the repository:
   ```bash
   git clone https://github.com/uswaa123/RISC-V-Single-Cycle-Architecture-with-CSR.git
   ```
2. Launch the project in **VSCode** and verify that appropriate SystemVerilog extensions are installed.
3. Compile the SystemVerilog modules with your chosen simulator (ModelSim/Vivado).
4. Employ **GTKWave** for waveform viewing, remembering that **Multisim** is needed to operate GTKWave.
5. Execute the testbench to monitor the processor's behavior.
6. Test various RISC-V instructions and CSR capabilities.


