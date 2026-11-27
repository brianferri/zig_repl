# `vhsubpd` -- **V**EX-Encoded **H**orizontal **Sub**tract **P**acked **D**ouble Precision Floating-Point Values

[HSUBPD -- Packed Double Precision Floating-Point Horizontal Subtract](sdm/hsubpd.md)

## Opcodes

| Opcode                    | Instruction                     | CPUID | Description                                                                               |
| ------------------------- | ------------------------------- | ----- | ----------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 7D /r` | `VHSUBPD xmm1,xmm2, xmm3/m128`  | AVX   | Horizontal subtract packed double precision floating-point values from xmm2 and xmm3/mem. |
| `VEX.256.66.0F.WIG 7D /r` | `VHSUBPD ymm1, ymm2, ymm3/m256` | AVX   | Horizontal subtract packed double precision floating-point values from ymm2 and ymm3/mem. |

The rows' description ("Horizontal subtract packed double precision floating-point values") gives
the name in its order, and the `V` stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vhsubpd ymm1, ymm2, ymm3`, naming the elements of `ymm2` a0 to a3 and those of `ymm3` b0 to
b3, lane 0 on the right:

```
lane              3      2      1      0
ymm2 (a)          1      5      2      8
ymm3 (b)         10     40     20     80
            ----------------------------
computes      b2-b3  a2-a3  b0-b1  a0-a1
ymm1             30      4     60      6
```

Each 128-bit half works on its own, as the 128-bit form does, so `a` and `b` differences
alternate.

## Related

- [`hsubpd`](hsubpd.md) -- the legacy SSE3 form.
- [`vhsubps`](vhsubps.md) -- subtracts single precision values.
- [`vhaddpd`](vhaddpd.md) -- adds horizontally.
- [`vsubpd`](vsubpd.md) -- subtracts corresponding elements of two sources.
