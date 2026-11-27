# `pmulhuw` -- **P**acked **Mul**tiply, Store **H**igh Result of **U**nsigned **W**ord Integers

[PMULHUW -- Multiply Packed Unsigned Integers and Store High Result](sdm/pmulhuw.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                               |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F E4 /r` | `PMULHUW mm1, mm2/m64`    | SSE   | Multiply the packed unsigned word integers in mm1 register and mm2/m64, and store the high 16 bits of the results in mm1. |
| `66 0F E4 /r` | `PMULHUW xmm1, xmm2/m128` | SSE2  | Multiply the packed unsigned word integers in xmm1 and xmm2/m128, and store the high 16 bits of the results in xmm1.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Multiply Packed Unsigned Integers and Store High Result", in the
mnemonic's order, with the word size its rows give.

Each product of two words is 32 bits wide, and the instruction stores its upper 16. For
`pmulhuw xmm1, xmm2`, the low four words, word 0 on the right:

```
word                    3            2            1            0
xmm1                65535         1000          256            3
xmm2                65535         1000          256            5
            ----------------------------------------------------
product        4294836225      1000000        65536           15
xmm1                65534           15            1            0
```

The high word is the product divided by 65536, rounded down: 1000000 = 15 x 65536 + 16960.

## Related

- [`vpmulhuw`](vpmulhuw.md) -- the VEX and EVEX forms.
- [`pmulhw`](pmulhw.md) -- the signed counterpart.
- [`pmullw`](pmullw.md) -- stores the low 16 bits.
