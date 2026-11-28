`timescale 1ns/1ps
module tb_controller;
    logic        clk, reset;
    logic [31:12] Instr;
    logic [3:0]  ALUFlags;
    logic [1:0]  RegSrc, ImmSrc;
    logic        RegWrite, ALUSrc, MemWrite, MemtoReg, PCSrc;
    logic [2:0]  ALUControl;

    controller dut (
        .clk(clk), .reset(reset), .Instr(Instr), .ALUFlags(ALUFlags),
        .RegSrc(RegSrc), .RegWrite(RegWrite), .ImmSrc(ImmSrc),
        .ALUSrc(ALUSrc), .ALUControl(ALUControl),
        .MemWrite(MemWrite), .MemtoReg(MemtoReg), .PCSrc(PCSrc)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; ALUFlags = 4'b0000; Instr = 20'hE3A00;
        #12 reset = 0;

        // MOV R0, #5 (E3A00)
        Instr = 20'hE3A00; #10;
        $display("MOV imm: ALUCtrl=%b ALUSrc=%b RegWrite=%b", ALUControl, ALUSrc, RegWrite);

        // NAND R4, R0, R1 (E1C04)
        Instr = 20'hE1C04; #10;
        $display("NAND:    ALUCtrl=%b ALUSrc=%b RegWrite=%b", ALUControl, ALUSrc, RegWrite);

        // NOR R5, R0, R1 (E1E05)
        Instr = 20'hE1E05; #10;
        $display("NOR:     ALUCtrl=%b ALUSrc=%b RegWrite=%b", ALUControl, ALUSrc, RegWrite);

        // CMP R8, #0 with Z=1 (E3580)
        @(negedge clk);
        Instr = 20'hE3580; ALUFlags = 4'b0100; // Z=1
        @(posedge clk); #1;
        $display("CMP:     ALUCtrl=%b RegWrite=%b (expect 0)", ALUControl, RegWrite);

        // BNE when Z=1 -> PCSrc=0; BEQ when Z=1 -> PCSrc=1
        Instr = 20'h1AFFF; #5;
        $display("BNE (Z=1): PCSrc=%b (expect 0)", PCSrc);
        Instr = 20'h0AFFF; #5;
        $display("BEQ (Z=1): PCSrc=%b (expect 1)", PCSrc);

        $stop;
    end
endmodule
