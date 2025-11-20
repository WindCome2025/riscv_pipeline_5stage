//======================================================================
//  File Name   : fulladder1.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-29
//  Description : 1-bits full adder
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-29  Qiao Zhang      Initial creation
//======================================================================

`timescale 1ns / 1ps

module fulladder1 (
    output wire sum_o,
    output wire carry_o,
    input wire a_i,
    input  wire b_i,
    input  wire carry_i
);

    //combinational logical
    assign {carry_o,sum_o} = a_i + b_i + carry_i;

endmodule //fulladder1
