module tb_rv_regfile;
  logic        clk = 0, we3;
  logic [4:0]  a1, a2, a3;
  logic [31:0] wd3, rd1, rd2;
  logic [31:0] model [32];
  int pass = 0, fail = 0;

  rv_regfile dut (.*);
  always #5 clk = ~clk;

  // expected read value (includes x0 rule + same-cycle bypass)
  function automatic logic [31:0] exp_read(logic [4:0] ra);
    if (ra == 5'd0)            return 32'd0;
    if (we3 && a3 == ra)       return wd3;
    return model[ra];
  endfunction

  // apply inputs at negedge, check before posedge, update model at posedge
  task automatic cycle(logic we, logic [4:0] r1, r2, wa, logic [31:0] wd, string tag);
    logic [31:0] e1, e2;
    @(negedge clk);
    we3 = we; a1 = r1; a2 = r2; a3 = wa; wd3 = wd;
    #1;
    e1 = exp_read(r1);
    e2 = exp_read(r2);
    if (rd1 === e1 && rd2 === e2) pass++;
    else begin
      fail++;
      if (fail <= 10)
        $display("FAIL [%s] a1=%0d rd1=%h exp=%h | a2=%0d rd2=%h exp=%h | we3=%b a3=%0d wd3=%h",
                 tag, r1, rd1, e1, r2, rd2, e2, we, wa, wd);
    end
    @(posedge clk);
    if (we && wa != 5'd0) model[wa] = wd;
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_regfile);
    model[0] = 32'd0;

    // 1. write every register x1..x31
    for (int i = 1; i < 32; i++)
      cycle(1'b1, 5'd0, 5'd0, 5'(i), 32'hA000_0000 + i, "init write");

    // 2. read them all back (both ports, different regs)
    for (int i = 0; i < 32; i++)
      cycle(1'b0, 5'(i), 5'(31 - i), 5'd0, 32'd0, "readback");

    // 3. writing x0 must be ignored
    cycle(1'b1, 5'd0, 5'd0, 5'd0, 32'hFFFF_FFFF, "x0 write");
    cycle(1'b0, 5'd0, 5'd0, 5'd0, 32'd0,         "x0 read");

    // 4. we3 = 0 must not write
    cycle(1'b0, 5'd5, 5'd5, 5'd5, 32'h1234_5678, "we3=0");
    cycle(1'b0, 5'd5, 5'd5, 5'd0, 32'd0,         "we3=0 check");

    // 5. same-cycle bypass
    cycle(1'b1, 5'd7,  5'd8,  5'd7,  32'hCAFE_0007, "bypass rd1");
    cycle(1'b1, 5'd8,  5'd9,  5'd9,  32'hCAFE_0009, "bypass rd2");
    cycle(1'b1, 5'd10, 5'd10, 5'd10, 32'hBEEF_0010, "bypass both");
    cycle(1'b1, 5'd0,  5'd0,  5'd0,  32'h5555_5555, "no bypass on x0");

    // 6. random
    repeat (3000)
      cycle(1'($urandom), 5'($urandom), 5'($urandom), 5'($urandom), $urandom, "random");

    $display("========================================");
    $display(" rv_regfile TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule