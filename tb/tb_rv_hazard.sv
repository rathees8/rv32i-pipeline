module tb_rv_hazard;
  logic [1:0] ResultSrcE, NextSrcE;
  logic [4:0] rs1D, rs2D, rdE;
  logic       StallF, StallD, FlushD, FlushE;
  int pass = 0, fail = 0;

  rv_hazard dut (.*);

  task automatic check(logic [1:0] rs, logic [4:0] r1, r2, rd, logic [1:0] ns, string tag);
    logic lw, tk;
    logic [3:0] exp, got;
    ResultSrcE = rs; rs1D = r1; rs2D = r2; rdE = rd; NextSrcE = ns;
    #1;
    lw  = (rs == 2'b01) && (rd != 0) && (rd == r1 || rd == r2);
    tk  = (ns != 2'b00);
    exp = {lw, lw, tk, lw || tk};
    got = {StallF, StallD, FlushD, FlushE};
    if (got === exp) pass++;
    else begin
      fail++;
      if (fail <= 10)
        $display("FAIL [%s] ResSrcE=%b rs1D=%0d rs2D=%0d rdE=%0d NextSrcE=%b | got SF SD FD FE=%b exp=%b",
                 tag, rs, r1, r2, rd, ns, got, exp);
    end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_hazard);

    check(2'b01, 5'd1, 5'd2, 5'd1, 2'b00, "load-use on rs1");
    check(2'b01, 5'd3, 5'd2, 5'd2, 2'b00, "load-use on rs2");
    check(2'b01, 5'd0, 5'd0, 5'd0, 2'b00, "load into x0: no stall");
    check(2'b00, 5'd1, 5'd2, 5'd1, 2'b00, "ALU instr in EX: no stall");
    check(2'b01, 5'd3, 5'd4, 5'd5, 2'b00, "load, no match: no stall");
    check(2'b00, 5'd1, 5'd2, 5'd3, 2'b01, "branch/jal taken: flush");
    check(2'b00, 5'd1, 5'd2, 5'd3, 2'b10, "jalr taken: flush");
    check(2'b00, 5'd1, 5'd2, 5'd3, 2'b00, "nothing");

    repeat (5000)
      check(2'($urandom), 5'($urandom_range(0, 7)), 5'($urandom_range(0, 7)),
            5'($urandom_range(0, 7)), 2'($urandom_range(0, 2)), "random");

    $display("========================================");
    $display(" rv_hazard TB: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display(" RESULT: ALL TESTS PASSED");
    else           $display(" RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule