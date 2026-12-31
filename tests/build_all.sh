#!/bin/bash
set -e
cd "$(dirname "$0")"
mkdir -p build
TESTS="add addi and andi auipc beq bge bgeu blt bltu bne jal jalr \
       lb lbu lh lhu lui lw or ori sb sh simple sll slli slt slti \
       sltiu sltu sra srai srl srli sub sw xor xori"
for t in $TESTS; do
  riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -nostartfiles \
    -T env/link.ld -I env -I riscv-tests/isa/macros/scalar \
    riscv-tests/isa/rv32ui/$t.S -o build/$t.elf
  riscv-none-elf-objcopy -O binary build/$t.elf build/$t.bin
  od -An -tx4 -w4 -v build/$t.bin | tr -d ' ' > build/$t.mem
  n=$(wc -l < build/$t.mem)
  if [ "$n" -ge 1023 ]; then echo "WARNING: $t is $n words"; fi
  echo "built $t ($n words)"
done
