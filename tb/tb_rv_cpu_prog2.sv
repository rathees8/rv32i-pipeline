module tb_rv_cpu_prog2;
  logic clk = 0, rst;
  int pass = 0, fail = 0;

  rv_cpu_single #(.MEM_FILE("tb/programs/prog2.mem")) dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;

  task automatic chk(string what, logic [31:0] got, logic [31:0] exp);
    if (got === exp) pass++;
    else begin fail++; $display("FAIL %-24s got=%h exp=%h", what, got, exp); end
  endtask

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_cpu_prog2);
    rst = 1; repeat (2) @(posedge clk);
    rst = 0; repeat (150) @(posedge clk); #1;

    chk("x3  sll",   dut.rf.rf[3],  32'hFFFF_FFC0);
    chk("x4  srl",   dut.rf.rf[4],  32'h1FFF_FFFF);
    chk("x5  sra",   dut.rf.rf[5],  32'hFFFF_FFFF);
    chk("x6  slli",  dut.rf.rf[6],  32'h0000_0030);
    chk("x7  srli",  dut.rf.rf[7],  32'h0000_000F);
    chk("x8  srai",  dut.rf.rf[8],  32'hFFFF_FFFC);
    chk("x9  slt",   dut.rf.rf[9],  32'd1);
    chk("x10 sltu",  dut.rf.rf[10], 32'd0);
    chk("x11 slti",  dut.rf.rf[11], 32'd1);
    chk("x12 sltiu", dut.rf.rf[12], 32'd1);
    chk("x13 xor",   dut.rf.rf[13], 32'hFFFF_FFFB);
    chk("x14 or",    dut.rf.rf[14], 32'hFFFF_FFFB);
    chk("x15 and",   dut.rf.rf[15], 32'h0000_0000);
    chk("x16 xori",  dut.rf.rf[16], 32'hFFFF_FFFC);
    chk("x17 ori",   dut.rf.rf[17], 32'h0000_0073);
    chk("x18 andi",  dut.rf.rf[18], 32'h0000_00F0);
    chk("x19 lui",   dut.rf.rf[19], 32'h1234_5000);
    chk("x20 auipc", dut.rf.rf[20], 32'h0000_004C);
    chk("x22 branches passed (12)", dut.rf.rf[22], 32'd12);
    chk("x23 jal link",   dut.rf.rf[23], 32'h0000_00D0);
    chk("x24 auipc",      dut.rf.rf[24], 32'h0000_00D4);
    chk("x25 jalr link",  dut.rf.rf[25], 32'h0000_00DC);
    chk("x28 lb",    dut.rf.rf[28], 32'hFFFF_FF80);
    chk("x29 lbu",   dut.rf.rf[29], 32'h0000_0080);
    chk("x30 lh",    dut.rf.rf[30], 32'hFFFF_807F);
    chk("x31 lhu",   dut.rf.rf[31], 32'h0000_807F);
    chk("x21 lw after sb/sh", dut.rf.rf[21],     32'h0030_0334);
    chk("Mem[0x200]",         dut.dmem.mem[128], 32'h0030_0334);
    chk("PC parked at done",  dut.PC,            32'h0000_010C);

    $display("========================================");
    $display(" rv_cpu_single prog2: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display(" RESULT: ALL TESTS PASSED");
    else           $display(" RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule