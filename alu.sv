// 32-bit ALU supporting ADD, SUB, AND, ORR, NAND, NOR, MOV
module alu (
    input  logic [31:0] a, b,
    input  logic [2:0]  ALUControl,
    output logic [31:0] Result,
    output logic [3:0]  ALUFlags
);
    logic        neg, zero, carry, overflow;
    logic [31:0] condinvb;
    logic [32:0] sum;

    assign condinvb = ALUControl[0] ? ~b : b;
    assign sum      = a + condinvb + ALUControl[0];

    always_comb begin
        casex (ALUControl)
            3'b00?: Result = sum[31:0]; // 000: ADD, 001: SUB / CMP
            3'b010: Result = a & b;     // 010: AND
            3'b011: Result = a | b;     // 011: ORR
            3'b100: Result = ~(a & b);  // 100: NAND (custom)
            3'b101: Result = ~(a | b);  // 101: NOR  (custom)
            3'b110: Result = b;         // 110: MOV
            default: Result = 32'b0;
        endcase
    end

    assign neg      = Result[31];
    assign zero     = (Result == 32'b0);
    assign carry    = (ALUControl[2:1] == 2'b00) & sum[32];
    assign overflow = (ALUControl[2:1] == 2'b00) &
                      ~(a[31] ^ b[31] ^ ALUControl[0]) &
                      (a[31] ^ sum[31]);

    assign ALUFlags = {neg, zero, carry, overflow};
endmodule
