# RV32I 5-stage pipelined CPU
 
A 32-bit RISC-V (RV32I) CPU in SystemVerilog with a classic 5-stage pipeline, full hazard handling, and a demo running on a Sipeed Tang Nano 20K FPGA. It passes the official `riscv-tests` rv32ui suite (38/38).
 
| | |
|---|---|
| ISA | RV32I base integer (no FENCE.I, no CSRs, no interrupts) |
| Pipeline | IF, ID, EX, MEM, WB |
| Hazards | Forwarding MEM→EX and WB→EX, 1-cycle load-use stall, branches and jumps resolved in EX (2-instruction flush) |
| Memories | Harvard: separate instruction and data memories, size set by the `WORDS` parameter |
| Verification | Unit testbenches for every module, program-level tests, `riscv-tests` rv32ui 38/38 |
| FPGA | Tang Nano 20K (Gowin GW2AR-18C) at 27 MHz, LEDs driven by a memory-mapped register |
 
A single-cycle version (`rtl/rv_cpu_single.sv`) is included as the reference design the pipeline was built from.
 
## Repository layout
 
| Path | Contents |
|---|---|
| `rtl/` | CPU modules, the pipeline top `rv_cpu_pipe.sv` and the board wrapper `rv_fpga_top.sv` |
| `tb/` | Testbenches (`tb_<design>.sv`) |
| `tb/programs/` | Test and demo programs (`.S` source, `.mem` hex for `$readmemh`) |
| `filelists/` | Verilator file lists, one per testbench |
| `tests/` | Minimal environment and scripts to run `riscv-tests` |
| `fpga/tangnano20k/` | Pin constraints for the Tang Nano 20K |
 
## Modules
 
| Module | Role |
|---|---|
| `rv_pc` | Program counter with reset and enable (stall) |
| `rv_imem` | Instruction memory, async read, loaded from `MEM_FILE` |
| `rv_regfile` | 32×32 register file, x0 hard-wired to 0, optional write-first bypass |
| `rv_control` | Main decoder (9 opcodes) and ALU decoder |
| `rv_immgen` | I, S, B, U and J immediates |
| `rv_alu` | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| `rv_branch` | Branch comparison and next-PC select (PC+4, PC+imm, rs1+imm) |
| `rv_dmem` | Data memory with byte, half-word and word stores and sign/zero-extended loads |
| `rv_forward` | Forwarding unit (MEM has priority over WB) |
| `rv_hazard` | Load-use stall and branch flush control |
| `rv_cpu_pipe` | 5-stage pipeline top, memory-mapped LED register at `0x1000` |
| `rv_fpga_top` | Board wrapper: power-on reset, 2-FF button synchronizer, active-low LEDs, `WORDS=256` |
 
## Getting started
 
### 1. Clone
 
```bash
git clone --recurse-submodules https://github.com/<your-username>/rv32i-pipeline.git
cd rv32i-pipeline
```
 
`--recurse-submodules` also fetches `riscv-tests`. If you cloned without it, run `git submodule update --init`.
 
### 2. Install the tools
 
| Tool | Needed for | How |
|---|---|---|
| Verilator 5.x | All simulations | [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases) (includes GTKWave and openFPGALoader), or build Verilator from source. Many distro packages are still 4.x, which lacks `--timing` |
| C++ compiler, make, lz4 and zlib headers | Building the simulator | Ubuntu/Debian: `sudo apt install build-essential liblz4-dev zlib1g-dev`<br>Fedora: `sudo dnf install gcc-c++ make lz4-devel zlib-devel` |
| RISC-V GCC (`riscv-none-elf-`) | Only to re-assemble programs or build `riscv-tests` | e.g. the xPack `riscv-none-elf-gcc`. The `.mem` files are already in the repo |
| Gowin EDA, openFPGALoader | Only the FPGA demo | See the FPGA section below |
 
With OSS CAD Suite, run `source <path>/oss-cad-suite/environment` in each new terminal.
 
### 3. Run a simulation
 
```bash
make sim  DESIGN=rv_pipe_prog2    # pipeline running a 70-instruction test program: 28 checks
make sim  DESIGN=rv_led_test      # memory-mapped LED register
make sim  DESIGN=rv_demo          # demo program on a 256-word CPU
make wave DESIGN=rv_pipe_prog2    # open the waveform
```
 
`DESIGN` picks `tb/tb_<DESIGN>.sv` with the file list `filelists/<DESIGN>.f`. Unit tests use the module name, e.g. `make sim DESIGN=rv_alu`.
 
## riscv-tests
 
```bash
./tests/build_all.sh              # assembles the rv32ui tests (needs the RISC-V GCC)
make sim DESIGN=rv_riscv_tests    # builds the test runner
./tests/run_all.sh                # runs them: 38/38 pass
```
 
The custom environment in `tests/env/` replaces the standard one: each test writes its pass/fail code to address `0xFFC`, which the testbench polls. `fence_i` and `ma_data` are excluded (not supported by this core).
 
## FPGA demo (Tang Nano 20K)
 
The demo program `tb/programs/demo.S` shows a 6-bit binary counter on the board LEDs, about 4 counts per second. Holding button S1 resets the CPU.
 
| Port | Pin |
|---|---|
| `clk` (27 MHz) | 4 |
| `S1` (reset button) | 88 |
| `led[0]`–`led[5]` | 15–20 |
 
Build with Gowin EDA (Education edition):
 
1. `make prog P=demo` to assemble the program.
2. Create a Gowin project in `fpga/tangnano20k/` (so `cpu.gprj` sits in that folder) for `GW2AR-LV18QN88C8/I7`, device version C, and enable SystemVerilog 2017.
3. Add `rtl/*.sv` except `rv_cpu_single.sv`, plus `fpga/tangnano20k/cpu.cst`, and set the top module to `rv_fpga_top`. `MEM_FILE` in `rv_fpga_top` defaults to `../../tb/programs/demo.mem`, relative to the project folder.
4. Run Synthesize and Place & Route. The program is built into the bitstream, so any change to `demo.mem` needs both steps again.
5. Program the board: `openFPGALoader -b tangnano20k impl/pnr/<project>.fs` (add `-f` to write flash).
 
Programs must fit in 256 words and use addresses `0x000`–`0x3FF` for data. A store to `0x1000` sets the LEDs (low 6 bits, 1 = on).
 
### Resource use
 
| Resource | Used |
|---|---|
| Logic (LUT + ALU) | 1,502 / 20,736 |
| Registers | 545 / 15,552 |
| BSRAM | 6 / 46 |
| Max frequency | TBD (target 27 MHz) |
 
Rewriting the data memory with a byte-write mask let Gowin map it to block RAM, cutting logic from 15,292 to 1,502 and registers from 8,737 to 545.
 
## Possible extensions
 
M extension (multiply/divide), Zicsr performance counters, a UART with a bootloader, and branch prediction.
 
## License
 
MIT
 

