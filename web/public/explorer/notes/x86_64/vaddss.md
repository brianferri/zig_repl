# `vaddss` -- **V**EX-Encoded **Add** **S**calar **S**ingle Precision Floating-Point Values

[ADDSS -- Add Scalar Single Precision Floating-Point Values](sdm/addss.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID              | Description                                                                                                            |
| -------------------------- | ---------------------------------------- | ------------------ | ---------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 58 /r`  | `VADDSS xmm1,xmm2, xmm3/m32`             | AVX                | Add the low single precision floating-point value from xmm3/mem to xmm2 and store the result in xmm1.                  |
| `EVEX.LLIG.F3.0F.W0 58 /r` | `VADDSS xmm1{k1}{z}, xmm2, xmm3/m32{er}` | AVX512F OR AVX10.1 | Add the low single precision floating-point value from xmm3/m32 to xmm2 and store the result in xmm1with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             3     2     1     0
xmm2             4     3     2  0.75
xmm3             9     9     9   0.5
            ------------------------
xmm1             4     3     2  1.25
```

Lane 0 is the sum, lanes 1 to 3 are copied from `xmm2`, and the destination register's bits above
127 are zeroed.

## Related

- [`addss`](addss.md) -- the legacy SSE form.
- [`vaddsd`](vaddsd.md) -- adds the lowest double precision value.
- [`vaddps`](vaddps.md) -- adds every element.
- [`vsubss`](vsubss.md) -- subtracts.
