# `jmp` -- **J**u**mp**

[JMP -- Jump](sdm/jmp.md)

## Opcodes

| Opcode        | Instruction    | Description                                                                                   |
| ------------- | -------------- | --------------------------------------------------------------------------------------------- |
| `EB cb`       | `JMP rel8`     | Jump short, RIP = RIP + 8-bit displacement sign extended to 64-bits.                          |
| `E9 cw`       | `JMP rel16`    | Jump near, relative, displacement relative to next instruction. Not supported in 64-bit mode. |
| `E9 cd`       | `JMP rel32`    | Jump near, relative, RIP = RIP + 32-bit displacement sign extended to 64-bits.                |
| `FF /4`       | `JMP r/m16`    | Jump near, absolute indirect, address = zero-extended r/m16. Not supported in 64-bit mode.    |
| `FF /4`       | `JMP r/m32`    | Jump near, absolute indirect, address given in r/m32. Not supported in 64-bit mode.           |
| `FF /4`       | `JMP r/m64`    | Jump near, absolute indirect, RIP = 64-Bit offset from register or memory.                    |
| `EA cd`       | `JMP ptr16:16` | Jump far, absolute, address given in operand.                                                 |
| `EA cp`       | `JMP ptr16:32` | Jump far, absolute, address given in operand.                                                 |
| `FF /5`       | `JMP m16:16`   | Jump far, absolute indirect, address given in m16:16.                                         |
| `FF /5`       | `JMP m16:32`   | Jump far, absolute indirect, address given in m16:32.                                         |
| `REX.W FF /5` | `JMP m16:64`   | Jump far, absolute indirect, address given in m16:64.                                         |

## Related

- [`call`](call.md) -- jumps and records where to return.
- [`jb`](jb.md), [`je`](je.md), [`jl`](jl.md) -- jump only when a condition is met.
- [`loop`](loop.md) -- jumps while a counter isn't 0.
- [`endbr64`](endbr64.md) -- terminates an indirect branch when CET tracks them.
