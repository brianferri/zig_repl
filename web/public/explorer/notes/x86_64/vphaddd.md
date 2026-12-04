# `vphaddd` -- **V**EX-Encoded **P**acked **H**orizontal **Add** of **D**oublewords

[PHADDW/PHADDD -- Packed Horizontal Add](sdm/phaddw.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                            |
| --------------------------- | ------------------------------- | ----- | ------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 02 /r` | `VPHADDD xmm1, xmm2, xmm3/m128` | AVX   | Add 32-bit integers horizontally, pack to xmm1.        |
| `VEX.256.66.0F38.WIG 02 /r` | `VPHADDD ymm1, ymm2, ymm3/m256` | AVX2  | Add 32-bit signed integers horizontally, pack to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` is the operand type code "d Doubleword, regardless of operand-size
attribute." (Volume 2D, section A.2.2, page A-2); the rows add 32-bit integers.

The entry's Description says what "horizontal" means: "(V)PHADDD adds two adjacent 32-bit signed
integers horizontally from the source and destination operands and packs the 32-bit signed
results to the destination operand (first operand)."

For the AVX2 form `vphaddd ymm1, ymm2, ymm3`, doubleword 0 on the right:

```
ymm2     8   7   6   5   4   3   2   1
ymm3    80  70  60  50  40  30  20  10
      --------------------------------
ymm1   150 110  15  11  70  30   7   3
```

Each 128-bit half works on its own: the low half of `ymm1` contains the pair sums of the low halves
of `ymm2` (3, 7) then `ymm3` (30, 70), and the high half does the same with the high halves.

## Related

- [`phaddd`](phaddd.md) -- the legacy SSSE3 form.
- [`vphaddw`](vphaddw.md) -- adds adjacent words.
- [`vphsubd`](vphsubd.md) -- subtracts adjacent doublewords.
- [`vpaddd`](vpaddd.md) -- adds corresponding doublewords of two sources.
