# `pclmulqdq` -- **P**acked **C**arry-**L**ess **Mul**tiplication, **Q**word to **D**ouble **Q**word

[PCLMULQDQ -- Carry-Less Multiplication Quadword](sdm/pclmulqdq.md)

## Opcodes

| Opcode              | Instruction                       | CPUID     | Description                                                                                                                                                                                                          |
| ------------------- | --------------------------------- | --------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 44 /r ib` | `PCLMULQDQ xmm1, xmm2/m128, imm8` | PCLMULQDQ | Performs carry-less multiplication of one quadword of xmm1 by one quadword of xmm2/m128, stores the 128-bit result in xmm1. The immediate is used to determine which quadwords of xmm1 and xmm2/m128 should be used. |

The entry title gives Carry-Less Multiplication Quadword, and the opcode table stores the product
as a 128-bit result, a double quadword. The SDM doesn't spell out the leading P; its description
calls the operation "packed carry-less multiplication".

Bit 0 of the immediate picks the low or high quadword of the destination, bit 4 that of the
source. Carry-less means each bit of the product is the XOR of the partial-product bits of its
column, as the entry's Operation section spells out.

For `pclmulqdq xmm1, xmm2, 0x10`, bit 0 of the immediate is 0 and picks quadword 0 of `xmm1`, `a`;
bit 4 is 1 and picks quadword 1 of `xmm2`, `b`. With `a = 11` and `b = 7`, bit 0 on the right:

```
bit                6   5   4   3   2   1   0
a = 11                         1   0   1   1
b = 7                          0   1   1   1
                ----------------------------
a << 0                         1   0   1   1
a << 1                     1   0   1   1
a << 2                 1   0   1   1
                ----------------------------
xor = 49           0   1   1   0   0   0   1
```

Each set bit of `b` contributes a copy of `a` shifted by its index, and each column XORs its
bits. An ordinary multiply adds the same rows with carries and gets 77. The 128-bit result, 49,
replaces all of `xmm1`.

## Related

- [`vpclmulqdq`](vpclmulqdq.md) -- the VEX form.
- [`pmuludq`](pmuludq.md) -- the ordinary unsigned product of doublewords.
