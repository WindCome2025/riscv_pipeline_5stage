
# 5-Stage Pipelined RISC-V Processor

*A lightweight educational RISC-V pipeline CPU with full hazard handling*

---

##  Table of Contents

- [5-Stage Pipelined RISC-V Processor](#5-stage-pipelined-risc-v-processor)
  - [Table of Contents](#table-of-contents)
  - [Introduction](#introduction)
  - [Features](#features)
  - [Supported Instructions](#supported-instructions)
    - [Load / Store](#load--store)
    - [Arithmetic](#arithmetic)
    - [Control Flow](#control-flow)
    - [Planned / Pending](#planned--pending)
  - [Architecture Overview](#architecture-overview)
    - [Pipeline Stages](#pipeline-stages)
    - [Pipeline Registers](#pipeline-registers)
    - [Full 5-stage pipeline with hazard handling](#full-5-stage-pipeline-with-hazard-handling)
    - [Pipelined processor with Control](#pipelined-processor-with-control)
  - [Hazard Handling](#hazard-handling)
    - [Data Hazards](#data-hazards)
    - [Load-Use Hazard Stall](#load-use-hazard-stall)
    - [Control Hazards](#control-hazards)
  - [Project Structure](#project-structure)
  - [Instruction Formats](#instruction-formats)
    - [R-type](#r-type)
    - [I-type](#i-type)
    - [S-type](#s-type)
    - [B-type](#b-type)
    - [UJ-type (jal)](#uj-type-jal)
  - [Build \& Simulate](#build--simulate)
    - [Compile (VCS)](#compile-vcs)
    - [Waveform Debug (Verdi)](#waveform-debug-verdi)
  - [Notes \& Limitations](#notes--limitations)
  - [License](#license)

---

##  Introduction

This project implements a **5-stage pipelined RISC-V CPU** in Verilog, supporting fundamental RV32I instructions and full hazard handling (data forwarding, stalling, branch flush).

The design is intended for **education, CPU architecture learning, computer organization courses, and simulation experiments**. It closely follows the principles from classical RISC-V pipeline design.

---

##  Features

*  **RV32I subset**: load/store, arithmetic, logic, jump, branch
*  **5-stage pipeline** with IF/ID/EX/MEM/WB
*  **Full hazard handling**

  * Data forwarding (EX/MEM, MEM/WB)
  * Load-use stall
  * Branch misprediction flush
*  **Clean modular Verilog implementation**
*  **Unified instruction & data memory interface**
*  Designed for **VCS/VERDI** simulation (Makefile included)

---

##  Supported Instructions

### Load / Store

```
lw – load word
sw – store word
```

### Arithmetic

```
add – addition
and – bitwise AND
or  – bitwise OR
```

### Control Flow

```
beq – branch if equal
jal – jump and link
```

### Planned / Pending

* `lb` (load byte) — requires additional memory byte-select support
  *(see “Notes & Limitations” section)*

---

##  Architecture Overview

### Pipeline Stages

| Stage | Name              | Description                                        |
| ----- | ----------------- | -------------------------------------------------- |
| IF    | Instruction Fetch | Fetch instruction & PC+4                           |
| ID    | Decode            | Register read, immediate gen, early PC target calc |
| EX    | Execute           | ALU operations, branch resolution                  |
| MEM   | Memory            | Load and store                                     |
| WB    | Write Back        | Result written into register file                  |

---

### Pipeline Registers

* `IF/ID`
* `ID/EX`
* `EX/MEM`
* `MEM/WB`

Each carries instruction, control signals, and relevant operands.

---

### Full 5-stage pipeline with hazard handling
The following is main components which are located in the 5-pipeline risc-v processor showed in the next picture!

![alt text](Pipelined_processor_with_full_hazard_handling.png)

- Instruction Memory - Program instruction storage
- Register File - 32 × 32-bit registers
- ALU - Arithmetic Logic Unit
- Control Unit - Multi-cycle finite state machine controller
- Data Memory - Data storage
- Hazard Unit - Deal with data hazards and control hazards


### Pipelined processor with Control

![alt text](Pipelined_processor_with_control.png)
>Same control unit as a single-cycle processor **rather than a multicycle processor**
>Control signals travel with the instruction(drop off when used)


---

##  Hazard Handling
When an instruction depends on result form last instruction that hasn't completed. These hazards may happen:
- Data hazards: register value not yet written back to register file

- Control hazard: next instruction not decided yet(caused by branch)
### Data Hazards

Handled by **forwarding**:

| Case | Condition            | Action                 |
| ---- | -------------------- | ---------------------- |
| 1    | EX.Rs matches MEM.Rd | Forward from MEM stage |
| 2    | EX.Rs matches WB.Rd  | Forward from WB stage  |
| 3    | otherwise            | Use RF value           |

Example forwarding logic:

```verilog
if ((Rs1E == RdM) && RegWriteM && Rs1E != 0)
    ForwardAE = 2'b10;
else if ((Rs1E == RdW) && RegWriteW && Rs1E != 0)
    ForwardAE = 2'b01;
else
    ForwardAE = 2'b00;
```
Liking the following diagram:
![alt text](Abstract_pipeline_diagram_illustrating_forwarding.png)

>But, there has may problems about `lw` dependency.Liking the following diagram:

![alt text](Abstract_pipeline_diagram_illustrating_trouble_forwarding_from_lw.png)

**Because this data is coming form DATA MEMORY rather than ALU or Register Memory in this time.**

---

### Load-Use Hazard Stall

When:

```
ID.Rs1 == EX.Rd  OR  ID.Rs2 == EX.Rd
AND EX instruction is lw
```

Then:

* Stall IF
* Stall ID
* Flush EX

Logic:

```verilog
lwStall = ((Rs1D == RdE) || (Rs2D == RdE)) && ResultSrcE[0];
StallF = lwStall;
StallD = lwStall;
FlushE = lwStall;
```
> Why the `ResultSrcE` represents `lw` instruction ?
> For once the `ResultSrcE` is `1b'1`, it represents the mux3 in the `WriteBack` stage will be `2b'01`and choose the result form the data memory which only happens in `lw` instruction. Only finial result of`lw` will come form data memory rather than ALU or PC+4.

  **Stall the Fetch and Decode stages, and flush the execute stage.**
>Pay attention to: the flush is must due to you have got the wrong `Rs1/Rs2` data.
---

###  Control Hazards

Branch taken in EX stage → flush IF/ID and ID/EX:

```verilog
FlushD = PCSrcE;
FlushE = lwStall || PCSrcE;
```
Liking the following diagram:
![alt text](Abstract_pipeline_diagram_illustrating_flushing_when_a_branch_is_taken.png)
Therefore, there will have branch misprediction penalty:
>The number of instructions flushed when a branch is taken(in this case, 2 instructions)

Note: **No FlushF needed**, because IF stage has no pipeline register.

In a summary: we could get the pipelined processor with full hazards handling liking the following figure:
![alt text](Pipelined_processor_with_full_hazard_handling.png)
>**All `stall` and `flush` signals are synchronous!**
---

##  Project Structure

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
│   │   └── readme.md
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
│   ├── hazard/                # Hazard Module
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
│   │   ├── tb_cpu.v
│   │   └── tb_pc_update.v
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
└── README.md ( Current File)
```

---

##  Instruction Formats

### R-type

```
funct7 | rs2 | rs1 | funct3 | rd | opcode
```

### I-type

```
imm[31:20] | rs1 | funct3 | rd | opcode
```

### S-type

```
imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode
```

### B-type

```
imm[12|10:5] | rs2 | rs1 | funct3 | imm[4:1|11] | opcode
```

### UJ-type (jal)

```
imm[31:12] | rd | opcode
```

---

##  Build & Simulate

### Compile (VCS)

```bash
make all
```

### Waveform Debug (Verdi)

```bash
make dbg
```

---

##  Notes & Limitations

* `lb` instruction planned but **not yet implemented**:
  Requires:

  * byte-addressable data memory
  * sign-extension logic

* Register file read/write behavior:

  * RF read on rising edge
  * RF write on falling edge (prevents EX→EX forwarding)

* Memory operations occur on rising edge.

---

##  License

MIT License
This project is intended for learning and research purposes.

---

*If you want a Chinese version, an extended docs folder, or an automated CI config (Verilator/GitHub Actions), I can add them directly in the repo.*
