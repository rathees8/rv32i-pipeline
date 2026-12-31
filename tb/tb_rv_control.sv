module tb_rv_control;
  logic [6:0] opcode;
  logic [2:0] funct3;
  logic       funct7b5;
  logic       reg_write, ALUSrcB, MemWrite, Branch, Jump, Jalr;
  logic [2:0] imm_src;
  logic [1:0] ALUSrcA, ResultSrc, ALUOp;
  logic [3:0] ALUControl;
  int pass = 0, fail = 0;

  rv_control dut (.*);

  // field order: rw, imm_src, A, B, mw, res, br, j, jalr, aluop  (15 bits)
  // returns {care_mask, value}: mask bit 0 = don't care
  function automatic logic [29:0] expected(logic [6:0] op);
    case (op)
      //                    rw   imm     A      B     mw    res    br    j     jalr  aluop
      7'b0110011: return {{1'b1,3'b000,2'b11,1'b1,1'b1,2'b11,1'b1,1'b1,1'b1,2'b11},   // R (imm dc)
                          {1'b1,3'b000,2'b00,1'b0,1'b0,2'b00,1'b0,1'b0,1'b0,2'b10}};
      7'b0010011: return {{15'h7FFF},                                                 // I-ALU
                          {1'b1,3'b000,2'b00,1'b1,1'b0,2'b00,1'b0,1'b0,1'b0,2'b10}};
      7'b0000011: return {{15'h7FFF},                                                 // Load
                          {1'b1,3'b000,2'b00,1'b1,1'b0,2'b01,1'b0,1'b0,1'b0,2'b00}};
      7'b0100011: return {{1'b1,3'b111,2'b11,1'b1,1'b1,2'b00,1'b1,1'b1,1'b1,2'b11},   // Store (res dc)
                          {1'b0,3'b001,2'b00,1'b1,1'b1,2'b00,1'b0,1'b0,1'b0,2'b00}};
      7'b1100011: return {{1'b1,3'b111,2'b00,1'b0,1'b1,2'b00,1'b1,1'b1,1'b1,2'b00},   // Branch
                          {1'b0,3'b010,2'b00,1'b0,1'b0,2'b00,1'b1,1'b0,1'b0,2'b00}};
      7'b1101111: return {{1'b1,3'b111,2'b00,1'b0,1'b1,2'b11,1'b1,1'b1,1'b1,2'b00},   // JAL
                          {1'b1,3'b100,2'b00,1'b0,1'b0,2'b10,1'b0,1'b1,1'b0,2'b00}};
      7'b1100111: return {{1'b1,3'b111,2'b11,1'b1,1'b1,2'b11,1'b1,1'b0,1'b1,2'b11},   // JALR (jump dc)
                          {1'b1,3'b000,2'b00,1'b1,1'b0,2'b10,1'b0,1'b0,1'b1,2'b00}};
      7'b0110111: return {{15'h7FFF},                                                 // LUI
                          {1'b1,3'b011,2'b10,1'b1,1'b0,2'b00,1'b0,1'b0,1'b0,2'b00}};
      7'b0010111: return {{15'h7FFF},                                                 // AUIPC
                          {1'b1,3'b011,2'b01,1'b1,1'b0,2'b00,1'b0,1'b0,1'b0,2'b00}};
      default:    return {{1'b1,3'b000,2'b00,1'b0,1'b1,2'b00,1'b1,1'b1,1'b1,2'b00},   // invalid → NOP
                          {15'b0}};
    endcase
  endfunction

  // returns {care, value}
  function automatic logic [4:0] exp_alu(logic [6:0] op, logic [2:0] f3, logic f7);
    case (op)
      7'b0110011, 7'b0010011:
        case (f3)
          3'b000:  return {1'b1, (op[5] & f7) ? 4'b0001 : 4'b0000};
          3'b001:  return {1'b1, 4'b0101};
          3'b010:  return {1'b1, 4'b1000};
          3'b011:  return {1'b1, 4'b1001};
          3'b100:  return {1'b1, 4'b0100};
          3'b101:  return {1'b1, f7 ? 4'b0111 : 4'b0110};
          3'b110:  return {1'b1, 4'b0011};
          default: return {1'b1, 4'b0010};
        endcase
      7'b0000011, 7'b0100011, 7'b1100111,
      7'b0110111, 7'b0010111:  return {1'b1, 4'b0000};   // must ADD
      default:                 return {1'b0, 4'b0000};   // don't care
    endcase
  endfunction

  function automatic string name(logic [6:0] op);
    case (op)
      7'b0110011: return "R";      7'b0010011: return "I-ALU";
      7'b0000011: return "Load";   7'b0100011: return "Store";
      7'b1100011: return "Branch"; 7'b1101111: return "JAL";
      7'b1100111: return "JALR";   7'b0110111: return "LUI";
      7'b0010111: return "AUIPC";  default:    return "INVALID";
    endcase
  endfunction

  task automatic check(logic [6:0] op, logic [2:0] f3, logic f7);
    logic [14:0] got, val, mask;
    logic [4:0]  ea;
    opcode = op; funct3 = f3; funct7b5 = f7;
    #1;
    got          = {reg_write, imm_src, ALUSrcA, ALUSrcB, MemWrite,
                    ResultSrc, Branch, Jump, Jalr, ALUOp};
    {mask, val}  = expected(op);
    if (((got ^ val) & mask) == 15'b0) pass++;
    else begin
      fail++;
      if (fail <= 15)
        $display("FAIL MAIN %-7s op=%b f3=%b f7b5=%b\n  got: rw=%b imm=%b A=%b B=%b mw=%b res=%b br=%b j=%b jalr=%b aluop=%b\n  exp: rw=%b imm=%b A=%b B=%b mw=%b res=%b br=%b j=%b jalr=%b aluop=%b  (mask %b)",
          name(op), op, f3, f7,
          got[14], got[13:11], got[10:9], got[8], got[7], got[6:5], got[4], got[3], got[2], got[1:0],
          val[14], val[13:11], val[10:9], val[8], val[7], val[6:5], val[4], val[3], val[2], val[1:0], mask);
    end
    ea = exp_alu(op, f3, f7);
    if (!ea[4] || ALUControl == ea[3:0]) pass++;
    else begin
      fail++;
      if (fail <= 15)
        $display("FAIL ALU  %-7s op=%b f3=%b f7b5=%b  got=%b exp=%b",
                 name(op), op, f3, f7, ALUControl, ea[3:0]);
    end
  endtask

  logic [6:0] ops [12] = '{7'b0110011, 7'b0010011, 7'b0000011, 7'b0100011,
                           7'b1100011, 7'b1101111, 7'b1100111, 7'b0110111,
                           7'b0010111, 7'b0000000, 7'b1111111, 7'b0001111};

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_control);
    foreach (ops[i])
      for (int f3 = 0; f3 < 8; f3++)
        for (int f7 = 0; f7 < 2; f7++)
          check(ops[i], 3'(f3), 1'(f7));
    $display("========================================");
    $display(" rv_control TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule