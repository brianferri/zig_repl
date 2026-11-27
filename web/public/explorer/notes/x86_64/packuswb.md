# `packuswb` -- **Pack** with **U**nsigned **S**aturation, **W**ords into **B**ytes

[PACKUSWB -- Pack With Unsigned Saturation](sdm/packuswb.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                                                           |
| ------------- | -------------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 67 /r` | `PACKUSWB mm, mm/m64`      | MMX   | Converts 4 signed word integers from mm and 4 signed word integers from mm/m64 into 8 unsigned byte integers in mm using unsigned saturation.         |
| `66 0F 67 /r` | `PACKUSWB xmm1, xmm2/m128` | SSE2  | Converts 8 signed word integers from xmm1 and 8 signed word integers from xmm2/m128 into 16 unsigned byte integers in xmm1 using unsigned saturation. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Pack words into bytes with unsigned saturation" (Section 5.4.2).

For `packuswb mm0, mm1`, signed words in, unsigned bytes out, lane 0 on the right:

```
word                   3         2         1         0
mm0                  300        -5       255         7
mm1                  256         0        -1       128

byte              7    6    5    4    3    2    1    0
mm0             255    0    0  128  255    0  255    7
               [     from mm1    ] [     from mm0    ]
```

Bytes 0 to 3 come from the words of mm0 and bytes 4 to 7 from those of mm1; 300 and 256 clamp to
255, -5 and -1 to 0.

## Related

- [`vpackuswb`](vpackuswb.md) -- the VEX and EVEX forms.
- [`packsswb`](packsswb.md) -- packs with signed saturation.
- [`packusdw`](packusdw.md) -- packs doublewords into words with unsigned saturation.
