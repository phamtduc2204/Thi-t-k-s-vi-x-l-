// Instruction Memory (64 x 32-bit ROM)
// Nạp trực tiếp mã lệnh 32-bit (không cần đọc file ngoài)
module imem (
    input  logic [31:0] a,
    output logic [31:0] rd
);
    logic [31:0] RAM[63:0];

    initial begin
        RAM[0]  = 32'hE3A00005; // 0x00: MOV R0, #5
        RAM[1]  = 32'hE3A01003; // 0x04: MOV R1, #3
        RAM[2]  = 32'hE0002001; // 0x08: AND R2, R0, R1      (5 & 3 = 1)
        RAM[3]  = 32'hE1803001; // 0x0C: ORR R3, R0, R1      (5 | 3 = 7)
        RAM[4]  = 32'hE1C04001; // 0x10: NAND R4, R0, R1     (~(5 & 3) = 0xFFFFFFFE)
        RAM[5]  = 32'hE1E05001; // 0x14: NOR R5, R0, R1      (~(5 | 3) = 0xFFFFFFF8)
        RAM[6]  = 32'hE1A06081; // 0x18: MOV R6, R1, LSL #1  (3 << 1 = 6)
        RAM[7]  = 32'hE3A07000; // 0x1C: MOV R7, #0          (sum = 0)
        RAM[8]  = 32'hE3A08004; // 0x20: MOV R8, #4          (i = 4)
        RAM[9]  = 32'hE0877008; // 0x24: LOOP: ADD R7, R7, R8
        RAM[10] = 32'hE2488001; // 0x28: SUB R8, R8, #1
        RAM[11] = 32'hE3580000; // 0x2C: CMP R8, #0
        RAM[12] = 32'h1AFFFFFB; // 0x30: BNE LOOP            (nhảy về 0x24 nếu R8 != 0)
        RAM[13] = 32'hE5887054; // 0x34: STR R7, [R8, #84]   (ghi 10 vào DMEM[84])
        RAM[14] = 32'hE5989054; // 0x38: LDR R9, [R8, #84]   (đọc DMEM[84] vào R9)
        RAM[15] = 32'hEAFFFFFE; // 0x3C: DONE: B DONE        (dừng tại 0x3C)
    end

    assign rd = RAM[a[31:2]]; // word aligned
endmodule
