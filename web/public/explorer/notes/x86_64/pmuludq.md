# `pmuludq` -- **P**acked **Mul**tiply of **U**nsigned **D**oubleword Integers to **Q**uadword Results

[PMULUDQ -- Multiply Packed Unsigned Doubleword Integers](sdm/pmuludq.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                                                       |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F F4 /r` | `PMULUDQ mm1, mm2/m64`    | SSE2  | Multiply unsigned doubleword integer in mm1 by unsigned doubleword integer in mm2/m64, and store the quadword result in mm1.                      |
| `66 0F F4 /r` | `PMULUDQ xmm1, xmm2/m128` | SSE2  | Multiply packed unsigned doubleword integers in xmm1 by packed unsigned doubleword integers in xmm2/m128, and store the quadword results in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's `xmm` row, which multiplies packed unsigned doubleword integers and
stores the quadword results, with "packed" first, where the mnemonic puts its `p`.

Only the even doublewords, 0 and 2, are multiplied, and each 64-bit product fills a whole quadword.
For `pmuludq xmm1, xmm2`, doubleword 0 on the right, the bottom row in quadwords:

```
dword                  3           2           1           0
xmm1                   7  4294967295           9      100000
xmm2                   8  4294967295           9      100000
            ------------------------------------------------
xmm1            18446744065119617025             10000000000
```

Doublewords 1 and 3 don't reach the result. Neither product fits in 32 bits, and both are stored
in full.

## Related

- [`vpmuludq`](vpmuludq.md) -- the VEX and EVEX forms.
- [`pmuldq`](pmuldq.md) -- the signed counterpart.
- [`pmulhuw`](pmulhuw.md) -- multiplies unsigned words and stores the high halves.
