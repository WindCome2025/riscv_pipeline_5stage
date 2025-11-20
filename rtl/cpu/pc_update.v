//======================================================================
//  File Name   : pc_update.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-29
//  Description : update pc value according to different situations
//  Dependencies: adder32_ripple.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-10-27  Qiao Zhang      Initial creation
//    2025-10-29  Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns / 1ps

module pc_update #(
    parameter WIDTH = 32
)(
    output reg  [WIDTH-1 : 0] PC_o,
    input  wire [WIDTH-1 : 0] A_i,
    input  wire [WIDTH-1 : 0] B_i,
    input  wire PCSrc_i,
    input  wire Rst_n_i,
    input  wire Clk_i
);
    //declare some mid-signal
    wire [WIDTH-1 : 0] pc_next_w;


    assign pc_next_w = (!PCSrc_i) ? A_i : B_i;

    always @(posedge Clk_i) begin
        if(Rst_n_i == 1'b1)
            PC_o <= pc_next_w;
        else
            PC_o <= {WIDTH{1'b0}};
    end
endmodule //pc_update
