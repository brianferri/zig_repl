# `dppd` -- **D**ot **P**roduct of **P**acked **D**ouble Precision Floating-Point Values

[DPPD -- Dot Product of Packed Double Precision Floating-Point Values](sdm/dppd.md)

## Opcodes

| Opcode              | Instruction                  | CPUID  | Description                                                                                                                                                                                                                     |
| ------------------- | ---------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 41 /r ib` | `DPPD xmm1, xmm2/m128, imm8` | SSE4_1 | Selectively multiply packed double precision floating-point values from xmm1 with packed double precision floating-point values from xmm2, add and selectively store the packed double precision floating-point values to xmm1. |

Bits 5:4 of the immediate pick which products enter the sum, and bits 1:0 pick which elements of
the destination receive it; the others are set to zero.

For `dppd xmm1, xmm2, 31h`, lane 0 on the right, bits 5:4 (11b) include both products and bits 1:0
(01b) send their sum, 8 + 15 = 23, to lane 0 only:

```
lane               1   0
xmm1               3   2
xmm2               5   4
imm8 bits 5:4      1   1
                --------
products          15   8
imm8 bits 1:0      0   1
                --------
xmm1               0  23
```

## Related

- [`vdppd`](vdppd.md) -- the VEX form.
- [`dpps`](dpps.md) -- the single precision version.
- [`haddpd`](haddpd.md) -- adds the elements within each operand.
