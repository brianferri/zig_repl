# `psadbw` -- Compute **P**acked **S**um of **A**bsolute **D**ifferences of Unsigned **B**ytes to an Unsigned **W**ord

[PSADBW -- Compute Sum of Absolute Differences](sdm/psadbw.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                                                                                                                            |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F F6 /r` | `PSADBW mm1, mm2/m64`    | SSE   | Computes the absolute differences of the packed unsigned byte integers from mm2 /m64 and mm1; differences are then summed to produce an unsigned word integer result.                                                  |
| `66 0F F6 /r` | `PSADBW xmm1, xmm2/m128` | SSE2  | Computes the absolute differences of the packed unsigned byte integers from xmm2 /m128 and xmm1; the 8 low differences and 8 high differences are then summed separately to produce two unsigned word integer results. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title with the rows' "packed", "byte" and "word" placed where the
mnemonic puts its `p`, `b` and `w`.

For `psadbw xmm1, xmm2`, byte 0 on the right, the bottom row in words, each word under the two
bytes it occupies:

```
byte      15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
xmm1       9   8   7   6   5   4   3   2 255   0  10  20  30  40  50  60
xmm2       1   2   3   4   5   6   7   8   0 255  20  10  30  50  40  60
        ----------------------------------------------------------------
abs diff   8   6   4   2   0   2   4   6 255 255  10  10   0  10  10   0
xmm1           0       0       0      32       0       0       0     550
```

Bytes 0 to 7 sum to 550 in word 0 and bytes 8 to 15 sum to 32 in word 4; the other words of each
quadword are zeroed.

## Related

- [`vpsadbw`](vpsadbw.md) -- the VEX and EVEX forms.
