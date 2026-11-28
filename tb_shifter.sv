`timescale 1ns/1ps
module tb_shifter;
    logic [31:0] in, out;
    logic [1:0]  sh;
    logic [4:0]  shamt;

    shifter dut (.in(in), .sh(sh), .shamt(shamt), .out(out));

    initial begin
        in = 32'h8000_0008; shamt = 5'd2;

        sh = 2'b00; #10; // LSL #2 -> 0x0000_0020
        $display("LSL: %h << %0d = %h", in, shamt, out);

        sh = 2'b01; #10; // LSR #2 -> 0x2000_0002
        $display("LSR: %h >> %0d = %h", in, shamt, out);

        sh = 2'b10; #10; // ASR #2 -> 0xE000_0002
        $display("ASR: %h >>> %0d = %h", in, shamt, out);

        sh = 2'b11; #10; // ROR #2 -> 0x2000_0002
        $display("ROR: %h ror %0d = %h", in, shamt, out);

        $stop;
    end
endmodule
