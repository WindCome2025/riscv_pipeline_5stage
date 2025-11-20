## 📘 **`docs/coding_style.md`**

# Hardware Design Coding Style Guide

**Author:** Qiao Zhang
**Last Updated:** 2025-10-28
**Version:** 1.0

---

## 1. Overview

This document defines the **coding style and naming conventions** used in this project to ensure readability, consistency, and maintainability of all hardware description files (`*.v`, `*.sv`, `*.vh`, etc.).
It applies to RTL design, testbench, and synthesis scripts.

---

## 2. File Organization

| Item                    | Rule                                                                                          | Example                        |
| ----------------------- | --------------------------------------------------------------------------------------------- | ------------------------------ |
| **File name**           | Use lowercase letters and underscores `_`.                                                    | `and32.v`, `alu_ctrl.v`        |
| **File header**         | Each file **must include** author, version, date, description, license, and revision history. | ✅ See `and32.v`                |
| **Timescale**           | Always specify `\`timescale 1ns / 1ps` at the top.                                            | `\`timescale 1ns / 1ps`        |
| **One module per file** | File name = module name.                                                                      | `and32.v → module and32`       |
| **Dependencies**        | If the module includes or depends on headers, list them clearly in the header comment.        | `Dependencies: common_defs.vh` |

---

## 3. Naming Conventions

### 3.1 General Rules

| Type                 | Convention                          | Example                  |
| -------------------- | ----------------------------------- | ------------------------ |
| Identifiers          | Use lowercase with underscores `_`  | `data_bus`, `alu_result` |
| Acronyms             | Use lowercase (no all-caps)         | `clk_en`, not `CLKEN`    |
| Avoid reserved words | Don’t use Verilog keywords as names | `reg`, `wire`, etc.      |
| Active-low signals   | End with `_n` or `_b`               | `reset_n`, `cs_n`        |

---

### 3.2 Module Names

* Use **lowercase + underscore**.
* Should describe the function, not the implementation.

✅ Examples:

```verilog
module and32;
module alu_decoder;
module regfile;
```

❌ Avoid:

```verilog
module AND32;
module AndGate32;
```

---

### 3.3 Port Naming

| Direction     | Suffix | Example                          |
| ------------- | ------ | -------------------------------- |
| Input         | `_i`   | `clk_i`, `rst_n_i`, `a_i`, `b_i` |
| Output        | `_o`   | `y_o`, `valid_o`                 |
| Bidirectional | `_io`  | `data_io`                        |

Additional notes:

* Active-low signals must end with `_n` **before** direction suffix:
  → `rst_n_i` ✅, not `rst_i_n`.
* Clock and reset must always be named `clk_i` and `rst_n_i` for consistency.

---

### 3.4 Internal Signals

| Type               | Rule                                          | Example                  |
| ------------------ | --------------------------------------------- | ------------------------ |
| Wire / Reg         | lowercase + descriptive name                  | `sum_tmp`, `pc_next`  |
| Local parameters   | all uppercase                                 | `localparam WIDTH = 32;` |
| Temporary signals  | add `_tmp` suffix                             | `data_tmp`               |
| Registered signals | use `_q` for flop output, `_d` for next state | `state_d`, `state_q`     |

>Signals in Pipelined Processor are append with first letter of stage(i.e.,PCF, PCD, PCE)
---

### 3.5 Constants and Parameters

| Type        | Convention            | Example                      |
| ----------- | --------------------- | ---------------------------- |
| Parameters  | ALL CAPS, underscores | `parameter DATA_WIDTH = 32;` |
| Localparams | Same as parameters    | `localparam DEPTH = 256;`    |

---

### 3.6 Comments

| Type              | Rule                                                 | Example                                  |
| ----------------- | ---------------------------------------------------- | ---------------------------------------- |
| Block comments    | Use `//------` or `/* ... */` for section separation | `// Control Logic`                       |
| Inline comments   | Keep on the same line, brief and clear               | `assign y_o = a_i & b_i; // bitwise AND` |
| Function comments | Before always block or case statement                | `// Next-state logic`                    |

---

### 3.7 Hierarchical Naming (by Module Level)

| Module Level                                        | Naming Style        | Example                   |
| --------------------------------------------------- | ------------------- | ------------------------- |
| Basic logic module (`and32`, `mux2`)                | lowercase + `_i/_o` | `a_i`, `b_i`, `y_o`       |
| Functional / control module (`alu`, `main_decoder`) | CamelCase + `_i/_o` | `ALUSrc_o`, `ALUOp_o`     |
| Top-level (`cpu`, `riscv_core`)                     | CamelCase + `_i/_o` | `InstrMem_i`, `DataMem_o` |

