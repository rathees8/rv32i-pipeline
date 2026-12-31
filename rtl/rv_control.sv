// rv_control.sv - main decoder + ALU decoder
// ImmSrc: 000 I, 001 S, 010 B, 011 U, 100 J
// ALUSrcA: 00 rs1, 01 PC, 10 zero      
// ALUSrcB:  0 rs2, 1 imm
// ResultSrc: 00 ALU, 01 memory, 10 PC+4

module rv_control (
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic funct7b5,
    output logic reg_write,
    output logic [2:0] imm_src,
    output logic [1:0] ALUSrcA,
    output logic ALUSrcB,
    output logic MemWrite,
    output logic [1:0] ResultSrc,
    output logic Branch,
    output logic Jump,
    output logic Jalr,
    output logic [1:0] ALUOp,
    output logic [3:0] ALUControl    
);
always_comb case (opcode)
    7'b0110011 : begin               //R
        reg_write = 1'b1; 
        imm_src = 3'b101; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b0;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b10;
    end 

    7'b0010011 : begin               //I-ALU
        reg_write = 1'b1; 
        imm_src = 3'b000; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b10;
    end 

    7'b0000011 : begin               //Load
        reg_write = 1'b1; 
        imm_src = 3'b000; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b01;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b00;
    end 

    7'b0100011 : begin               //Store
        reg_write = 1'b0; 
        imm_src = 3'b001; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b1;
        MemWrite = 1'b1;
        ResultSrc = 2'b01;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b00;
    end 

    7'b1100011 : begin               //Branch
        reg_write = 1'b0; 
        imm_src = 3'b010; 
        ALUSrcA = 2'b01;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b1;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b01; //don't care
    end 

    7'b1101111 : begin               //JAL
        reg_write = 1'b1; 
        imm_src = 3'b100; 
        ALUSrcA = 2'b01;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b10;
        Branch  = 1'b0;
        Jump  = 1'b1;
        Jalr = 1'b0;
        ALUOp = 2'b01; //don't care
    end 

    7'b1100111 : begin               //JALR
        reg_write = 1'b1; 
        imm_src = 3'b000; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b10;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b1;
        ALUOp = 2'b00; 
    end

    7'b0110111 : begin               //LVI
        reg_write = 1'b1; 
        imm_src = 3'b011; 
        ALUSrcA = 2'b10;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b00; 
    end  

    7'b0010111 : begin               //AUIPC
        reg_write = 1'b1; 
        imm_src = 3'b011; 
        ALUSrcA = 2'b01;
        ALUSrcB = 1'b1;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b00; 
    end 

    default : begin               
        reg_write = 1'b0; 
        imm_src = 3'b000; 
        ALUSrcA = 2'b00;
        ALUSrcB = 1'b0;
        MemWrite = 1'b0;
        ResultSrc = 2'b00;
        Branch  = 1'b0;
        Jump  = 1'b0;
        Jalr = 1'b0;
        ALUOp = 2'b00;
    end
endcase

// ---------- ALU DECODER ----------
always_comb begin
    case (ALUOp)
        2'b00: ALUControl = 4'b0000;                             // ADD: load, store, jalr, lui, auipc
        2'b01: ALUControl = 4'b0001;                             // SUB: branch 
        2'b10: case (funct3)                                     // R-type / I-ALU: decode funct
            3'b000: ALUControl = (opcode[5] & funct7b5)          // SUB only if R-type AND bit30
                                 ? 4'b0001 : 4'b0000;            // else ADD (covers addi with negative imm)
            3'b001: ALUControl = 4'b0101;                        // SLL
            3'b010: ALUControl = 4'b1000;                        // SLT
            3'b011: ALUControl = 4'b1001;                        // SLTU
            3'b100: ALUControl = 4'b0100;                        // XOR
            3'b101: ALUControl = funct7b5 ? 4'b0111 : 4'b0110;   // SRA if bit30 (R and I), else SRL
            3'b110: ALUControl = 4'b0011;                        // OR
            3'b111: ALUControl = 4'b0010;                        // AND
            default: ALUControl = 4'b0000;
        endcase
        default: ALUControl = 4'b0000;                    
    endcase
end

endmodule