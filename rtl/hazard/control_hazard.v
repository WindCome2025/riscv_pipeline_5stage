/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-16 13:12:22
 * @LastEditTime: 2025-11-16 17:47:30
 * @LastEditors: Qiao Zhang
 * @Description: Handle control hazard(`beq` flush)
 * @FilePath: /riscv_pipeline_5stage/rtl/hazard/control_hazard.v
 */

//  if branch is taken in the execute stage,  need to flush the instructions in the `Fetch` and `Decode` stages.
//     - Do this by clearing `Decode` and `Execute` Pipeline registers using `FlushD` and `FlushE`.
//  So, the equations:
// ``` verilog
// FlushD = PCSrcE;
// FlushE = lwStall OR PCSrcE
// ```
module control_hazard (
    output wire     FlushD_o,
    output wire     FlushE_o,
    input  wire     PCSrcE_i
);
    assign FlushD_o = PCSrcE_i;
    assign FlushE_o = PCSrcE_i;
endmodule //control_hazard
