// rv_fpga_top.sv - Tang Nano 20K board wrapper for rv_cpu_pipe
// Power-on reset: holds rst for 15 cycles after configuration


module rv_fpga_top #(
    parameter MEM_FILE = "../../tb/programs/demo.mem"
)(
    input  logic       clk,      // 27 MHz
    input  logic       S1,       // pin 88
    output logic [5:0] led       // activelow
);

logic [3:0] por_cnt = 4'd0;
logic       por_rst;

always_ff @(posedge clk)
    if (por_cnt != 4'hF) por_cnt <= por_cnt+1;       

assign por_rst = (por_cnt != 4'hF);

logic s1_a, s1_b;
always_ff @(posedge clk) begin
    s1_a <= S1;
    s1_b <= s1_a;                                
end

//Reset 
logic rst;
assign rst = por_rst || s1_b;                  

// ---------- CPU ----------
logic [5:0] leds_cpu;            // activehigh

rv_cpu_pipe #(
    .MEM_FILE(MEM_FILE),
    .WORDS(256)                                
) cpu (
    .clk (clk),
    .rst (rst),
    .leds(leds_cpu)
);

//------------LED------------
assign led = ~leds_cpu;                         

endmodule