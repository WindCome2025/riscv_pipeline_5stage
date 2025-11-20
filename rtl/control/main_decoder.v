/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-16 13:26:58
 * @LastEditors: Qiao Zhang
 * @Description: decode instruction then produce domain control signal
 * @FilePath: /riscv_pipeline_5stage/rtl/control/main_decoder.v
 */

//===================================================================================
//Instruction |  OpCode   |RegWrite|ImmSrc|ALUSrc|MemWrite|ResultSrc|Branch|ALUop|Jump
//  lw        |  0000011  |   1    |  00  |  1   |   0    |  01     |  0   | 00  | 0
//  sw        |  0100011  |   0    |  01  |  1   |   1    |  xx     |  0   | 00  | 0
// or(R-type) |  0110011  |   1    |  xx  |  0   |   0    |  00     |  0   | 10  | 0
//  beq       |  1100011  |   0    |  10  |  0   |   0    |  xx     |  1   | 01  | 0
//addi(I-type)|  0010011  |   1    |  00  |  1   |   0    |  00     |  0   | 10  | 0
//   jal      |  1101111  |   1    |  11  |  1   |   0    |  10     |  0   | xx  | 1



module main_decoder (
    output wire         Branch_o,
    output wire         Jump_o,
    output wire  [1:0]  ResultSrc_o,
    output wire         MemWrite_o,
    output wire         ALUSrc_o,
    output wire  [1:0]  ImmSrc_o,
    output wire         RegWrite_o,
    output wire  [1:0]  ALUOp_o,
    input  wire  [6:0]  OP_i
);
    //==================================================================
    //        localparam define: assembly code mnemonic
    //==================================================================
    localparam LW   = 7'b000_0011;
    localparam SW   = 7'b010_0011;
    localparam OR   = 7'b011_0011;
    localparam BEQ  = 7'b110_0011;
    localparam ADDI = 7'b001_0011;
    localparam JAL  = 7'b110_1111;

    //==================================================================
    //        localparam define: memory depth
    //==================================================================
    localparam integer DEPTH = 128;

    //micro code ROM define
    reg [10:0] control_rom [DEPTH];
    //initial control_rom
    initial begin
        control_rom[LW]   = 11'b1_00_1_0_01_0_00_0;
        control_rom[SW]   = 11'b0_01_1_1_11_0_00_0;
        control_rom[OR]   = 11'b1_11_0_0_00_0_10_0;
        control_rom[BEQ]  = 11'b0_10_0_0_11_1_01_0;
        control_rom[ADDI] = 11'b1_00_1_0_00_0_10_0;
        control_rom[JAL]  = 11'b1_11_1_0_10_0_00_1;
    end

    /*Output Control Signal Assignments:
    {RegWrite_o, ImmSrc_o, ALUSrc_o, MemWrite_o,ResultSrc_o, Branch_o, ALUOp_o, Jump_o}*/
    assign {RegWrite_o, ImmSrc_o, ALUSrc_o, MemWrite_o,
            ResultSrc_o, Branch_o, ALUOp_o, Jump_o} = control_rom[OP_i];

endmodule //main_decoder
