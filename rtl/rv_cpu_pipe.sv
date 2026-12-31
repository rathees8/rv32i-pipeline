// rv_cpu_pipe.sv - RV32I 5-stage pipelined CPU
// Stages: IF -> ID -> EX -> MEM -> WB
// Each signal has suffix corresponsding to its stage
// Hazards: Forwarding MEM->EX and WB->EX (rv_forward)
//          Load-use: 1-cycle stall + bubble (rv_hazard)
//          Branch/jump resolved in EX: flush IF/ID and ID/EX

module rv_cpu_pipe#(
    parameter MEM_FILE = "test.mem",
    parameter WORDS = 1024
)(
    input logic clk,
    input logic rst,
    output logic [5:0] leds
);

//IF
logic [31:0] PCF, PCPlus4F, PCNextF;
logic [31:0] InstrF;

//ID
logic [31:0] InstrD;
logic [31:0] PCD, PCPlus4D;
logic [31:0] RD1D, RD2D;
logic [31:0] ImmExtD;
logic RegWriteD;
logic [2:0] ImmSrcD;
logic [1:0] ALUSrcAD;
logic ALUSrcBD;
logic MemWriteD;
logic [1:0] ResultSrcD;
logic BranchD;
logic JumpD;
logic JalrD;
logic [1:0] ALUOpD;
logic [3:0] ALUControlD; 

//EX
logic [31:0] RD1E, RD2E;
logic [31:0] ImmExtE;
logic [31:0] PCE, PCPlus4E;
logic [4:0] rs1E, rs2E, rdE;
logic [2:0] funct3E;
logic [31:0] SrcAE, SrcBE;
logic [31:0] ALUResultE;
logic [31:0] PCTargetE;
logic [1:0] NextSrcE;
logic RegWriteE;
logic [1:0] ResultSrcE;
logic MemWriteE;
logic BranchE;
logic JumpE;
logic JalrE;
logic [3:0] ALUControlE; 
logic [1:0] ALUSrcAE;
logic ALUSrcBE;


//Mem
logic [31:0] ALUResultM;
logic [31:0] WriteDataM;
logic [31:0] PCPlus4M;
logic [4:0] rdM;
logic [2:0] funct3M;
logic [31:0] ReadDataM;
logic RegWriteM;
logic [1:0] ResultSrcM;
logic MemWriteM;


//WB
logic [31:0] ALUResultW;
logic [31:0] ReadDataW;
logic [31:0] PCPlus4W;
logic [4:0] rdW;    
logic [31:0] ResultW;
logic RegWriteW;
logic [1:0] ResultSrcW;

//Forwarding
logic [1:0] ForwardAE, ForwardBE;
logic [31:0] FwdValueM;
logic [31:0] RD1FwdE, RD2FwdE;

//Hazard
logic StallF, StallD, FlushD, FlushE;

//LED
logic isLED; 
assign isLED = (MemWriteM && ALUResultM == 32'h0000_1000);

//----------IF-------------
rv_pc pc_reg (
    .clk(clk),
    .rst(rst),
    .en(~StallF),
    .PCNext(PCNextF),
    .PC(PCF)
);

rv_imem #(
    .MEM_FILE(MEM_FILE),
    .WORDS(WORDS)
) imem (
    .PC(PCF),
    .instr(InstrF)
);

assign PCPlus4F = PCF + 4;

always_comb begin
    case (NextSrcE)
        2'b00 : PCNextF = PCPlus4F;
        2'b01 : PCNextF = PCTargetE;
        2'b10: PCNextF  = ALUResultE & ~32'd1;
        default : PCNextF = PCPlus4F;
    endcase
end

//------------IF/ID-------------
always_ff @(posedge clk) begin
    if (rst || FlushD) begin
        InstrD   <= 32'h0000_0013;   // NOP: addi x0, x0, 0
        PCD      <= 32'b0;
        PCPlus4D <= 32'b0;
    end 
    else if (!StallD) begin
        InstrD   <= InstrF;
        PCD      <= PCF;
        PCPlus4D <= PCPlus4F;
    end
    else ;
end

//------------ID--------------
rv_control control (
    .opcode(InstrD[6:0]),
    .funct3(InstrD[14:12]),
    .funct7b5(InstrD[30]),
    .reg_write(RegWriteD),
    .imm_src(ImmSrcD),
    .ALUSrcA(ALUSrcAD),
    .ALUSrcB(ALUSrcBD),
    .MemWrite(MemWriteD),
    .ResultSrc(ResultSrcD),
    .Branch(BranchD),
    .Jump(JumpD),
    .Jalr(JalrD),
    .ALUOp(ALUOpD),
    .ALUControl(ALUControlD)
);

rv_regfile #(.BYPASS(1)) rf (
    .clk(clk),
    .we3(RegWriteW),
    .a1(InstrD[19:15]),
    .a2(InstrD[24:20]),
    .a3(rdW),
    .wd3(ResultW),
    .rd1(RD1D),
    .rd2(RD2D)
);

