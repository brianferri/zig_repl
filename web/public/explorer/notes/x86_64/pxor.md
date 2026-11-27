# `pxor` -- Logical E**x**clusive **Or**

[PXOR -- Logical Exclusive OR](sdm/pxor.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                        |
| ------------- | ---------------------- | ----- | ---------------------------------- |
| `NP 0F EF /r` | `PXOR mm, mm/m64`      | MMX   | Bitwise XOR of mm/m64 and mm.      |
| `66 0F EF /r` | `PXOR xmm1, xmm2/m128` | SSE2  | Bitwise XOR of xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Bitwise logical exclusive OR" (Section 5.4.5); the SDM doesn't spell out the leading P.

## Related

- [`vpxor`](vpxor.md) -- the VEX form.
- [`pand`](pand.md), [`por`](por.md) -- bitwise AND and OR.
- [`xorps`](xorps.md), [`xorpd`](xorpd.md) -- XOR packed floating-point values bit by bit.
- [`xor`](xor.md) -- the general-purpose XOR.
