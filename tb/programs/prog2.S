.globl _start
_start:
    addi  x1,  x0, -8
    addi  x2,  x0, 3
    sll   x3,  x1, x2
    srl   x4,  x1, x2
    sra   x5,  x1, x2
    slli  x6,  x2, 4
    srli  x7,  x1, 28
    srai  x8,  x1, 1
    slt   x9,  x1, x2
    sltu  x10, x1, x2
    slti  x11, x1, -7
    sltiu x12, x2, 4
    xor   x13, x1, x2
    or    x14, x1, x2
    and   x15, x1, x2
    xori  x16, x2, -1
    ori   x17, x2, 0x70
    andi  x18, x1, 0xF0
    lui   x19, 0x12345
    auipc x20, 0

    addi  x22, x0, 0
    beq   x2, x2, b1
    jal   x0, fail
b1: addi  x22, x22, 1
    bne   x1, x2, b2
    jal   x0, fail
b2: addi  x22, x22, 1
    blt   x1, x2, b3
    jal   x0, fail
b3: addi  x22, x22, 1
    bge   x2, x1, b4
    jal   x0, fail
b4: addi  x22, x22, 1
    bltu  x2, x1, b5
    jal   x0, fail
b5: addi  x22, x22, 1
    bgeu  x1, x2, b6
    jal   x0, fail
b6: addi  x22, x22, 1
    beq   x1, x2, fail
    addi  x22, x22, 1
    bne   x2, x2, fail
    addi  x22, x22, 1
    blt   x2, x1, fail
    addi  x22, x22, 1
    bge   x1, x2, fail
    addi  x22, x22, 1
    bltu  x1, x2, fail
    addi  x22, x22, 1
    bgeu  x2, x1, fail
    addi  x22, x22, 1

    jal   x23, j1
    jal   x0, fail
j1: auipc x24, 0
    jalr  x25, 13(x24)
    jal   x0, fail

    addi  x26, x0, 0x200
    lui   x27, 0x807F1
    addi  x27, x27, 0x234
    sw    x27, 0(x26)
    lb    x28, 3(x26)
    lbu   x29, 3(x26)
    lh    x30, 2(x26)
    lhu   x31, 2(x26)
    sb    x2,  1(x26)
    sh    x6,  2(x26)
    lw    x21, 0(x26)
done:
    jal   x0, done
fail:
    addi  x22, x0, -1
1:  jal   x0, 1b
