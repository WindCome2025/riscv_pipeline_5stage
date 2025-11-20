# Total Control Unit Schematic 
![alt text](image.png)
## Instr_decoder
>In multi-cycle RISC-V processor, the control unit consists of a Main FSM, ALU Decoder, and Instruction Decoder (Instr Decoder) as shown in above picture. The ALU Decoder is the same as in the single-cycle processor, but the combinational Main Decoder of the single-cycle processor is replaced with the Main FSM in the multicycle processor to produce a sequence of control signals on the appropriate cycles. A small Instruction Decoder combinationally produces the ImmSrc select signal based on the opcode using the ImmSrc column. We design the Main FSM as a Moore machine so that the outputs are only a function of the current state. The remainder of this section develops the state transition diagram for the Main FSM.

Pay attention to: **due to we can judge the type of instruction by only opcode and it won't be changed in the total instruction execute time so we create the combinational device: Instr_decoder**

## Project Tree Structure
```
riscv_single_cycle/            # 项目根目录
│
├── rtl/                       # Verilog 源文件
│   ├── alu/                   # ALU 相关模块
│   │   ├── adder32_ripple.v
│   │   ├── alu.v
│   │   └── fulladder1.v
|   |   └── readme.md
│   │
│   ├── basic/                 # 基础逻辑模块
│   │   ├── and32.v
│   │   ├── or32.v
│   │   ├── mux2.v
│   │   ├── mux3.v
│   │   └── imm_extend.v
│   │
│   ├── control/               # 控制单元模块
│   │   ├── alu_decoder.v
│   │   └── main_decoder.v
|   |   └── readme.md  (Current File)
│   │
│   ├── cpu/                   # CPU 核心模块
│   │   ├── cpu.v
│   │   └── pc_update.v
│   │
│   ├── memory/                # 存储器模块
│   │   ├── data_mem.v
│   │   ├── instr_mem.v
│   │   └── program.hex
│   │
│   └── register_file/         # 寄存器文件
│       └── regfile.v
│
├── sim/                       # 仿真脚本
│   ├── alu/                   # ALU 仿真目录
│   │   ├── adder32_ripple/    
│   │   │   ├── run.sh
│   │   │   └── tb_adder32_ripple.v
│   │   └── alu/               
│   │       └── tb_alu.v
│   ├── basic/                 
│   ├── control/               
│   ├── cpu/                   
│   ├── memory/                
│   └── register_file/         
│
├── docs/                      # 文档
│   └── coding_style.md 
│
├── include/                   # 集中 include 文件头
│   └── all_modules.vh
│
└── README.md
```

## ALU_Decoder.V
## MAIN_DECODER.V
