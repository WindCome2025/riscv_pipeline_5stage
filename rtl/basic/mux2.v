//======================================================================
//  File Name   : mux2.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 2-input MUX(32bits)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//   2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns / 1ps

module mux2#(
    parameter WIDTH = 32
)(
    output wire [WIDTH-1 : 0] y_o,
    input  wire [WIDTH-1 : 0] a_i,
    input  wire [WIDTH-1 : 0] b_i,
    input  wire  sel_i
);
    //combinational logic
    assign y_o = (!sel_i) ? a_i:b_i;//0 selects a_i, 1 selects b_i

endmodule//mux2
