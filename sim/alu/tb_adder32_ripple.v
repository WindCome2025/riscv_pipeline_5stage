//======================================================================
//  File Name   : tb_alu_decoder.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-23
//  Description : Test bench for 32-bits ripple adder
//  Dependencies: adder32_ripple.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//======================================================================

`include "../../rtl/alu/adder32_ripple.v"

module tb_adder32_ripple;
    wire [31:0] sum_o;
    wire  carry_o;
    reg [31:0] a_i;
    reg [31:0] b_i;
    wire carry_i;


    adder32_ripple dut(
        .sum_o(sum_o),
        .carry_o(carry_o),
        .a_i(a_i),
        .b_i(b_i),
        .carry_i(carry_i)
    );


    assign carry_i = 1'b1;

    initial begin

        $display("=========================================");
        $display("Test bench for 32-bits Ripple Adder");
        $display("=========================================");

        //initial signal :ALU_Op Funct3_2to0 Funct7_5 Op_5
        a_i = 32'b0;
        b_i = 32'b0;

        $display("===========initial value================");
        $display("sum = %b",sum_o);
        $display("carry_out = %b",carry_o);
        $display("carry_in = %b",carry_i);
        $display("a = %b",a_i);
        $display("b = %b",b_i);
        $display("=========================================");


        #5;
        $display("Staring to Change the Value of a,b,carry_in");
        $display("--------------------------------------");

        a_i = 32'h0000_0001;
        b_i = 32'h0000_0001;
        #1;//Wait Signal Update
        $display("sum = %b",sum_o);
        $display("carry_out = %b",carry_o);
        $display("carry_in = %b",carry_i);
        $display("a = %b",a_i);
        $display("b = %b",b_i);
        $display("--------------------------------------");

        a_i = 32'h7fff_ffff;
        b_i = 32'h7fff_ffff;
        #1;//Wait Signal Update
        $display("sum = %b",sum_o);
        $display("carry_out = %b",carry_o);
        $display("carry_in = %b",carry_i);
        $display("a = %b",a_i);
        $display("b = %b",b_i);
        $display("--------------------------------------");

        a_i = (32'h0f00_0001 << 4);
        b_i = (32'h0f00_0001 << 4);
        #1;//Wait Signal Update
        $display("sum = %b",sum_o);
        $display("carry_out = %b",carry_o);
        $display("carry_in = %b",carry_i);
        $display("a = %b",a_i);
        $display("b = %b",b_i);
        $display("--------------------------------------");

        $finish;
    end

endmodule
