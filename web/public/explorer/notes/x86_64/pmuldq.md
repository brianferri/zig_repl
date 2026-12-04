# `pmuldq` -- **P**acked **Mul**tiply of **D**oublewords to **Q**uadwords

[PMULDQ -- Multiply Packed Doubleword Integers](sdm/pmuldq.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                                                                                                   |
| ---------------- | ------------------------ | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 28 /r` | `PMULDQ xmm1, xmm2/m128` | SSE4_1 | Multiply packed signed doubleword integers in xmm1 by packed signed doubleword integers in xmm2/m128, and store the quadword results in xmm1. |

The entry title gives Multiply Packed Doubleword Integers, and the opcode-table description stores
the full products as quadwords.

Only doublewords 0 and 2 of each operand are multiplied, and each signed 64-bit product fills a
whole quadword of the result. For `pmuldq xmm1, xmm2`, doubleword 0 on the right, the bottom row
in quadwords:

```
dword                  3           2           1           0
xmm1                   7 -2147483648           9          -2
xmm2                   8 -2147483648           9           3
            ------------------------------------------------
xmm1             4611686018427387904                      -6
```

Doublewords 1 and 3 don't reach the result. Each doubleword is sign-extended to 64 bits before the
multiply, so -2 x 3 is -6 across the whole quadword.

## Related

- [`vpmuldq`](vpmuldq.md) -- the VEX form.
- [`pmuludq`](pmuludq.md) -- the unsigned version.
- [`pmulld`](pmulld.md) -- multiplies all four doublewords and stores the low halves.
