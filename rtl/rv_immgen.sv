// rv_immgen.sv - immediate generator
// imm_src: 000 I-type   001 S-type   010 B-type (bit 0 = 0)
//          011 U-type (imm << 12)    100 J-type (bit 0 = 0)

module rv_immgen (
    input logic [31:0] instr,
    input logic [2:0] imm_src,
    output logic [31:0] imm_ext  
);

always_comb case (imm_src)
    3'b000 : imm_ext = {{20{instr[31]}}, instr[31:20]};
    3'b001 : imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    3'b010 : imm_ext = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
    3'b011 : imm_ext = {instr[31:12], 12'b0};
    3'b100 : imm_ext = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
    default : imm_ext = 32'b0;
endcase 
endmodule