# `vhaddpd` -- **V**EX-Encoded **H**orizontal **Add** **P**acked **D**ouble Precision Floating-Point Values

[HADDPD -- Packed Double Precision Floating-Point Horizontal Add](sdm/haddpd.md)

## Opcodes

| Opcode                    | Instruction                     | CPUID | Description                                                                          |
| ------------------------- | ------------------------------- | ----- | ------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG 7C /r` | `VHADDPD xmm1,xmm2, xmm3/m128`  | AVX   | Horizontal add packed double precision floating-point values from xmm2 and xmm3/mem. |
| `VEX.256.66.0F.WIG 7C /r` | `VHADDPD ymm1, ymm2, ymm3/m256` | AVX   | Horizontal add packed double precision floating-point values from ymm2 and ymm3/mem. |

The rows' description ("Horizontal add packed double precision floating-point values") gives the
name in its order, and the `V` stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vhaddpd ymm1, ymm2, ymm3`, naming the elements of `ymm2` a0 to a3 and those of `ymm3` b0 to
b3, lane 0 on the right:

```
lane              3      2      1      0
ymm2 (a)          4      3      2      1
ymm3 (b)         40     30     20     10
            ----------------------------
computes      b3+b2  a3+a2  b1+b0  a1+a0
ymm1             70      7     30      3
```

Each 128-bit half works on its own, as the 128-bit form does, so `a` and `b` sums alternate.

## Related

- [`haddpd`](haddpd.md) -- the legacy SSE3 form.
- [`vhaddps`](vhaddps.md) -- adds single precision values.
- [`vhsubpd`](vhsubpd.md) -- subtracts horizontally.
- [`vaddpd`](vaddpd.md) -- adds corresponding elements of two sources.
