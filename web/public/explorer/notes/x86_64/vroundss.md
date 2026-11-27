# `vroundss` -- **V**EX-Encoded **Round** **S**calar **S**ingle Precision Floating-Point Values

[ROUNDSS -- Round Scalar Single Precision Floating-Point Values](sdm/roundss.md)

## Opcodes

| Opcode                         | Instruction                           | CPUID | Description                                                                                                                                                                                                                                                  |
| ------------------------------ | ------------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.66.0F3A.WIG 0A /r ib` | `VROUNDSS xmm1, xmm2, xmm3/m32, imm8` | AVX   | Round the low packed single precision floating-point value in xmm3/m32 and place the result in xmm1. The rounding mode is determined by imm8. Also, upper packed single precision floating-point values (bits[127:32]) from xmm2 are copied to xmm1[127:32]. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vroundss xmm1, xmm2, xmm3, 08h` (bits 3:0 are 1000b: round to nearest even):

```
lane             3     2     1     0
xmm2            a3    a2    a1    a0
xmm3            b3    b2    b1   2.5
            ------------------------
xmm1            a3    a2    a1     2
```

Lane 0 comes from `xmm3` rounded, lanes 1 to 3 from `xmm2`, and the bits of `ymm1` above 127 are
zeroed.

## Related

- [`roundss`](roundss.md) -- the legacy SSE4.1 form.
- [`vroundsd`](vroundsd.md) -- rounds a double precision value.
- [`vroundps`](vroundps.md) -- rounds every element.
