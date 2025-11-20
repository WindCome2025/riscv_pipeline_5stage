//======================================================================
//File name     :tb_mux3.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-23
//  Description : Test bench for 3-input MUX(32bits) (mux2.v)
//  Dependencies: mux3.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//======================================================================
`include "../../../src/basic/mux3.v"

module tb_mux3;
    reg  [31:0] a,b,c;
    reg  [1:0]  sel;
    wire [31:0] y;


    mux3 dut(
        .y_o(y),
        .a_i(a),
        .b_i(b),
        .c_i(c),
        .sel_i(sel)
    );

    // ========================
    // FSDB dump for Verdi
    // ========================
    initial begin
        $fsdbDumpfile("tb_mux3.fsdb");  // 输出文件名
        $fsdbDumpvars(0, y);      // 层级 0 表示 dump 全部信号
    end

    initial begin
        $display("=========================================");
        $display("Test bench for 3-input MUX(32bits)");
        $display("y = a when sel = 01; y = b when sel = 01;y = c when sel = 10");
        $display("=========================================");

        a = 32'h84a2_5d21;
        b = 32'h0000_0000;
        c = 32'h26ac_5512;
        sel = 2'bxx;

        //print the value of a and b
        $display("a=%h",a);
        $display("b=%h",b);
        $display("c=%h",c);

        #5;  
        sel = 2'b00;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");

        #5;  
        sel = 2'b01;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");

        #5;  
        sel = 2'b10;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");

        #5;  
        sel = 2'b11;
        #1;//Wait signal y update
        $display("sel = %b ==>",sel);
        $display("y = %h",y);   
        $display("-----------------------------------------");

        $finish;     
    end

endmodule