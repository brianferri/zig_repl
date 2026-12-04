# `vdppd` -- **V**EX-Encoded **D**ot **P**roduct of **P**acked **D**ouble Precision Floating-Point Values

[DPPD -- Dot Product of Packed Double Precision Floating-Point Values](sdm/dppd.md)

## Opcodes

| Opcode                         | Instruction                        | CPUID | Description                                                                                                                                                                                                                     |
| ------------------------------ | ---------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 41 /r ib` | `VDPPD xmm1,xmm2, xmm3/m128, imm8` | AVX   | Selectively multiply packed double precision floating-point values from xmm2 with packed double precision floating-point values from xmm3, add and selectively store the packed double precision floating-point values to xmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bits 5:4 of the immediate select which products enter the sum, and bits 1:0 select which
elements of the destination receive it; the others are set to zero.

For `vdppd xmm1, xmm2, xmm3, 32h`, lane 0 on the right, bits 5:4 (11b) include both products and
bits 1:0 (10b) send their sum, 8 + 15 = 23, to lane 1 only:

```
lane               1   0
xmm2               3   2
xmm3               5   4
imm8 bits 5:4      1   1
                --------
products          15   8
imm8 bits 1:0      1   0
                --------
xmm1              23   0
```

The bits of `ymm1` above 127 are zeroed.

## Related

- [`dppd`](dppd.md) -- the legacy SSE4.1 form.
- [`vdpps`](vdpps.md) -- the single precision form.
- [`vmulpd`](vmulpd.md) -- multiplies element by element and stores each product.
- [`vhaddpd`](vhaddpd.md) -- adds adjacent pairs.
