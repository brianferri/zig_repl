# `vmaxsd` -- **V**EX-Encoded Return **Max**imum **S**calar **D**ouble Precision Floating-Point Value

[MAXSD -- Return Maximum Scalar Double Precision Floating-Point Value](sdm/maxsd.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID              | Description                                                                                |
| -------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.WIG 5F /r`  | `VMAXSD xmm1, xmm2, xmm3/m64`              | AVX                | Return the maximum scalar double precision floating-point value between xmm3/m64 and xmm2. |
| `EVEX.LLIG.F2.0F.W1 5F /r` | `VMAXSD xmm1 {k1}{z}, xmm2, xmm3/m64{sae}` | AVX512F OR AVX10.1 | Return the maximum scalar double precision floating-point value between xmm3/m64 and xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmaxsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             1     0
xmm2             7   NaN
xmm3             1    -6
            ------------
xmm1             7    -6
```

Lane 0 of `xmm2` is a NaN, so lane 0 is the `xmm3` value. Lane 1 is copied from `xmm2`, and the
destination register's bits above 127 are zeroed.

## Related

- [`maxsd`](maxsd.md) -- the legacy SSE2 form.
- [`vmaxss`](vmaxss.md) -- returns the maximum scalar single precision value.
- [`vmaxpd`](vmaxpd.md) -- returns the maximum of every element.
- [`vminsd`](vminsd.md) -- returns the minimum.
