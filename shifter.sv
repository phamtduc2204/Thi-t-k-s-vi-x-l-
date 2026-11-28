// 32-bit Barrel Shifter: LSL, LSR, ASR, ROR
module shifter (
    input  logic [31:0] in,
    input  logic [1:0]  sh,
    input  logic [4:0]  shamt,
    output logic [31:0] out
);
    always_comb begin
        case (sh)
            2'b00: out = in << shamt;                                  // LSL
            2'b01: out = in >> shamt;                                  // LSR
            2'b10: out = $signed(in) >>> shamt;                        // ASR
            2'b11: out = (in >> shamt) | (in << (32 - shamt));         // ROR
            default: out = in;
        endcase
    end
endmodule
