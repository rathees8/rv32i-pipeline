`timescale 1ns/1ps
module tb_rv_led_test;
  logic clk = 0, rst = 1;
  logic [5:0] leds;
  always #5 clk = ~clk;

  rv_cpu_pipe #(.MEM_FILE("tb/programs/led_test.mem")) dut (
    .clk(clk), .rst(rst), .leds(leds)
  );

  int errors = 0;
  bit saw42  = 0;
  always @(posedge clk) if (leds == 6'd42) saw42 <= 1;

  task automatic check(input string name, input logic [31:0] got, input logic [31:0] exp);
    if (got !== exp) begin
      $display("FAIL %s: got %0d, expected %0d", name, got, exp);
      errors++;
    end else
      $display("PASS %s = %0d", name, got);
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_led_test);
    repeat (2) @(posedge clk);
    rst = 0;
    repeat (60) @(posedge clk);

    check("LEDs showed 42 (101010)",     {31'b0, saw42},  1);
    check("final LEDs = 21 (010101)",    {26'b0, leds},   21);
    check("x8  = lw mem[0]",             dut.rf.rf[8],    123);
    check("x10 = mem[0] after LED store", dut.rf.rf[10],  123);
    check("dmem.mem[0] not corrupted",   dut.dmem.mem[0], 123);

    if (errors == 0) $display("ALL 5 PASSED");
    else             $display("%0d FAILED", errors);
    $finish;
  end
endmodule