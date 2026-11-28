// Immediate Extension unit
// ImmSrc = 00: 8-bit unsigned immediate (with 4-bit rot support)
// ImmSrc = 01: 12-bit unsigned offset (LDR/STR)
// ImmSrc = 10: 24-bit signed branch offset << 2
module extend (
    input  logic [23:0] Instr,
    input  logic [1:0]  ImmSrc,
    output logic [31:0] ExtImm
);
    logic [31:0] imm8_ext;
    logic [4:0]  rot_amt;

    assign imm8_ext = {24'b0, Instr[7:0]};
    assign rot_amt  = {Instr[11:8], 1'b0}; // 2 * rot

    always_comb begin
        case (ImmSrc)
            2'b00:   ExtImm = (rot_amt == 5'd0) ? imm8_ext :
                              ((imm8_ext >> rot_amt) | (imm8_ext << (32 - rot_amt)));
            2'b01:   ExtImm = {20'b0, Instr[11:0]};
            2'b10:   ExtImm = {{6{Instr[23]}}, Instr[23:0], 2'b00};
            default: ExtImm = 32'bx;
        endcase
    end
endmodule
