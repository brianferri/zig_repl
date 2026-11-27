# `vmulsd` -- **V**EX-Encoded **Mul**tiply **S**calar **D**ouble Precision Floating-Point Value

[MULSD -- Multiply Scalar Double Precision Floating-Point Value](sdm/mulsd.md)

| Opcode                     | Instruction                                | CPUID              | Description                                                                                                              |
| -------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.WIG 59 /r`  | `VMULSD xmm1,xmm2, xmm3/m64`               | AVX                | Multiply the low double precision floating-point value in xmm3/m64 by low double precision floating-point value in xmm2. |
| `EVEX.LLIG.F2.0F.W1 59 /r` | `VMULSD xmm1 {k1}{z}, xmm2, xmm3/m64 {er}` | AVX512F OR AVX10.1 | Multiply the low double precision floating-point value in xmm3/m64 by low double precision floating-point value in xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmulsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane              1      0
xmm2             -5   -1.5
xmm3              2    1.5
            --------------
xmm1             -5  -2.25
```

Lane 0 is the product, lane 1 is copied from `xmm2`, and the destination register's bits above 127
are zeroed.

## Related

- [`mulsd`](mulsd.md) -- the legacy SSE2 form.
- [`vmulss`](vmulss.md) -- multiplies single precision values.
- [`vmulpd`](vmulpd.md) -- multiplies every element.
- [`vdivsd`](vdivsd.md) -- divides.
- [`vfmadd231sd`](vfmadd231sd.md) -- fused multiply-add.
