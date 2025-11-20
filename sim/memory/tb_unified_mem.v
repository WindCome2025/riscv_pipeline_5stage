//======================================================================
//  File Name   : tb_unified_mem.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-11-6
//  Description : Testbench for unified_mem.v
//  Dependencies: unified.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-11-16  Qiao Zhang      Initial creation
//======================================================================

`timescale 1ns / 1ps

module tb_unified_mem;

parameter PERIOD       = 10;
parameter WIDTH        = 32;
parameter INSTR_DEPTH  = 1024;
parameter DATA_DEPTH   = 3072;

// Inputs
reg [WIDTH-1:0] WD_i   = 0;
reg [WIDTH-1:0] Addr_i = 0;
reg WE_i              = 0;
reg Clk_i             = 0;

// Outputs
wire [WIDTH-1:0] RD_o;

// Clock generation
initial begin
    forever #(PERIOD/2) Clk_i = ~Clk_i;
end

// DUT Instance
unified_mem #(
    .WIDTH       (WIDTH),
    .INSTR_DEPTH (INSTR_DEPTH),
    .DATA_DEPTH  (DATA_DEPTH)
) u_unified_mem (
    .WD_i   (WD_i),
    .Addr_i (Addr_i),
    .WE_i   (WE_i),
    .Clk_i  (Clk_i),
    .RD_o   (RD_o)
);

//===========================
// Task Definitions
//===========================

task write_mem(input [WIDTH-1:0] addr, input [WIDTH-1:0] data);
begin
    Addr_i = addr;
    WD_i   = data;
    WE_i   = 1'b1;
end
endtask

task read_mem(input [WIDTH-1:0] addr);
begin
    Addr_i = addr;
end
endtask

task stop_write;
begin
    WE_i = 1'b0;
end
endtask

task show_result;
    $display("Time=%t, RD_o = %h, Addr_i = %h, WD_i = %h",$time ,RD_o, Addr_i, WD_i);
endtask
//===========================
// Stimulus
//===========================
initial begin
    $display("================== Test Starting ============");
    WE_i = 1'b0;
    Clk_i = 1'b0;
    #PERIOD;
    read_mem(32'h0);//right read test
    #1; show_result;
    read_mem(32'h4);//right read test
    #1; show_result;
    read_mem(32'h8);//right read test
    #1; show_result;
    read_mem(32'hc);//right read test
    #1; show_result;
    read_mem(32'h10);//right read test
    #1; show_result;
    read_mem(32'h3);//wrong read test
    #1; show_result;

    //wrong write test
    @(negedge Clk_i);
    write_mem(32'h4, 32'h12345678);
    @(posedge Clk_i);
    #1; read_mem(32'h4);
    #1; show_result;

    //right write test
    @(negedge Clk_i);
    write_mem(1024<<2, 32'h12345678);
    @(posedge Clk_i);
    #1; read_mem(1024<<2);
    #1; show_result;

    @(negedge Clk_i);
    stop_write();

    @(negedge Clk_i);
    $finish;
end

endmodule
