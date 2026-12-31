// rv_hazard.sv - hazard detection unit
//  case             | StallF StallD FlushD FlushE 
//  -----------------+-----------------------------
//  normal           |   0      0      0      0    | everything moves one stage
//  load-use         |   1      1      0      1    | PC + IF/ID hold, bubble into EX
//  taken br / jump  |   0      0      1      1    | 2 wrong-path instrs become NOPs

module rv_hazard(
    input logic [1:0] ResultSrcE,
    input logic [4:0] rs1D, rs2D, rdE,
    input logic [1:0] NextSrcE,
    output logic StallF, StallD, FlushD, FlushE
);

logic lwStall;
logic taken;

assign lwStall = (ResultSrcE == 2'b01 && rdE != 0 && (rdE == rs1D || rdE == rs2D));

assign taken = (NextSrcE != 2'b00);

assign StallF = (lwStall);

assign StallD = (lwStall);

assign FlushD = (taken);

assign FlushE = (lwStall || taken);
endmodule