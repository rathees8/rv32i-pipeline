// rv_dmem.sv - data memory, WORDS x 32 bits
// Write is clocked and Read is combinational

module rv_dmem #(
    parameter WORDS = 1024
)(
    input logic MemWrite,
    input logic [31:0] rd2, ALUResult,
    input logic [2:0] funct3,
    input logic clk,
    output logic [31:0] ReadData
);

logic [31:0] mem [0:WORDS-1];

logic [31:0] word, wdata;

logic [$clog2(WORDS)-1:0] addr;
assign addr = ALUResult[$clog2(WORDS)+1:2];

assign word = mem[addr];

logic [3:0] mask;

always_comb begin 
    if (MemWrite) begin
    case (funct3)
        3'b000 : begin                         
            case (ALUResult[1:0])
                2'b00 : mask = 4'b0001;
                2'b01 : mask = 4'b0010;
                2'b10 : mask = 4'b0100;
                2'b11 : mask = 4'b1000;
            endcase
        end

        3'b001 : begin
            case (ALUResult[1:0])
                2'b00 : mask = 4'b0011;
                2'b10 : mask = 4'b1100;
                default : mask = 4'b0000;
            endcase
        end

        3'b010 : begin
            if (ALUResult[1:0]==2'b00) mask = 4'b1111;
            else mask = 4'b0000;
        end

        default : mask = 4'b0000;
    endcase
    end
    else mask = 4'b0000;
end

always_comb begin
    case (funct3)
        3'b000: wdata = {4{rd2[7:0]}};
        3'b001: wdata = {2{rd2[15:0]}};
        default: wdata = rd2;
    endcase
end

always_ff @(posedge clk) begin
    if (mask[0]) mem[addr][7:0]   <= wdata[7:0];
    if (mask[1]) mem[addr][15:8]  <= wdata[15:8];
    if (mask[2]) mem[addr][23:16] <= wdata[23:16];
    if (mask[3]) mem[addr][31:24] <= wdata[31:24];
end


always_comb begin 
    ReadData = 32'b0;
    case (funct3)
        3'b000 : begin                         
            case (ALUResult[1:0])
                2'b00 : ReadData = {{24{word[7]}}, {word[7:0]}};
                2'b01 : ReadData = {{24{word[15]}}, {word[15:8]}};
                2'b10 : ReadData = {{24{word[23]}}, {word[23:16]}};
                2'b11 : ReadData = {{24{word[31]}}, {word[31:24]}};
            endcase
        end

        3'b001 : begin
            case (ALUResult[1:0])
                2'b00 : ReadData = {{16{word[15]}}, {word[15:0]}};
                2'b10 : ReadData = {{16{word[31]}}, {word[31:16]}};
                default : ;
            endcase
        end

        3'b010 : begin
            if (ALUResult[1:0]==2'b00) ReadData = word;
            else ;
        end

        3'b100 : begin
            case (ALUResult[1:0])
                2'b00 : ReadData = {{24{1'b0}}, {word[7:0]}};
                2'b01 : ReadData = {{24{1'b0}}, {word[15:8]}};
                2'b10 : ReadData = {{24{1'b0}}, {word[23:16]}};
                2'b11 : ReadData = {{24{1'b0}}, {word[31:24]}};
                default : ;
            endcase
        end

        3'b101 : begin
            case (ALUResult[1:0])
                2'b00 : ReadData = {{16{1'b0}}, {word[15:0]}};
                2'b10 : ReadData = {{16{1'b0}}, {word[31:16]}};
                default : ;
            endcase
        end

        default : ;
        
    endcase
end
endmodule