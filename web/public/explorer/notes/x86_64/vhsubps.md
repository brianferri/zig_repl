# `vhsubps` -- **V**EX-Encoded **H**orizontal **Sub**tract **P**acked **S**ingle Precision Floating-Point Values

[HSUBPS -- Packed Single Precision Floating-Point Horizontal Subtract](sdm/hsubps.md)

## Opcodes

| Opcode                    | Instruction                     | CPUID | Description                                                                               |
| ------------------------- | ------------------------------- | ----- | ----------------------------------------------------------------------------------------- |
| `VEX.128.F2.0F.WIG 7D /r` | `VHSUBPS xmm1, xmm2, xmm3/m128` | AVX   | Horizontal subtract packed single precision floating-point values from xmm2 and xmm3/mem. |
| `VEX.256.F2.0F.WIG 7D /r` | `VHSUBPS ymm1, ymm2, ymm3/m256` | AVX   | Horizontal subtract packed single precision floating-point values from ymm2 and ymm3/mem. |

The rows' description ("Horizontal subtract packed single precision floating-point values") gives
the name in its order, and the `V` stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vhsubps ymm1, ymm2, ymm3`, naming the elements of `ymm2` a0 to a7 and those of `ymm3` b0 to
b7, lane 0 on the right:

```
lane              7      6      5      4      3      2      1      0
ymm2 (a)          6      7      3      9      1      5      2      8
ymm3 (b)         60     70     30     90     10     50     20     80
            --------------------------------------------------------
computes      b6-b7  b4-b5  a6-a7  a4-a5  b2-b3  b0-b1  a2-a3  a0-a1
ymm1             10     60      1      6     40     60      4      6
```

Each 128-bit half works on its own, as the 128-bit form does.

## Related

- [`hsubps`](hsubps.md) -- the legacy SSE3 form.
- [`vhsubpd`](vhsubpd.md) -- subtracts double precision values.
- [`vhaddps`](vhaddps.md) -- adds horizontally.
- [`vsubps`](vsubps.md) -- subtracts corresponding elements of two sources.
