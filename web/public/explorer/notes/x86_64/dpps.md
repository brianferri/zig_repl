# `dpps` -- **D**ot **P**roduct of **P**acked **S**ingle Precision Floating-Point Values

[DPPS -- Dot Product of Packed Single Precision Floating-Point Values](sdm/dpps.md)

## Opcodes

| Opcode              | Instruction                  | CPUID  | Description                                                                                                                                                                                                                                    |
| ------------------- | ---------------------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 40 /r ib` | `DPPS xmm1, xmm2/m128, imm8` | SSE4_1 | Selectively multiply packed single precision floating-point values from xmm1 with packed single precision floating-point values from xmm2, add and selectively store the packed single precision floating-point values or zero values to xmm1. |

Bits 7:4 of the immediate pick which products enter the sum, and bits 3:0 pick which elements of
the destination receive it; the others are set to zero.

For `dpps xmm1, xmm2, 75h`, lane 0 on the right, bits 7:4 (0111b) include the products of lanes 0
to 2 and bits 3:0 (0101b) send their sum, 5 + 12 + 21 = 38, to lanes 0 and 2:

```
lane               3   2   1   0
xmm1               4   3   2   1
xmm2               8   7   6   5
imm8 bits 7:4      0   1   1   1
                ----------------
products           0  21  12   5
imm8 bits 3:0      0   1   0   1
                ----------------
xmm1               0  38   0  38
```

## Related

- [`vdpps`](vdpps.md) -- the VEX form.
- [`dppd`](dppd.md) -- the double precision version.
- [`haddps`](haddps.md) -- adds adjacent elements within each operand.
