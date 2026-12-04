# `or` -- Logical Inclusive **OR**

[OR -- Logical Inclusive OR](sdm/or.md)

## Opcodes

| Opcode             | Instruction       | Description                     |
| ------------------ | ----------------- | ------------------------------- |
| `0C ib`            | `OR AL, imm8`     | AL OR imm8.                     |
| `0D iw`            | `OR AX, imm16`    | AX OR imm16.                    |
| `0D id`            | `OR EAX, imm32`   | EAX OR imm32.                   |
| `REX.W + 0D id`    | `OR RAX, imm32`   | RAX OR imm32 (sign-extended).   |
| `80 /1 ib`         | `OR r/m8, imm8`   | r/m8 OR imm8.                   |
| `81 /1 iw`         | `OR r/m16, imm16` | r/m16 OR imm16.                 |
| `81 /1 id`         | `OR r/m32, imm32` | r/m32 OR imm32.                 |
| `REX.W + 81 /1 id` | `OR r/m64, imm32` | r/m64 OR imm32 (sign-extended). |
| `83 /1 ib`         | `OR r/m16, imm8`  | r/m16 OR imm8 (sign-extended).  |
| `83 /1 ib`         | `OR r/m32, imm8`  | r/m32 OR imm8 (sign-extended).  |
| `REX.W + 83 /1 ib` | `OR r/m64, imm8`  | r/m64 OR imm8 (sign-extended).  |
| `08 /r`            | `OR r/m8, r8`     | r/m8 OR r8.                     |
| `09 /r`            | `OR r/m16, r16`   | r/m16 OR r16.                   |
| `09 /r`            | `OR r/m32, r32`   | r/m32 OR r32.                   |
| `REX.W + 09 /r`    | `OR r/m64, r64`   | r/m64 OR r64.                   |
| `0A /r`            | `OR r8, r/m8`     | r8 OR r/m8.                     |
| `0B /r`            | `OR r16, r/m16`   | r16 OR r/m16.                   |
| `0B /r`            | `OR r32, r/m32`   | r32 OR r/m32.                   |
| `REX.W + 0B /r`    | `OR r64, r/m64`   | r64 OR r/m64.                   |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

Each result bit is 1 when either operand's bit is, as with `|`:

```zig
@as(u8, 0b1100) | 0b1010 == 0b1110
```

## Related

- [`and`](and.md) -- returns the bits set in both operands.
- [`xor`](xor.md) -- returns the bits set in exactly one operand.
- [`not`](not.md) -- flips every bit.
- [`por`](por.md), [`orps`](orps.md), [`orpd`](orpd.md) -- the OR of SSE registers.
