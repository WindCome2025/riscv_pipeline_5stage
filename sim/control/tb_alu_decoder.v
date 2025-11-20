//======================================================================
//  File Name   : tb_alu_decoder.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-23
//  Description : Test bench for ALU Decoder
//  Dependencies: alu_decoder.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//      2025-10-23  Qiao Zhang      Initial creation
//======================================================================

//===========================================================================
// ALUOp  | funct3 | {op[5],funct7[5]} | ALUControl        | Instruction
// -------|--------|-------------------|-------------------|----------------
// 00     | x      | x                 | 000(add)          | lw, sw
// 01     | x      | x                 | 001(subtract)     | beq
// 10     | 000    | 00,01,10          | 000(add)          | add
// 10     | 000    | 11                | 001(subtract)     | sub
// 10     | 010    | x                 | 101(set less than)| slt
// 10     | 110    | x                 | 011(or)           | or
// 10     | 111    | x                 | 010(and)          | and

module tb_alu_decoder;
    reg [2:0] ALU_Control;
    reg [1:0] ALU_Op;
    reg [2:0] Funct3_2to0;
    reg  Funct7_5;
    reg  Op_5;

    alu_decoder dut(
        .alu_control_o(ALU_Control),
        .alu_op_i(ALU_Op),
        .funct3_2to0_i(Funct3_2to0),
        .funct7_5_i(Funct7_5),
        .op_5_i(Op_5)
    );

    // ========================
    // FSDB dump for Verdi
    // ========================
    initial begin
        $fsdbDumpfile("tb_alu_decoder.fsdb");  // 输出文件名
        $fsdbDumpvars(0, ALU_Control);      // 层级 0 表示 dump 全部信号
    end

    initial begin

        $display("=========================================");
        $display("Test bench for ALU Decoder");
        $display("=========================================");

        //initial signal :ALU_Op Funct3_2to0 Funct7_5 Op_5
        ALU_Op      = 2'b00;
        Funct3_2to0 = 3'b000;
        Funct7_5    = 1'b0;
        Op_5        = 1'b0;

        $display("===========initial value================");
        $display("ALU_Control = %b",ALU_Control);
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("=========================================");

    
        #5;    
        $display("Staring Change The Type of imm_type_i");
        $display("--------------------------------------");

        ALU_Op = 2'b00;
        Funct3_2to0 = 3'bxxx;
        Funct7_5 = 1'bx;
        Op_5 = 1'bx;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//ADD
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b01;
        Funct3_2to0 = 3'bxxx;
        Funct7_5 = 1'bx;
        Op_5 = 1'bx;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//SUBTRACT
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b10;
        Funct3_2to0 = 3'b000;
        Funct7_5 = 1'b1;
        Op_5 = 1'b0;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//ADD
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b10;
        Funct3_2to0 = 3'b000;
        Funct7_5 = 1'b1;
        Op_5 = 1'b1;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//SUBTRACT
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b10;
        Funct3_2to0 = 3'b010;
        Funct7_5 = 1'bx;
        Op_5 = 1'bx;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//SLT
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b10;
        Funct3_2to0 = 3'b110;
        Funct7_5 = 1'bx;
        Op_5 = 1'bx;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//OR
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        ALU_Op = 2'b10;
        Funct3_2to0 = 3'b111;
        Funct7_5 = 1'bx;
        Op_5 = 1'bx;
        #1;//Wait Signal Update
        $display("ALU_Control = %b",ALU_Control);//AND
        $display("ALU_Op = %b",ALU_Op);
        $display("Funct3_2to0 = %b",Funct3_2to0);
        $display("Funct7_5 = %b",Funct7_5);
        $display("Op_5 = %b",Op_5);
        $display("--------------------------------------");

        $finish;
    end

endmodule