# `por` -- Bitwise Logical **Or**

[POR -- Bitwise Logical OR](sdm/por.md)

## Opcodes

| Opcode        | Instruction           | CPUID | Description                       |
| ------------- | --------------------- | ----- | --------------------------------- |
| `NP 0F EB /r` | `POR mm, mm/m64`      | MMX   | Bitwise OR of mm/m64 and mm.      |
| `66 0F EB /r` | `POR xmm1, xmm2/m128` | SSE2  | Bitwise OR of xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Bitwise logical OR" (Section 5.4.5); the SDM doesn't spell out the leading P.

## Related

- [`vpor`](vpor.md) -- the VEX form.
- [`pand`](pand.md), [`pxor`](pxor.md) -- bitwise AND and exclusive OR.
- [`orps`](orps.md), [`orpd`](orpd.md) -- OR packed floating-point values bit by bit.
- [`or`](or.md) -- the general-purpose OR.
