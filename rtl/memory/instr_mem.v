/**
 * @Author: Qiao Zhang
 * @Date: 2025-11-15 09:18:56
 * @LastEditTime: 2025-11-18 01:23:23
 * @LastEditors: Qiao Zhang
 * @Description:
 * @FilePath: /riscv_pipeline_5stage/rtl/memory/instr_mem.v
 */
//======================================================================
//  File Name   : instr_mem.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-26
//  Description : a memory space for storing instruction (No instruction compress)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-26  Qiao Zhang      Initial creation
//    2025-10-29  Qiao Zhang      Updated naming conventions
//======================================================================

module instr_mem #(
    parameter WIDTH = 32,
    parameter DEPTH = 1024
) (
    input  wire [WIDTH-1 : 0] Addr_i,
    output wire [WIDTH-1 : 0] Instr_o
);
    //address width of traversal total data memory in depth dimension
    localparam ADDR_WIDTH = $clog2(DEPTH);

    //declare the instruction memory space
    reg [WIDTH-1 : 0] instr_mems [DEPTH];

    //declare the instruction address
    wire [ADDR_WIDTH-1 : 0] instr_address_w;

    //declare a status flag : assert whether is address out of range
    wire out_of_range_flag_w ;

    //==================================================================
    //          Assignments Block
    //==================================================================
    initial begin   //initial instr_mems form program.hex
        $readmemh("/home/qiaozhang/MyProgram/Verilog/riscv_pipeline_5stage/rtl/memory/program.hex",
                    instr_mems);
    end

    //assert instr_address index whether it is out of range
        //instruction compressed ==> |{address_i[WIDTH-1 : $clog2(DEPTH)+1] , address_i[0]};
        //no instruction compress ==> |{address_i[WIDTH-1 : $clog2(DEPTH)+2],address_i[1 : 0]};
    assign out_of_range_flag_w = |{Addr_i[WIDTH-1 : ADDR_WIDTH+2] , Addr_i[1 : 0]};

    //produce the instruction address form address_i
        //instruction compressed ==> address_i[$clog2(DEPTH):1]
        //no instruction compress ==> address_i[$clog2(DEPTH)+1 : 2]
    assign instr_address_w = Addr_i[ADDR_WIDTH+1 :2];


    //produce the instruction form instr_mem by instr_address
        //case 1(do have out of range):read data always keep WIDTH-bits 1
        //case 0(don't out of range):normally read data
    assign Instr_o = out_of_range_flag_w ? {WIDTH{1'b1}} : instr_mems[instr_address_w];


endmodule//instr_mem
