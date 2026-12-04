# `pabsd` -- **P**acked **Abs**olute Value **D**ouble Words

[PABSB/PABSW/PABSD/PABSQ -- Packed Absolute Value](sdm/pabsb.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                                                   |
| ---------------- | ----------------------- | ----- | --------------------------------------------------------------------------------------------- |
| `NP 0F 38 1E /r` | `PABSD mm1, mm2/m64`    | SSSE3 | Compute the absolute value of 32-bit integers in mm2/m64 and store UNSIGNED result in mm1.    |
| `66 0F 38 1E /r` | `PABSD xmm1, xmm2/m128` | SSSE3 | Compute the absolute value of 32-bit integers in xmm2/m128 and store UNSIGNED result in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-58).

The result is unsigned, so -2147483648 becomes 2147483648. `@abs` on a vector of `i32` returns a
vector of `u32` the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L76339)
lowers it to this instruction:

```zig
@abs(@as(@Vector(2, i32), .{ -2147483648, -5 }))
```

Lane by lane, lane 0 on the right:

```
lane                    1            0
a                      -5  -2147483648
            --------------------------
@abs(a)                 5   2147483648
```

Lane 0 contains the doubleword `80000000` before and after: read as signed it is -2147483648, read
as unsigned 2147483648.

## Related

- [`vpabsd`](vpabsd.md) -- the VEX form.
- [`pabsb`](pabsb.md), [`pabsw`](pabsw.md) -- the byte and word versions.
- [`psignd`](psignd.md) -- negates, zeroes or preserves each doubleword by the sign of another.
