# `packssdw` -- **Pack** with **S**igned **S**aturation, **D**oublewords into **W**ords

[PACKSSWB/PACKSSDW -- Pack With Signed Saturation](sdm/packsswb.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                                                   |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 6B /r` | `PACKSSDW mm1, mm2/m64`    | MMX   | Converts 2 packed signed doubleword integers from mm1 and from mm2/m64 into 4 packed signed word integers in mm1 using signed saturation.     |
| `66 0F 6B /r` | `PACKSSDW xmm1, xmm2/m128` | SSE2  | Converts 4 packed signed doubleword integers from xmm1 and from xmm2/m128 into 8 packed signed word integers in xmm1 using signed saturation. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Pack doublewords into words with signed saturation" (Section 5.4.2).

For `packssdw mm0, mm1`, signed doublewords in, signed words out, lane 0 on the right:

```
doubleword             1         0
mm0                70000        -5
mm1               -70000     32767

word                   3         2         1         0
mm0               -32768     32767     32767        -5
               [     from mm1    ] [     from mm0    ]
```

Words 0 and 1 come from the doublewords of mm0 and words 2 and 3 from those of mm1; 70000 clamps to
32767 and -70000 to -32768.

## Related

- [`vpackssdw`](vpackssdw.md) -- the VEX and EVEX forms.
- [`packsswb`](packsswb.md) -- packs words into bytes.
- [`packusdw`](packusdw.md) -- packs doublewords into words with unsigned saturation.
