//======================================================================
// File Name   : tb_main_decoder.v
// Author      : Qiao Zhang
// Date        : 2025-11-5
// Description : a testbench for main_decoder.v
//======================================================================
`timescale  1ns / 1ps

module tb_main_decoder;

// main_decoder Parameters
parameter PERIOD  = 10;


// main_decoder Inputs
reg   [6:0]  OP_i                          = 0 ;
reg   [3:0]  ALUStatusFlags_i              = 0 ;
reg   Clk_i                                = 0 ;
reg   Rst_n_i                              = 0 ;

// main_decoder Outputs
wire  PCWrite_o                            ;
wire  [1:0]  ResultSrc_o                   ;
wire  MemWrite_o                           ;
wire  [1 : 0]  ALUSrcA_o                   ;
wire  [1 : 0]  ALUSrcB_o                   ;
wire  RegWrite_o                           ;
wire  [1:0]  ALUOp_o                       ;
wire  AddrSrc_o                            ;
wire  IRWrite_o                            ;
wire  StateValid_o                         ;
wire  [3 : 0]CurrentState_o                       ;//just for test

integer i;

initial
begin
    forever #(PERIOD/2)  Clk_i=~Clk_i;
end

initial
begin
    Rst_n_i = 1'b1;
    //#(PERIOD*2) Rst_n_i  =  0;
end

main_decoder  u_main_decoder (
    .OP_i                    ( OP_i              [6:0]   ),
    .ALUStatusFlags_i        ( ALUStatusFlags_i  [3:0]   ),
    .Clk_i                   ( Clk_i                     ),
    .Rst_n_i                 ( Rst_n_i                   ),

    .CurrentState_o          (CurrentState_o             ),//just for test
    .PCWrite_o               ( PCWrite_o                 ),
    .ResultSrc_o             ( ResultSrc_o       [1:0]   ),
    .MemWrite_o              ( MemWrite_o                ),
    .ALUSrcA_o               ( ALUSrcA_o         [1 : 0] ),
    .ALUSrcB_o               ( ALUSrcB_o         [1 : 0] ),
    .RegWrite_o              ( RegWrite_o                ),
    .ALUOp_o                 ( ALUOp_o           [1:0]   ),
    .AddrSrc_o               ( AddrSrc_o                 ),
    .IRWrite_o               ( IRWrite_o                 ),
    .StateValid_o            ( StateValid_o              )
);

    // ========================
    // Task for displaying results
    // ========================
    task show_result;
        $display("=======OP_i = %b=======",OP_i);
        $display("CurrentState_o = %b",CurrentState_o);
        $display("-------i =%d--------",i);
        $display("PCWrite_o = %b",PCWrite_o);
        $display("ResultSrc_o = %b",ResultSrc_o);
        $display("MemWrite_o = %b",MemWrite_o);
        $display("ALUSrcA_o = %b",ALUSrcA_o);
        $display("ALUSrcB_o = %b",ALUSrcB_o);
        $display("RegWrite_o = %b",RegWrite_o);
        $display("ALUOp_o = %b",ALUOp_o);
        $display("AddrSrc_o = %b",AddrSrc_o);
        $display("IRWrite_o = %b",IRWrite_o);
        $display("StateValid_o = %b",StateValid_o);
    endtask

initial
begin
    //test for lw
    OP_i = 7'b0000011;
    ALUStatusFlags_i = 4'b0000;
    #1;
    for (i=0; i<5; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end

    //test for sw
    OP_i = 7'b0100011;
    ALUStatusFlags_i = 4'b0000;
    #1;
    for (i=0; i<4; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end

    //test for R-type
    OP_i = 7'b0110011;
    ALUStatusFlags_i = 4'b0000;
    #1;
    for (i=0; i<4; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end

    //test for I-type
    OP_i = 7'b0010011;
    ALUStatusFlags_i = 4'b0000;
    #1;
    for (i=0; i<4; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end

    //test for jal
    OP_i = 7'b1101111;
    ALUStatusFlags_i = 4'b0000;
    #1;
    for (i=0; i<4; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end

    //test for beq
    OP_i = 7'b1100011;
    ALUStatusFlags_i = 4'b0100;
    #1;
    for (i=0; i<4; i=i+1) begin
        show_result;
        if(i == 0)
            #(PERIOD-1);
        else
            #PERIOD;
    end
    $finish;
end

endmodule
