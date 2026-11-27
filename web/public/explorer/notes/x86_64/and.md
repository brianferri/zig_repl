# `and` -- Logical **AND**

[AND -- Logical AND](sdm/and.md)

## Opcodes

| Opcode             | Instruction        | Description                               |
| ------------------ | ------------------ | ----------------------------------------- |
| `24 ib`            | `AND AL, imm8`     | AL AND imm8.                              |
| `25 iw`            | `AND AX, imm16`    | AX AND imm16.                             |
| `25 id`            | `AND EAX, imm32`   | EAX AND imm32.                            |
| `REX.W + 25 id`    | `AND RAX, imm32`   | RAX AND imm32 sign-extended to 64-bits.   |
| `80 /4 ib`         | `AND r/m8, imm8`   | r/m8 AND imm8.                            |
| `81 /4 iw`         | `AND r/m16, imm16` | r/m16 AND imm16.                          |
| `81 /4 id`         | `AND r/m32, imm32` | r/m32 AND imm32.                          |
| `REX.W + 81 /4 id` | `AND r/m64, imm32` | r/m64 AND imm32 sign extended to 64-bits. |
| `83 /4 ib`         | `AND r/m16, imm8`  | r/m16 AND imm8 (sign-extended).           |
| `83 /4 ib`         | `AND r/m32, imm8`  | r/m32 AND imm8 (sign-extended).           |
| `REX.W + 83 /4 ib` | `AND r/m64, imm8`  | r/m64 AND imm8 (sign-extended).           |
| `20 /r`            | `AND r/m8, r8`     | r/m8 AND r8.                              |
| `21 /r`            | `AND r/m16, r16`   | r/m16 AND r16.                            |
| `21 /r`            | `AND r/m32, r32`   | r/m32 AND r32.                            |
| `REX.W + 21 /r`    | `AND r/m64, r64`   | r/m64 AND r64.                            |
| `22 /r`            | `AND r8, r/m8`     | r8 AND r/m8.                              |
| `23 /r`            | `AND r16, r/m16`   | r16 AND r/m16.                            |
| `23 /r`            | `AND r32, r/m32`   | r32 AND r/m32.                            |
| `REX.W + 23 /r`    | `AND r64, r/m64`   | r64 AND r/m64.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

## Related

- [`or`](or.md), [`xor`](xor.md) -- the other bitwise operations.
- [`test`](test.md) -- ANDs and stores only the flags.
- [`andn`](andn.md) -- ANDs with the complement of the first source.
- [`pand`](pand.md), [`andps`](andps.md) -- AND vector registers.
