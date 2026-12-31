// rv_alu.sv - 32-bit ALU
// alu_control:0000 ADD   0001 SUB   0010 AND   0011 OR    0100 XOR
//             0101 SLL   0110 SRL   0111 SRA   1000 SLT   1001 SLTU

module rv_alu (
    input logic [31:0] a,b,
    input logic [3:0] alu_control,
    output logic [31:0] result,
    output logic zero
);

always_comb begin
    case (alu_control)
        4'b0000 : result = a + b;
        4'b0001 : result = a - b;
        4'b0010 : result = a & b;
        4'b0011 : result = a | b;
        4'b0100 : result = a ^ b;
        4'b0101 : result = a << b[4:0];
        4'b0110 : result = a >> b[4:0];
        4'b0111 : result = $signed(a) >>> b[4:0];
        4'b1000 : result = {31'b0, $signed(a) < $signed(b)};
        4'b1001 : result = {31'b0, a < b}; 
        default : result = 32'b0;
    endcase
end

assign zero = (result == 32'b0);
endmodule