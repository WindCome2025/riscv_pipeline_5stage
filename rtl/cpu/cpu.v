/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-18 17:47:05
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/rtl/cpu/cpu.v
 */

`timescale 1ns / 1ps

module cpu #(
    parameter int WIDTH = 32
)(
    output wire [WIDTH-1 : 0]   PC_o            ,
    output wire [WIDTH-1 : 0]   Instr_o         ,
    output wire [WIDTH-1 : 0]   ALUResult_o     ,
    output wire [WIDTH-1 : 0]   WD_o            ,
    output wire [WIDTH-1 : 0]   RD_o            ,
    output wire [WIDTH-1 : 0]   WD3_o           ,

    input  wire                 Clk_i           ,
    input  wire                 Rst_async_n_i
);



    //================== Signals declare and define ===================
    //------------------ Fetch Stage Signals --------------------------
    //PC register signals
    wire [WIDTH-1 : 0]      PCF_d_w         ;
    reg  [WIDTH-1 : 0]      PCF_q_r         ;//IF/ID pipeline register signal

    //PC plus 4 unit output
    wire [WIDTH-1 : 0]      PCPlus4F_w      ;//IF/ID pipeline register signal

    //hazard unit signals in Fetch
    wire                    StallF_w        ;

    //Instruction Memory output
    wire [WIDTH-1 : 0]      InstrF_w        ;//IF/ID pipeline register signal

    //------------------ Decode Stage Signals -------------------------
    reg  [WIDTH-1 : 0]      InstrD_r        ;
    reg  [WIDTH-1 : 0]      PCD_r           ;//ID/EX pipeline register signal
    reg  [WIDTH-1 : 0]      PCPlus4D_r      ;//ID/EX pipeline register signal

    //Hazard Unit signals in Decode Stage
    wire                    FlushD_w        ;
    wire                    StallD_w        ;

    //Control Unit outputs
    wire                    RegWriteD_w     ;//ID/EX pipeline register signal
    wire [1 : 0]            ResultSrcD_w    ;//ID/EX pipeline register signal
    wire                    MemWriteD_w     ;//ID/EX pipeline register signal
    wire                    JumpD_w         ;//ID/EX pipeline register signal
    wire                    BranchD_w       ;//ID/EX pipeline register signal
    wire [2 : 0]            ALUControlD_w   ;//ID/EX pipeline register signal
    wire                    ALUSrcD_w       ;//ID/EX pipeline register signal
    wire [1 : 0]            ImmSrcD_w       ;

    //Register File Unit outputs
    wire [WIDTH-1 : 0]      RD1D_w          ;//ID/EX pipeline register signal
    wire [WIDTH-1 : 0]      RD2D_w          ;//ID/EX pipeline register signal


    wire [4 : 0]            Rs1D_w          ;//ID/EX pipeline register signal
    wire [4 : 0]            Rs2D_w          ;//ID/EX pipeline register signal
    wire [4 : 0]            RdD_w           ;//ID/EX pipeline register signal

    //Immediate Extend Unit outputs
    wire [WIDTH-1 : 0]      ExtImmD_w       ;//ID/EX pipeline register signal


    //------------------ Execute Stage Signals ------------------------
    //ID/EX pipeline register signals
    reg                     RegWriteE_r     ;
    reg  [1 : 0]            ResultSrcE_r    ;
    reg                     MemWriteE_r     ;
    reg                     JumpE_r         ;
    reg                     BranchE_r       ;
    reg  [2 : 0]            ALUControlE_r   ;
    reg                     ALUSrcE_r       ;
    reg  [WIDTH-1 : 0]      RD1E_r          ;
    reg  [WIDTH-1 : 0]      RD2E_r          ;
    reg  [WIDTH-1 : 0]      PCE_r           ;
    reg  [4 : 0]            Rs1E_r          ;
    reg  [4 : 0]            Rs2E_r          ;
    reg  [4 : 0]            RdE_r           ;
    reg  [WIDTH-1 : 0]      ExtImmE_r       ;
    reg  [WIDTH-1 : 0]      PCPlus4E_r      ;

    //PC source select signal
    wire                    PCSrcE_w        ;

    //PC immediate target output
    wire [WIDTH-1 : 0]      PCTargetE_w     ;

    //hazard unit outputs
    wire                    FlushE_w        ;
    wire [1 : 0]            ForwardAE_w     ;
    wire [1 : 0]            ForwardBE_w     ;

    //ALU Status Flags signal
    wire [3 : 0]            ALUStatusFlag_w ;

    //ALU inputs signals
    wire [WIDTH-1 : 0]      SrcAE_w         ;
    wire [WIDTH-1 : 0]      WriteDataE_w    ;
    wire [WIDTH-1 : 0]      SrcBE_w         ;

    //ALU outputs signals
    wire [WIDTH-1 : 0]      ALUResultE_w    ;

    //------------------ Memory Stage Signals -------------------------
    //EX/ME pipeline register signals
    reg                     RegWriteM_r     ;
    reg  [1 : 0]            ResultSrcM_r    ;
    reg                     MemWriteM_r     ;
    reg  [WIDTH-1 : 0]      ALUResultM_r    ;
    reg  [WIDTH-1 : 0]      WriteDataM_r    ;
    reg  [4 : 0]            RdM_r           ;
    reg  [WIDTH-1 : 0]      PCPlus4M_r      ;

    //Data Memory outputs signals
    wire [WIDTH-1 : 0]      ReadDataM_w     ;

    //------------------ WriteBack Stage Signals ----------------------
    //ME/WB pipeline register signals
    reg                     RegWriteW_r     ;
    reg  [1 : 0]            ResultSrcW_r    ;
    reg  [WIDTH-1 : 0]      ReadDataW_r     ;
    reg  [4 : 0]            RdW_r           ;
    reg  [WIDTH-1 : 0]      PCPlus4W_r      ;

    // Result Mux3 output
    wire [WIDTH-1 : 0]      ResultW_w       ;

    //------------------ Hazard Unit Signals --------------------------
    wire                    lwStall_w       ;



    //================== test only ====================================
    assign PC_o = PCF_q_r;
    assign Instr_o = InstrD_r;
    assign ALUResult_o = ALUResultE_w;
    assign WD_o  = WriteDataM_r;
    assign RD_o  = ReadDataM_w;
    assign WD3_o = ResultW_w;

    //================== Instance and Design Logic ====================
    //------------------ Fetch Stage Logic ----------------------------
    assign PCF_d_w = (!PCSrcE_w) ? PCPlus4F_w : PCTargetE_w;   //mux2 -> select pc source

    //PC register
    always @(posedge Clk_i or negedge Rst_async_n_i) begin
        if(! Rst_async_n_i) begin
            PCF_q_r <= {WIDTH{1'b0}};
        end else if(!StallF_w) begin
            PCF_q_r <= PCF_d_w;
        end
    end

    adder32_ripple PCPlus4(
        .sum_o(PCPlus4F_w)  ,
        .carry_o()          ,
        .a_i(PCF_q_r)       ,
        .b_i('d4)           ,
        .carry_i('d0)
    );

    instr_mem cpu_instr_mem(
        .Addr_i(PCF_q_r)    ,
        .Instr_o(InstrF_w)
    );

    //pipeline register: IF/ID stage
    always @(posedge Clk_i or negedge Rst_async_n_i) begin
        if(! Rst_async_n_i) begin
            InstrD_r   <= {WIDTH{1'b0}} ;
            PCD_r      <= {WIDTH{1'b0}} ;
            PCPlus4D_r <= {WIDTH{1'b0}} ;
        end else if(FlushD_w) begin
            InstrD_r   <= 32'h0000_0013 ;
            PCD_r      <= {WIDTH{1'b0}} ;
            PCPlus4D_r <= {WIDTH{1'b0}} ;
        end else if(!StallD_w) begin
            InstrD_r   <= InstrF_w      ;
            PCD_r      <= PCF_q_r       ;
            PCPlus4D_r <= PCPlus4F_w    ;
        end
    end

    //------------------ Decode Stage Logic ---------------------------
    control cpu_control(
        .RegWrite_o(RegWriteD_w)    ,
        .ResultSrc_o(ResultSrcD_w)  ,
        .MemWrite_o(MemWriteD_w)    ,
        .Jump_o(JumpD_w)            ,
        .Branch_o(BranchD_w)        ,
        .ALUControl_o(ALUControlD_w),
        .ALUSrc_o(ALUSrcD_w)        ,
        .ImmSrc_o(ImmSrcD_w)        ,
        .OP_6to0_i(InstrD_r[6:0])   ,
        .funct3_i(InstrD_r[14:12])  ,
        .funct7_5_i(InstrD_r[30])
    );

    regfile cpu_reg_file(
        .RD1_o(RD1D_w)              ,
        .RD2_o(RD2D_w)              ,
        .WD_i(ResultW_w)            ,
        .RDAddr_i (RdW_r)           ,
        .RS1Addr_i(InstrD_r[19:15]) ,
        .RS2Addr_i(InstrD_r[24:20]) ,
        .WE_i(RegWriteW_r)          ,
        .Clk_i(Clk_i)
    );

    imm_extend cpu_extend_imm(
        .imm_o(ExtImmD_w)           ,
        .imm_i(InstrD_r[31:7])      ,
        .imm_type_i(ImmSrcD_w)
    );

    //produce Rs1D_w Rs2D_w RdD_w
    assign Rs1D_w = InstrD_r[19 : 15]   ;
    assign Rs2D_w = InstrD_r[24 : 20]   ;
    assign RdD_w  = InstrD_r[11 : 7 ]   ;

    //pipeline register: ID/EX stage
    always @(posedge Clk_i or negedge Rst_async_n_i) begin
        if(!Rst_async_n_i) begin
            RegWriteE_r   <= 1'b0       ;
            ResultSrcE_r  <= 2'b00      ;
            MemWriteE_r   <= 1'b0       ;
            JumpE_r       <= 1'b0       ;
            BranchE_r     <= 1'b0       ;
            ALUControlE_r <= 3'b000     ;
            ALUSrcE_r     <= 1'b0       ;
            RD1E_r        <= 'd0        ;
            RD2E_r        <= 'd0        ;
            PCE_r         <= 'd0        ;
            Rs1E_r        <= 5'b00000   ;
            Rs2E_r        <= 5'b00000   ;
            RdE_r         <= 5'b00000   ;
            ExtImmE_r     <= 'd0        ;
            PCPlus4E_r    <= 'd0        ;
        end else if(FlushE_w) begin
            RegWriteE_r   <= 1'b0       ;
            ResultSrcE_r  <= 2'b00      ;
            MemWriteE_r   <= 1'b0       ;
            JumpE_r       <= 1'b0       ;
            BranchE_r     <= 1'b0       ;
            ALUControlE_r <= 3'b000     ;
            ALUSrcE_r     <= 1'b0       ;
            RD1E_r        <= 'd0        ;
            RD2E_r        <= 'd0        ;
            PCE_r         <= 'd0        ;
            Rs1E_r        <= 5'b00000   ;
            Rs2E_r        <= 5'b00000   ;
            RdE_r         <= 5'b00000   ;
            ExtImmE_r     <= 'd0        ;
            PCPlus4E_r    <= 'd0        ;
        end else begin
            RegWriteE_r   <= RegWriteD_w    ;
            ResultSrcE_r  <= ResultSrcD_w   ;
            MemWriteE_r   <= MemWriteD_w    ;
            JumpE_r       <= JumpD_w        ;
            BranchE_r     <= BranchD_w      ;
            ALUControlE_r <= ALUControlD_w  ;
            ALUSrcE_r     <= ALUSrcD_w      ;
            RD1E_r        <= RD1D_w         ;
            RD2E_r        <= RD2D_w         ;
            PCE_r         <= PCD_r          ;
            Rs1E_r        <= Rs1D_w         ;
            Rs2E_r        <= Rs2D_w         ;
            RdE_r         <= RdD_w          ;
            ExtImmE_r     <= ExtImmD_w      ;
            PCPlus4E_r    <= PCPlus4D_r     ;
        end
    end


    //------------------ Execute Stage Logic --------------------------
    assign PCSrcE_w = JumpE_r || (BranchE_r && ALUStatusFlag_w[2]);

    mux3 cpu_aluA_mux3(
        .y_o(SrcAE_w)       ,
        .a_i(RD1E_r)        ,
        .b_i(ResultW_w)     ,
        .c_i(ALUResultM_r)  ,
        .sel_i(ForwardAE_w)
    );

    mux3 cpu_aluB_mux3(
        .y_o(WriteDataE_w)  ,
        .a_i(RD2E_r)        ,
        .b_i(ResultW_w)     ,
        .c_i(ALUResultM_r)  ,
        .sel_i(ForwardBE_w)
    );

    //ALU source B select mux2
    assign SrcBE_w = (!ALUSrcE_r) ? WriteDataE_w : ExtImmE_r;

    //PC Target Calculate Unit
    adder32_ripple PCTargetCalculate(
        .sum_o(PCTargetE_w)             ,
        .carry_o()                      ,
        .a_i(PCE_r)                     ,
        .b_i(ExtImmE_r)                 ,
        .carry_i('d0)
    );

    alu cpu_alu(
        .Result_o(ALUResultE_w)         ,
        .ALUFlags_o(ALUStatusFlag_w)    ,
        .A_i(SrcAE_w)                   ,
        .B_i(SrcBE_w)                   ,
        .ALUControl_i(ALUControlE_r)
    );

    //pipeline register: EX/ME stage
    always @(posedge Clk_i or negedge Rst_async_n_i) begin
        if(!Rst_async_n_i) begin
            RegWriteM_r   <= 1'b0           ;
            ResultSrcM_r  <= 2'b00          ;
            MemWriteM_r   <= 1'b0           ;
            ALUResultM_r  <= 'd0            ;
            WriteDataM_r  <= 'd0            ;
            RdM_r         <= 5'b0           ;
            PCPlus4M_r    <= 'd0            ;
        end else begin
            RegWriteM_r   <= RegWriteE_r    ;
            ResultSrcM_r  <= ResultSrcE_r   ;
            MemWriteM_r   <= MemWriteE_r    ;
            ALUResultM_r  <= ALUResultE_w   ;
            WriteDataM_r  <= WriteDataE_w   ;
            RdM_r         <= RdE_r          ;
            PCPlus4M_r    <= PCPlus4E_r     ;
        end
    end

    //------------------ Memory Stage Logic ---------------------------
    data_mem cpu_data_mem(
        .RD_o(ReadDataM_w)      ,
        .Addr_i(ALUResultM_r)   ,
        .WD_i(WriteDataM_r)     ,
        .WE_i(MemWriteM_r)      ,
        .Clk_i(Clk_i)
    );

    //pipeline register: ME/WB stage
    always @(posedge Clk_i or negedge Rst_async_n_i) begin
        if(!Rst_async_n_i) begin
            RegWriteW_r   <= 1'b0           ;
            ResultSrcW_r  <= 2'b00          ;
            ReadDataW_r   <= 'd0            ;
            RdW_r         <= 5'b0           ;
            PCPlus4W_r    <= 'd0            ;
        end else begin
            RegWriteW_r   <= RegWriteM_r    ;
            ResultSrcW_r  <= ResultSrcM_r   ;
            ReadDataW_r   <= ReadDataM_w    ;
            RdW_r         <= RdM_r          ;
            PCPlus4W_r    <= PCPlus4M_r     ;
        end
    end

    //------------------ WriteBack Stage Logic ------------------------
    mux3 result_mux3(
        .y_o(ResultW_w)     ,
        .a_i(ALUResultM_r)  ,
        .b_i(ReadDataW_r)   ,
        .c_i(PCPlus4W_r)    ,
        .sel_i(ResultSrcW_r)
    );

    //---------------------- Hazard Unit Logic ------------------------
    hazard cpu_hazard(
        .ForwardAE_o(ForwardAE_w)           ,
        .ForwardBE_o(ForwardBE_w)           ,
        .lwStall_o(lwStall_w)               ,
        .StallF_o(StallF_w)                 ,
        .StallD_o(StallD_w)                 ,
        .FlushE_o(FlushE_w)                 ,
        .FlushD_o(FlushD_w)                 ,
        .RegWriteM_i(RegWriteM_r)           ,
        .RegWriteW_i(RegWriteW_r)           ,
        .Rs1E_i(Rs1E_r)                     ,
        .Rs2E_i(Rs2E_r)                     ,
        .RdM_i(RdM_r)                       ,
        .RdW_i(RdW_r)                       ,
        .Rs1D_i(Rs1D_w)                     ,
        .Rs2D_i(Rs2D_w)                     ,
        .RdE_i(RdE_r)                       ,
        .ResultSrcE_0_i(ResultSrcE_r[0])    ,
        .PCSrcE_i(PCSrcE_w)
    );

endmodule
