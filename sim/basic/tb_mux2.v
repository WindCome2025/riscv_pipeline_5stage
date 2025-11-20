//======================================================================
//File name     :tb_mux2.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-23
//  Description : Test bench for 2-input MUX(32bits) (mux2.v)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//======================================================================
`include "../../../src/basic/mux2.v"

module tb_mux2;
    reg  [31:0] a,b;
    reg sel;
    wire [31:0] y;


    mux2 dut(
        .y_o(y),
        .a_i(a),
        .b_i(b),
        .sel_i(sel)
    );

    // ========================
    // FSDB dump for Verdi
    // ========================
    initial begin
        $fsdbDumpfile("tb_mux2.fsdb");  // 输出文件名
        $fsdbDumpvars(0, y);      // 层级 0 表示 dump 全部信号
    end

    initial begin
        $display("=========================================");
        $display("Test bench for 2-input MUX(32bits)");
        $display("y = a when sel = 1; y = b when sel = 0");
        $display("=========================================");

        a = 32'h84a2_5d21;
        b = 32'h0000_0000;

        //print the value of a and b
        $display("a=%h",a);
        $display("b=%h",b);

        #5;  
        sel = 0;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");

        #5;  
        sel = 1;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");
        $finish;     
    end

endmodule