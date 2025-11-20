//=======================================================================================
//  File Name   : unified_mem.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-11-2
//  Description : memory space for storing instruction (No instruction compress) and data
//  Dependencies: None
//  License     : MIT
//---------------------------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-11-2  Qiao Zhang      Initial creation
//=======================================================================================

`timescale 1ns / 1ps

module unified_mem #(
    parameter integer WIDTH = 32,
    parameter integer INSTR_DEPTH = 1024,   //instruction memory: default 4*1024=4kB
    parameter integer DATA_DEPTH = 3072     //data memory: default 4*3072=12kB
)(
    output reg [WIDTH-1 : 0] RD_o,  //read data into unified memory
    input  wire [WIDTH-1 : 0] WD_i, //write data into unified memory
    input  wire [WIDTH-1 : 0] Addr_i, //read and write address for unified memory
    input  wire WE_i,    //write enable in unified memory
    input  wire Clk_i    //input clk for unified memory
);

    //declare total depth for unified memory
    localparam integer TOTAL_DEPTH_WORDS = INSTR_DEPTH + DATA_DEPTH;
    localparam integer INSTR_ADDR_LIMIT_BYTE = INSTR_DEPTH *  WIDTH / 8;

    //address bits-width of traversal total unified memory in depth dimension
    localparam integer TOTAL_ADDR_BITS = $clog2(TOTAL_DEPTH_WORDS);

    wire [TOTAL_ADDR_BITS-1 : 0] unified_internal_address_w;

    wire valid_rd_address_flag_w;
    wire valid_wd_address_flag_w;
    //====================================
    //       declare memory
    //====================================
    reg [WIDTH-1 : 0] unified_mems [TOTAL_DEPTH_WORDS];

    //===========================================================
    //   init unified_mems and read instructions into instr_depth
    //===========================================================
    integer i;
    initial begin
        // Clear memory first
        for (i = 0; i < TOTAL_DEPTH_WORDS; i = i + 1) begin
            unified_mems[i] = {WIDTH{1'b0}};
        end
        //load instructions from program.hex
        $readmemh("/home/qiaozhang/MyProgram/Verilog/riscv_multicycle/rtl/memory/program.hex",
                    unified_mems,0,255);
    end

    //Assert whether instruction address is right
    assign valid_rd_address_flag_w = {2'b00,Addr_i[WIDTH-1:2]} < TOTAL_DEPTH_WORDS
                                        && (Addr_i[1 : 0] == 2'b00);
    assign valid_wd_address_flag_w = {2'b00,Addr_i[WIDTH-1:2]} >= INSTR_DEPTH
                                        && {2'b00,Addr_i[WIDTH-1:2]} < TOTAL_DEPTH_WORDS
                                        && (Addr_i[1 : 0] == 2'b00);

    //Assign unified_mems address from Addr_i
    assign unified_internal_address_w = Addr_i[TOTAL_ADDR_BITS+1 : 2];

    //Read instruction or data by combinational logic
    //due to we won't read and write in the same clock cycle
    always @(*) begin
        if(valid_rd_address_flag_w)
            RD_o = unified_mems[unified_internal_address_w];
        else
            RD_o = {WIDTH{1'b1}};
    end

    //Write data in positive edge of Clk_i
    always @(posedge Clk_i) begin
        if (WE_i==1'b1 && valid_wd_address_flag_w) begin
            unified_mems[unified_internal_address_w] <= WD_i;
        end
    end

endmodule //unified_mem
