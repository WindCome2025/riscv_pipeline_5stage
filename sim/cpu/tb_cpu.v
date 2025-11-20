/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-12 09:03:14
 * @LastEditTime: 2025-11-18 02:55:31
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/sim/cpu/tb_cpu.v
 */
 `timescale 1ns / 1ps
 module tb_cpu;

 parameter WIDTH  = 32;
 parameter PERIOD = 10;

 // Inputs
 reg  Clk_i;
 reg  Rst_n_i;

 // Outputs
 wire [WIDTH-1:0] PC_o;
 wire [WIDTH-1:0] Instr_o;
 wire [WIDTH-1:0] ALUResult_o;
 wire [WIDTH-1:0] WD_o;
 wire [WIDTH-1:0] RD_o;
 wire [WIDTH-1:0] WD3_o;

 // Clock generation
 initial begin
     Clk_i = 1'b0;
     forever #(PERIOD/2) Clk_i = ~Clk_i;
 end

 // Reset generation (active-low)
 initial begin
     Rst_n_i = 1'b1;     // hold high (inactive)
     #1;
     Rst_n_i = 1'b0;     // assert reset
     #(PERIOD*3);
     Rst_n_i = 1'b1;     // deassert reset
 end

 // DUT instance
 cpu #(
     .WIDTH(WIDTH)
 ) dut (
     .Clk_i         (Clk_i),
     .Rst_async_n_i (Rst_n_i),
     .PC_o          (PC_o),
     .Instr_o       (Instr_o),
     .ALUResult_o   (ALUResult_o),
     .WD_o          (WD_o),
     .RD_o          (RD_o),
     .WD3_o         (WD3_o)
 );

 // Improved monitor
 initial begin
     $display("====== Pipeline CPU Simulation Start ======");
     $monitor("[%0t ns] PC=%08h | Instr=%08h | ALU=%08h | WD=%08h | RD=%08h | WB=%08h",
         $time, PC_o, Instr_o, ALUResult_o, WD_o, RD_o, WD3_o);
 end

 // End simulation
 initial begin
     #(PERIOD*40);
     $display("====== Simulation Finished ======");
     $finish;
 end

 endmodule
