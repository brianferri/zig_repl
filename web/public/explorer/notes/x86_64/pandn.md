# `pandn` -- Logical **And** **N**ot

[PANDN -- Logical AND NOT](sdm/pandn.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                            |
| ------------- | ----------------------- | ----- | -------------------------------------- |
| `NP 0F DF /r` | `PANDN mm, mm/m64`      | MMX   | Bitwise AND NOT of mm/m64 and mm.      |
| `66 0F DF /r` | `PANDN xmm1, xmm2/m128` | SSE2  | Bitwise AND NOT of xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Bitwise logical AND NOT" (Section 5.4.5); the SDM doesn't spell out the leading P.

For `pandn mm0, mm1` with F0H in byte 0 of mm0 and AAH in byte 0 of mm1, bit by bit:

```
bit              7   6   5   4   3   2   1   0
mm0              1   1   1   1   0   0   0   0
NOT mm0          0   0   0   0   1   1   1   1
mm1              1   0   1   0   1   0   1   0
          ------------------------------------
mm0              0   0   0   0   1   0   1   0
```

The inverted operand is the destination, mm0, and the result 0AH replaces it.

## Related

- [`vpandn`](vpandn.md) -- the VEX form.
- [`pand`](pand.md) -- ANDs the operands as they are.
- [`andnps`](andnps.md), [`andnpd`](andnpd.md) -- AND NOT packed floating-point values bit by
  bit.
- [`andn`](andn.md) -- the general-purpose AND NOT.
