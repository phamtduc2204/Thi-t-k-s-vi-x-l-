`timescale 1ns/1ps
module tb_alu;
    logic [31:0] a, b;
    logic [2:0]  ALUControl;
    logic [31:0] Result;
    logic [3:0]  ALUFlags; // {N, Z, C, V}

    alu dut (
        .a(a), .b(b), .ALUControl(ALUControl),
        .Result(Result), .ALUFlags(ALUFlags)
    );

    initial begin
        a = 32'd10; b = 32'd3;

        ALUControl = 3'b000; #10; // ADD: 10 + 3 = 13
        $display("ADD: %0d + %0d = %0d, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b001; #10; // SUB: 10 - 3 = 7
        $display("SUB: %0d - %0d = %0d, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b010; #10; // AND: 10 & 3 = 2
        $display("AND: %h & %h = %h, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b011; #10; // ORR: 10 | 3 = 11
        $display("ORR: %h | %h = %h, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b100; #10; // NAND: ~(10 & 3)
        $display("NAND: ~(%h & %h) = %h, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b101; #10; // NOR: ~(10 | 3)
        $display("NOR: ~(%h | %h) = %h, Flags=%b", a, b, Result, ALUFlags);

        ALUControl = 3'b110; #10; // MOV: Result = b = 3
        $display("MOV: b=%0d -> Result=%0d, Flags=%b", b, Result, ALUFlags);

        // Test Zero flag (CMP / SUB equal)
        a = 32'd15; b = 32'd15; ALUControl = 3'b001; #10;
        $display("CMP equal (15-15): Result=%0d, Z=%b", Result, ALUFlags[2]);

        $stop;
    end
endmodule
