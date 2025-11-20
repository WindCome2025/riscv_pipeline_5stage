/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 13:12:59
 * @LastEditTime: 2025-11-17 21:53:55
 * @LastEditors: Qiao Zhang
 * @Description: Handle hazard(combine module data_hazard and module control hazard)
 * @FilePath: /riscv_pipeline_5stage/rtl/hazard/hazard.v
 */

 module hazard (
    //data forward outputs
    output wire [1 : 0] ForwardAE_o    ,
    output wire [1 : 0] ForwardBE_o    ,
    //`lw` stall outputs
    output wire         lwStall_o      ,
    output wire         StallF_o       ,
    output wire         StallD_o       ,
    output wire         FlushE_o       ,
    //control hazard outputs
    output wire         FlushD_o       ,

    //data forward inputs
    input  wire         RegWriteM_i    ,
    input  wire         RegWriteW_i    ,
    input  wire [4 : 0] Rs1E_i         ,
    input  wire [4 : 0] Rs2E_i         ,
    input  wire [4 : 0] RdM_i          ,
    input  wire [4 : 0] RdW_i          ,
    //`lw` stall inputs
    input  wire [4 : 0] Rs1D_i         ,
    input  wire [4 : 0] Rs2D_i         ,
    input  wire [4 : 0] RdE_i          ,
    input  wire         ResultSrcE_0_i ,
    //control hazard input
    input  wire         PCSrcE_i
 );

   //control hazard outputs signal
   wire        FlushE_control_w;

   //data hazard outputs signal
   wire FlushE_data_w; // from lwStall

   //instance module data_hazard and control hazard
   data_hazard hazard_data_hazard(
   .ForwardAE_o(ForwardAE_o) ,
   .ForwardBE_o(ForwardBE_o) ,
   .lwStall_o(lwStall_o)     ,
   .StallF_o(StallF_o)       ,
   .StallD_o(StallD_o)       ,
   .FlushE_o(FlushE_data_w)  ,
   .RegWriteM_i(RegWriteM_i) ,
   .RegWriteW_i(RegWriteW_i) ,
   .Rs1E_i(Rs1E_i)           ,
   .Rs2E_i(Rs2E_i)           ,
   .RdM_i(RdM_i)             ,
   .RdW_i(RdW_i)             ,
   .Rs1D_i(Rs1D_i)           ,
   .Rs2D_i(Rs2D_i)           ,
   .RdE_i(RdE_i)             ,
   .ResultSrcE_0_i(ResultSrcE_0_i)
   );

   control_hazard hazard_control_hazard(
       .FlushD_o(FlushD_o)         ,
       .FlushE_o(FlushE_control_w) ,
       .PCSrcE_i(PCSrcE_i)
   );

   // ==== Combine ====
   assign FlushE_o = FlushE_control_w | FlushE_data_w;

 endmodule //hazard
