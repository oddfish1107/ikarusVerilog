`timescale 1ns / 1ps

module counter_tb;
    reg        clk;
    reg        rst;
    reg        en;
    wire [3:0] count;

    integer errors;
    integer i;

    counter uut (
        .clk   (clk),
        .rst   (rst),
        .en    (en),
        .count (count)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_count;
        input [3:0] expected;
        input [8*32-1:0] label;
        begin
            if (count !== expected) begin
                $display("[FAIL] %0s: expected=%0d (4'b%04b), got=%0d (4'b%04b) at t=%0t",
                         label, expected, expected, count, count, $time);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("build/counter.vcd");
        $dumpvars(0, counter_tb);

        errors = 0;
        rst    = 1'b1;
        en     = 1'b0;

        // 1. Verify synchronous reset
        @(posedge clk); #1;
        check_count(4'd0, "Reset");

        // 2. Release reset with enable low -> count should hold at 0
        @(negedge clk);
        rst = 1'b0;
        en  = 1'b0;
        repeat (2) begin
            @(posedge clk); #1;
            check_count(4'd0, "Hold when en=0");
        end

        // 3. Enable counting through full 4-bit range + wrap-around (1..15, then 0)
        @(negedge clk);
        en = 1'b1;
        for (i = 1; i <= 16; i = i + 1) begin
            @(posedge clk); #1;
            check_count(i[3:0], "Count up");
        end

        // 4. Disable counting at count=0 -> should stay 0, then increment to 3 and hold
        for (i = 1; i <= 3; i = i + 1) begin
            @(posedge clk); #1;
            check_count(i[3:0], "Count to 3");
        end

        @(negedge clk);
        en = 1'b0;
        repeat (2) begin
            @(posedge clk); #1;
            check_count(4'd3, "Hold at 3");
        end

        // 5. Assert reset while enabled -> should return to 0
        @(negedge clk);
        rst = 1'b1;
        en  = 1'b1;
        @(posedge clk); #1;
        check_count(4'd0, "Mid-run reset");

        // Summary
        if (errors == 0) begin
            $display("[PASS] counter_tb: all checks passed!");
        end else begin
            $display("[FAIL] counter_tb: %0d error(s) detected.", errors);
        end

        #10;
        $finish;
    end
endmodule
