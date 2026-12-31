#ifndef _ENV_MYCPU_H
#define _ENV_MYCPU_H
#define RVTEST_RV32U  .macro init; .endm
#define RVTEST_RV64U  RVTEST_RV32U
#define TESTNUM       gp
#define TOHOST        0xFFC
#define RVTEST_CODE_BEGIN  .text; .globl _start; _start: li TESTNUM, 0;
#define RVTEST_CODE_END
#define RVTEST_PASS  li t0, TOHOST; li t1, 1; sw t1, 0(t0); 1: j 1b;
#define RVTEST_FAIL  li t0, TOHOST; slli t1, TESTNUM, 1; ori t1, t1, 1; sw t1, 0(t0); 1: j 1b;
#define RVTEST_DATA_BEGIN  .data; .align 4;
#define RVTEST_DATA_END
#endif
