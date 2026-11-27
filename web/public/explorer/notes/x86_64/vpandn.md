# `vpandn` -- **V**EX-Encoded **P**acked Integer Logical **AND** **N**OT

[PANDN -- Logical AND NOT](sdm/pandn.md)

## Opcodes

| Opcode                    | Instruction                    | CPUID | Description                                                      |
| ------------------------- | ------------------------------ | ----- | ---------------------------------------------------------------- |
| `VEX.128.66.0F.WIG DF /r` | `VPANDN xmm1, xmm2, xmm3/m128` | AVX   | Bitwise AND NOT of xmm3/m128 and xmm2.                           |
| `VEX.256.66.0F.WIG DF /r` | `VPANDN ymm1, ymm2, ymm3/m256` | AVX2  | Bitwise AND NOT of ymm2, and ymm3/m256 and store result in ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `P` comes from the same table's EVEX rows, which describe a "Bitwise AND NOT
of packed doubleword integers"; those rows are the `VPANDND` and `VPANDNQ` mnemonics.

The entry's Description gives the operand order: it "Performs a bitwise logical NOT operation on
the first source operand, then performs bitwise AND with second source operand".

For `vpandn ymm1, ymm2, ymm3`, one byte of each register drawn bit by bit, bit 0 on the right:

```
bit            7   6   5   4   3   2   1   0
ymm2           1   1   0   0   1   0   1   0
NOT ymm2       0   0   1   1   0   1   0   1
ymm3           1   0   1   0   0   1   1   0
            --------------------------------
ymm1           0   0   1   0   0   1   0   0
```

Only `ymm2` is inverted: a result bit is 1 where `ymm3` has a 1 and `ymm2` has a 0. All 256 bits
combine the same way.

## Related

- [`pandn`](pandn.md) -- the legacy form.
- [`vpand`](vpand.md) -- ANDs both sources as they are.
- [`vandnps`](vandnps.md) -- the AND NOT for packed single precision values.
- [`andn`](andn.md) -- the BMI1 AND NOT on general-purpose registers.
