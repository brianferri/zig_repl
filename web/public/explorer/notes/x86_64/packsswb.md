# `packsswb` -- **Pack** with **S**igned **S**aturation, **W**ords into **B**ytes

[PACKSSWB/PACKSSDW -- Pack With Signed Saturation](sdm/packsswb.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                                              |
| ------------- | -------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 63 /r` | `PACKSSWB mm1, mm2/m64`    | MMX   | Converts 4 packed signed word integers from mm1 and from mm2/m64 into 8 packed signed byte integers in mm1 using signed saturation.      |
| `66 0F 63 /r` | `PACKSSWB xmm1, xmm2/m128` | SSE2  | Converts 8 packed signed word integers from xmm1 and from xmm2/m128 into 16 packed signed byte integers in xmm1 using signed saturation. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Pack words into bytes with signed saturation" (Section 5.4.2).

For `packsswb mm0, mm1`, signed words in, signed bytes out, lane 0 on the right:

```
word                   3         2         1         0
mm0                  300      -300       100        -1
mm1                  127       128      -128      -129

byte              7    6    5    4    3    2    1    0
mm0             127  127 -128 -128  127 -128  100   -1
               [     from mm1    ] [     from mm0    ]
```

Bytes 0 to 3 come from the words of mm0 and bytes 4 to 7 from those of mm1; 300 and 128 clamp to
127, -300 and -129 to -128.

## Related

- [`vpacksswb`](vpacksswb.md) -- the VEX and EVEX forms.
- [`packssdw`](packssdw.md) -- packs doublewords into words.
- [`packuswb`](packuswb.md) -- packs with unsigned saturation.
