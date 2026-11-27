# `vphaddw` -- **V**EX-Encoded **P**acked **H**orizontal **Add** of **W**ords

[PHADDW/PHADDD -- Packed Horizontal Add](sdm/phaddw.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                            |
| --------------------------- | ------------------------------- | ----- | ------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 01 /r` | `VPHADDW xmm1, xmm2, xmm3/m128` | AVX   | Add 16-bit integers horizontally, pack to xmm1.        |
| `VEX.256.66.0F38.WIG 01 /r` | `VPHADDW ymm1, ymm2, ymm3/m256` | AVX2  | Add 16-bit signed integers horizontally, pack to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` is the operand type code "w Word, regardless of operand-size attribute."
(Volume 2D, section A.2.2, page A-3); the rows add 16-bit integers.

The entry's Description says what "horizontal" means: "(V)PHADDW adds two adjacent 16-bit signed
integers horizontally from the source and destination operands and packs the 16-bit signed
results to the destination operand (first operand)."

For `vphaddw xmm1, xmm2, xmm3`, word 0 on the right:

```
xmm2     8   7   6   5   4   3   2   1
xmm3    80  70  60  50  40  30  20  10
      --------------------------------
xmm1   150 110  70  30  15  11   7   3
```

Words 0 to 3 of `xmm1` are the sums of the four pairs of `xmm2` (1 + 2, 3 + 4, ...), and words 4
to 7 the sums of the pairs of `xmm3`.

## Related

- [`phaddw`](phaddw.md) -- the legacy SSSE3 form.
- [`vphaddd`](vphaddd.md) -- adds adjacent doublewords.
- [`vphaddsw`](vphaddsw.md) -- adds adjacent words with signed saturation.
- [`vphsubw`](vphsubw.md) -- subtracts adjacent words.
- [`vpaddw`](vpaddw.md) -- adds corresponding words of two sources.
