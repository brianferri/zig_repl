# `pmaxuw` -- **P**acked **Max**imum of **U**nsigned **W**ord Integers

[PMAXUB/PMAXUW -- Maximum of Packed Unsigned Integers](sdm/pmaxub.md)

## Opcodes

| Opcode          | Instruction              | CPUID  | Description                                                                                           |
| --------------- | ------------------------ | ------ | ----------------------------------------------------------------------------------------------------- |
| `66 0F 38 3E/r` | `PMAXUW xmm1, xmm2/m128` | SSE4_1 | Compare packed unsigned word integers in xmm2/m128 and xmm1 and stores maximum packed values in xmm1. |

The SDM's Appendix B calls it Maximum of Packed Unsigned Word Integers (Table B-35, Volume 2D, page
B-66).

`@max` on vectors of `u16` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L42654)
lowers it to this instruction:

```zig
@max(@as(@Vector(4, u16), .{ 0xffff, 1, 0, 5 }), @as(@Vector(4, u16), @splat(2)))
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                  5       0       1   65535
b                  2       2       2       2
            --------------------------------
@max(a, b)         5       2       2   65535
```

65535 is the word `ffff`. [`pmaxsw`](pmaxsw.md) reads it as -1 and would return 2 in lane 0.

## Related

- [`vpmaxuw`](vpmaxuw.md) -- the VEX form.
- [`pmaxsw`](pmaxsw.md) -- the signed word version.
- [`pmaxub`](pmaxub.md), [`pmaxud`](pmaxud.md) -- the byte and doubleword versions.
- [`pminuw`](pminuw.md) -- the minimum.
