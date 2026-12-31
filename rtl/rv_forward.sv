// rv_forward.sv - forwarding unit
// Forward_E: 01 forward from MEM 
//            10 forward from WB
//            00 use the register file value

module rv_forward(
    input logic [4:0] rs1E, rs2E, rdM, rdW,
    input logic RegWriteM, RegWriteW,
    output logic [1:0] ForwardAE, ForwardBE
);

always_comb begin
    if (RegWriteM && rdM != 0 && rs1E == rdM) begin
        ForwardAE = 2'b01;
    end
    else if (RegWriteW && rdW != 0 && rs1E == rdW) begin
        ForwardAE = 2'b10;
    end
    else ForwardAE = 2'b00;

    if (RegWriteM && rdM != 0 && rs2E == rdM) begin
        ForwardBE = 2'b01;
    end
    else if (RegWriteW && rdW != 0 && rs2E == rdW) begin
        ForwardBE = 2'b10;
    end
    else ForwardBE = 2'b00;
end
endmodule