---
## 4. Code Structure

### 4.1 Module Layout

Recommended order inside each file:

1. File header comment
2. `timescale` directive
3. `include` statements (if any)
4. Module declaration
5. Parameter declarations
6. Port declarations
7. Signal declarations
8. Combinational logic
9. Sequential logic
10. Output assignments
11. `endmodule` with comment (`// endmodule and32`)

---

### 4.2 Example Template

```verilog
/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 13:12:59
 * @LastEditTime: 2025-11-17 21:53:55
 * @LastEditors: Qiao Zhang
 * @Description: Handle hazard(combine module data_hazard and module control hazard)
 * @FilePath: /riscv_pipeline_5stage/rtl/hazard/hazard.v
 */

 module hazard (
    //data forward outputs
    output wire [1 : 0] ForwardAE_o    ,
    output wire [1 : 0] ForwardBE_o    ,
    //`lw` stall outputs
    output wire         lwStall_o      ,
    output wire         StallF_o       ,
    output wire         StallD_o       ,
    output wire         FlushE_o       ,
    //control hazard outputs
    output wire         FlushD_o       ,

    //data forward inputs
    input  wire         RegWriteM_i    ,
    input  wire         RegWriteW_i    ,
    input  wire [4 : 0] Rs1E_i         ,
    input  wire [4 : 0] Rs2E_i         ,
    input  wire [4 : 0] RdM_i          ,
    input  wire [4 : 0] RdW_i          ,
    //`lw` stall inputs
    input  wire [4 : 0] Rs1D_i         ,
    input  wire [4 : 0] Rs2D_i         ,
    input  wire [4 : 0] RdE_i          ,
    input  wire         ResultSrcE_0_i ,
    //control hazard input
    input  wire         PCSrcE_i
 );

   //control hazard outputs signal
   wire        FlushE_control_w;

   //data hazard outputs signal
   wire FlushE_data_w; // from lwStall

   //instance module data_hazard and control hazard
   data_hazard hazard_data_hazard(
   .ForwardAE_o(ForwardAE_o) ,
   .ForwardBE_o(ForwardBE_o) ,
   .lwStall_o(lwStall_o)     ,
   .StallF_o(StallF_o)       ,
   .StallD_o(StallD_o)       ,
   .FlushE_o(FlushE_data_w)  ,
   .RegWriteM_i(RegWriteM_i) ,
   .RegWriteW_i(RegWriteW_i) ,
   .Rs1E_i(Rs1E_i)           ,
   .Rs2E_i(Rs2E_i)           ,
   .RdM_i(RdM_i)             ,
   .RdW_i(RdW_i)             ,
   .Rs1D_i(Rs1D_i)           ,
   .Rs2D_i(Rs2D_i)           ,
   .RdE_i(RdE_i)             ,
   .ResultSrcE_0_i(ResultSrcE_0_i)
   );

   control_hazard hazard_control_hazard(
       .FlushD_o(FlushD_o)         ,
       .FlushE_o(FlushE_control_w) ,
       .PCSrcE_i(PCSrcE_i)
   );

   // ==== Combine ====
   assign FlushE_o = FlushE_control_w | FlushE_data_w;

 endmodule //hazard

```

---

## 5. Indentation & Formatting

| Rule                   | Recommendation                                         |
| ---------------------- | ------------------------------------------------------ |
| Indent size            | 4 spaces (no tabs)                                     |
| Line length            | ≤ 100 characters                                       |
| Port alignment         | Align by type and name for readability                 |
| Block separation       | One blank line between logic sections                  |
| Always block begin/end | Always use `begin ... end`, even for single statements |

---

## 6. Directory Structure (Recommended)

``` bash
riscv_single_cycle/            # Project root directory
│── .vscode/                   # Some Config File of VSCode
│
│──build
│
├── docs/                      # documents
│   └── coding_style.md ( Current File)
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
└── README.md
```

---

## 7. Revision Policy

* Each file update **must** include a new revision entry.
* Version numbers use semantic format `Major.Minor` (e.g. `1.0`, `1.1`).
* Minor version increments for naming / format updates, major for logic change.

---

## 8. References

* [CHIPS Alliance HDL Style Guide](https://github.com/chipsalliance/verible)
* [OpenTitan Verilog Style Guide](https://docs.opentitan.org/doc/rm/verilog_coding_style/)
* [Google SystemVerilog Style Guide](https://google.github.io/styleguide/verilogguide.html)

---