rv_immgen immgen (
    .instr(InstrD),
    .imm_src(ImmSrcD),
    .imm_ext(ImmExtD)
);

//----------ID/EX---------------
always_ff @(posedge clk) begin
    if (rst || FlushE) begin
        RegWriteE <= 0;
        MemWriteE <= 0;
        BranchE <= 0;
        JumpE <= 0; 
        JalrE <= 0;
        ResultSrcE <= 2'b00;
        rdE <= 5'd0;

    end else begin
        PCE <= PCD;
        PCPlus4E <= PCPlus4D;
        RD1E <= RD1D;
        RD2E <= RD2D;
        rdE <= InstrD[11:7];
        rs1E <= InstrD[19:15];
        rs2E <= InstrD[24:20];
        funct3E <= InstrD[14:12];
        RegWriteE <= RegWriteD;
        ImmExtE <= ImmExtD;
        ALUSrcAE <= ALUSrcAD;
        ALUSrcBE <= ALUSrcBD;
        MemWriteE <= MemWriteD;
        ResultSrcE <= ResultSrcD;
        BranchE <= BranchD;
        JumpE <= JumpD;
        JalrE <= JalrD;
        ALUControlE <= ALUControlD;
    end
end

//-----------EX-------------
always_comb begin
    case (ALUSrcAE)
        2'b00 : SrcAE = RD1FwdE;
        2'b01 : SrcAE = PCE;
        2'b10 : SrcAE = 32'b0;
        default : SrcAE = 32'b0;
    endcase
end

assign SrcBE = (ALUSrcBE) ? ImmExtE : RD2FwdE;

rv_alu alu (
    .a(SrcAE),
    .b(SrcBE),
    .alu_control(ALUControlE),
    .result(ALUResultE),
    .zero()
);

rv_branch br (
    .Branch(BranchE),
    .Jump(JumpE),
    .Jalr(JalrE),
    .rd1(RD1FwdE),
    .rd2(RD2FwdE),
    .funct3(funct3E),
    .NextSrc(NextSrcE)
);

rv_forward fwd (
    .rs1E(rs1E),
    .rs2E(rs2E),
    .rdM(rdM),
    .rdW(rdW),
    .RegWriteM(RegWriteM),
    .RegWriteW(RegWriteW),
    .ForwardAE(ForwardAE),
    .ForwardBE(ForwardBE)
);

assign FwdValueM = (ResultSrcM == 2'b10) ? PCPlus4M : ALUResultM;

always_comb begin
    case (ForwardAE)
        2'b00: RD1FwdE = RD1E;
        2'b01: RD1FwdE = FwdValueM;
        2'b10: RD1FwdE = ResultW;
        default: RD1FwdE = RD1E;
    endcase
end

always_comb begin
    case (ForwardBE)
        2'b00: RD2FwdE = RD2E;
        2'b01: RD2FwdE = FwdValueM;
        2'b10: RD2FwdE = ResultW;
        default: RD2FwdE = RD2E;
    endcase
end

assign PCTargetE = PCE + ImmExtE;

//------------EX/Mem-------------
always_ff @(posedge clk) begin
    if (rst) begin
        RegWriteM <= 0; 
        MemWriteM <= 0;
    end else begin
        ALUResultM <= ALUResultE;
        WriteDataM <= RD2FwdE;
        PCPlus4M <= PCPlus4E;
        rdM <= rdE;
        funct3M <= funct3E;
        RegWriteM <= RegWriteE;
        ResultSrcM <= ResultSrcE;
        MemWriteM <= MemWriteE;
    end
end

//------------Mem--------------
rv_dmem #(
    .WORDS(WORDS)
) dmem (
    .MemWrite(MemWriteM && !isLED),
    .rd2(WriteDataM),
    .ALUResult(ALUResultM),
    .funct3(funct3M),
    .clk(clk),
    .ReadData(ReadDataM)
);

//-----------Mem/WB------------
always_ff @(posedge clk) begin
    if (rst) begin
        RegWriteW <= 0;
    end else begin
        ALUResultW <= ALUResultM;
        ReadDataW <= ReadDataM;
        PCPlus4W <= PCPlus4M;
        rdW <= rdM;
        RegWriteW <= RegWriteM;
        ResultSrcW <= ResultSrcM;
    end
end

//------------WB---------------
always_comb begin
    case (ResultSrcW)
        2'b00 : ResultW = ALUResultW;
        2'b01 : ResultW = ReadDataW;
        2'b10: ResultW = PCPlus4W;
        default : ResultW = 32'b0;
    endcase
end

//-----------Hazard-------------
rv_hazard hazard (
    .rs1D(InstrD[19:15]),
    .rs2D(InstrD[24:20]),
    .rdE(rdE),
    .NextSrcE(NextSrcE),
    .ResultSrcE(ResultSrcE),
    .StallD(StallD),
    .StallF(StallF),
    .FlushD(FlushD),
    .FlushE(FlushE)
);

always_ff @(posedge clk) begin
    if (rst) leds <= 0;
    else if (isLED) leds <= WriteDataM[5:0];
    else ;
end
endmodule


