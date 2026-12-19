`timescale 1ns/1ps

module gay_goy_tb;
    reg  [3:0] In;
    wire       Out;

    integer i;
    integer errors;
    reg expected;

    // Kết nối module cần kiểm tra (DUT - Device Under Test)
    gay_goy dut (
        .In  (In),
        .Out (Out)
    );

    initial begin
        // Xuất file sóng để xem bằng VaporView / WaveTrace / GTKWave
        $dumpfile("build/gay_goy.vcd");
        $dumpvars(0, gay_goy_tb);

        errors = 0;
        $display("=========================================");
        $display("  In (dec) | In (bin) | Out | Exp | KQ");
        $display("=========================================");

        // Quét toàn bộ 16 giá trị từ 0 đến 15
        for (i = 0; i < 16; i = i + 1) begin
            In = i[3:0];
            #10; // Chờ 10ns để mạch tổ hợp ổn định

            expected = ((i % 4) == 0) ? 1'b1 : 1'b0;
            if (Out === expected) begin
                $display("     %2d    |   %4b   |  %b  |  %b  | PASS", In, In, Out, expected);
            end else begin
                $display("     %2d    |   %4b   |  %b  |  %b  | FAIL", In, In, Out, expected);
                errors = errors + 1;
            end
        end

        $display("=========================================");
        if (errors == 0)
            $display("[PASS] gay_goy_tb: Tat ca 16/16 truong hop deu DUNG!");
        else
            $display("[FAIL] gay_goy_tb: Co %0d truong hop sai!", errors);

        $finish;
    end
endmodule
