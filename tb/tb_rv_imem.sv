module tb_rv_imem;
  logic [31:0] PC, instr;
  int pass = 0, fail = 0;

  // path is relative to where the simulation runs (your make directory)
  rv_imem #(.MEM_FILE("tb/programs/imem_test.mem")) dut (.*);

  task automatic check(logic [31:0] pc, logic [31:0] exp, string tag);
    PC = pc; #1;                          // no clock: combinational read
    if (instr === exp) pass++;
    else begin
      fail++;
      if (fail <= 10) $display("FAIL [%s] PC=%h instr=%h exp=%h", tag, pc, instr, exp);
    end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_imem);
    #1;                                   // let $readmemh finish

    for (int i = 0; i < 1024; i++) begin
      logic [31:0] exp;
      exp = 32'hA500_0000 + i;
      check(32'(i * 4),              exp, "word-aligned");
      check(32'(i * 4 + 1),          exp, "PC[1:0]=01 ignored");
      check(32'(i * 4 + 2),          exp, "PC[1:0]=10 ignored");
      check(32'(i * 4 + 3),          exp, "PC[1:0]=11 ignored");
      check(32'(32'h1000 + i * 4),   exp, "PC[31:12] ignored");
    end

    $display("========================================");
    $display(" rv_imem TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule