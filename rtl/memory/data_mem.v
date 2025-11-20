//======================================================================
//  File Name   : data_mem.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-29
//  Description : a memory space for storing data
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-26  Qiao Zhang      Initial creation
//    2025-10-29  Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns / 1ps

module data_mem #(
    parameter WIDTH = 32,
    parameter DEPTH = 2048
) (
    output wire [WIDTH-1 : 0]   RD_o    ,
    input  wire [WIDTH-1 : 0]   Addr_i  ,
    input  wire [WIDTH-1 : 0]   WD_i    ,
    input  wire                 WE_i    ,
    input  wire                 Clk_i
);

    //address width of traversal total data memory in depth dimension
    localparam ADDR_WIDTH =  $clog2(DEPTH);

    //declare the data memory space
    reg [WIDTH-1 : 0] data_mems [DEPTH];
    reg [WIDTH-1 : 0] read_data_temp_r;
    //declare the data address
    wire [ADDR_WIDTH-1 : 0] data_address_w;

    //declare a status flag : assert whether is address out of range
    wire out_of_range_flag_w;

    //assert instr_address index whether it is out of range
    //pay attention to :due to we consider about:lb sb instruction,so the data address index is byte-unit
    assign out_of_range_flag_w = |Addr_i[WIDTH-1 : ADDR_WIDTH];

    //produce the data address form address_i
    assign data_address_w = Addr_i[ADDR_WIDTH-1 : 0];

    always @(posedge Clk_i) begin
        if (WE_i == 1'b1) begin
            data_mems[data_address_w] <= WD_i;
        end

        read_data_temp_r <= data_mems[data_address_w];
    end

    //produce the data form idata_mems by data_address
        //case 1(do have out of range):read data always keep WIDTH-bits 1
        //case 0(don't out of range):normally read data
    assign RD_o = out_of_range_flag_w ? {(WIDTH){1'b1}} : read_data_temp_r;

endmodule//data_mem
