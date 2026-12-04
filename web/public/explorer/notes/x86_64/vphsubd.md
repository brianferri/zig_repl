# `vphsubd` -- **V**EX-Encoded **P**acked **H**orizontal **Sub**tract of **D**oublewords

[PHSUBW/PHSUBD -- Packed Horizontal Subtract](sdm/phsubw.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                                 |
| --------------------------- | ------------------------------- | ----- | ----------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 06 /r` | `VPHSUBD xmm1, xmm2, xmm3/m128` | AVX   | Subtract 32-bit signed integers horizontally, pack to xmm1. |
| `VEX.256.66.0F38.WIG 06 /r` | `VPHSUBD ymm1, ymm2, ymm3/m256` | AVX2  | Subtract 32-bit signed integers horizontally, pack to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` is the operand type code "d Doubleword, regardless of operand-size
attribute." (Volume 2D, section A.2.2, page A-2); the rows subtract 32-bit integers.

The entry's Description gives the order: "(V)PHSUBD performs horizontal subtraction on each
adjacent pair of 32-bit signed integers by subtracting the most significant doubleword from the
least significant doubleword of each pair".

For the AVX2 form `vphsubd ymm1, ymm2, ymm3`, doubleword 0 on the right:

```
ymm2     8   7   6   5   4   3   2   1
ymm3    80  70  60  50  40  30  20  10
      --------------------------------
ymm1   -10 -10  -1  -1 -10 -10  -1  -1
```

Each 128-bit half works on its own: the low half of `ymm1` contains 1 - 2 and 3 - 4 from `ymm2`,
then 10 - 20 and 30 - 40 from `ymm3`, and the high half does the same with the high halves.

## Related

- [`phsubd`](phsubd.md) -- the legacy SSSE3 form.
- [`vphsubw`](vphsubw.md) -- subtracts adjacent words.
- [`vphaddd`](vphaddd.md) -- adds adjacent doublewords.
