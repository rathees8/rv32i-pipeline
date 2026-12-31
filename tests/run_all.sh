#!/bin/bash
cd "$(dirname "$0")/.."
BIN=build/rv_riscv_tests/obj_dir/Vtb_rv_riscv_tests
pass=0; fail=0
for f in tests/build/*.mem; do
  out=$($BIN +TEST=$f | grep -E "^(PASS|FAIL|TIMEOUT)")
  echo "$out"
  if [[ "$out" == PASS* ]]; then pass=$((pass+1)); else fail=$((fail+1)); fi
done
echo "========================================"
echo " riscv-tests rv32ui: $pass passed, $fail failed"
echo "========================================"
