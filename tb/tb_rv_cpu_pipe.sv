module tb_rv_cpu_pipe;
  logic clk = 0, rst;
  int pass = 0, fail = 0;

  rv_cpu_pipe #(.MEM_FILE("tb/programs/prog1.mem")) dut (.clk(clk), .rst(rst), .leds());
  always #5 clk = ~clk;

  task automatic chk(string what, logic [31:0] got, logic [31:0] exp);
    if (got === exp) pass++;
    else begin fail++; $display("FAIL %-12s got=%h exp=%h", what, got, exp); end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_cpu_pipe);
    rst = 1; repeat (2) @(posedge clk);
    rst = 0; repeat (60) @(posedge clk); #1;

    chk("x1", dut.rf.rf[1], 32'd5);
    chk("x2", dut.rf.rf[2], 32'd7);
    chk("x3", dut.rf.rf[3], 32'd12);
    chk("x4", dut.rf.rf[4], 32'd2);
    chk("x5", dut.rf.rf[5], 32'd12);
    chk("x7", dut.rf.rf[7], 32'd9);
    chk("Mem[0]", dut.dmem.mem[0], 32'd12);
    if (dut.rf.rf[6] !== 32'd1) pass++;
    else begin fail++; $display("FAIL x6 = 1: wrong-path instruction ran"); end

    $display("========================================");
    $display(" rv_cpu_pipe prog1: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display(" RESULT: ALL TESTS PASSED");
    else           $display(" RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule