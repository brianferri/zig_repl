# `vmaxss` -- **V**EX-Encoded Return **Max**imum **S**calar **S**ingle Precision Floating-Point Value

[MAXSS -- Return Maximum Scalar Single Precision Floating-Point Value](sdm/maxss.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID              | Description                                                                                |
| -------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------ |
| `VEX.LIG.F3.0F.WIG 5F /r`  | `VMAXSS xmm1, xmm2, xmm3/m32`              | AVX                | Return the maximum scalar single precision floating-point value between xmm3/m32 and xmm2. |
| `EVEX.LLIG.F3.0F.W0 5F /r` | `VMAXSS xmm1 {k1}{z}, xmm2, xmm3/m32{sae}` | AVX512F OR AVX10.1 | Return the maximum scalar single precision floating-point value between xmm3/m32 and xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmaxss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane              3      2      1      0
xmm2            0.5   0.25  0.125   -1.5
xmm3              8      8      8   -2.5
            ----------------------------
xmm1            0.5   0.25  0.125   -1.5
```

Lane 0 is the larger value, lanes 1 to 3 are copied from `xmm2`, and the destination register's bits
above 127 are zeroed.

## Related

- [`maxss`](maxss.md) -- the legacy SSE form.
- [`vmaxsd`](vmaxsd.md) -- returns the maximum scalar double precision value.
- [`vmaxps`](vmaxps.md) -- returns the maximum of every element.
- [`vminss`](vminss.md) -- returns the minimum.
