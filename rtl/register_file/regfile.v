//======================================================================
//  File Name   : regfile.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-25
//  Description : register file:store 32 32-bits register x0-x31
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-10-25  Qiao Zhang      Initial creation
//    2025-10-29  Qiao Zhang      Updated naming conventions
//======================================================================
`timescale 1ns / 1ps

module regfile #(
    parameter WIDTH = 32,
    parameter DEPTH = 32,
    parameter  ADDR_WIDTH = $clog2(DEPTH)
) (
    output wire [WIDTH-1 : 0] RD1_o,
    output wire [WIDTH-1 : 0] RD2_o,
    input  wire [WIDTH-1 : 0] WD_i,
    input  wire [ADDR_WIDTH-1 : 0] RDAddr_i,
    input  wire [ADDR_WIDTH-1 : 0] RS1Addr_i,
    input  wire [ADDR_WIDTH-1 : 0] RS2Addr_i,
    input  wire  WE_i,
    input  wire  Clk_i
);

    //declare the register storage space
    reg [WIDTH-1 : 0] regs [DEPTH];

    //read register data
    assign RD1_o = regs[RS1Addr_i];
    assign RD2_o = regs[RS2Addr_i];

    //make x0(ZERO) always is 32'b0 and write data into register file when WriteEnable == 1
    always @(posedge Clk_i) begin
        if (WE_i  && (RDAddr_i != 5'b0)) begin
            regs[RDAddr_i] <= WD_i;
        end

        // x0 always hardwired to zero
        regs[0] <= {WIDTH{1'b0}};
    end

endmodule//regfile
