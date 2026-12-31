module tb_rv_cpu_single;
  logic clk = 0, rst;
  int pass = 0, fail = 0;

  rv_cpu_single #(.MEM_FILE("tb/programs/prog1.mem")) dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;

  task automatic check_reg(int r, logic [31:0] exp);
    if (dut.rf.rf[r] === exp) pass++;
    else begin fail++; $display("FAIL x%0d = %h, expected %h", r, dut.rf.rf[r], exp); end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_cpu_single);

    rst = 1; repeat (2) @(posedge clk);
    rst = 0;
    repeat (20) @(posedge clk);
    #1;

    check_reg(1, 32'd5);
    check_reg(2, 32'd7);
    check_reg(3, 32'd12);
    check_reg(4, 32'd2);
    check_reg(5, 32'd12);
    check_reg(7, 32'd9);
    if (dut.rf.rf[6] !== 32'd1) pass++; else begin fail++; $display("FAIL x6 = 1: branch not taken"); end
    if (dut.dmem.mem[0] === 32'd12) pass++; else begin fail++; $display("FAIL Mem[0] = %h, expected 12", dut.dmem.mem[0]); end
    if (dut.PC === 32'h24) pass++; else begin fail++; $display("FAIL PC = %h, expected 24", dut.PC); end

    $display("========================================");
    $display(" rv_cpu_single prog1: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule