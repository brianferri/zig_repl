# `pmaxsb` -- **P**acked **Max**imum of **S**igned **B**yte Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                        |
| ---------------- | ------------------------ | ------ | -------------------------------------------------------------------------------------------------- |
| `66 0F 38 3C /r` | `PMAXSB xmm1, xmm2/m128` | SSE4_1 | Compare packed signed byte integers in xmm1 and xmm2/m128 and store packed maximum values in xmm1. |

The SDM's Appendix B calls it Maximum of Packed Signed Byte Integers (Table B-35, Volume 2D, page
B-66).

`@max` on vectors of `i8` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L42654)
lowers it to this instruction:

```zig
@max(@as(@Vector(4, i8), .{ -128, -1, 0, 127 }), @as(@Vector(4, i8), @splat(-1)))
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                127       0      -1    -128
b                 -1      -1      -1      -1
            --------------------------------
@max(a, b)       127       0      -1      -1
```

-1 is the byte `ff`. [`pmaxub`](pmaxub.md) reads it as 255 and would return it in every lane.

## Related

- [`vpmaxsb`](vpmaxsb.md) -- the VEX form.
- [`pmaxub`](pmaxub.md) -- the unsigned byte version.
- [`pmaxsw`](pmaxsw.md), [`pmaxsd`](pmaxsd.md) -- the word and doubleword versions.
- [`pminsb`](pminsb.md) -- the minimum.
