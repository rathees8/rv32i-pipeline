module rv_cpu_single#(
    parameter string MEM_FILE = "test.mem"
)(
    input logic clk,
    input logic rst
);
// ---------- PC path ----------
logic [31:0] PC, PCPlus4, PCTarget, PCNext;
logic [1:0]  NextSrc;

// ---------- Fetch / decode ----------
logic [31:0] Instr;
logic [31:0] RD1, RD2;
logic [31:0] ImmExt;

// ---------- Execute ----------
logic [31:0] SrcA, SrcB;
logic [31:0] ALUResult;

// ---------- Memory / write-back ----------
logic [31:0] ReadData;
logic [31:0] Result;          // mux R → RegFile wd3

// ---------- Control ----------
logic       RegWrite;
logic [2:0] ImmSrc;
logic [1:0] ALUSrcA;
logic       ALUSrcB;
logic       MemWrite;
logic [1:0] ResultSrc;
logic       Branch, Jump, Jalr;
logic [1:0] ALUOp;
logic [3:0] ALUControl;

rv_pc pc_reg (
    .clk(clk),
    .rst(rst),
    .en(1'b1),
    .PCNext(PCNext),
    .PC(PC)
);

rv_imem #(.MEM_FILE(MEM_FILE)) imem (
    .PC(PC),
    .instr(Instr)
);

rv_control control (
    .opcode(Instr[6:0]),
    .funct3(Instr[14:12]),
    .funct7b5(Instr[30]),
    .reg_write(RegWrite),
    .imm_src(ImmSrc),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .MemWrite(MemWrite),
    .ResultSrc(ResultSrc),
    .Branch(Branch),
    .Jump(Jump),
    .Jalr(Jalr),
    .ALUOp(ALUOp),
    .ALUControl(ALUControl)
);

rv_regfile #(.BYPASS(0)) rf (
    .clk(clk),
    .we3(RegWrite),
    .a1(Instr[19:15]),
    .a2(Instr[24:20]),
    .a3(Instr[11:7]),
    .wd3(Result),
    .rd1(RD1),
    .rd2(RD2)
);

rv_immgen immgen (
    .instr(Instr),
    .imm_src(ImmSrc),
    .imm_ext(ImmExt)
);

rv_alu alu (
    .a(SrcA),
    .b(SrcB),
    .alu_control(ALUControl),
    .result(ALUResult),
    .zero()
);

rv_dmem dmem (
    .MemWrite(MemWrite),
    .rd2(RD2),
    .ALUResult(ALUResult),
    .funct3(Instr[14:12]),
    .clk(clk),
    .ReadData(ReadData)
);

rv_branch br (
    .Branch(Branch),
    .Jump(Jump),
    .Jalr(Jalr),
    .rd1(RD1),
    .rd2(RD2),
    .funct3(Instr[14:12]),
    .NextSrc(NextSrc)
);

assign PCPlus4 = PC + 4;

assign PCTarget = PC + ImmExt;

always_comb begin
    case (ALUSrcA)
        2'b00 : SrcA = RD1;
        2'b01 : SrcA = PC;
        2'b10 : SrcA = 32'b0;
        default : SrcA = 32'b0;
    endcase
end

assign SrcB = (ALUSrcB) ? ImmExt : RD2;

always_comb begin
    case (ResultSrc)
        2'b00 : Result = ALUResult;
        2'b01 : Result = ReadData;
        2'b10: Result = PCPlus4;
        default : Result = 32'b0;
    endcase
end

always_comb begin
    case (NextSrc)
        2'b00 : PCNext = PCPlus4;
        2'b01 : PCNext = PCTarget;
        2'b10: PCNext  = ALUResult & ~32'd1;
        default : PCNext = PCPlus4;
    endcase
end

endmodule