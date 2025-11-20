//======================================================================
//File name     :tb_imm_extend.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-23
//  Description : Test bench for immediate extend 32bits (imm_extend.v)
//  Dependencies: imm_extend.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//======================================================================

//================================================================================================
//ImmSrc    ImmExt                                                  Type          Description
// 00   {{20{instr[31]}},instr[31:20]}                               I     12-bit signed immediate
// 01   {{20{instr[31]}},instr[31:25],instr[11:7]}                   S     12-bit signed immediate
// 10   {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0}     B     13-bit signed immediate
// 11   {{12{instr[31]}},instr[19:12],instr[20],instr[30:21,1'b0]}   J     21-bit signed immediate
`include "../../../src/basic/imm_extend"

module tb_imm_extend;
    reg [31:0] imm_i;
    reg [1:0]  imm_type_i;
    reg [31:0] imm_o;

    imm_extend dut(
        .imm_o(imm_o),
        .imm_i(imm_i),
        .imm_type_i(imm_type_i)
    );

    // ========================
    // FSDB dump for Verdi
    // ========================
    initial begin
        $fsdbDumpfile("tb_imm_extend.fsdb");  // 输出文件名
        $fsdbDumpvars(0, imm_o);      // 层级 0 表示 dump 全部信号
    end


    initial begin

        $display("=========================================");
        $display("Test bench for immediate extend 32bits");
        $display("=========================================");
        //initial signal :imm_i imm_type_i imm_o
        imm_i      = 32'ha13c_124f;
        imm_type_i = 2'b00;

        $display("===========initial value================");
        $display("imm_i = %b",imm_i);
        $display("imm_type_i = %b",imm_type_i);
        $display("imm_o = %b",imm_o);
        $display("=========================================");

    
        #5;    
        $display("Staring Change The Type of imm_type_i");
        imm_type_i = 2'b00;//I-Type
        #1;//Wait Signal Update
        $display("imm_type_i = %b",imm_type_i);
        $display("imm_o = %b",imm_o);
        $display("--------------------------------------");

        #5;
        imm_type_i = 2'b01;//S-Type
        #1;//Wait Signal Update
        $display("imm_type_i = %b",imm_type_i);
        $display("imm_o = %b",imm_o);
        $display("--------------------------------------");

        #5;
        imm_type_i = 2'b10;//B-Type
        #1;//Wait Signal Update
        $display("imm_type_i = %b",imm_type_i);
        $display("imm_o = %b",imm_o);
        $display("--------------------------------------");

        #5;
        imm_type_i = 2'b11;//J-Type
        #1;//Wait Signal Update
        $display("imm_type_i = %b",imm_type_i);
        $display("imm_o = %b",imm_o);
        $display("--------------------------------------");

        $finish;
    end

endmodule