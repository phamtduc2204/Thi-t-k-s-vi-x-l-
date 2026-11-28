`timescale 1ns/1ps
module tb_top;
    logic        clk, reset;
    logic [31:0] PC, Instr;
    logic [31:0] ALUResult, WriteData, ReadData;
    logic        MemWrite;

    arm_single_cycle dut (
        .clk       (clk),
        .reset     (reset),
        .PC        (PC),
        .Instr     (Instr),
        .ALUResult (ALUResult),
        .WriteData (WriteData),
        .ReadData  (ReadData),
        .MemWrite  (MemWrite)
    );

    // Clock 100 MHz (T = 10 ns)
    always begin
        clk = 1'b1; #5;
        clk = 1'b0; #5;
    end

    initial begin
        reset = 1'b1;
        #12;
        reset = 1'b0;
    end

    always @(negedge clk) begin
        if (!reset) begin
            $display("Time=%0t | PC=0x%02h | Instr=%h | ALUResult=%h | WriteData=%0d | MemWrite=%b | ReadData=%0d",
                     $time, PC, Instr, ALUResult, WriteData, MemWrite, ReadData);

            if (MemWrite) begin
                if (ALUResult === 32'd84 && WriteData === 32'd10) begin
                    $display(">>> PASS: STR sum=10 into DMEM[84]!");
                end else begin
                    $display(">>> FAIL: Unexpected MemWrite Addr=%0d Data=%0d", ALUResult, WriteData);
                    $stop;
                end
            end

            if (PC === 32'h0000003C) begin
                $display(">>> SIMULATION FINISHED AT PC=0x3C (B DONE)");
                $stop;
            end
        end
    end
endmodule
