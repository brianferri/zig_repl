# `ud0` -- **U**n**d**efined Instruction **0**

[UD -- Undefined Instruction](sdm/ud.md)

## Opcodes

| Opcode     | Instruction      | Description                     |
| ---------- | ---------------- | ------------------------------- |
| `0F FF /r` | `UD0 r32, r/m32` | Raise invalid opcode exception. |

> Some processors decode the UD0 instruction without a ModR/M byte. As a result, those processors
> would deliver an invalid-opcode exception instead of a fault on instruction fetch when the
> instruction with a ModR/M byte (and any implied bytes) would cross a page or segment boundary.

The SDM carries that note on this row.

## Related

- [`ud1`](ud1.md), [`ud2`](ud2.md) -- the other undefined instructions.
