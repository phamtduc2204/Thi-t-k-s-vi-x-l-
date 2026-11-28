// Top-Level: Single-Cycle ARM 32-bit Processor
module arm_single_cycle (
    input  logic        clk, reset,
    output logic [31:0] PC, Instr,
    output logic [31:0] ALUResult, WriteData, ReadData,
    output logic        MemWrite
);
    logic [31:0] PCNext, PCPlus4, PCPlus8;
    logic [31:0] ExtImm, SrcA, SrcB, ShiftedRD2, Result;
    logic [3:0]  RA1, RA2, ALUFlags;
    logic [1:0]  RegSrc, ImmSrc;
    logic [2:0]  ALUControl;
    logic        RegWrite, ALUSrc, MemtoReg, PCSrc;

    // 1. Program Counter (PC)
    always_ff @(posedge clk or posedge reset) begin
        if (reset) PC <= 32'b0;
        else       PC <= PCNext;
    end

    assign PCPlus4 = PC + 32'd4;
    assign PCPlus8 = PCPlus4 + 32'd4;
    assign PCNext  = PCSrc ? Result : PCPlus4;

    // 2. Instruction Memory (ROM)
    imem imem_unit (.a(PC), .rd(Instr));

    // 3. Control Unit
    controller cnt (
        .clk        (clk),
        .reset      (reset),
        .Instr      (Instr[31:12]),
        .ALUFlags   (ALUFlags),
        .RegSrc     (RegSrc),
        .RegWrite   (RegWrite),
        .ImmSrc     (ImmSrc),
        .ALUSrc     (ALUSrc),
        .ALUControl (ALUControl),
        .MemWrite   (MemWrite),
        .MemtoReg   (MemtoReg),
        .PCSrc      (PCSrc)
    );

    // 4. Register File
    assign RA1 = RegSrc[0] ? 4'd15        : Instr[19:16];
    assign RA2 = RegSrc[1] ? Instr[15:12] : Instr[3:0];

    regfile rf (
        .clk (clk),
        .we3 (RegWrite),
        .ra1 (RA1),
        .ra2 (RA2),
        .wa3 (Instr[15:12]),
        .wd3 (Result),
        .r15 (PCPlus8),
        .rd1 (SrcA),
        .rd2 (WriteData)
    );

    // 5. Immediate Extension
    extend ext (.Instr(Instr[23:0]), .ImmSrc(ImmSrc), .ExtImm(ExtImm));

    // 6. Barrel Shifter
    shifter sh_unit (
        .in    (WriteData),
        .sh    (Instr[6:5]),
        .shamt (Instr[11:7]),
        .out   (ShiftedRD2)
    );

    // 7. ALU
    assign SrcB = ALUSrc ? ExtImm : ShiftedRD2;

    alu alu_unit (
        .a          (SrcA),
        .b          (SrcB),
        .ALUControl (ALUControl),
        .Result     (ALUResult),
        .ALUFlags   (ALUFlags)
    );

    // 8. Data Memory (RAM) & Writeback MUX
    dmem dmem_unit (
        .clk (clk),
        .we  (MemWrite),
        .a   (ALUResult),
        .wd  (WriteData),
        .rd  (ReadData)
    );

    assign Result = MemtoReg ? ReadData : ALUResult;
endmodule
