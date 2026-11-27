# `psignd` -- **P**acked **Sign** **D**ouble Words

[PSIGNB/PSIGNW/PSIGND -- Packed SIGN](sdm/psignb.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                                                                               |
| ---------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 0A /r` | `PSIGND mm1, mm2/m64`    | SSSE3 | Negate/zero/preserve packed doubleword integers in mm1 depending on the corresponding sign in mm2/m128.   |
| `66 0F 38 0A /r` | `PSIGND xmm1, xmm2/m128` | SSSE3 | Negate/zero/preserve packed doubleword integers in xmm1 depending on the corresponding sign in xmm2/m128. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-60).

Each doubleword of `xmm2` decides what happens to the doubleword of `xmm1` in its lane: negative
negates it, zero zeroes it, positive leaves it as it is. For `psignd xmm1, xmm2`, doubleword 0 on
the right:

```
dword              3       2       1       0
xmm1               9      -6       4       3
xmm2              -1      -2       0     100
            --------------------------------
xmm1              -9       6       0       3
```

Only the sign of each `xmm2` doubleword matters: -1 and -2 both negate.

## Related

- [`vpsignd`](vpsignd.md) -- the VEX form.
- [`psignb`](psignb.md), [`psignw`](psignw.md) -- the byte and word versions.
- [`pabsd`](pabsd.md) -- the absolute value of each doubleword.
