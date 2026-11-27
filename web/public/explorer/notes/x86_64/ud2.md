# `ud2` -- **U**n**d**efined Instruction **2**

[UD -- Undefined Instruction](sdm/ud.md)

## Opcodes

| Opcode  | Instruction | Description                     |
| ------- | ----------- | ------------------------------- |
| `0F 0B` | `UD2`       | Raise invalid opcode exception. |

The x86_64 backend lowers the AIR instruction `trap` to this instruction
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L66393)).

## Related

- [`ud0`](ud0.md), [`ud1`](ud1.md) -- the other undefined instructions, with operands.
- [`int3`](int3.md) -- the breakpoint trap.
