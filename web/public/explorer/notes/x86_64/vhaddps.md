# `vhaddps` -- **V**EX-Encoded **H**orizontal **Add** **P**acked **S**ingle Precision Floating-Point Values

[HADDPS -- Packed Single Precision Floating-Point Horizontal Add](sdm/haddps.md)

## Opcodes

| Opcode                    | Instruction                     | CPUID | Description                                                                          |
| ------------------------- | ------------------------------- | ----- | ------------------------------------------------------------------------------------ |
| `VEX.128.F2.0F.WIG 7C /r` | `VHADDPS xmm1, xmm2, xmm3/m128` | AVX   | Horizontal add packed single precision floating-point values from xmm2 and xmm3/mem. |
| `VEX.256.F2.0F.WIG 7C /r` | `VHADDPS ymm1, ymm2, ymm3/m256` | AVX   | Horizontal add packed single precision floating-point values from ymm2 and ymm3/mem. |

The rows' description ("Horizontal add packed single precision floating-point values") gives the
name in its order, and the `V` stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vhaddps ymm1, ymm2, ymm3`, naming the elements of `ymm2` a0 to a7 and those of `ymm3` b0 to
b7, lane 0 on the right:

```
lane              7      6      5      4      3      2      1      0
ymm2 (a)          8      7      6      5      4      3      2      1
ymm3 (b)         80     70     60     50     40     30     20     10
            --------------------------------------------------------
computes      b7+b6  b5+b4  a7+a6  a5+a4  b3+b2  b1+b0  a3+a2  a1+a0
ymm1            150    110     15     11     70     30      7      3
```

Each 128-bit half works on its own, as the 128-bit form does.

## Related

- [`haddps`](haddps.md) -- the legacy SSE3 form.
- [`vhaddpd`](vhaddpd.md) -- adds double precision values.
- [`vhsubps`](vhsubps.md) -- subtracts horizontally.
- [`vaddps`](vaddps.md) -- adds corresponding elements of two sources.
