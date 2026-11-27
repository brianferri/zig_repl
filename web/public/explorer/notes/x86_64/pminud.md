# `pminud` -- **P**acked **Min**imum of **U**nsigned **D**word Integers

[PMINUD/PMINUQ -- Minimum of Packed Unsigned Integers](sdm/pminud.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                           |
| ---------------- | ------------------------ | ------ | ----------------------------------------------------------------------------------------------------- |
| `66 0F 38 3B /r` | `PMINUD xmm1, xmm2/m128` | SSE4_1 | Compare packed unsigned dword integers in xmm1 and xmm2/m128 and store packed minimum values in xmm1. |

The SDM's Appendix B calls it Minimum of Packed Unsigned Dword Integers (Table B-35, Volume 2D,
page B-67).

`@min` on vectors of `u32` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46890)
lowers it to this instruction:

```zig
@min(@as(@Vector(4, u32), .{ 0xffff_ffff, 1, 0, 5 }), @as(@Vector(4, u32), @splat(2)))
```

Lane by lane, lane 0 on the right:

```
lane                    3            2            1            0
a                       5            0            1   4294967295
b                       2            2            2            2
            ----------------------------------------------------
@min(a, b)              2            0            1            2
```

4294967295 is the doubleword `ffffffff`. [`pminsd`](pminsd.md) reads it as -1 and would return it
in lane 0.

## Related

- [`vpminud`](vpminud.md) -- the VEX form.
- [`pminsd`](pminsd.md) -- the signed doubleword version.
- [`pminub`](pminub.md), [`pminuw`](pminuw.md) -- the byte and word versions.
- [`pmaxud`](pmaxud.md) -- the maximum.
