# `pause` -- **Pause**, the Spin Loop Hint

[PAUSE -- Spin Loop Hint](sdm/pause.md)

## Opcodes

| Opcode  | Instruction | Description                                                           |
| ------- | ----------- | --------------------------------------------------------------------- |
| `F3 90` | `PAUSE`     | Gives hint to processor that improves performance of spin-wait loops. |

The mnemonic is the plain word; the SDM's title calls the instruction a Spin Loop Hint.

On x86, Zig's
[`std.atomic.spinLoopHint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/atomic.zig#L357)
is this instruction, written as inline assembly.

## Related

- [`tpause`](tpause.md) -- pauses until a time-stamp counter deadline.
- [`nop`](nop.md) -- what PAUSE operates like on processors before the Pentium 4.
