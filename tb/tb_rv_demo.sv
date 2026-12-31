`timescale 1ns/1ps
// tb_rv_demo.sv — runs demo_sim.mem (tiny delay) on rv_cpu_pipe with WORDS=256
// and checks that the LEDs count 1, 2, 3, ... (each change = previous + 1)
module tb_rv_demo;
  logic clk = 0, rst = 1;
  logic [5:0] leds;
  always #5 clk = ~clk;

  rv_cpu_pipe #(
    .MEM_FILE("tb/programs/demo_sim.mem"),
    .WORDS(256)                     // same size as on the FPGA
  ) dut (
    .clk(clk), .rst(rst), .leds(leds)
  );

  int changes = 0, errors = 0;
  logic [5:0] prev;

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_demo);
    repeat (2) @(posedge clk);
    rst  = 0;
    prev = 6'd0;

    repeat (600) begin
      @(posedge clk);
      if (leds !== prev) begin
        if (leds !== prev + 6'd1) begin
          $display("FAIL: LEDs jumped %0d -> %0d", prev, leds);
          errors++;
        end else
          $display("LEDs = %0d (%06b)", leds, leds);
        prev = leds;
        changes++;
      end
    end

    if (changes < 10) begin
      $display("FAIL: only %0d LED changes in 600 cycles", changes);
      errors++;
    end

    if (errors == 0) $display("ALL PASSED (%0d increments)", changes);
    else             $display("%0d FAILED", errors);
    $finish;
  end
endmodule