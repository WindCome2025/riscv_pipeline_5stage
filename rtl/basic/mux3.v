/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-17 16:46:43
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/rtl/basic/mux3.v
 */
//======================================================================
//  File Name   : mux3.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 3-input MUX(32bits)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-23  Qiao Zhang      Initial creation
//     2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns/1ps

module mux3#(
    parameter WIDTH = 32
)(
    output wire [WIDTH-1 : 0]   y_o ,
    input  wire [WIDTH-1 : 0]   a_i ,
    input  wire [WIDTH-1 : 0]   b_i ,
    input  wire [WIDTH-1 : 0]   c_i ,
    input  wire [1:0]           sel_i
);
    //declare some internal reg signals for y_o
    reg [WIDTH-1 : 0]   y_r;

    //combinational logic
    always @(*) begin//00 selects a_i, 01 selects b_i ,10 selects c_i ,11 assign 1 into y_o
        case (sel_i)
            2'b00 : y_r = a_i;
            2'b01 : y_r = b_i;
            2'b10 : y_r = c_i;
            default: y_r = 32'hFFFF_FFFF;
        endcase
    end

    assign y_o = y_r;
endmodule//mux3
