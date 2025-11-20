/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 13:13:50
 * @LastEditTime: 2025-11-16 16:01:07
 * @LastEditors: Qiao Zhang
 * @Description: Control Unit combines main_decoder and alu_decoder
 * @FilePath: /riscv_pipeline_5stage/rtl/control/control.v
 */

 `timescale 1ns / 1ps

 module control (
    output  wire            RegWrite_o,
    output  wire [1 : 0]    ResultSrc_o,
    output  wire            MemWrite_o,
    output  wire            Jump_o,
    output  wire            Branch_o,
    output  wire [2 : 0]    ALUControl_o,
    output  wire            ALUSrc_o,
    output  wire [1 : 0]    ImmSrc_o,

    input   wire [6 : 0]    OP_6to0_i,
    input   wire [2 : 0]    funct3_i,
    input   wire            funct7_5_i
 );

    //declare some internal signal between main_decoder and alu_decoder
    wire [1 : 0] main2alu_alu_op_w;

    //instance module main_decoder and alu_decoder
    main_decoder control_main_decoder(
        .RegWrite_o(RegWrite_o),
        .ResultSrc_o(ResultSrc_o),
        .MemWrite_o(MemWrite_o),
        .Jump_o(Jump_o),
        .Branch_o(Branch_o),
        .ALUSrc_o(ALUSrc_o),
        .ImmSrc_o(ImmSrc_o),
        .ALUOp_o(main2alu_alu_op_w),

        .OP_i(OP_6to0_i)
    );

    alu_decoder control_alu_decoder(
        .alu_control_o(ALUControl_o),

        .alu_op_i(main2alu_alu_op_w),
        .funct3_2to0_i(funct3_i),
        .funct7_5_i(funct7_5_i),
        .op_5_i(OP_6to0_i[5])
    );

 endmodule //control
