/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 17:06:29
 * @LastEditTime: 2025-11-16 17:16:49
 * @LastEditors: Qiao Zhang
 * @Description: Testbench for data_hazard.v
 * @FilePath: /riscv_pipeline_5stage/sim/hazard/tb_data_hazard.v
 */

 `timescale  1ns / 1ps

 module tb_data_hazard;

 // data_hazard Parameters
 parameter PERIOD  = 10;


 // data_hazard Inputs
 reg   RegWriteM_i                          = 0 ;
 reg   RegWriteW_i                          = 0 ;
 reg   [4 : 0]  Rs1E_i                      = 0 ;
 reg   [4 : 0]  Rs2E_i                      = 0 ;
 reg   [4 : 0]  RdM_i                       = 0 ;
 reg   [4 : 0]  RdW_i                       = 0 ;
 reg   [4 : 0]  Rs1D_i                      = 0 ;
 reg   [4 : 0]  Rs2D_i                      = 0 ;
 reg   [4 : 0]  RdE_i                       = 0 ;
 reg   ResultSrcE_0_i                       = 0 ;

 // data_hazard Outputs
 wire  [1 : 0]  ForwardAE_o                 ;
 wire  [1 : 0]  ForwardBE_o                 ;
 wire  lwStall_o                            ;
 wire  StallF_o                             ;
 wire  StallD_o                             ;
 wire  FlushE_o                             ;


//  initial
//  begin
//      forever #(PERIOD/2)  clk=~clk;
//  end

//  initial
//  begin
//      #(PERIOD*2) rst_n  =  1;
//  end

 data_hazard  u_data_hazard (
     .RegWriteM_i             ( RegWriteM_i             ),
     .RegWriteW_i             ( RegWriteW_i             ),
     .Rs1E_i                  ( Rs1E_i          [4 : 0] ),
     .Rs2E_i                  ( Rs2E_i          [4 : 0] ),
     .RdM_i                   ( RdM_i           [4 : 0] ),
     .RdW_i                   ( RdW_i           [4 : 0] ),
     .Rs1D_i                  ( Rs1D_i          [4 : 0] ),
     .Rs2D_i                  ( Rs2D_i          [4 : 0] ),
     .RdE_i                   ( RdE_i           [4 : 0] ),
     .ResultSrcE_0_i          ( ResultSrcE_0_i          ),

     .ForwardAE_o             ( ForwardAE_o     [1 : 0] ),
     .ForwardBE_o             ( ForwardBE_o     [1 : 0] ),
     .lwStall_o               ( lwStall_o               ),
     .StallF_o                ( StallF_o                ),
     .StallD_o                ( StallD_o                ),
     .FlushE_o                ( FlushE_o                )
 );


 initial begin
    $display("time\tForwardAE ForwardBE lwStall StallF StallD FlushE");
    $monitor("%0t\t%b\t\t%b\t\t%b\t%b\t%b\t%b", $time,
             ForwardAE_o, ForwardBE_o, lwStall_o, StallF_o, StallD_o, FlushE_o);

    // default
    RegWriteM_i = 0; RegWriteW_i = 0;
    Rs1E_i = 5'd0; Rs2E_i = 5'd0; RdM_i = 5'd0; RdW_i = 5'd0;
    Rs1D_i = 5'd0; Rs2D_i = 5'd0; RdE_i = 5'd0; ResultSrcE_0_i = 0;
    #5;

    // 1) Memory-forward: M writing to x5, EX reading x5
    RegWriteM_i = 1; RdM_i = 5'd5;
    RegWriteW_i = 1; RdW_i = 5'd6;
    Rs1E_i = 5'd5; Rs2E_i = 5'd1;
    #5;

    // 2) Writeback-forward: M not writing, W writing x3, EX reads x3
    RegWriteM_i = 0; RdM_i = 5'd0;
    RegWriteW_i = 1; RdW_i = 5'd3;
    Rs1E_i = 5'd3; Rs2E_i = 5'd0;
    #5;

    // 3) lw stall: EX stage is load (RdE = x7), ID stage reading x7 -> stall
    RegWriteM_i = 0; RegWriteW_i = 0;
    RdE_i = 5'd7; ResultSrcE_0_i = 1; // EX is load
    Rs1D_i = 5'd7; Rs2D_i = 5'd0;
    #5;

    // 4) no-stall when EX is not load
    ResultSrcE_0_i = 0;
    #5;

    $finish;
end

 endmodule
