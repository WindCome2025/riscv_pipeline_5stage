//======================================================================
//File name     :tb_and32.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-22
//  Description : Test bench for 32bit AND gate(and32.v)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-22  Qiao Zhang      Initial creation
//======================================================================
`include "../../../src/basic/and32.v"

module tb_and32;
    reg  [31:0] a,b;
    wire [31:0] y;

    integer shift;
    localparam integer i = 1;

    and32 dut(
        .y_o(y),
        .a_i(a),
        .b_i(b)
    );

    // ========================
    // FSDB dump for Verdi
    // ========================
    initial begin
        $fsdbDumpfile("tb_and32.fsdb");  // 输出文件名
        $fsdbDumpvars(0, y);      // 层级 0 表示 dump 全部信号
    end

    initial begin
        $display("=========================================");
        $display("Test bench for 32bit AND Gate");
        $display("=========================================");

        a = 32'b0000_0000_0000_0000_0000_0000_0000_0001;
        b = 32'b0000_0000_0001_0000_0000_0000_0000_0000;
        for (shift = 1; shift <= 32; shift=shift+1) begin

            $display("a=%b\nb=%b\ny=%b",a,b,y);
            a = a<<i;
            #5;  
            $display("-----------------------------------------");
        end
        
        $display("-----------------------------------------");
        $finish;     
    end

endmodule