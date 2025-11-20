//======================================================================
//  File Name   : alu.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-29
//  Description : 32-bits arithmetic logical unit
//  Dependencies: and32.v,or32.v,mux2.v,adder32_ripple.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-24  Qiao Zhang      Initial creation
//     2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================

/*
ALUControl | Function
------------|------------------------
000         | add
001         | subtract
010         | and
011         | or
100         | xor
101         | set less than
110         | shift left logical (sll)
111         | shift right logical (srl)

Status Flags | Description
-------------|-----------------------
N            | Result is Negative
Z            | Result is Zero
C            | Adder produces Carry Out
V            | Adder Overflowed
*/

`timescale 1ns / 1ps


module alu #(
    parameter integer WIDTH = 32
)(
    output reg  [WIDTH-1 : 0]   Result_o    ,
    output wire [3:0]           ALUFlags_o  ,
    input  wire [WIDTH-1 : 0]   A_i         ,
    input  wire [WIDTH-1 : 0]   B_i         ,
    input  wire [2:0]           ALUControl_i
);

    //alu function state define
    localparam ADD      = 3'b000;
    localparam SUBTRACT = 3'b001;
    localparam AND      = 3'b010;
    localparam OR       = 3'b011;
    localparam XOR      = 3'b100;
    localparam SLT      = 3'b101;
    localparam SLL      = 3'b110;
    localparam SRL      = 3'b111;

    //==================================================================
    //    Module Internal Signal Declare
    //==================================================================a_i

    //declare the function result signal:adder(subtract) | and | or | xor| slt | sll | srl
    wire  [WIDTH-1 : 0] adder_result_w;//the result of adder32_ripple
    wire  [WIDTH-1 : 0] and_result_w;  //the result of and32
    wire  [WIDTH-1 : 0] or_result_w;   //the result of or32
//   wire  [WIDTH-1 : 0] xor_result_w;  //the result of xor 32
    wire  [WIDTH-1 : 0] slt_result_w;  //the result of set less than
//   wire  [WIDTH-1 : 0] sll_result_w;  //the result of shift left logical
//   wire  [WIDTH-1 : 0] srl_result_w;  //the result of shift right logical

    //declare ALU status flags
    wire alu_status_N_flag_w;
    wire alu_status_Z_flag_w;
    wire alu_status_C_flag_w;
    wire alu_status_V_flag_w;

    //declare some mid signals of overflow
    wire alu_overflow_xnor_output_w;//the output of overflow of alu xnor
    wire alu_overflow_xor_output_w; //the output of overflow of alu xor
    wire alu_overflow_and_output_w; //the output of overflow of alu and

    //declare some mid signals of addition function of adder
    wire  [WIDTH-1 : 0] b_bar_w;//the bar of b
    wire  [WIDTH-1 : 0] mux2_output_w;//the output of mux2
    wire  adder_carry_output_w;//adder carry out


    //declare some mid signals of set less than(slt)
    wire alu_slt_xor_output_w;

    //==================================================================
    //  module instantiation: AND32 OR32 ADDER32_RIPPLE MUX2
    //==================================================================
    and32 alu_and_u(
        .a_i(A_i),
        .b_i(B_i),
        .y_o(and_result_w)
    );

    or32 alu_or_u(
        .a_i(A_i),
        .b_i(B_i),
        .y_o(or_result_w)
    );

    adder32_ripple alu_adder_u(
        .a_i(A_i),
        .b_i(mux2_output_w),
        .carry_i(ALUControl_i[0]),
        .sum_o(adder_result_w),
        .carry_o(adder_carry_output_w)
    );


        //assert the b_i whether it is needer to inverse before inputting to the alu_adder
    mux2 alu_mux2_u(
        .a_i(B_i),
        .b_i(b_bar_w),
        .y_o(mux2_output_w),
        .sel_i(ALUControl_i[0])
    );

    //==================================================================
    //  module instantiation: XNOR XOR AND
    //==================================================================
    //produce these mid-signals of overflow
    xnor alu_overflow_xnor(alu_overflow_xnor_output_w, ALUControl_i[0], A_i[31], B_i[31]);
    xor  alu_overflow_xor(alu_overflow_xor_output_w, adder_result_w[31], A_i[31]);
    and  alu_overflow_and(alu_overflow_and_output_w, alu_overflow_xnor_output_w,
                            alu_overflow_xor_output_w, (~ALUControl_i[1]));

    //produce these mid-signals of set less than(slt)
    xor  alu_slt_xor(alu_slt_xor_output_w, alu_overflow_and_output_w, adder_result_w[31]);

    //produce set less than result
    assign slt_result_w = {31'b0, alu_slt_xor_output_w};

    //produce b_bar by inverse B_i
    assign b_bar_w = ~B_i;

    //produce ALU status flags
    assign alu_status_N_flag_w = Result_o[31];
        //True when all of the bits of result_o are zero
    assign alu_status_Z_flag_w = ~(|Result_o);
        //True when cout==1 and alu function is add or subtract
    assign alu_status_C_flag_w = adder_carry_output_w & ((ALUControl_i == ADD)
                                || (ALUControl_i == SUBTRACT));
        //True when alu_overflow_and_o==1 and alu function is add or subtract
    assign alu_status_V_flag_w = alu_overflow_and_output_w & ((ALUControl_i == ADD)
                                || (ALUControl_i == SUBTRACT));


    //==================================================================
    //  Output ALU Flags Select
    //==================================================================
        //modify ALU status flags
    assign ALUFlags_o = {alu_status_N_flag_w, alu_status_Z_flag_w,
                            alu_status_C_flag_w, alu_status_V_flag_w};

    //==================================================================
    //  Output ALU Result Select
    //==================================================================
    always @(*) begin       //main function description
        case (ALUControl_i)
        ADD,SUBTRACT: Result_o = adder_result_w;
        AND         : Result_o = and_result_w;
        OR          : Result_o = or_result_w;
 //       XOR     : Result_o = xor_result_w;
        SLT         : Result_o = slt_result_w;
 //       SLL     : Result_o = sll_result_w;
 //       SRL     : Result_o = srl_result_w;
            default : Result_o = 32'hFFFF_FFFF;
        endcase
    end

endmodule//alu
