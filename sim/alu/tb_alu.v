//======================================================================
//  File Name   : tb_alu.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-24
//  Description : Enhanced Test bench for ALU
//  Dependencies: and32.v, or32.v, mux2.v, adder32_ripple.v, alu.v
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-10-24  Qiao Zhang      Initial creation
//    2025-10-24  ChatGPT (GPT-5) Add extended ALU test cases
//======================================================================

module tb_alu;

    reg  [31:0] a_i;
    reg  [31:0] b_i;
    reg  [2:0]  alu_control;
    wire [31:0] result_o;
    wire [3:0]  alu_flags;  // N Z C V

    alu dut(
        .result_o(result_o),
        .alu_flags(alu_flags),
        .a_i(a_i),
        .b_i(b_i),
        .alu_control(alu_control)
    );

    // ========================
    // Task for displaying results (with golden check)
    // ========================
    task show_result;
        input [31:0] a, b;
        input [2:0] ctrl;
        input [127:0] desc;
        reg   [31:0] gold_res;
        reg   [3:0]  gold_flags; // {N,Z,C,V}
        reg   [32:0] sum33;
        reg   [31:0] b_inv;
        reg          gold_c, gold_v;
        begin
            // drive DUT inputs
            a_i = a;
            b_i = b;
            alu_control = ctrl;

            // wait a small amount for combinational logic to settle
            #2;

            // ---------- compute golden result & flags ----------
            gold_res = 32'h00000000;
            gold_flags = 4'b0000;

            case (ctrl)
                3'b000: begin // ADD
                    sum33 = {1'b0, a} + {1'b0, b}; // unsigned 33-bit
                    gold_res = sum33[31:0];
                    gold_c   = sum33[32];
                    // signed overflow: a[31]==b[31] && res[31]!=a[31]
                    gold_v   = (~(a[31] ^ b[31])) & (a[31] ^ gold_res[31]);
                end
                3'b001: begin // SUB: a - b  -> a + (~b) + 1
                    b_inv = ~b;
                    sum33 = {1'b0, a} + {1'b0, b_inv} + 33'd1;
                    gold_res = sum33[31:0];
                    gold_c   = sum33[32]; // carry-out of two's complement subtraction
                    // overflow for subtraction: a[31]!=b[31] && res[31]!=a[31]
                    gold_v   = (a[31] ^ b[31]) & (a[31] ^ gold_res[31]);
                end
                3'b010: begin // AND
                    gold_res = a & b;
                    gold_c = 1'b0; gold_v = 1'b0;
                end
                3'b011: begin // OR
                    gold_res = a | b;
                    gold_c = 1'b0; gold_v = 1'b0;
                end
                3'b101: begin // SLT (set less than, signed)
                    gold_res = {31'b0, ($signed(a) < $signed(b))};
                    gold_c = 1'b0; gold_v = 1'b0;
                end
                default: begin
                    // undefined control -> mark as don't-check (set sentinel)
                    gold_res = 32'hDEAD_BEEF;
                    gold_c = 1'b0; gold_v = 1'b0;
                end
            endcase

            // N and Z
            gold_flags[3] = gold_res[31];        // N
            gold_flags[2] = ~(|gold_res);        // Z
            gold_flags[1] = gold_c;              // C
            gold_flags[0] = gold_v;              // V

            // ---------- print and compare ----------
            $display("====================================================");
            $display(" %-50s", desc);
            $display("  ALUControl = %03b | A = 0x%08h | B = 0x%08h", ctrl, a, b);
            $display("  Result     = 0x%08h", result_o);
            $display("  Flags (NZCV)= %b", alu_flags);

            if (gold_res === 32'hDEAD_BEEF) begin
                $display("  NOTE: control code %03b undefined for golden check - skipping check", ctrl);
            end else begin
                if (result_o === gold_res)
                    $display("  RESULT: PASS");
                else begin
                    $display("  RESULT: FAIL (expected 0x%08h)", gold_res);
                end

                if (alu_flags === gold_flags)
                    $display("  FLAGS : PASS");
                else begin
                    $display("  FLAGS : FAIL (expected NZCV=%b)", gold_flags);
                end
            end
        end
    endtask



    initial begin
        $display("=========================================");
        $display(" Test bench for 32-bit Ripple-Carry ALU ");
        $display("=========================================");

        // initialize
        a_i = 0; b_i = 0; alu_control = 3'b000;
        #5;

        // -----------------------------
        // 1️⃣ ADDITION TESTS
        // -----------------------------
        show_result(32'h0000_0001, 32'h0000_0001, 3'b000, "ADD: 1 + 1 = 2");
        show_result(32'h7FFF_FFFF, 32'h0000_0001, 3'b000, "ADD overflow: +2147483647 + 1");
        show_result(32'hFFFF_FFFF, 32'h0000_0001, 3'b000, "ADD carry test: -1 + 1");
        show_result(32'h8000_0000, 32'h8000_0000, 3'b000, "ADD overflow: -2147483648 + -2147483648");

        // -----------------------------
        // 2️⃣ SUBTRACTION TESTS
        // -----------------------------
        show_result(32'h0000_0003, 32'h0000_0001, 3'b001, "SUB: 3 - 1 = 2");
        show_result(32'h8000_0000, 32'h7FFF_FFFF, 3'b001, "SUB overflow: -2147483648 - (+2147483647)");
        show_result(32'h0000_0000, 32'h0000_0001, 3'b001, "SUB underflow: 0 - 1");
        show_result(32'hFFFF_FFFF, 32'hFFFF_FFFE, 3'b001, "SUB: -1 - (-2)");

        // -----------------------------
        // 3️⃣ AND TESTS
        // -----------------------------
        show_result(32'hAAAA_AAAA, 32'h5555_5555, 3'b010, "AND alternating bits");
        show_result(32'hFFFF_FFFF, 32'h0F0F_0F0F, 3'b010, "AND mask low bits");
        show_result(32'h0000_0000, 32'hFFFF_FFFF, 3'b010, "AND with zero");

        // -----------------------------
        // 4️⃣ OR TESTS
        // -----------------------------
        show_result(32'hAAAA_AAAA, 32'h5555_5555, 3'b011, "OR alternating bits");
        show_result(32'h0000_00F0, 32'h0000_0F00, 3'b011, "OR merge middle bits");
        show_result(32'h0000_0000, 32'h0000_0000, 3'b011, "OR zero result");

        // -----------------------------
        // 5️⃣ SET LESS THAN (SLT)
        // -----------------------------
        show_result(32'h0000_0001, 32'h0000_0002, 3'b101, "SLT: 1 < 2");
        show_result(32'hFFFF_FFFF, 32'h0000_0001, 3'b101, "SLT: -1 < 1");
        show_result(32'h0000_0002, 32'h0000_0001, 3'b101, "SLT: 2 < 1");
        show_result(32'h8000_0000, 32'h7FFF_FFFF, 3'b101, "SLT signed compare (-2^31 < +2^31-1)");

        // -----------------------------
        // 6️⃣ RANDOM TESTS (optional)
        // -----------------------------
        repeat (5) begin
            a_i = $random;
            b_i = $random;
            alu_control = $urandom_range(0,5);
            #2;
            $display("RAND | Ctrl=%b A=0x%08h B=0x%08h -> R=0x%08h F=%b",
                     alu_control, a_i, b_i, result_o, alu_flags);
        end

        $display("=========================================");
        $display(" All ALU tests completed. ");
        $display("=========================================");
        $finish;
    end

endmodule
