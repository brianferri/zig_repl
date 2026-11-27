# `pmaxsd` -- **P**acked **Max**imum of **S**igned **D**word Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                         |
| ---------------- | ------------------------ | ------ | --------------------------------------------------------------------------------------------------- |
| `66 0F 38 3D /r` | `PMAXSD xmm1, xmm2/m128` | SSE4_1 | Compare packed signed dword integers in xmm1 and xmm2/m128 and store packed maximum values in xmm1. |

The SDM's Appendix B calls it Maximum of Packed Signed Dword Integers (Table B-35, Volume 2D, page
B-66).

`@max` on vectors of `i32` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L42654)
lowers it to this instruction:

```zig
@max(@as(@Vector(4, i32), .{ -5, 7, 0, -2147483648 }), @as(@Vector(4, i32), @splat(0)))
```

Lane by lane, lane 0 on the right:

```
lane                    3            2            1            0
a             -2147483648            0            7           -5
b                       0            0            0            0
            ----------------------------------------------------
@max(a, b)              0            0            7            0
```

-2147483648 is the doubleword `80000000`. [`pmaxud`](pmaxud.md) reads it as 2147483648 and would
return it in lane 3.

## Related

- [`vpmaxsd`](vpmaxsd.md) -- the VEX form.
- [`pmaxud`](pmaxud.md) -- the unsigned doubleword version.
- [`pmaxsb`](pmaxsb.md), [`pmaxsw`](pmaxsw.md) -- the byte and word versions.
- [`pminsd`](pminsd.md) -- the minimum.
