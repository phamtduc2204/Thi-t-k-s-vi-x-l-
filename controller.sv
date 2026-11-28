// Control Unit: Main Decoder, ALU Decoder, PC Logic, and Conditional Logic
module controller (
    input  logic        clk, reset,
    input  logic [31:12] Instr,
    input  logic [3:0]  ALUFlags,
    output logic [1:0]  RegSrc,
    output logic        RegWrite,
    output logic [1:0]  ImmSrc,
    output logic        ALUSrc,
    output logic [2:0]  ALUControl,
    output logic        MemWrite, MemtoReg,
    output logic        PCSrc
);
    logic [1:0] FlagW;
    logic       PCS, RegW, MemW, NoWrite;

    decoder dec (
        .Op         (Instr[27:26]),
        .Funct      (Instr[25:20]),
        .Rd         (Instr[15:12]),
        .FlagW      (FlagW),
        .PCS        (PCS),
        .RegW       (RegW),
        .MemW       (MemW),
        .MemtoReg   (MemtoReg),
        .ALUSrc     (ALUSrc),
        .NoWrite    (NoWrite),
        .ImmSrc     (ImmSrc),
        .RegSrc     (RegSrc),
        .ALUControl (ALUControl)
    );

    condlogic cl (
        .clk      (clk),
        .reset    (reset),
        .Cond     (Instr[31:28]),
        .ALUFlags (ALUFlags),
        .FlagW    (FlagW),
        .PCS      (PCS),
        .RegW     (RegW),
        .MemW     (MemW),
        .NoWrite  (NoWrite),
        .PCSrc    (PCSrc),
        .RegWrite (RegWrite),
        .MemWrite (MemWrite)
    );
endmodule

module decoder (
    input  logic [1:0] Op,
    input  logic [5:0] Funct,
    input  logic [3:0] Rd,
    output logic [1:0] FlagW,
    output logic       PCS, RegW, MemW,
    output logic       MemtoReg, ALUSrc, NoWrite,
    output logic [1:0] ImmSrc, RegSrc,
    output logic [2:0] ALUControl
);
    logic [9:0] controls;
    logic       Branch, ALUOp;

    // Main Decoder
    always_comb begin
        casex (Op)
            2'b00: begin
                if (Funct[5]) controls = 10'b0000101001; // Data-processing Immediate
                else          controls = 10'b0000001001; // Data-processing Register
            end
            2'b01: begin
                if (Funct[0]) controls = 10'b0001111000; // LDR
                else          controls = 10'b1001110100; // STR
            end
            2'b10:            controls = 10'b0110100010; // Branch (B)
            default:          controls = 10'bxxxxxxxxxx;
        endcase
    end

    assign {RegSrc, ImmSrc, ALUSrc, MemtoReg, RegW, MemW, Branch, ALUOp} = controls;

    // ALU Decoder
    always_comb begin
        if (ALUOp) begin
            case (Funct[4:1])
                4'b0100: begin ALUControl = 3'b000; FlagW = Funct[0] ? 2'b11 : 2'b00; NoWrite = 1'b0; end // ADD
                4'b0010: begin ALUControl = 3'b001; FlagW = Funct[0] ? 2'b11 : 2'b00; NoWrite = 1'b0; end // SUB
                4'b0000: begin ALUControl = 3'b010; FlagW = Funct[0] ? 2'b10 : 2'b00; NoWrite = 1'b0; end // AND
                4'b1100: begin ALUControl = 3'b011; FlagW = Funct[0] ? 2'b10 : 2'b00; NoWrite = 1'b0; end // ORR
                4'b1110: begin ALUControl = 3'b100; FlagW = Funct[0] ? 2'b10 : 2'b00; NoWrite = 1'b0; end // NAND (custom)
                4'b1111: begin ALUControl = 3'b101; FlagW = Funct[0] ? 2'b10 : 2'b00; NoWrite = 1'b0; end // NOR  (custom)
                4'b1101: begin ALUControl = 3'b110; FlagW = Funct[0] ? 2'b10 : 2'b00; NoWrite = 1'b0; end // MOV
                4'b1010: begin ALUControl = 3'b001; FlagW = 2'b11;                    NoWrite = 1'b1; end // CMP
                default: begin ALUControl = 3'bxxx; FlagW = 2'b00;                    NoWrite = 1'b0; end
            endcase
        end else begin
            ALUControl = 3'b000; // ADD for LDR/STR/B
            FlagW      = 2'b00;
            NoWrite    = 1'b0;
        end
    end

    // PC Logic
    assign PCS = ((Rd == 4'd15) & RegW) | Branch;
endmodule

module condlogic (
    input  logic       clk, reset,
    input  logic [3:0] Cond,
    input  logic [3:0] ALUFlags,
    input  logic [1:0] FlagW,
    input  logic       PCS, RegW, MemW, NoWrite,
    output logic       PCSrc, RegWrite, MemWrite
);
    logic [1:0] FlagWrite;
    logic [3:0] Flags;
    logic       CondEx;

    // Status Register (Flags = {N, Z, C, V})
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            Flags <= 4'b0000;
        end else begin
            if (FlagWrite[1]) Flags[3:2] <= ALUFlags[3:2];
            if (FlagWrite[0]) Flags[1:0] <= ALUFlags[1:0];
        end
    end

    condcheck cc (
        .Cond   (Cond),
        .Flags  (Flags),
        .CondEx (CondEx)
    );

    assign FlagWrite = FlagW & {2{CondEx}};
    assign PCSrc     = PCS & CondEx;
    assign RegWrite  = RegW & CondEx & ~NoWrite;
    assign MemWrite  = MemW & CondEx;
endmodule

module condcheck (
    input  logic [3:0] Cond,
    input  logic [3:0] Flags,
    output logic       CondEx
);
    logic neg, zero, carry, overflow, ge;

    assign {neg, zero, carry, overflow} = Flags;
    assign ge = (neg == overflow);

    always_comb begin
        case (Cond)
            4'b0000: CondEx = zero;               // EQ
            4'b0001: CondEx = ~zero;              // NE
            4'b0010: CondEx = carry;              // CS / HS
            4'b0011: CondEx = ~carry;             // CC / LO
            4'b0100: CondEx = neg;                // MI
            4'b0101: CondEx = ~neg;               // PL
            4'b0110: CondEx = overflow;           // VS
            4'b0111: CondEx = ~overflow;          // VC
            4'b1000: CondEx = carry & ~zero;      // HI
            4'b1001: CondEx = ~(carry & ~zero);   // LS
            4'b1010: CondEx = ge;                 // GE
            4'b1011: CondEx = ~ge;                // LT
            4'b1100: CondEx = ~zero & ge;         // GT
            4'b1101: CondEx = ~(~zero & ge);      // LE
            4'b1110: CondEx = 1'b1;               // AL (Unconditional)
            default: CondEx = 1'bx;
        endcase
    end
endmodule
