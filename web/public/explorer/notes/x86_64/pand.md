# `pand` -- Logical **And**

[PAND -- Logical AND](sdm/pand.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                        |
| ------------- | ---------------------- | ----- | ---------------------------------- |
| `NP 0F DB /r` | `PAND mm, mm/m64`      | MMX   | Bitwise AND mm/m64 and mm.         |
| `66 0F DB /r` | `PAND xmm1, xmm2/m128` | SSE2  | Bitwise AND of xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Bitwise logical AND" (Section 5.4.5); the SDM doesn't spell out the leading P.

## Related

- [`vpand`](vpand.md) -- the VEX form.
- [`pandn`](pandn.md) -- inverts the first operand before the AND.
- [`por`](por.md), [`pxor`](pxor.md) -- bitwise OR and exclusive OR.
- [`andps`](andps.md), [`andpd`](andpd.md) -- AND packed floating-point values bit by bit.
- [`and`](and.md) -- the general-purpose AND.
