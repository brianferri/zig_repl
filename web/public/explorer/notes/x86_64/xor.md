# `xor` -- Logical E**x**clusive **OR**

[XOR -- Logical Exclusive OR](sdm/xor.md)

## Opcodes

| Opcode             | Instruction        | Description                      |
| ------------------ | ------------------ | -------------------------------- |
| `34 ib`            | `XOR AL, imm8`     | AL XOR imm8.                     |
| `35 iw`            | `XOR AX, imm16`    | AX XOR imm16.                    |
| `35 id`            | `XOR EAX, imm32`   | EAX XOR imm32.                   |
| `REX.W + 35 id`    | `XOR RAX, imm32`   | RAX XOR imm32 (sign-extended).   |
| `80 /6 ib`         | `XOR r/m8, imm8`   | r/m8 XOR imm8.                   |
| `81 /6 iw`         | `XOR r/m16, imm16` | r/m16 XOR imm16.                 |
| `81 /6 id`         | `XOR r/m32, imm32` | r/m32 XOR imm32.                 |
| `REX.W + 81 /6 id` | `XOR r/m64, imm32` | r/m64 XOR imm32 (sign-extended). |
| `83 /6 ib`         | `XOR r/m16, imm8`  | r/m16 XOR imm8 (sign-extended).  |
| `83 /6 ib`         | `XOR r/m32, imm8`  | r/m32 XOR imm8 (sign-extended).  |
| `REX.W + 83 /6 ib` | `XOR r/m64, imm8`  | r/m64 XOR imm8 (sign-extended).  |
| `30 /r`            | `XOR r/m8, r8`     | r/m8 XOR r8.                     |
| `31 /r`            | `XOR r/m16, r16`   | r/m16 XOR r16.                   |
| `31 /r`            | `XOR r/m32, r32`   | r/m32 XOR r32.                   |
| `REX.W + 31 /r`    | `XOR r/m64, r64`   | r/m64 XOR r64.                   |
| `32 /r`            | `XOR r8, r/m8`     | r8 XOR r/m8.                     |
| `33 /r`            | `XOR r16, r/m16`   | r16 XOR r/m16.                   |
| `33 /r`            | `XOR r32, r/m32`   | r32 XOR r/m32.                   |
| `REX.W + 33 /r`    | `XOR r64, r/m64`   | r64 XOR r/m64.                   |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

A register XORed with itself becomes 0. The x86_64 backend sets a register to zero by XORing its
32-bit form with itself
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L178507)).

## Related

- [`or`](or.md), [`and`](and.md) -- the other bitwise logical operations.
- [`not`](not.md) -- inverts every bit.
- [`pxor`](pxor.md), [`xorps`](xorps.md), [`xorpd`](xorpd.md) -- XOR of vector registers.
