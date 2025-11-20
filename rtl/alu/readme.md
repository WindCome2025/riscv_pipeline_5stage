# Total ALU Circuit Schematic
![alt text](image.png)

## Project Tree Structure
``` bash
riscv_single_cycle/            # Project root directory
│── .vscode/                   # Some Config File of VSCode
│
│──build
│
├── docs/                      # documents
│   └── coding_style.md
├── include/                   # include file header
│
├── rtl/                       # Verilog Design Code
│   ├── alu/                   # ALU MOdule
│   │   ├── adder32_ripple.v
│   │   ├── alu.v
│   │   ├── fulladder1.v
│   │   └── readme.md   ( Current File)
│   │
│   ├── basic/                 # Basic Logic Module
│   │   ├── and32.v
│   │   ├── or32.v
│   │   ├── mux2.v
│   │   ├── mux3.v
│   │   └── imm_extend.v
│   │
│   ├── control/               # Control Unit Module
│   │   ├── control.v
│   │   ├── alu_decoder.v
│   │   └── main_decoder.v
│   │
│   ├── cpu/                   # CPU Core Module
│   │   └── cpu.v
│   │
│   ├── hazard/                # Memory Module
│   │   ├── hazard.v
│   │   ├── data_hazard.v
│   │   └── control_hazard.v
│   │
│   ├── memory/                # Memory Module
│   │   ├── data_mem.v
│   │   ├── instr_mem.v
│   │   └── program.hex
│   │
│   └── register_file/         # Register File Module
│       └── regfile.v
│
├── scripts/                   # some tcl scripts for VCS VERDI
│   └── dump_fsdb_vcs.tcl
│
├── sim/                       # Verilog Testbench File
│   ├── alu/                   # ALU Testbench Module
│   │   ├── tb_adder32_ripple.v
│   │   ├── tb_alu.v
│   │   ├── tb_fulladder1.v
│   │   └── readme.md
│   │
│   ├── basic/                 # Basic Logic Testbench Module
│   │   ├── tb_and32.v
│   │   ├── tb_or32.v
│   │   ├── tb_mux2.v
│   │   ├── tb_mux3.v
│   │   └── tb_imm_extend.v
│   │
│   ├── control/               # Control Unit Testbench Module
│   │   ├── tb_alu_decoder.v
│   │   └── tb_main_decoder.v
│   │
│   ├── cpu/                   # CPU Core Testbench Module
│   │   └── tb_cpu.v
│   │
│   ├── hazard/                # Hazards Testbench Module
│   │   ├── tb_hazard.v
│   │   ├── tb_data_hazard.v
│   │   └── tb_control_hazard.v
│   │
│   ├── memory/                # Memory Testbench Module
│   │   ├── tb_data_mem.v
│   │   └── tb_instr_mem.v
│   │
│   ├── register_file/         # Register File Testbench
│   │    └── tb_regfile.v
│   │
│   ├── filelist               # filelist for verilog HDL files which will be used in compiling and simulation
│   └── makefile               # makefile File for compiling and simulation
│
│
└── README.md
```
## ALU.V
### ADDER32_RIPPLE.V
### FULLADDER1.V
### AND32.V
### OR32.V
### MUX2.V
