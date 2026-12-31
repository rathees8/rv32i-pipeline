module tb_rv_pc;
  logic        clk = 0, rst, en = 1;
  logic [31:0] PCNext, PC;
  int pass = 0, fail = 0;

  rv_pc dut (.*);
  always #5 clk = ~clk;

  task automatic check(logic [31:0] exp, string tag);
    if (PC === exp) pass++;
    else begin
      fail++;
      if (fail <= 10) $display("FAIL [%s] PC=%h exp=%h", tag, PC, exp);
    end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_pc);

    // 1. reset forces 0, even with garbage on PCNext
    rst = 1; PCNext = 32'hDEAD_BEEF;
    @(posedge clk); #1 check(32'h0, "reset");
    @(posedge clk); #1 check(32'h0, "reset held");

    // 2. release reset → loads PCNext on the next edge
    rst = 0; PCNext = 32'h4;
    @(posedge clk); #1 check(32'h4, "first load");

    // 3. PC must NOT change between edges
    PCNext = 32'h8;
    #2 check(32'h4, "holds between edges");
    @(posedge clk); #1 check(32'h8, "second load");

    // 4. random sequence of next-PC values (sequential, branch, jump)
    repeat (500) begin
      logic [31:0] v;
      v = $urandom;
      PCNext = v;
      @(posedge clk); #1 check(v, "random load");
    end

    // 5. reset in the middle of running
    rst = 1; PCNext = 32'h1234;
    @(posedge clk); #1 check(32'h0, "mid-run reset");
    rst = 0;
    @(posedge clk); #1 check(32'h1234, "resume after reset");

    // 6. enable = 0 must hold the PC
    en = 1; PCNext = 32'h40;
    @(posedge clk); #1 check(32'h40, "load before hold");
    en = 0; PCNext = 32'h80;
    @(posedge clk); #1 check(32'h40, "hold when en=0");
    @(posedge clk); #1 check(32'h40, "still held");
    en = 1;
    @(posedge clk); #1 check(32'h80, "resume when en=1");

    $display("========================================");
    $display(" rv_pc TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule