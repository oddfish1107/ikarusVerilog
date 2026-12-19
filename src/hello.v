`timescale 1ns / 1ps

// Simple Hello World module to verify Icarus Verilog compilation & simulation.
module hello;
    initial begin
        $display("===========================================");
        $display("  Hello from Icarus Verilog!");
        $display("  Workspace is ready for RTL simulation.");
        $display("===========================================");
        $finish;
    end
endmodule
