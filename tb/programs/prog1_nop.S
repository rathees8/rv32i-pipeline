.globl _start
_start:
    addi x1, x0, 5
    addi x2, x0, 7
    nop
    nop
    add  x3, x1, x2      # x3 = 12
    sub  x4, x2, x1      # x4 = 2
    nop
    nop
    sw   x3, 0(x0)       # Mem[0] = 12
    lw   x5, 0(x0)       # x5 = 12
    nop
    nop
    beq  x3, x5, skip    # taken
    nop
    nop
    addi x6, x0, 1       # must NOT run
skip:
    addi x7, x0, 9       # x7 = 9
done:
    jal  x0, done
    nop
    nop
