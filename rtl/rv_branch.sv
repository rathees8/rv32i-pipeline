// rv_branch.sv - branch decision and next-PC select
// NextSrc: 00 = PC+4
//          01 = PC+imm (taken branch, JAL)
//          10 = rs1+imm (JALR)

module rv_branch(
    input logic Branch,
    input logic Jump,
    input logic Jalr,
    input logic [31:0] rd1,
    input logic [31:0] rd2,
    input logic [2:0] funct3,
    output logic [1:0] NextSrc
);

logic take;

always_comb begin
    case (funct3)
        3'b000: take = (rd1 == rd2);                    
        3'b001: take = (rd1 != rd2);                    
        3'b100: take = ($signed(rd1) < $signed(rd2));
        3'b101: take = ($signed(rd1) >= $signed(rd2));
        3'b110: take = (rd1 < rd2);
        3'b111: take = (rd1 >= rd2);
        default: take = 1'b0;
    endcase
end

always_comb begin
    NextSrc = 2'b00;
    if (Jalr)
        NextSrc = 2'b10;
    else if (Jump || (Branch && take))
        NextSrc = 2'b01;
end

endmodule