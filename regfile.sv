// 16 x 32-bit Register File (2 async read ports, 1 sync write port)
// Reading R15 returns PC + 8 (r15 input)
module regfile (
    input  logic        clk,
    input  logic        we3,
    input  logic [3:0]  ra1, ra2, wa3,
    input  logic [31:0] wd3, r15,
    output logic [31:0] rd1, rd2
);
    logic [31:0] rf[14:0];

    always_ff @(posedge clk) begin
        if (we3 && (wa3 != 4'd15))
            rf[wa3] <= wd3;
    end

    assign rd1 = (ra1 == 4'd15) ? r15 : rf[ra1];
    assign rd2 = (ra2 == 4'd15) ? r15 : rf[ra2];
endmodule
