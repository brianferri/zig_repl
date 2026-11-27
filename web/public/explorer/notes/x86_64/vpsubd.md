# `vpsubd` -- **V**EX-Encoded **P**acked **Sub**tract of **D**oubleword Integers

[PSUBB/PSUBW/PSUBD -- Subtract Packed Integers](sdm/psubb.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                             | Description                                                                                              |
| ------------------------- | ---------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG FA /r` | `VPSUBD xmm1, xmm2, xmm3/m128`                 | AVX                               | Subtract packed doubleword integers in xmm3/m128 from xmm2.                                              |
| `VEX.256.66.0F.WIG FA /r` | `VPSUBD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Subtract packed doubleword integers in ymm3/m256 from ymm2.                                              |
| `EVEX.128.66.0F.W0 FA /r` | `VPSUBD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed doubleword integers in xmm3/m128/m32bcst from xmm2 and store in xmm1 using writemask k1. |
| `EVEX.256.66.0F.W0 FA /r` | `VPSUBD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed doubleword integers in ymm3/m256/m32bcst from ymm2 and store in ymm1 using writemask k1. |
| `EVEX.512.66.0F.W0 FA /r` | `VPSUBD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Subtract packed doubleword integers in zmm3/m512/m32bcst from zmm2 and store in zmm1 using writemask k1  |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Subtract packed doubleword
integers", give the rest.

For `vpsubd xmm1, xmm2, xmm3`, doubleword 0 on the right, values read as unsigned:

```
xmm2          100 4000000000          1          0
xmm3           23          1          2          1
      --------------------------------------------
xmm1           77 3999999999 4294967295 4294967295
```

Doublewords 0 and 1 go below 0 and wrap to 4294967295, which read as signed is -1.

## Related

- [`psubd`](psubd.md) -- the legacy MMX and SSE2 form.
- [`vpsubb`](vpsubb.md), [`vpsubw`](vpsubw.md), [`vpsubq`](vpsubq.md) -- the byte, word and
  quadword forms.
- [`vpaddd`](vpaddd.md) -- adds.
