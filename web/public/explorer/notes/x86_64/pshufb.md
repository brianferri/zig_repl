# `pshufb` -- **P**acked **Shuf**fle **B**ytes

[PSHUFB -- Packed Shuffle Bytes](sdm/pshufb.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                               |
| ---------------- | ------------------------ | ----- | --------------------------------------------------------- |
| `NP 0F 38 00 /r` | `PSHUFB mm1, mm2/m64`    | SSSE3 | Shuffle bytes in mm1 according to contents of mm2/m64.    |
| `66 0F 38 00 /r` | `PSHUFB xmm1, xmm2/m128` | SSSE3 | Shuffle bytes in xmm1 according to contents of xmm2/m128. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

For `pshufb xmm1, xmm2`, byte 0 on the right, each byte of `xmm2` (in hex) controls the result
byte above it:

```
byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
xmm2    00  01  02  03  80  8f  ff  80  07  07  07  07  1b  0a  09  08
      ----------------------------------------------------------------
xmm1    a0  a1  a2  a3   0   0   0   0  a7  a7  a7  a7 a11 a10  a9  a8
```

A control byte with bit 7 set writes zero. Otherwise its low four bits are the index of a byte of
the original `xmm1`, so `1b` picks byte 11 and a byte can be picked many times.

## Related

- [`vpshufb`](vpshufb.md) -- the VEX form.
- [`pshufd`](pshufd.md) -- shuffles doublewords by an immediate.
- [`palignr`](palignr.md) -- extracts bytes from two concatenated registers.
