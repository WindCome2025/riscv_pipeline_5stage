/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-16 13:31:19
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/rtl/control/alu_decoder.v
 */
//======================================================================
//  File Name   : alu_decoder.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-29
//  Description : decode instruction then produce alu control signal
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-10-23  Qiao Zhang      Initial creation
//    2025-10-29  Qiao Zhang      Updated naming conventions
//======================================================================

//===========================================================================
// ALUOp  | funct3 | {op[5],funct7[5]} | ALUControl        | Instruction
// -------|--------|-------------------|-------------------|----------------
// 00      x                x            000(add)               lw, sw
// 01      x                x            001(subtract)           beq
// 10     000           00,01,10         000(add)                add
// 10     000              11            001(subtract)           sub
// 10     010              x             101(set less than)      slt
// 10     110              x             011(or)                 or
// 10     111              x             010(and)                and

//=========================================
//ALUControl  | Function
//-----------------------------------------
//    000       add
//    001       subtract
//    010       and
//    011       or
//    100       xor
//    101       set less than
//    110       shift left logical(sll)
//    111       shift right logical(srl)

module alu_decoder (
    output reg  [2:0]   alu_control_o,

    input  wire [1:0]   alu_op_i,//comes from "main_decoder.v"
    input  wire [2:0]   funct3_2to0_i,
    input  wire         funct7_5_i,
    input  wire         op_5_i
);
    localparam      ADD = 3'b 000;
    localparam SUBTRACT = 3'b 001;
    localparam      AND = 3'b 010;
    localparam       OR = 3'b 011;
    localparam      SLT = 3'b 101;
    localparam    ERROR = 3'b 111;

    wire [1:0] op_5_connect_funct7_5;

    assign op_5_connect_funct7_5 = {op_5_i,funct7_5_i};

    always@(*) begin
        case (alu_op_i)
           2'b00 : alu_control_o = ADD;     //addition
           2'b01 : alu_control_o = SUBTRACT;//subtraction
           2'b10 : begin                    //consider more conditions
                    if( (funct3_2to0_i == 3'b000) && (
                        (op_5_connect_funct7_5 == 2'b00) || (op_5_connect_funct7_5 == 2'b01)
                        || (op_5_connect_funct7_5 == 2'b10)
                        ))
                        alu_control_o = ADD;

                    else if ( (funct3_2to0_i == 3'b000) && (op_5_connect_funct7_5 == 2'b11))
                        alu_control_o = SUBTRACT;
                    else if (funct3_2to0_i == 3'b010)
                        alu_control_o = SLT;
                    else if (funct3_2to0_i == 3'b110)
                        alu_control_o = OR;
                    else if (funct3_2to0_i == 3'b111)
                        alu_control_o = AND;
                    else
                        alu_control_o = ERROR;
           end
            default: alu_control_o = ERROR;
        endcase
    end

endmodule //alu_decoder
