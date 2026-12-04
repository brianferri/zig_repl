# `mov` -- **Mov**e

[MOV -- Move](sdm/mov.md)

[MOV -- Move to/from Control Registers](sdm/mov_cr.md)

[MOV -- Move to/from Debug Registers](sdm/mov_dr.md)

## Opcodes

From MOV -- Move:

| Opcode              | Instruction             | Description                                                |
| ------------------- | ----------------------- | ---------------------------------------------------------- |
| `88 /r`             | `MOV r/m8, r8`          | Move r8 to r/m8.                                           |
| `89 /r`             | `MOV r/m16, r16`        | Move r16 to r/m16.                                         |
| `89 /r`             | `MOV r/m32, r32`        | Move r32 to r/m32.                                         |
| `REX.W + 89 /r`     | `MOV r/m64, r64`        | Move r64 to r/m64.                                         |
| `8A /r`             | `MOV r8, r/m8`          | Move r/m8 to r8.                                           |
| `8B /r`             | `MOV r16, r/m16`        | Move r/m16 to r16.                                         |
| `8B /r`             | `MOV r32, r/m32`        | Move r/m32 to r32.                                         |
| `REX.W + 8B /r`     | `MOV r64, r/m64`        | Move r/m64 to r64.                                         |
| `8C /r`             | `MOV r/m16, Sreg`       | Move segment register to r/m16.                            |
| `8C /r`             | `MOV r16/r32/m16, Sreg` | Move zero extended 16-bit segment register to r16/r32/m16. |
| `REX.W + 8C /r`     | `MOV r64/m16, Sreg`     | Move zero extended 16-bit segment register to r64/m16.     |
| `8E /r`             | `MOV Sreg, r/m16`       | Move r/m16 to segment register.                            |
| `REX.W + 8E /r`     | `MOV Sreg, r/m64`       | Move lower 16 bits of r/m64 to segment register.           |
| `A0`                | `MOV AL, moffs8`        | Move byte at (seg:offset) to AL.                           |
| `REX.W + A0`        | `MOV AL, moffs8`        | Move byte at (offset) to AL.                               |
| `A1`                | `MOV AX, moffs16`       | Move word at (seg:offset) to AX.                           |
| `A1`                | `MOV EAX, moffs32`      | Move doubleword at (seg:offset) to EAX.                    |
| `REX.W + A1`        | `MOV RAX, moffs64`      | Move quadword at (offset) to RAX.                          |
| `A2`                | `MOV moffs8, AL`        | Move AL to (seg:offset).                                   |
| `REX.W + A2`        | `MOV moffs8, AL`        | Move AL to (offset).                                       |
| `A3`                | `MOV moffs16, AX`       | Move AX to (seg:offset).                                   |
| `A3`                | `MOV moffs32, EAX`      | Move EAX to (seg:offset).                                  |
| `REX.W + A3`        | `MOV moffs64, RAX`      | Move RAX to (offset).                                      |
| `B0+ rb ib`         | `MOV r8, imm8`          | Move imm8 to r8.                                           |
| `B8+ rw iw`         | `MOV r16, imm16`        | Move imm16 to r16.                                         |
| `B8+ rd id`         | `MOV r32, imm32`        | Move imm32 to r32.                                         |
| `REX.W + B8+ rd io` | `MOV r64, imm64`        | Move imm64 to r64.                                         |
| `C6 /0 ib`          | `MOV r/m8, imm8`        | Move imm8 to r/m8.                                         |
| `C7 /0 iw`          | `MOV r/m16, imm16`      | Move imm16 to r/m16.                                       |
| `C7 /0 id`          | `MOV r/m32, imm32`      | Move imm32 to r/m32.                                       |
| `REX.W + C7 /0 id`  | `MOV r/m64, imm32`      | Move imm32 sign extended to 64-bits to r/m64.              |

> 1. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

> 2. In 32-bit mode, the assembler may insert the 16-bit operand-size prefix with this instruction
> (see the following "Description" section for further information).

> 3. The moffs8, moffs16, moffs32, and moffs64 operands specify a simple offset relative to the
> segment base, where 8, 16, 32, and 64 refer to the size of the data. The address-size attribute
> of the instruction determines the size of the offset, either 16, 32, or 64 bits.

In the SDM, note 1 marks the 8-bit register operands (`r8` and `r/m8`, and the `moffs8` of
`REX.W + A2`), note 2 marks the `Sreg` operands and the `r/m16` and `r/m64` moved into one, and
note 3 marks the `moffs` operands of the other rows.

From MOV -- Move to/from Control Registers:

| Opcode             | Instruction        | Description                            |
| ------------------ | ------------------ | -------------------------------------- |
| `0F 20/r`          | `MOV r32, CR0-CR7` | Move control register to r32.          |
| `0F 20/r`          | `MOV r64, CR0-CR7` | Move extended control register to r64. |
| `REX.R + 0F 20 /0` | `MOV r64, CR8`     | Move extended CR8 to r64.              |
| `0F 22 /r`         | `MOV CR0-CR7, r32` | Move r32 to control register.          |
| `0F 22 /r`         | `MOV CR0-CR7, r64` | Move r64 to extended control register. |
| `REX.R + 0F 22 /0` | `MOV CR8, r64`     | Move r64 to extended CR8.              |

> MOV CR* instructions, except for MOV CR8, are serializing instructions. MOV CR8 is not
> architecturally defined as a serializing instruction. For more information, see Chapter 11 in
> the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3A.

The two `CR8` rows carry that note in the SDM.

From MOV -- Move to/from Debug Registers:

| Opcode     | Instruction        | Description                          |
| ---------- | ------------------ | ------------------------------------ |
| `0F 21/r`  | `MOV r32, DR0-DR7` | Move debug register to r32.          |
| `0F 21/r`  | `MOV r64, DR0-DR7` | Move extended debug register to r64. |
| `0F 23 /r` | `MOV DR0-DR7, r32` | Move r32 to debug register.          |
| `0F 23 /r` | `MOV DR0-DR7, r64` | Move r64 to extended debug register. |

## Related

- [`movzx`](movzx.md), [`movsx`](movsx.md) -- move a smaller operand, zero or sign extending it.
- [`movbe`](movbe.md) -- moves with the byte order reversed.
- [`cmova`](cmova.md) -- moves only when a condition is met, one of the `cmovcc` family.
- [`xchg`](xchg.md) -- swaps the two operands.
- [`lea`](lea.md) -- stores the address of its source operand.
- [`push`](push.md), [`pop`](pop.md) -- move to and from the top of the stack.
