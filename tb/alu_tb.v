`timescale 1ns / 1ps

module alu_tb;
    localparam [2:0] OP_ADD = 3'b000;
    localparam [2:0] OP_SUB = 3'b001;
    localparam [2:0] OP_AND = 3'b010;
    localparam [2:0] OP_OR  = 3'b011;
    localparam [2:0] OP_XOR = 3'b100;

    reg  [3:0] a;
    reg  [3:0] b;
    reg  [2:0] op;
    wire [3:0] result;
    wire       carry;
    wire       zero;

    integer errors;
    integer tests;

    alu uut (
        .a      (a),
        .b      (b),
        .op     (op),
        .result (result),
        .carry  (carry),
        .zero   (zero)
    );

    task check_alu;
        input [3:0] in_a;
        input [3:0] in_b;
        input [2:0] in_op;
        input [3:0] exp_result;
        input       exp_carry;
        input       exp_zero;
        input [8*24-1:0] label;
        begin
            a  = in_a;
            b  = in_b;
            op = in_op;
            #10;
            tests = tests + 1;

            if (result !== exp_result || carry !== exp_carry || zero !== exp_zero) begin
                $display("[FAIL] %0s (a=0x%0h, b=0x%0h, op=%03b): expected res=0x%0h C=%0b Z=%0b, got res=0x%0h C=%0b Z=%0b",
                         label, in_a, in_b, in_op,
                         exp_result, exp_carry, exp_zero,
                         result, carry, zero);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("build/alu.vcd");
        $dumpvars(0, alu_tb);

        errors = 0;
        tests  = 0;
        a      = 4'h0;
        b      = 4'h0;
        op     = OP_ADD;

        // ADD tests
        check_alu(4'h3, 4'h5, OP_ADD, 4'h8, 1'b0, 1'b0, "ADD normal");
        check_alu(4'h0, 4'h0, OP_ADD, 4'h0, 1'b0, 1'b1, "ADD zero");
        check_alu(4'hF, 4'h1, OP_ADD, 4'h0, 1'b1, 1'b1, "ADD overflow zero");
        check_alu(4'hA, 4'h7, OP_ADD, 4'h1, 1'b1, 1'b0, "ADD overflow");

        // SUB tests (carry = borrow)
        check_alu(4'h9, 4'h4, OP_SUB, 4'h5, 1'b0, 1'b0, "SUB normal");
        check_alu(4'h6, 4'h6, OP_SUB, 4'h0, 1'b0, 1'b1, "SUB equal zero");
        check_alu(4'h3, 4'h5, OP_SUB, 4'hE, 1'b1, 1'b0, "SUB borrow");

        // AND tests
        check_alu(4'b1100, 4'b1010, OP_AND, 4'b1000, 1'b0, 1'b0, "AND normal");
        check_alu(4'b1010, 4'b0101, OP_AND, 4'b0000, 1'b0, 1'b1, "AND zero");

        // OR tests
        check_alu(4'b1100, 4'b1010, OP_OR,  4'b1110, 1'b0, 1'b0, "OR normal");
        check_alu(4'b0000, 4'b0000, OP_OR,  4'b0000, 1'b0, 1'b1, "OR zero");

        // XOR tests
        check_alu(4'b1100, 4'b1010, OP_XOR, 4'b0110, 1'b0, 1'b0, "XOR normal");
        check_alu(4'b1111, 4'b1111, OP_XOR, 4'b0000, 1'b0, 1'b1, "XOR zero");

        // Default / unused opcode
        check_alu(4'hF, 4'hF, 3'b111, 4'h0, 1'b0, 1'b1, "Default op");

        if (errors == 0) begin
            $display("[PASS] alu_tb: all %0d test cases passed!", tests);
        end else begin
            $display("[FAIL] alu_tb: %0d / %0d test case(s) failed.", errors, tests);
        end

        #10;
        $finish;
    end
endmodule
