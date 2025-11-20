/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 13:12:03
 * @LastEditTime: 2025-11-18 01:17:24
 * @LastEditors: Qiao Zhang
 * @Description: Handle Data Hazard by data forward and stalling
 * @FilePath: /riscv_pipeline_5stage/rtl/hazard/data_hazard.v
 */

//=============== Data Forward ========================
//The equations for *Rs1*:
// ```verilog
//if    ((Rs1E == RdM) AND RegWriteM AND (Rs1E != 0))       //Forward form `Memory` stage
//       ForwardAE = 10;
//else if ((Rs1E == RdW) AND RegWriteW AND (Rs1E != 0))     //Forward form `WriteBack` stage
//       ForwardAE = 01;
//else  ForwardAE = 00;                                     //As usual
//```
//`ForwardBE` equations are similar(replace `Rs1E` with `Rs2E`)

//================ Stalling for `lw` dependency ===========
//```verilog
//if lwStall = ((Rs1D == RdE) OR (Rs2D == RdE)) AND ResultSrcE_0
//      StallF = StallD = FlushE = lwStall
//```

`timescale 1ns / 1ps

module data_hazard (
    //data forward outputs
    output wire [1 : 0] ForwardAE_o,
    output wire [1 : 0] ForwardBE_o,
    //`lw` stall outputs
    output wire         lwStall_o,
    output wire         StallF_o,
    output wire         StallD_o,
    output wire         FlushE_o,

    //data forward inputs
    input  wire         RegWriteM_i,
    input  wire         RegWriteW_i,
    input  wire [4 : 0] Rs1E_i,
    input  wire [4 : 0] Rs2E_i,
    input  wire [4 : 0] RdM_i,
    input  wire [4 : 0] RdW_i,

    //`lw` stall inputs
    input  wire [4 : 0] Rs1D_i,
    input  wire [4 : 0] Rs2D_i,
    input  wire [4 : 0] RdE_i,
    input  wire         ResultSrcE_0_i
);
    //define some localparam for mux select
    localparam [1 : 0]  NOFWD = 2'b00;
    localparam [1 : 0]  FWD_W = 2'b01;
    localparam [1 : 0]  FWD_M = 2'b10;

    //declare some internal reg signal
    reg [1 : 0] ForwardAE_r;
    reg [1 : 0] ForwardBE_r;

    //combinational logic: data forward -> ForwardAE
    always @(*) begin
        if((Rs1E_i == RdM_i) && RegWriteM_i && (Rs1E_i != 5'b0))
            ForwardAE_r = FWD_M;
        else if((Rs1E_i == RdW_i) && RegWriteW_i && (Rs1E_i != 5'b0))
            ForwardAE_r = FWD_W;
        else
            ForwardAE_r = NOFWD;
    end
    assign ForwardAE_o = ForwardAE_r;

    //combinational logic: data forward -> ForwardBE
    always @(*) begin
        if((Rs2E_i == RdM_i) && RegWriteM_i && (Rs2E_i != 5'b0))
            ForwardBE_r = FWD_M;
        else if((Rs2E_i == RdW_i) && RegWriteW_i && (Rs2E_i != 5'b0))
            ForwardBE_r = FWD_W;
        else
            ForwardBE_r = NOFWD;
    end
    assign ForwardBE_o = ForwardBE_r;

    //combinational logic: `lw` stall
    assign lwStall_o = ((Rs1D_i == RdE_i) || (Rs2D_i == RdE_i )) && ResultSrcE_0_i;

    assign StallF_o = lwStall_o;
    assign StallD_o = lwStall_o;
    assign FlushE_o = lwStall_o;

endmodule //data_hazard
