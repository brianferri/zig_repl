# `pavgb` -- **P**acked **Av**era**g**e of Unsigned **B**yte Integers

[PAVGB/PAVGW -- Average Packed Integers](sdm/pavgb.md)

## Opcodes

| Opcode         | Instruction             | CPUID | Description                                                                  |
| -------------- | ----------------------- | ----- | ---------------------------------------------------------------------------- |
| `NP 0F E0 /r`  | `PAVGB mm1, mm2/m64`    | SSE   | Average packed unsigned byte integers from mm2/m64 and mm1 with rounding.    |
| `66 0F E0, /r` | `PAVGB xmm1, xmm2/m128` | SSE2  | Average packed unsigned byte integers from xmm2/m128 and xmm1 with rounding. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2B, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's row, "Average packed unsigned byte integers", with "packed" first, where
the mnemonic puts its `p`.

Each byte becomes `(xmm1 + xmm2 + 1) >> 1`. For `pavgb xmm1, xmm2`, the low four bytes, byte 0 on
the right:

```
byte               3       2       1       0
xmm1             255       1       7       2
xmm2             255       2       8       2
            --------------------------------
sum + 1          511       4      16       5
xmm1             255       2       8       2
```

The sum is 9 bits wide before the shift, so 255 + 255 doesn't wrap, and the `+ 1` rounds a half up:
the average of 1 and 2 is 2.

## Related

- [`vpavgb`](vpavgb.md) -- the VEX and EVEX forms.
- [`pavgw`](pavgw.md) -- averages unsigned words.
