module tb_rv_branch;
  logic        Branch, Jump, Jalr;
  logic [31:0] rd1, rd2;
  logic [2:0]  funct3;
  logic [1:0]  NextSrc;
  int pass = 0, fail = 0;

  rv_branch dut (.*);

  function automatic logic ref_take(logic [2:0] f3, logic [31:0] a, b);
    case (f3)
      3'b000:  return a == b;                       // beq
      3'b001:  return a != b;                       // bne
      3'b100:  return $signed(a) <  $signed(b);     // blt
      3'b101:  return $signed(a) >= $signed(b);     // bge
      3'b110:  return a <  b;                       // bltu
      3'b111:  return a >= b;                       // bgeu
      default: return 1'b0;
    endcase
  endfunction

  function automatic logic [1:0] ref_next(logic br, j, jr, t);
    if (jr)           return 2'b10;   // JALR
    else if (j)       return 2'b01;   // JAL
    else if (br && t) return 2'b01;   // branch taken
    else              return 2'b00;   // PC + 4
  endfunction

  task automatic check(logic [2:0] ctl, logic [2:0] f3, logic [31:0] a, b);
    logic [1:0] exp;
    {Branch, Jump, Jalr} = ctl;
    funct3 = f3; rd1 = a; rd2 = b;
    #1;
    exp = ref_next(ctl[2], ctl[1], ctl[0], ref_take(f3, a, b));
    if (NextSrc == exp) pass++;
    else begin
      fail++;
      if (fail <= 15)
        $display("FAIL B=%b J=%b Jalr=%b f3=%b rd1=%h rd2=%h | got=%b exp=%b",
                 ctl[2], ctl[1], ctl[0], f3, a, b, NextSrc, exp);
    end
  endtask

  // {Branch, Jump, Jalr}: normal instr, branch, jal, jalr
  logic [2:0]  ctls [4] = '{3'b000, 3'b100, 3'b010, 3'b001};
  logic [31:0] vals [8] = '{32'h0000_0000, 32'h0000_0001, 32'hFFFF_FFFF, 32'h7FFF_FFFF,
                            32'h8000_0000, 32'h0000_0005, 32'hFFFF_FFFB, 32'h1234_5678};

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_branch);

    // directed: every control combo × funct3 × edge-value pair
    foreach (ctls[c])
      for (int f3 = 0; f3 < 8; f3++)
        foreach (vals[i])
          foreach (vals[k])
            check(ctls[c], 3'(f3), vals[i], vals[k]);

    // random (1 in 4 with equal operands, to hit beq/bge/bgeu equality)
    repeat (4000) begin
      logic [31:0] a, b;
      a = $urandom;
      b = ($urandom_range(0, 3) == 0) ? a : $urandom;
      check(ctls[$urandom_range(0, 3)], 3'($urandom_range(0, 7)), a, b);
    end

    $display("========================================");
    $display(" rv_branch TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule