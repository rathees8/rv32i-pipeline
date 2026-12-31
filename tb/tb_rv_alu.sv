// tb/rv_alu_tb.sv
module tb_rv_alu;
  logic [31:0] a, b, result;
  logic [3:0]  alu_control;
  logic        zero;
  int pass = 0, fail = 0;

  rv_alu dut (.*);

  // ---------- reference model ----------
  function automatic logic [31:0] ref_alu(logic [31:0] x, y, logic [3:0] op);
    case (op)
      4'b0000: return x + y;
      4'b0001: return x - y;
      4'b0010: return x & y;
      4'b0011: return x | y;
      4'b0100: return x ^ y;
      4'b0101: return x << y[4:0];
      4'b0110: return x >> y[4:0];
      4'b0111: return $signed(x) >>> y[4:0];
      4'b1000: return {31'b0, $signed(x) < $signed(y)};
      4'b1001: return {31'b0, x < y};
      default: return 32'b0;
    endcase
  endfunction

  // ---------- one check ----------
  task automatic check(logic [31:0] x, y, logic [3:0] op);
    logic [31:0] exp;
    a = x; b = y; alu_control = op;
    #1;
    exp = ref_alu(x, y, op);
    if (result === exp && zero === (exp == 32'b0)) pass++;
    else begin
      fail++;
      if (fail <= 10)
        $display("FAIL op=%b a=%h b=%h | got=%h exp=%h | zero=%b",
                 op, x, y, result, exp, zero);
    end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars();

    // ---------- directed corner cases (all 10 ops + 1 invalid) ----------
    for (int op = 0; op <= 10; op++) begin
      check(32'h0000_0000, 32'h0000_0000, 4'(op)); // zeros
      check(32'hFFFF_FFFF, 32'h0000_0001, 4'(op)); // -1 vs 1 (signed vs unsigned)
      check(32'h0000_0001, 32'hFFFF_FFFF, 4'(op)); // 1 vs -1
      check(32'h7FFF_FFFF, 32'h0000_0001, 4'(op)); // signed overflow
      check(32'h8000_0000, 32'h7FFF_FFFF, 4'(op)); // min vs max
      check(32'h8000_0000, 32'h0000_001F, 4'(op)); // shift by 31
      check(32'h8000_0000, 32'h0000_0020, 4'(op)); // shift uses only b[4:0] → by 0
      check(32'h1234_5678, 32'h1234_5678, 4'(op)); // equal → SUB = 0
      check(32'hDEAD_BEEF, 32'h0000_0004, 4'(op)); // general
    end

    // ---------- random ----------
    repeat (5000)
      check($urandom, $urandom, 4'($urandom_range(0, 9)));

    // ---------- summary ----------
    $display("========================================");
    $display(" rv_alu TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule