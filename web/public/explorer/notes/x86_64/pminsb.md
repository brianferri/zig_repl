# `pminsb` -- **P**acked **Min**imum of **S**igned **B**yte Integers

[PMINSB/PMINSW -- Minimum of Packed Signed Integers](sdm/pminsb.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                        |
| ---------------- | ------------------------ | ------ | -------------------------------------------------------------------------------------------------- |
| `66 0F 38 38 /r` | `PMINSB xmm1, xmm2/m128` | SSE4_1 | Compare packed signed byte integers in xmm1 and xmm2/m128 and store packed minimum values in xmm1. |

The SDM's Appendix B calls it Minimum of Packed Signed Byte Integers (Table B-35, Volume 2D, page
B-67).

`@min` on vectors of `i8` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46890)
lowers it to this instruction:

```zig
@min(@as(@Vector(4, i8), .{ -128, -1, 0, 127 }), @as(@Vector(4, i8), @splat(-1)))
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                127       0      -1    -128
b                 -1      -1      -1      -1
            --------------------------------
@min(a, b)        -1      -1      -1    -128
```

-1 is the byte `ff`. [`pminub`](pminub.md) reads it as 255, the largest byte, and would return
`a` in every lane.

## Related

- [`vpminsb`](vpminsb.md) -- the VEX form.
- [`pminub`](pminub.md) -- the unsigned byte version.
- [`pminsw`](pminsw.md), [`pminsd`](pminsd.md) -- the word and doubleword versions.
- [`pmaxsb`](pmaxsb.md) -- the maximum.
