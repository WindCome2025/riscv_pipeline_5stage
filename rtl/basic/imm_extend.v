/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-18 02:11:05
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/rtl/basic/imm_extend.v
 */
//======================================================================
//  File Name   : imm_extend.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 12bits(may more bits) immediate extend to 32bits
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//      2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================


//================================================================================================
//ImmSrc    ImmExt                                                    Type          Description
// 00  {{20{instr[31]}},instr[31:20]}                                   I   12-bit signed immediate
// 01  {{20{instr[31]}},instr[31:25],instr[11:7]}                       S   12-bit signed immediate
// 10  {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0}         B   13-bit signed immediate
// 11  {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0}   J   21-bit signed immediate

`timescale 1ns / 1ps

module imm_extend#(
    parameter WIDTH = 32
)(
    output reg  [WIDTH-1 : 0]   imm_o       ,
    input  wire [WIDTH-8 : 0]   imm_i       ,
    input  wire [1:0]           imm_type_i
);//the input immediate only needs 24-bits for 32-bits risc-v,instruction[6:0] is op code

    localparam I_TYPE = 2'b00;
    localparam S_TYPE = 2'b01;
    localparam B_TYPE = 2'b10;
    localparam J_TYPE = 2'b11;

    //combinational logic
    always @(*) begin
        case (imm_type_i)
            I_TYPE : imm_o = {{20{imm_i[24]}}, imm_i[24:13]};
            S_TYPE : imm_o = {{20{imm_i[24]}}, imm_i[24:18], imm_i[4:0]};
            B_TYPE : imm_o = {{20{imm_i[24]}}, imm_i[0],imm_i[23:18], imm_i[4:1], 1'b0};
            J_TYPE : imm_o = {{12{imm_i[24]}}, imm_i[12:5], imm_i[13], imm_i[23:14], 1'b0};
            default: imm_o = 'd0;
        endcase
    end

endmodule//imm_extend
