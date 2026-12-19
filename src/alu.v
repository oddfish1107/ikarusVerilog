`timescale 1ns / 1ps

// 4-bit combinational ALU supporting ADD, SUB, AND, OR, XOR with zero and carry flags.
// Note:
//   - For ADD (3'b000): carry is the unsigned carry-out bit.
//   - For SUB (3'b001): carry is the unsigned borrow bit (1 when a < b).
//   - For logic ops:    carry is 0.
module alu (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [2:0] op,
    output reg  [3:0] result,
    output reg        carry,
    output wire       zero
);
    localparam [2:0] OP_ADD = 3'b000;
    localparam [2:0] OP_SUB = 3'b001;
    localparam [2:0] OP_AND = 3'b010;
    localparam [2:0] OP_OR  = 3'b011;
    localparam [2:0] OP_XOR = 3'b100;

    always @(*) begin
        result = 4'b0000;
        carry  = 1'b0;

        case (op)
            OP_ADD: {carry, result} = {1'b0, a} + {1'b0, b};
            OP_SUB: {carry, result} = {1'b0, a} - {1'b0, b};
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            default: begin
                result = 4'b0000;
                carry  = 1'b0;
            end
        endcase
    end

    assign zero = (result == 4'b0000);
endmodule
