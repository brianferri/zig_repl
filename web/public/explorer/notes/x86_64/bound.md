# `bound` -- Check Array Index Against **Bound**s

[BOUND -- Check Array Index Against Bounds](sdm/bound.md)

## Opcodes

| Opcode  | Instruction         | Description                                                      |
| ------- | ------------------- | ---------------------------------------------------------------- |
| `62 /r` | `BOUND r16, m16&16` | Check if r16 (array index) is within bounds specified by m16&16. |
| `62 /r` | `BOUND r32, m32&32` | Check if r32 (array index) is within bounds specified by m32&32. |

The SDM marks both forms invalid in 64-bit mode.

## Related

- [`into`](into.md) -- raises the overflow exception when OF is set.
- [`cmp`](cmp.md) -- compares and leaves the decision to a jump.
