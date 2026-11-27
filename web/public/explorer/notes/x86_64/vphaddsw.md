# `vphaddsw` -- **V**EX-Encoded **P**acked **H**orizontal **Add** and **S**aturate of **W**ords

[PHADDSW -- Packed Horizontal Add and Saturate](sdm/phaddsw.md)

## Opcodes

| Opcode                      | Instruction                      | CPUID | Description                                                               |
| --------------------------- | -------------------------------- | ----- | ------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 03 /r` | `VPHADDSW xmm1, xmm2, xmm3/m128` | AVX   | Add 16-bit signed integers horizontally, pack saturated integers to xmm1. |
| `VEX.256.66.0F38.WIG 03 /r` | `VPHADDSW ymm1, ymm2, ymm3/m256` | AVX2  | Add 16-bit signed integers horizontally, pack saturated integers to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` is the operand type code "w Word, regardless of operand-size attribute."
(Volume 2D, section A.2.2, page A-3); the rows add 16-bit integers.

For `vphaddsw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed:

```
xmm2        8      7 -10000 -30000      4      3  10000  30000
xmm3       80     70     60     50      1 -32768     20     10
      --------------------------------------------------------
xmm1      150    110 -32767     30     15 -32768      7  32767
```

Words 0 to 3 of `xmm1` come from the pairs of `xmm2` and words 4 to 7 from the pairs of `xmm3`.
The pair 30000 + 10000 clamps to 32767 and -30000 + -10000 to -32768.

## Related

- [`phaddsw`](phaddsw.md) -- the legacy SSSE3 form.
- [`vphaddw`](vphaddw.md) -- adds adjacent words with wraparound.
- [`vphsubsw`](vphsubsw.md) -- subtracts adjacent words with saturation.
- [`vpaddsw`](vpaddsw.md) -- adds corresponding words of two sources with signed saturation.
