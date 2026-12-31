module tb_rv_immgen;
  logic [31:0] instr, imm_ext;
  logic [2:0]  imm_src;
  int pass = 0, fail = 0;

  rv_immgen dut (.*);

  task automatic check(logic [31:0] ins, logic [2:0] src, logic [31:0] exp, string tag);
    instr = ins; imm_src = src; #1;
    if (imm_ext === exp) pass++;
    else begin
      fail++;
      if (fail <= 10)
        $display("FAIL [%s] instr=%h got=%h exp=%h", tag, ins, imm_ext, exp);
    end
  endtask

  // encode imm into each format (other bits = random junk), then check decode
  task automatic test_all(logic [31:0] imm, logic [31:0] r);
    logic [31:0] ins;
    // I-type
    ins = {imm[11:0], r[19:0]};
    check(ins, 3'b000, {{20{imm[11]}}, imm[11:0]}, "I");
    // S-type
    ins = {imm[11:5], r[24:12], imm[4:0], r[6:0]};
    check(ins, 3'b001, {{20{imm[11]}}, imm[11:0]}, "S");
    // B-type
    ins = {imm[12], imm[10:5], r[24:12], imm[4:1], imm[11], r[6:0]};
    check(ins, 3'b010, {{19{imm[12]}}, imm[12:1], 1'b0}, "B");
    // U-type
    ins = {imm[31:12], r[11:0]};
    check(ins, 3'b011, {imm[31:12], 12'b0}, "U");
    // J-type
    ins = {imm[20], imm[10:1], imm[11], imm[19:12], r[11:0]};
    check(ins, 3'b100, {{11{imm[20]}}, imm[20:1], 1'b0}, "J");
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_immgen);

    // directed: zero, all-ones (-1), alternating bits, max/min
    test_all(32'h0000_0000, $urandom);
    test_all(32'hFFFF_FFFF, $urandom);
    test_all(32'h5555_5555, $urandom);
    test_all(32'hAAAA_AAAA, $urandom);
    test_all(32'h7FFF_FFFF, $urandom);
    test_all(32'h8000_0000, $urandom);
    test_all(32'h0000_0800, $urandom);   // I/S sign bit only
    test_all(32'h0000_1000, $urandom);   // B sign bit only
    test_all(32'h0010_0000, $urandom);   // J sign bit only

    // random
    repeat (2000) test_all($urandom, $urandom);

    $display("========================================");
    $display(" rv_immgen TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule