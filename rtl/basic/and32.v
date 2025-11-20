//======================================================================
//  File Name   : and32.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 32-bit bitwise AND gate
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//   2025-10-22   Qiao Zhang      Initial creation
//   2025-10-28   Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns / 1ps


module and32 #(
    parameter WIDTH = 32
)(
    output wire [WIDTH-1 : 0] y_o,
    input  wire [WIDTH-1 : 0] a_i,
    input  wire [WIDTH-1 : 0] b_i
);

    assign y_o = a_i & b_i ;

endmodule// and32
