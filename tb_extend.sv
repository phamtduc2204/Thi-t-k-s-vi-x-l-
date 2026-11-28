`timescale 1ns/1ps
module tb_extend;
    logic [23:0] Instr;
    logic [1:0]  ImmSrc;
    logic [31:0] ExtImm;

    extend dut (.Instr(Instr), .ImmSrc(ImmSrc), .ExtImm(ExtImm));

    initial begin
        // imm8 = 0x05, rot = 0
        Instr = 24'h000005; ImmSrc = 2'b00; #10;
        $display("Imm8: %h", ExtImm);

        // imm12 = 0x054 (84)
        Instr = 24'h000054; ImmSrc = 2'b01; #10;
        $display("Imm12: %0d (%h)", ExtImm, ExtImm);

        // imm24 = -5 (0xFFFFFB) -> -20 (0xFFFFFFEC)
        Instr = 24'hFFFFFB; ImmSrc = 2'b10; #10;
        $display("Imm24 (-5 << 2): %0d (%h)", $signed(ExtImm), ExtImm);

        $stop;
    end
endmodule
