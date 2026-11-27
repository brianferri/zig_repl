# `pminuw` -- **P**acked **Min**imum of **U**nsigned **W**ord Integers

[PMINUB/PMINUW -- Minimum of Packed Unsigned Integers](sdm/pminub.md)

## Opcodes

| Opcode          | Instruction              | CPUID  | Description                                                                                          |
| --------------- | ------------------------ | ------ | ---------------------------------------------------------------------------------------------------- |
| `66 0F 38 3A/r` | `PMINUW xmm1, xmm2/m128` | SSE4_1 | Compare packed unsigned word integers in xmm2/m128 and xmm1 and store packed minimum values in xmm1. |

The SDM's Appendix B calls it Minimum of Packed Unsigned Word Integers (Table B-35, Volume 2D, page
B-67).

`@min` on vectors of `u16` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46890)
lowers it to this instruction:

```zig
@min(@as(@Vector(4, u16), .{ 0xffff, 1, 0, 5 }), @as(@Vector(4, u16), @splat(2)))
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                  5       0       1   65535
b                  2       2       2       2
            --------------------------------
@min(a, b)         2       0       1       2
```

65535 is the word `ffff`. [`pminsw`](pminsw.md) reads it as -1 and would return it in lane 0.

## Related

- [`vpminuw`](vpminuw.md) -- the VEX form.
- [`pminsw`](pminsw.md) -- the signed word version.
- [`pminub`](pminub.md), [`pminud`](pminud.md) -- the byte and doubleword versions.
- [`pmaxuw`](pmaxuw.md) -- the maximum.
- [`phminposuw`](phminposuw.md) -- the minimum word within one operand, with its index.
