# `pminsd` -- **P**acked **Min**imum of **S**igned **D**word Integers

[PMINSD/PMINSQ -- Minimum of Packed Signed Integers](sdm/pminsd.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                         |
| ---------------- | ------------------------ | ------ | --------------------------------------------------------------------------------------------------- |
| `66 0F 38 39 /r` | `PMINSD xmm1, xmm2/m128` | SSE4_1 | Compare packed signed dword integers in xmm1 and xmm2/m128 and store packed minimum values in xmm1. |

The SDM's Appendix B calls it Minimum of Packed Signed Dword Integers (Table B-35, Volume 2D, page
B-67).

`@min` on vectors of `i32` compares the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L46890)
lowers it to this instruction:

```zig
@min(@as(@Vector(4, i32), .{ -5, 7, 0, -2147483648 }), @as(@Vector(4, i32), @splat(0)))
```

Lane by lane, lane 0 on the right:

```
lane                    3            2            1            0
a             -2147483648            0            7           -5
b                       0            0            0            0
            ----------------------------------------------------
@min(a, b)    -2147483648            0            0           -5
```

-2147483648 is the doubleword `80000000`. [`pminud`](pminud.md) reads it as 2147483648 and would
return 0 in lane 3.

## Related

- [`vpminsd`](vpminsd.md) -- the VEX form.
- [`pminud`](pminud.md) -- the unsigned doubleword version.
- [`pminsb`](pminsb.md), [`pminsw`](pminsw.md) -- the byte and word versions.
- [`pmaxsd`](pmaxsd.md) -- the maximum.
