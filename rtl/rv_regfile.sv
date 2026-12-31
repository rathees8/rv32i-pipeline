// rv_regfile.sv - 32 x 32-bit register file
// 2 combinational read ports, 1 clocked write port

module rv_regfile #(
    parameter bit BYPASS = 1 // a read of the register being written this cycle
)(
    input logic clk, we3,
    input logic [4:0] a1, a2, a3,
    input logic [31:0] wd3,
    output logic [31:0] rd1, rd2
);

logic [31:0] rf [31:0];
always_ff @(posedge clk) begin
    if (we3 == 1 && a3 != 0)
        rf[a3] <= wd3;
end

assign rd1 = (a1 == 5'd0) ? 32'd0 :
             (BYPASS && we3 && a3 == a1) ? wd3   :
                                                rf[a1];

assign rd2 = (a2 == 5'd0) ? 32'd0 :
             (BYPASS && we3 && a3 == a2) ? wd3   :
                                                rf[a2];

endmodule