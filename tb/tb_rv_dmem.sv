module tb_rv_dmem;
  logic        clk = 0, MemWrite;
  logic [31:0] rd2, ALUResult, ReadData;
  logic [2:0]  funct3;
  logic [7:0]  model [4096];
  int pass = 0, fail = 0;

  rv_dmem dut (.*);
  always #5 clk = ~clk;

  // ---------- store: drive at negedge, write at posedge, update model ----------
  task automatic store(logic [2:0] f3, logic [31:0] addr, logic [31:0] data);
    logic [11:0] a;
    a = addr[11:0];
    @(negedge clk);
    MemWrite = 1; funct3 = f3; ALUResult = addr; rd2 = data;
    @(posedge clk); #1;
    case (f3)
      3'b000: model[a] = data[7:0];                                        // sb
      3'b001: begin model[a] = data[7:0]; model[12'(a+1)] = data[15:8]; end // sh
      3'b010: for (int k = 0; k < 4; k++) model[12'(a+k)] = data[8*k +: 8]; // sw
      default: ;
    endcase
    MemWrite = 0;
  endtask

  // ---------- expected load value from the byte model ----------
  function automatic logic [31:0] exp_load(logic [2:0] f3, logic [31:0] addr);
    logic [11:0] a;
    logic [7:0]  b;
    logic [15:0] h;
    logic [31:0] w;
    a = addr[11:0];
    b = model[a];
    h = {model[12'(a+1)], model[a]};
    w = {model[12'(a+3)], model[12'(a+2)], model[12'(a+1)], model[a]};
    case (f3)
      3'b000:  return {{24{b[7]}},  b};   // lb
      3'b001:  return {{16{h[15]}}, h};   // lh
      3'b010:  return w;                  // lw
      3'b100:  return {24'b0, b};         // lbu
      3'b101:  return {16'b0, h};         // lhu
      default: return 32'b0;
    endcase
  endfunction

  // ---------- load: combinational read, no clock edge ----------
  task automatic load(logic [2:0] f3, logic [31:0] addr, string tag);
    logic [31:0] exp;
    @(negedge clk);
    MemWrite = 0; funct3 = f3; ALUResult = addr;
    #1;
    exp = exp_load(f3, addr);
    if (ReadData === exp) pass++;
    else begin
      fail++;
      if (fail <= 15)
        $display("FAIL [%s] f3=%b addr=%h got=%h exp=%h", tag, f3, addr, ReadData, exp);
    end
  endtask

  // aligned address for a given access size, random upper bits (must be ignored)
  function automatic logic [31:0] rand_addr(logic [2:0] f3);
    logic [31:0] base, upper;
    base  = 32'($urandom_range(0, 1023) * 4);
    upper = $urandom & 32'hFFFF_F000;
    case (f3[1:0])
      2'b00:   return upper | base | 32'($urandom_range(0, 3));       // byte
      2'b01:   return upper | base | 32'(2 * $urandom_range(0, 1));   // half
      default: return upper | base;                                    // word
    endcase
  endfunction

  initial begin
    $dumpfile(`FST_PATH);
    $dumpvars(0, tb_rv_dmem);
    MemWrite = 0; funct3 = 0; ALUResult = 0; rd2 = 0;

    // 1. initialise every word with sw
    for (int i = 0; i < 1024; i++) store(3'b010, 32'(i * 4), $urandom);

    // 2. directed: word 0x807F1234 at 0x100, read every way
    store(3'b010, 32'h100, 32'h807F_1234);
    load(3'b010, 32'h100, "lw");
    load(3'b000, 32'h100, "lb off0");    load(3'b000, 32'h101, "lb off1");
    load(3'b000, 32'h102, "lb off2");    load(3'b000, 32'h103, "lb off3 neg");
    load(3'b100, 32'h103, "lbu off3");   load(3'b100, 32'h100, "lbu off0");
    load(3'b001, 32'h100, "lh lower");   load(3'b001, 32'h102, "lh upper neg");
    load(3'b101, 32'h102, "lhu upper");  load(3'b101, 32'h100, "lhu lower");

    // 3. sb / sh must change only their own bytes
    store(3'b000, 32'h101, 32'hFFFF_FFAB);  load(3'b010, 32'h100, "after sb off1");
    store(3'b000, 32'h103, 32'h0000_0011);  load(3'b010, 32'h100, "after sb off3");
    store(3'b001, 32'h102, 32'h1234_BEEF);  load(3'b010, 32'h100, "after sh upper");
    store(3'b001, 32'h100, 32'h0000_CAFE);  load(3'b010, 32'h100, "after sh lower");

    // 4. MemWrite = 0 must not write
    @(negedge clk);
    MemWrite = 0; funct3 = 3'b010; ALUResult = 32'h100; rd2 = 32'hDEAD_BEEF;
    @(posedge clk); #1;
    load(3'b010, 32'h100, "no write when MemWrite=0");

    // 5. random mix of all 8 load/store types
    repeat (6000) begin
      logic [2:0] f3;
      if ($urandom_range(0, 1) == 1) begin
        case ($urandom_range(0, 2))
          0: f3 = 3'b000; 1: f3 = 3'b001; default: f3 = 3'b010;
        endcase
        store(f3, rand_addr(f3), $urandom);
      end else begin
        case ($urandom_range(0, 4))
          0: f3 = 3'b000; 1: f3 = 3'b001; 2: f3 = 3'b010; 3: f3 = 3'b100; default: f3 = 3'b101;
        endcase
        load(f3, rand_addr(f3), "random");
      end
    end

    $display("========================================");
    $display(" rv_dmem TB: %0d passed, %0d failed", pass, fail);
    $display(fail == 0 ? " RESULT: ALL TESTS PASSED" : " RESULT: FAILURES FOUND");
    $display("========================================");
    $finish;
  end
endmodule