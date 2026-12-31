# Usage:
#   make sim  DESIGN=rv_pipe_prog2    # build + run tb_<DESIGN> (file list: filelists/<DESIGN>.f)
#   make wave DESIGN=rv_pipe_prog2    # open the waveform
#   make prog P=demo                  # assemble tb/programs/<P>.S -> tb/programs/<P>.mem
#   make clean

DESIGN ?= rv_alu
P      ?= demo
OUT    := build/$(DESIGN)
CROSS  ?= riscv-none-elf-

.PHONY: sim wave prog clean

sim:
	mkdir -p $(OUT)
	verilator --binary --trace-fst --trace-structs --timing --sv --timescale 1ns/1ps \
	  --trace-max-array 1024 \
	  --top-module tb_$(DESIGN) \
	  -Mdir $(OUT)/obj_dir \
	  "-DFST_PATH=\"$(abspath $(OUT))/$(DESIGN).fst\"" \
	  -f filelists/$(DESIGN).f
	$(OUT)/obj_dir/Vtb_$(DESIGN)

wave:
	gtkwave $(OUT)/$(DESIGN).fst &

prog:
	mkdir -p build
	$(CROSS)as -march=rv32i tb/programs/$(P).S -o build/$(P).o
	$(CROSS)objcopy -O binary build/$(P).o build/$(P).bin
	od -An -tx4 -w4 -v build/$(P).bin | tr -d ' ' > tb/programs/$(P).mem
	@echo "tb/programs/$(P).mem: $$(wc -l < tb/programs/$(P).mem) words"

clean:
	rm -rf build
