// rv_pc.sv - program counter register

module rv_pc(
    input logic [31:0] PCNext,
    input logic clk,
    input logic rst,
    input logic en,
    output logic [31:0] PC
);

always_ff @(posedge clk) begin
    if (rst) PC <= 32'b0;
    else if (en) PC <= PCNext;
    else ;
end

endmodule