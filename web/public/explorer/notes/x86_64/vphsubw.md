# `vphsubw` -- **V**EX-Encoded **P**acked **H**orizontal **Sub**tract of **W**ords

[PHSUBW/PHSUBD -- Packed Horizontal Subtract](sdm/phsubw.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                                 |
| --------------------------- | ------------------------------- | ----- | ----------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 05 /r` | `VPHSUBW xmm1, xmm2, xmm3/m128` | AVX   | Subtract 16-bit signed integers horizontally, pack to xmm1. |
| `VEX.256.66.0F38.WIG 05 /r` | `VPHSUBW ymm1, ymm2, ymm3/m256` | AVX2  | Subtract 16-bit signed integers horizontally, pack to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` is the operand type code "w Word, regardless of operand-size attribute."
(Volume 2D, section A.2.2, page A-3); the rows subtract 16-bit integers.

The entry's Description gives the order: "(V)PHSUBW performs horizontal subtraction on each
adjacent pair of 16-bit signed integers by subtracting the most significant word from the least
significant word of each pair in the source and destination operands".

For `vphsubw xmm1, xmm2, xmm3`, word 0 on the right:

```
xmm2     8   7   6   5   4   3   2   1
xmm3    80  70  60  50  40  30  20  10
      --------------------------------
xmm1   -10 -10 -10 -10  -1  -1  -1  -1
```

Each result is the lower word of a pair less the higher one: word 0 is 1 - 2 and word 4 is
10 - 20. Words 0 to 3 come from `xmm2` and words 4 to 7 from `xmm3`.

## Related

- [`phsubw`](phsubw.md) -- the legacy SSSE3 form.
- [`vphsubd`](vphsubd.md) -- subtracts adjacent doublewords.
- [`vphsubsw`](vphsubsw.md) -- subtracts adjacent words with saturation.
- [`vphaddw`](vphaddw.md) -- adds adjacent words.
