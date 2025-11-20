//======================================================================
//  File Name   : adder32_ripple.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 32-bits ripple adder
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//      2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================


`ifndef ADDER32_RIPPLE_V
`define ADDER32_RIPPLE_V

`timescale 1ns / 1ps

//`include "include/all_modules.vh"

module adder32_ripple #(
    parameter int WIDTH = 32
)(
    output wire [WIDTH-1 : 0] sum_o,
    output wire carry_o,
    input  wire [WIDTH-1 : 0] a_i,
    input  wire [WIDTH-1 : 0] b_i,
    input  wire carry_i
);
    //declare mid-signal
    wire [WIDTH : 0] c;//1-bit full adder carry mid signal

    assign c[0] = carry_i;//produce 32-bits lsb carry-in signal

    genvar i;
    //======================================================================
    //  Generate 32 one-bit full adders in ripple-carry configuration
    //======================================================================

    generate
        for(i=0 ; i<WIDTH ; i=i+1) begin : g_ADDER32_RIPPLE_ROW
            fulladder1 adder32_ripple_fulladder1(
                .sum_o(sum_o[i]),
                .carry_o(c[i+1]),
                .a_i(a_i[i]),
                .b_i(b_i[i]),
                .carry_i(c[i])
            );
        end
    endgenerate

    assign carry_o = c[WIDTH];//produce 32-bits msb carry-out signal
endmodule //adder32_ripple

`endif
