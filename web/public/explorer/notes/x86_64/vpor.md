# `vpor` -- **V**EX-Encoded **P**acked Bitwise Logical **OR**

[POR -- Bitwise Logical OR](sdm/por.md)

## Opcodes

| Opcode                    | Instruction                  | CPUID | Description                       |
| ------------------------- | ---------------------------- | ----- | --------------------------------- |
| `VEX.128.66.0F.WIG EB /r` | `VPOR xmm1, xmm2, xmm3/m128` | AVX   | Bitwise OR of xmm2/m128 and xmm3. |
| `VEX.256.66.0F.WIG EB /r` | `VPOR ymm1, ymm2, ymm3/m256` | AVX2  | Bitwise OR of ymm2/m256 and ymm3. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest, and the EVEX rows of the same opcode, "Bitwise
OR of packed doubleword integers", give the "packed".

For `vpor ymm1, ymm2, ymm3`, one byte of each register drawn bit by bit, bit 0 on the right:

```
bit            7   6   5   4   3   2   1   0
ymm2           1   1   0   0   1   0   1   0
ymm3           1   0   1   0   0   1   1   0
            --------------------------------
ymm1           1   1   1   0   1   1   1   0
```

A result bit is 1 where either source has a 1, and all 256 bits combine the same way.

## Related

- [`por`](por.md) -- the legacy MMX and SSE2 form.
- [`vpand`](vpand.md) -- the bitwise AND.
- [`vpxor`](vpxor.md) -- the bitwise exclusive OR.
- [`vorps`](vorps.md), [`vorpd`](vorpd.md) -- the bitwise OR of floating-point values.
