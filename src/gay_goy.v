module gay_goy(
    input [3:0] In,
    output reg Out
    );
    always @(*) begin
        case(In[3:0])
            4'd0: Out = 1;
            4'd4: Out = 1;
            4'd8: Out = 1;
            4'd12: Out = 1;
            default: Out = 0;
        endcase
    end
endmodule
