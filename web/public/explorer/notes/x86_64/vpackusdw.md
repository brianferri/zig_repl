# `vpackusdw` -- **V**EX-Encoded **Pack** With **U**nsigned **S**aturation, **D**oublewords to **W**ords

[PACKUSDW -- Pack With Unsigned Saturation](sdm/packusdw.md)

## Opcodes

| Opcode                      | Instruction                                      | CPUID                              | Description                                                                                                                                                                                               |
| --------------------------- | ------------------------------------------------ | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38 2B /r`     | `VPACKUSDW xmm1,xmm2, xmm3/m128`                 | AVX                                | Convert 4 packed signed doubleword integers from xmm2 and 4 packed signed doubleword integers from xmm3/m128 into 8 packed unsigned word integers in xmm1 using unsigned saturation.                      |
| `VEX.256.66.0F38 2B /r`     | `VPACKUSDW ymm1, ymm2, ymm3/m256`                | AVX2                               | Convert 8 packed signed doubleword integers from ymm2 and 8 packed signed doubleword integers from ymm3/m256 into 16 packed unsigned word integers in ymm1 using unsigned saturation.                     |
| `EVEX.128.66.0F38.W0 2B /r` | `VPACKUSDW xmm1{k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512BW) OR AVX10.1 | Convert packed signed doubleword integers from xmm2 and packed signed doubleword integers from xmm3/m128/m32bcst into packed unsigned word integers in xmm1 using unsigned saturation under writemask k1. |
| `EVEX.256.66.0F38.W0 2B /r` | `VPACKUSDW ymm1{k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512BW) OR AVX10.1 | Convert packed signed doubleword integers from ymm2 and packed signed doubleword integers from ymm3/m256/m32bcst into packed unsigned word integers in ymm1 using unsigned saturation under writemask k1. |
| `EVEX.512.66.0F38.W0 2B /r` | `VPACKUSDW zmm1{k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512BW OR AVX10.1                | Convert packed signed doubleword integers from zmm2 and packed signed doubleword integers from zmm3/m512/m32bcst into packed unsigned word integers in zmm1 using unsigned saturation under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `DW` comes from the entry's Description: it "Converts packed signed
doubleword integers in the first and second source operands into packed unsigned word integers".

For `vpackusdw ymm1, ymm2, ymm3`, with the doublewords of ymm2 named a0 to a7 and those of ymm3 b0
to b7, each value drawn across the bytes it occupies, byte 0 on the right:

```
ymm2        a7      a6      a5      a4      a3      a2      a1      a0
ymm3        b7      b6      b5      b4      b3      b2      b1      b0
      ----------------------------------------------------------------
ymm1    b7  b6  b5  b4  a7  a6  a5  a4  b3  b2  b1  b0  a3  a2  a1  a0
```

Each word is its doubleword clamped to an unsigned word, 0..65535. The two 128-bit halves pack on
their own, so a4 to a7 land above b0 to b3.

## Related

- [`packusdw`](packusdw.md) -- the legacy SSE4.1 form.
- [`vpackuswb`](vpackuswb.md) -- packs words into bytes.
- [`vpackssdw`](vpackssdw.md) -- packs doublewords into words with signed saturation.
