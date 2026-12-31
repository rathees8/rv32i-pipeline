# demo.S — 6-bit binary counter on the Tang Nano 20K LEDs (SIMULATION version: tiny delay)
#
# Registers:
#   x5 = counter (shown on LEDs)
#   x6 = LED address (0x1000)
#   x7 = delay countdown
#
# Delay: 1 iteration = addi + bne + 2 flushed = 4 cycles
#        27,000,000 * 0.25 / 4 = 1,687,500 iterations
#        1,687,500 / 4096 = 412  ->  lui x7, 412  (~0.25 s per count)

    .text
    .globl _start
_start:
    lui  x6, 1             # x6 = 1 << 12 = 0x1000 (LED address)
    addi x5, x0, 0         # counter = 0

loop:
    sw   x5, 0(x6)         # show counter on the LEDs

    addi x7, x0, 3         # SIM: tiny delay so the waveform is short
delay:
    addi x7, x7, -1        # d = d - 1
    bne  x7, x0, delay     # until d == 0 (jump to delay, NOT loop)

    addi x5, x5, 1         # count = count + 1
    j    loop              # repeat forever