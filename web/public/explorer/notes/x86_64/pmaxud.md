# `pmaxud` -- **P**acked **Max**imum of **U**nsigned **D**word Integers

[PMAXUD/PMAXUQ -- Maximum of Packed Unsigned Integers](sdm/pmaxud.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                           |
| ---------------- | ------------------------ | ------ | ----------------------------------------------------------------------------------------------------- |
| `66 0F 38 3F /r` | `PMAXUD xmm1, xmm2/m128` | SSE4_1 | Compare packed unsigned dword integers in xmm1 and xmm2/m128 and store packed maximum values in xmm1. |

The SDM's Appendix B calls it Maximum of Packed Unsigned Dword Integers (Table B-35, Volume 2D,
page B-66).

`@max` on vectors of `u32` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L42654)
lowers it to this instruction:

```zig
@max(@as(@Vector(4, u32), .{ 0xffff_ffff, 1, 0, 5 }), @as(@Vector(4, u32), @splat(2)))
```

Lane by lane, lane 0 on the right:

```
lane                    3            2            1            0
a                       5            0            1   4294967295
b                       2            2            2            2
            ----------------------------------------------------
@max(a, b)              5            2            2   4294967295
```

4294967295 is the doubleword `ffffffff`. [`pmaxsd`](pmaxsd.md) reads it as -1 and would return 2
in lane 0.

## Related

- [`vpmaxud`](vpmaxud.md) -- the VEX form.
- [`pmaxsd`](pmaxsd.md) -- the signed doubleword version.
- [`pmaxub`](pmaxub.md), [`pmaxuw`](pmaxuw.md) -- the byte and word versions.
- [`pminud`](pminud.md) -- the minimum.
