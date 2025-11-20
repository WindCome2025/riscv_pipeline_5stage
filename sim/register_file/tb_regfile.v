`timescale 1ns / 1ps

//======================================================================
//  File Name   : tb_regfile.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-26
//  Description : Testbench for regfile.v
//  Dependencies: regfile.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-26  Qiao Zhang      Initial creation
//======================================================================

module tb_regfile;

    // Parameters
    localparam WIDTH = 32;
    localparam DEPTH = 32;

    // Signals
    reg clk;
    reg WriteEnable_i;
    reg [WIDTH-1:0] WriteData_i;
    reg [$clog2(DEPTH)-1:0] rd_address_i;
    reg [$clog2(DEPTH)-1:0] rs1_address_i;
    reg [$clog2(DEPTH)-1:0] rs2_address_i;
    wire [WIDTH-1:0] ReadData1_o;
    wire [WIDTH-1:0] ReadData2_o;

    // DUT
    regfile #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) uut (
        .ReadData1_o(ReadData1_o),
        .ReadData2_o(ReadData2_o),
        .WriteData_i(WriteData_i),
        .rd_address_i(rd_address_i),
        .rs1_address_i(rs1_address_i),
        .rs2_address_i(rs2_address_i),
        .WriteEnable_i(WriteEnable_i),
        .clk(clk)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Test procedure
    initial begin
        $display("===== Start regfile Test =====");
        clk = 0;
        WriteEnable_i = 0;
        WriteData_i = 0;
        rd_address_i = 0;
        rs1_address_i = 0;
        rs2_address_i = 0;

        #10;

        // Write x1 = 0xAAAA_BBBB
        WriteEnable_i = 1;
        rd_address_i = 5'd1;
        WriteData_i = 32'hAAAA_BBBB;
        #10;

        // Write x2 = 0x1234_5678
        rd_address_i = 5'd2;
        WriteData_i = 32'h1234_5678;
        #10;

        // Try to write x0 = 0xFFFF_FFFF (should stay 0)
        rd_address_i = 5'd0;
        WriteData_i = 32'hFFFF_FFFF;
        #10;
        WriteEnable_i = 0;

        // Read x1 and x2
        rs1_address_i = 5'd1;
        rs2_address_i = 5'd2;
        #5;
        $display("Read x1 = 0x%h (expect 0xAAAA_BBBB)", ReadData1_o);
        $display("Read x2 = 0x%h (expect 0x1234_5678)", ReadData2_o);

        // Read x0
        rs1_address_i = 5'd0;
        #5;
        $display("Read x0 = 0x%h (expect 0x0000_0000)", ReadData1_o);

        $display("===== Test Complete =====");
        #10;
        $finish;
    end

endmodule
