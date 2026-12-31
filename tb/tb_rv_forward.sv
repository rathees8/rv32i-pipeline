module tb_rv_forward;
  logic [4:0] rs1E, rs2E, rdM, rdW;
  logic       RegWriteM, RegWriteW;
  logic [1:0] ForwardAE, ForwardBE;
  int pass = 0, fail = 0;

  rv_forward dut (.*);

  // reference model, YOUR encoding: 01 = MEM, 10 = WB, 00 = none
  function automatic logic [1:0] ref_fwd(logic [4:0] rs, rdm, rdw, logic wm, ww);
    if (wm && rdm != 0 && rs == rdm)      return 2'b01;
    else if (ww && rdw != 0 && rs == rdw) return 2'b10;
    else                                  return 2'b00;
  endfunction

  task automatic check(logic [4:0] a, b, m, w, logic wm, ww, string tag);
    logic [1:0] ea, eb;
    rs1E = a; rs2E = b; rdM = m; rdW = w; RegWriteM = wm; RegWriteW = ww;
    #1;
    ea = ref_fwd(a, m, w, wm, ww);
    eb = ref_fwd(b, m, w, wm, ww);
    if (ForwardAE === ea && ForwardBE === eb) pass++;
    else begin
      fail++;
      if (fail <= 10)
        $display("FAIL [%s] rs1=%0d rs2=%0d rdM=%0d(we=%b) rdW=%0d(we=%b) | A got=%b exp=%b | B got=%b exp=%b",
                 tag, a, b, m, wm, w, ww, ForwardAE, ea, ForwardBE, eb);
    end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_forward);

    // directed
    check(5'd1, 5'd2, 5'd1, 5'd9, 1, 1, "A from MEM");
    check(5'd1, 5'd2, 5'd9, 5'd2, 1, 1, "B from WB");
    check(5'd1, 5'd1, 5'd1, 5'd1, 1, 1, "MEM beats WB");
    check(5'd1, 5'd2, 5'd1, 5'd1, 0, 1, "MEM not writing -> WB");
    check(5'd0, 5'd0, 5'd0, 5'd0, 1, 1, "never forward x0");
    check(5'd3, 5'd4, 5'd3, 5'd4, 0, 0, "no writes -> none");
    check(5'd5, 5'd6, 5'd7, 5'd8, 1, 1, "no match -> none");

    // random (registers drawn from a small range so matches happen often)
    repeat (5000)
      check(5'($urandom_range(0, 7)), 5'($urandom_range(0, 7)),
            5'($urandom_range(0, 7)), 5'($urandom_range(0, 7)),
            1'($urandom), 1'($urandom), "random");

    $display("========================================");
    $display(" rv_forward TB: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display(" RESULT: ALL TESTS PASSED");
    else           $display(" RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule