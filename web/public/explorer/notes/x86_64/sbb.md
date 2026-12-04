# `sbb` -- Integer **S**u**b**traction With **B**orrow

[SBB -- Integer Subtraction With Borrow](sdm/sbb.md)

## Opcodes

| Opcode             | Instruction        | Description                                                     |
| ------------------ | ------------------ | --------------------------------------------------------------- |
| `1C ib`            | `SBB AL, imm8`     | Subtract with borrow imm8 from AL.                              |
| `1D iw`            | `SBB AX, imm16`    | Subtract with borrow imm16 from AX.                             |
| `1D id`            | `SBB EAX, imm32`   | Subtract with borrow imm32 from EAX.                            |
| `REX.W + 1D id`    | `SBB RAX, imm32`   | Subtract with borrow sign-extended imm.32 to 64-bits from RAX.  |
| `80 /3 ib`         | `SBB r/m8, imm8`   | Subtract with borrow imm8 from r/m8.                            |
| `81 /3 iw`         | `SBB r/m16, imm16` | Subtract with borrow imm16 from r/m16.                          |
| `81 /3 id`         | `SBB r/m32, imm32` | Subtract with borrow imm32 from r/m32.                          |
| `REX.W + 81 /3 id` | `SBB r/m64, imm32` | Subtract with borrow sign-extended imm32 to 64-bits from r/m64. |
| `83 /3 ib`         | `SBB r/m16, imm8`  | Subtract with borrow sign-extended imm8 from r/m16.             |
| `83 /3 ib`         | `SBB r/m32, imm8`  | Subtract with borrow sign-extended imm8 from r/m32.             |
| `REX.W + 83 /3 ib` | `SBB r/m64, imm8`  | Subtract with borrow sign-extended imm8 from r/m64.             |
| `18 /r`            | `SBB r/m8, r8`     | Subtract with borrow r8 from r/m8.                              |
| `19 /r`            | `SBB r/m16, r16`   | Subtract with borrow r16 from r/m16.                            |
| `19 /r`            | `SBB r/m32, r32`   | Subtract with borrow r32 from r/m32.                            |
| `REX.W + 19 /r`    | `SBB r/m64, r64`   | Subtract with borrow r64 from r/m64.                            |
| `1A /r`            | `SBB r8, r/m8`     | Subtract with borrow r/m8 from r8.                              |
| `1B /r`            | `SBB r16, r/m16`   | Subtract with borrow r/m16 from r16.                            |
| `1B /r`            | `SBB r32, r/m32`   | Subtract with borrow r/m32 from r32.                            |
| `REX.W + 1B /r`    | `SBB r64, r/m64`   | Subtract with borrow r/m64 from r64.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

The SDM adds: "The SBB instruction is usually executed as part of a multibyte or multiword
subtraction in which a SUB instruction is followed by a SBB instruction."

For `0x1610 - 0x0320` with the operands in `ax` and `cx`, `sub al, cl` subtracts the low bytes and
`sbb ah, ch` subtracts the high bytes and the borrow:

```
                     ah     al
ax = 0x1610        0x16   0x10
cx = 0x0320        0x03   0x20
            ------------------
sub al, cl                0xf0    CF = 1
sbb ah, ch         0x12           0x16 - 0x03 - CF
```

0x10 - 0x20 borrows, which leaves 0xf0 in `al` and 1 in CF; SBB subtracts that borrow from the high
bytes, so `ax` contains the whole difference, 0x12f0.

## Related

- [`sub`](sub.md) -- subtracts the source operand alone.
- [`adc`](adc.md) -- adds with the carry flag.
