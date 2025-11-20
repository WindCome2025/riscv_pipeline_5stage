//======================================================================
//  File Name   : tb_mem_data.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-26
//  Description : Testbench for data_mem.v
//  Dependencies: data_mem.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-26  Qiao Zhang      Initial creation
//======================================================================

`timescale 1ns/1ps

module tb_mem_data;

    //==================================================================
    // Parameters
    //==================================================================
    parameter WIDTH = 32;
    parameter DEPTH = 16;   // 使用较小深度便于观察
    localparam ADDR_WIDTH = $clog2(DEPTH);

    //==================================================================
    // DUT Ports
    //==================================================================
    reg  [WIDTH-1:0] address_i;
    reg  [WIDTH-1:0] WriteData_i;
    reg               WriteEnable_i;
    reg               clk;
    wire [WIDTH-1:0]  ReadData_o;

    //==================================================================
    // DUT Instance
    //==================================================================
    data_mem #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .ReadData_o(ReadData_o),
        .address_i(address_i),
        .WriteData_i(WriteData_i),
        .WriteEnable_i(WriteEnable_i),
        .clk(clk)
    );

    //==================================================================
    // Clock Generation
    //==================================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 时钟周期10ns
    end

    //==================================================================
    // Tasks
    //==================================================================
    // 写操作任务
    task write_mem(input [WIDTH-1:0] addr, input [WIDTH-1:0] data);
        begin
            @(negedge clk);
            address_i     = addr;
            WriteData_i   = data;
            WriteEnable_i = 1'b1;
            @(negedge clk);
            WriteEnable_i = 1'b0;
        end
    endtask

    // 读操作任务
    task read_mem(input [WIDTH-1:0] addr);
        begin
            @(negedge clk);
            address_i = addr;
            @(posedge clk);
            $display("Time %t: READ addr=%h => data=%h", $time, addr, ReadData_o);
        end
    endtask

    //==================================================================
    // Test Sequence
    //==================================================================
    initial begin
        // 初始化信号
        address_i     = 0;
        WriteData_i   = 0;
        WriteEnable_i = 0;

        #10;
        $display("===== Start data_mem Test =====");

        // 1️⃣ 正常写入与读取
        write_mem(32'h0000_0000, 32'hAAAA_5555);
        write_mem(32'h0000_0004, 32'h1234_5678);
        write_mem(32'h0000_0008, 32'hDEAD_BEEF);
        read_mem(32'h0000_0000);
        read_mem(32'h0000_0004);
        read_mem(32'h0000_0008);

        // 2️⃣ 写使能关闭时，写入无效
        @(negedge clk);
        address_i     = 32'h0000_000C;
        WriteData_i   = 32'h9999_9999;
        WriteEnable_i = 1'b0;
        @(posedge clk);
        read_mem(32'h0000_000C); // 期望默认值

        // 3️⃣ 越界访问测试（应返回全1）
        read_mem(32'h0000_0100);

        // 4️⃣ 非对齐访问测试（可查看行为）
        read_mem(32'h0000_0007);

        #20;
        $display("===== End data_mem Test =====");
        $stop;
    end

endmodule
