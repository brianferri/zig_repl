# `pavgw` -- **P**acked **Av**era**g**e of Unsigned **W**ord Integers

[PAVGB/PAVGW -- Average Packed Integers](sdm/pavgb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                  |
| ------------- | ----------------------- | ----- | ---------------------------------------------------------------------------- |
| `NP 0F E3 /r` | `PAVGW mm1, mm2/m64`    | SSE   | Average packed unsigned word integers from mm2/m64 and mm1 with rounding.    |
| `66 0F E3 /r` | `PAVGW xmm1, xmm2/m128` | SSE2  | Average packed unsigned word integers from xmm2/m128 and xmm1 with rounding. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2B, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's row, "Average packed unsigned word integers", with "packed" first, where
the mnemonic puts its `p`.

Each word becomes `(xmm1 + xmm2 + 1) >> 1`. For `pavgw xmm1, xmm2`, the low four words, word 0 on
the right:

```
word               3       2       1       0
xmm1           65535     100       3       0
xmm2           65535     101       4       1
            --------------------------------
sum + 1       131071     202       8       2
xmm1           65535     101       4       1
```

The sum is 17 bits wide before the shift, so 65535 + 65535 doesn't wrap, and the `+ 1` rounds a
half up: the average of 100 and 101 is 101.

## Related

- [`vpavgw`](vpavgw.md) -- the VEX and EVEX forms.
- [`pavgb`](pavgb.md) -- averages unsigned bytes.
