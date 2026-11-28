`timescale 1ns/1ps
module tb_dmem;
    logic        clk, we;
    logic [31:0] a, wd, rd;

    dmem dut (.clk(clk), .we(we), .a(a), .wd(wd), .rd(rd));

    always #5 clk = ~clk;

    initial begin
        clk = 0; we = 0; a = 32'd84; wd = 32'd10;

        @(negedge clk); we = 1;
        @(posedge clk); #1;
        we = 0; #5;
        $display("DMEM[%0d] = %0d (expect 10)", a, rd);

        $stop;
    end
endmodule
