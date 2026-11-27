# `vpand` -- **V**EX-Encoded **P**acked Integer Logical **AND**

[PAND -- Logical AND](sdm/pand.md)

## Opcodes

| Opcode                    | Instruction                    | CPUID | Description                                                  |
| ------------------------- | ------------------------------ | ----- | ------------------------------------------------------------ |
| `VEX.128.66.0F.WIG DB /r` | `VPAND xmm1, xmm2, xmm3/m128`  | AVX   | Bitwise AND of xmm3/m128 and xmm.                            |
| `VEX.256.66.0F.WIG DB /r` | `VPAND ymm1, ymm2, ymm3/.m256` | AVX2  | Bitwise AND of ymm2, and ymm3/m256 and store result in ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `P` comes from the same table's EVEX rows, which describe a "Bitwise AND of
packed doubleword integers"; those rows are the `VPANDD` and `VPANDQ` mnemonics.

For `vpand ymm1, ymm2, ymm3`, one byte of each register drawn bit by bit, bit 0 on the right:

```
bit            7   6   5   4   3   2   1   0
ymm2           1   1   0   0   1   0   1   0
ymm3           1   0   1   0   0   1   1   0
            --------------------------------
ymm1           1   0   0   0   0   0   1   0
```

A result bit is 1 only where both sources have a 1, and all 256 bits combine the same way.

## Related

- [`pand`](pand.md) -- the legacy form.
- [`vpandn`](vpandn.md) -- inverts the first source before the AND.
- [`vpor`](vpor.md) -- ORs.
- [`vpxor`](vpxor.md) -- XORs.
- [`vandps`](vandps.md) -- the AND for packed single precision values.
