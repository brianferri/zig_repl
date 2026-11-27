# `test` -- Logical Compare

[TEST -- Logical Compare](sdm/test.md)

## Opcodes

| Opcode             | Instruction         | Description                                                                        |
| ------------------ | ------------------- | ---------------------------------------------------------------------------------- |
| `A8 ib`            | `TEST AL, imm8`     | AND imm8 with AL; set SF, ZF, PF according to result.                              |
| `A9 iw`            | `TEST AX, imm16`    | AND imm16 with AX; set SF, ZF, PF according to result.                             |
| `A9 id`            | `TEST EAX, imm32`   | AND imm32 with EAX; set SF, ZF, PF according to result.                            |
| `REX.W + A9 id`    | `TEST RAX, imm32`   | AND imm32 sign-extended to 64-bits with RAX; set SF, ZF, PF according to result.   |
| `F6 /0 ib`         | `TEST r/m8, imm8`   | AND imm8 with r/m8; set SF, ZF, PF according to result.                            |
| `F7 /0 iw`         | `TEST r/m16, imm16` | AND imm16 with r/m16; set SF, ZF, PF according to result.                          |
| `F7 /0 id`         | `TEST r/m32, imm32` | AND imm32 with r/m32; set SF, ZF, PF according to result.                          |
| `REX.W + F7 /0 id` | `TEST r/m64, imm32` | AND imm32 sign-extended to 64-bits with r/m64; set SF, ZF, PF according to result. |
| `84 /r`            | `TEST r/m8, r8`     | AND r8 with r/m8; set SF, ZF, PF according to result.                              |
| `85 /r`            | `TEST r/m16, r16`   | AND r16 with r/m16; set SF, ZF, PF according to result.                            |
| `85 /r`            | `TEST r/m32, r32`   | AND r32 with r/m32; set SF, ZF, PF according to result.                            |
| `REX.W + 85 /r`    | `TEST r/m64, r64`   | AND r64 with r/m64; set SF, ZF, PF according to result.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

The SDM names it Logical Compare and doesn't spell out the mnemonic.

For `test al, bl` with `al = 0x9c` and `bl = 0x03`, the AND it computes and the flags it leaves:

```
bit              7   6   5   4   3   2   1   0
al = 0x9c        1   0   0   1   1   1   0   0
bl = 0x03        0   0   0   0   0   0   1   1
          ------------------------------------
al AND bl        0   0   0   0   0   0   0   0

flag             CF   ZF   SF   OF   PF
after test        0    1    0    0    1
```

Bits 1 and 0 of `al` are both clear, so the AND is 0 and ZF=1; `al` keeps its value, and a `je`
after it jumps.

## Related

- [`and`](and.md) -- the same AND, keeping the result.
- [`cmp`](cmp.md) -- compares with a subtraction.
- [`ptest`](ptest.md) -- the logical compare of vector registers.
