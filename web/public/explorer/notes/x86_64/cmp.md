# `cmp` -- **C**o**mp**are Two Operands

[CMP -- Compare Two Operands](sdm/cmp.md)

## Opcodes

| Opcode             | Instruction        | Description                                        |
| ------------------ | ------------------ | -------------------------------------------------- |
| `3C ib`            | `CMP AL, imm8`     | Compare imm8 with AL.                              |
| `3D iw`            | `CMP AX, imm16`    | Compare imm16 with AX.                             |
| `3D id`            | `CMP EAX, imm32`   | Compare imm32 with EAX.                            |
| `REX.W + 3D id`    | `CMP RAX, imm32`   | Compare imm32 sign-extended to 64-bits with RAX.   |
| `80 /7 ib`         | `CMP r/m8, imm8`   | Compare imm8 with r/m8.                            |
| `81 /7 iw`         | `CMP r/m16, imm16` | Compare imm16 with r/m16.                          |
| `81 /7 id`         | `CMP r/m32, imm32` | Compare imm32 with r/m32.                          |
| `REX.W + 81 /7 id` | `CMP r/m64, imm32` | Compare imm32 sign-extended to 64-bits with r/m64. |
| `83 /7 ib`         | `CMP r/m16, imm8`  | Compare imm8 with r/m16.                           |
| `83 /7 ib`         | `CMP r/m32, imm8`  | Compare imm8 with r/m32.                           |
| `REX.W + 83 /7 ib` | `CMP r/m64, imm8`  | Compare imm8 with r/m64.                           |
| `38 /r`            | `CMP r/m8, r8`     | Compare r8 with r/m8.                              |
| `39 /r`            | `CMP r/m16, r16`   | Compare r16 with r/m16.                            |
| `39 /r`            | `CMP r/m32, r32`   | Compare r32 with r/m32.                            |
| `REX.W + 39 /r`    | `CMP r/m64,r64`    | Compare r64 with r/m64.                            |
| `3A /r`            | `CMP r8, r/m8`     | Compare r/m8 with r8.                              |
| `3B /r`            | `CMP r16, r/m16`   | Compare r/m16 with r16.                            |
| `3B /r`            | `CMP r32, r/m32`   | Compare r/m32 with r32.                            |
| `REX.W + 3B /r`    | `CMP r64, r/m64`   | Compare r/m64 with r64.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

It computes [`sub`](sub.md)'s subtraction and stores only the flags. The entry says the
conditions the Jcc, CMOVcc and SETcc instructions test are based on the results of a CMP.

For `cmp al, bl` with `al = 0x9c` and `bl = 0x32`, the difference it computes and the flags it
leaves:

```
                   binary     hex   unsigned   signed
al              1001 1100    0x9c        156     -100
bl              0011 0010    0x32         50       50
             ----------------------------------------
al - bl         0110 1010    0x6a        106      106
true difference                          106     -150

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    1
```

The unsigned conditions read CF and ZF, the signed ones SF, OF and ZF. Here CF=0 says `al >= bl` as
unsigned bytes, 156 >= 50, and SF != OF says `al < bl` as signed bytes, -100 < 50.

## Related

- [`sub`](sub.md) -- the same subtraction, storing the result.
- [`test`](test.md) -- compares with an AND.
- [`cmps`](cmps.md) -- compares two operands in memory.
- [`jb`](jb.md), [`jl`](jl.md), [`je`](je.md) -- jump on the flags it sets.
- [`cmova`](cmova.md), [`seta`](seta.md) -- move or set a byte on the flags it sets.
