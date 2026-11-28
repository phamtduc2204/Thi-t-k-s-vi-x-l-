`timescale 1ns/1ps
module tb_regfile;
    logic        clk, we3;
    logic [3:0]  ra1, ra2, wa3;
    logic [31:0] wd3, r15, rd1, rd2;

    regfile dut (
        .clk(clk), .we3(we3), .ra1(ra1), .ra2(ra2), .wa3(wa3),
        .wd3(wd3), .r15(r15), .rd1(rd1), .rd2(rd2)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; we3 = 0; r15 = 32'h0000_0010;
        ra1 = 4'd0; ra2 = 4'd1; wa3 = 4'd0; wd3 = 32'd0;

        // Write R1 = 42
        @(negedge clk); we3 = 1; wa3 = 4'd1; wd3 = 32'd42;
        @(posedge clk); #1;
        $display("Read R1 = %0d (expect 42)", rd2);

        // Write R2 = 99
        @(negedge clk); we3 = 1; wa3 = 4'd2; wd3 = 32'd99;
        @(posedge clk); #1;
        we3 = 0; ra1 = 4'd2; ra2 = 4'd15; #1;
        $display("Read R2 = %0d (expect 99), Read R15 = %h (expect 00000010)", rd1, rd2);

        $stop;
    end
endmodule
