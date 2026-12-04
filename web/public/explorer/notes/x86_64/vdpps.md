# `vdpps` -- **V**EX-Encoded **D**ot **P**roduct of **P**acked **S**ingle Precision Floating-Point Values

[DPPS -- Dot Product of Packed Single Precision Floating-Point Values](sdm/dpps.md)

## Opcodes

| Opcode                         | Instruction                         | CPUID | Description                                                                                                                                                                             |
| ------------------------------ | ----------------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 40 /r ib` | `VDPPS xmm1,xmm2, xmm3/m128, imm8`  | AVX   | Multiply packed single precision floating-point values from xmm1 with packed single precision floating-point values from xmm2/mem selectively add and store to xmm1.                    |
| `VEX.256.66.0F3A.WIG 40 /r ib` | `VDPPS ymm1, ymm2, ymm3/m256, imm8` | AVX   | Multiply packed single precision floating-point values from ymm2 with packed single precision floating-point values from ymm3/mem, selectively add pairs of elements and store to ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bits 7:4 of the immediate select which products enter the sum, and bits 3:0 select which
elements of the destination receive it; the others are set to zero.

For `vdpps ymm1, ymm2, ymm3, F3h`, lane 0 on the right, each 128-bit half reads the same imm8
bits and makes a dot product of its own: bits 7:4 (1111b) include all four products, and bits 3:0
(0011b) send each half's sum to its two low lanes:

```
lane               7   6   5   4   3   2   1   0
ymm2               8   7   6   5   4   3   2   1
ymm3               1   1   1   1   2   2   2   2
imm8 bits 7:4      1   1   1   1   1   1   1   1
                --------------------------------
products           8   7   6   5   8   6   4   2
imm8 bits 3:0      0   0   1   1   0   0   1   1
                --------------------------------
ymm1               0   0  26  26   0   0  20  20
```

The low half sums to 2 + 4 + 6 + 8 = 20 and the high half to 5 + 6 + 7 + 8 = 26.

## Related

- [`dpps`](dpps.md) -- the legacy SSE4.1 form.
- [`vdppd`](vdppd.md) -- the double precision form.
- [`vmulps`](vmulps.md) -- multiplies element by element and stores each product.
- [`vhaddps`](vhaddps.md) -- adds adjacent pairs.
