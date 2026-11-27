# `vroundsd` -- **V**EX-Encoded **Round** **S**calar **D**ouble Precision Floating-Point Values

[ROUNDSD -- Round Scalar Double Precision Floating-Point Values](sdm/roundsd.md)

## Opcodes

| Opcode                         | Instruction                           | CPUID | Description                                                                                                                                                                                                                                          |
| ------------------------------ | ------------------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F3A.WIG 0B /r ib` | `VROUNDSD xmm1, xmm2, xmm3/m64, imm8` | AVX   | Round the low packed double precision floating-point value in xmm3/m64 and place the result in xmm1. The rounding mode is determined by imm8. Upper packed double precision floating-point value (bits[127:64]) from xmm2 is copied to xmm1[127:64]. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vroundsd xmm1, xmm2, xmm3, 0Ah` (bits 3:0 are 1010b: round up):

```
lane             1     0
xmm2            a1    a0
xmm3            b1  -0.5
            ------------
xmm1            a1    -0
```

Lane 0 comes from `xmm3` rounded, lane 1 from `xmm2`, and the bits of `ymm1` above 127 are
zeroed. Rounded up, -0.5 becomes -0: the sign stays.

## Related

- [`roundsd`](roundsd.md) -- the legacy SSE4.1 form.
- [`vroundss`](vroundss.md) -- rounds a single precision value.
- [`vroundpd`](vroundpd.md) -- rounds every element.
