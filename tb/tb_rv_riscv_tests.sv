module tb_rv_riscv_tests;
  logic  clk = 0, rst;
  string test;
  int    cycles;
  logic [31:0] tohost;

  rv_cpu_pipe #(.MEM_FILE("tb/programs/prog1.mem")) dut (.clk(clk), .rst(rst), .leds());
  always #5 clk = ~clk;

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_riscv_tests);
    if (!$value$plusargs("TEST=%s", test)) test = "tests/build/add.mem";

    rst = 1;
    #1;
    $readmemh(test, dut.imem.mem);
    $readmemh(test, dut.dmem.mem);
    repeat (3) @(posedge clk);
    rst = 0;

    tohost = 0;
    for (cycles = 0; cycles < 20000; cycles++) begin
      @(posedge clk); #1;
      tohost = dut.dmem.mem[1023];
      if (tohost != 0) break;
    end

    if (tohost == 32'd1)  $display("PASS     %s  (%0d cycles)", test, cycles);
    else if (tohost[0])   $display("FAIL     %s  at test #%0d", test, tohost >> 1);
    else                  $display("TIMEOUT  %s", test);
    $finish;
  end
endmodule
