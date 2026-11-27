# `vphsubsw` -- **V**EX-Encoded **P**acked **H**orizontal **Sub**tract and **S**aturate of **W**ords

[PHSUBSW -- Packed Horizontal Subtract and Saturate](sdm/phsubsw.md)

## Opcodes

| Opcode                      | Instruction                      | CPUID | Description                                                                   |
| --------------------------- | -------------------------------- | ----- | ----------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 07 /r` | `VPHSUBSW xmm1, xmm2, xmm3/m128` | AVX   | Subtract 16-bit signed integer horizontally, pack saturated integers to xmm1. |
| `VEX.256.66.0F38.WIG 07 /r` | `VPHSUBSW ymm1, ymm2, ymm3/m256` | AVX2  | Subtract 16-bit signed integer horizontally, pack saturated integers to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` is the operand type code "w Word, regardless of operand-size attribute."
(Volume 2D, section A.2.2, page A-3); the rows subtract 16-bit integers.

For `vphsubsw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed; each result is the
lower word of a pair less the higher one:

```
xmm2        8      7 -10000 -30000      4      3  10000  30000
xmm3       80     70     60     50      1 -32768     20     10
      --------------------------------------------------------
xmm1      -10    -10 -32768    -10     -1 -20000     -1  20000
```

Word 5 is -32768 - 1, which clamps to -32768; [`vphsubw`](vphsubw.md) would wrap it to 32767.

## Related

- [`phsubsw`](phsubsw.md) -- the legacy SSSE3 form.
- [`vphsubw`](vphsubw.md) -- subtracts adjacent words with wraparound.
- [`vphaddsw`](vphaddsw.md) -- adds adjacent words with saturation.
- [`vpsubsw`](vpsubsw.md) -- subtracts corresponding words of two sources with signed saturation.
