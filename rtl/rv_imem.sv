// rv_imem.sv - instruction memory, WORDS x 32 bits

module rv_imem #(
    parameter MEM_FILE = "test.mem",
    parameter WORDS = 1024
)(
    input logic [31:0] PC,
    output logic [31:0] instr
);

logic [31:0] mem [0:WORDS-1];

initial begin
    $readmemh(MEM_FILE,mem);
    end

assign instr = mem[PC[$clog2(WORDS)+1:2]];

endmodule