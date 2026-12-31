    .text
    .globl _start
_start:
    lui  x6, 1          # x6 = 0x1000  (LED address)
    addi x5, x0, 42     # 0b101010
    sw   x5, 0(x6)      # LEDs = 101010
    addi x7, x0, 123
    sw   x7, 0(x0)      # mem[0] = 123
    lw   x8, 0(x0)      # x8 = 123
    addi x9, x0, 21     # 0b010101
    sw   x9, 0(x6)      # LEDs = 010101  (must NOT touch mem[0])
    lw   x10, 0(x0)     # x10 must still be 123
done:
    j    done