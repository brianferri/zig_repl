# `pabsb` -- **P**acked **Abs**olute Value **B**ytes

[PABSB/PABSW/PABSD/PABSQ -- Packed Absolute Value](sdm/pabsb.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                                         |
| ---------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------- |
| `NP 0F 38 1C /r` | `PABSB mm1, mm2/m64`    | SSSE3 | Compute the absolute value of bytes in mm2/m64 and store UNSIGNED result in mm1.    |
| `66 0F 38 1C /r` | `PABSB xmm1, xmm2/m128` | SSSE3 | Compute the absolute value of bytes in xmm2/m128 and store UNSIGNED result in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-58).

The result is unsigned, so -128 becomes 128 and fits. `@abs` on a vector of `i8` returns a vector
of `u8` the same way, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L76339)
lowers it to this instruction:

```zig
@abs(@as(@Vector(4, i8), .{ -128, -1, 0, 127 }))
```

Lane by lane, lane 0 on the right:

```
lane               3       2       1       0
a                127       0      -1    -128
            --------------------------------
@abs(a)          127       0       1     128
```

Lane 0 contains the byte `80` before and after: read as signed it is -128, read as unsigned 128.

## Related

- [`vpabsb`](vpabsb.md) -- the VEX form.
- [`pabsw`](pabsw.md), [`pabsd`](pabsd.md) -- the word and doubleword versions.
- [`psignb`](psignb.md) -- negates, zeroes or preserves each byte by the sign of another.
