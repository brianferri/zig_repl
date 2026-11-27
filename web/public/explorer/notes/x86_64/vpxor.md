# `vpxor` -- **V**EX-Encoded **P**acked Logical E**x**clusive **OR**

[PXOR -- Logical Exclusive OR](sdm/pxor.md)

## Opcodes

| Opcode                    | Instruction                   | CPUID | Description                        |
| ------------------------- | ----------------------------- | ----- | ---------------------------------- |
| `VEX.128.66.0F.WIG EF /r` | `VPXOR xmm1, xmm2, xmm3/m128` | AVX   | Bitwise XOR of xmm3/m128 and xmm2. |
| `VEX.256.66.0F.WIG EF /r` | `VPXOR ymm1, ymm2, ymm3/m256` | AVX2  | Bitwise XOR of ymm3/m256 and ymm2. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest, and the EVEX rows of the same opcode, "Bitwise
XOR of packed doubleword integers", give the "packed".

For `vpxor ymm1, ymm2, ymm3`, one byte of each register drawn bit by bit, bit 0 on the right:

```
bit            7   6   5   4   3   2   1   0
ymm2           1   1   0   0   1   0   1   0
ymm3           1   0   1   0   0   1   1   0
            --------------------------------
ymm1           0   1   1   0   1   1   0   0
```

A result bit is 1 where the sources differ, and all 256 bits combine the same way.

## Related

- [`pxor`](pxor.md) -- the legacy MMX and SSE2 form.
- [`vpand`](vpand.md) -- the bitwise AND.
- [`vpor`](vpor.md) -- the bitwise OR.
- [`vxorps`](vxorps.md), [`vxorpd`](vxorpd.md) -- the bitwise XOR of floating-point values.
