# `vmulss` -- **V**EX-Encoded **Mul**tiply **S**calar **S**ingle Precision Floating-Point Values

[MULSS -- Multiply Scalar Single Precision Floating-Point Values](sdm/mulss.md)

| Opcode                     | Instruction                                | CPUID              | Description                                                                                                                  |
| -------------------------- | ------------------------------------------ | ------------------ | ---------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 59 /r`  | `VMULSS xmm1,xmm2, xmm3/m32`               | AVX                | Multiply the low single precision floating-point value in xmm3/m32 by the low single precision floating-point value in xmm2. |
| `EVEX.LLIG.F3.0F.W0 59 /r` | `VMULSS xmm1 {k1}{z}, xmm2, xmm3/m32 {er}` | AVX512F OR AVX10.1 | Multiply the low single precision floating-point value in xmm3/m32 by the low single precision floating-point value in xmm2. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmulss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             3     2     1     0
xmm2             8     6     4   2.5
xmm3             0     0     0     4
            ------------------------
xmm1             8     6     4    10
```

Lane 0 is the product, lanes 1 to 3 are copied from `xmm2`, and the destination register's bits
above 127 are zeroed.

## Related

- [`mulss`](mulss.md) -- the legacy SSE form.
- [`vmulsd`](vmulsd.md) -- multiplies double precision values.
- [`vmulps`](vmulps.md) -- multiplies every element.
- [`vdivss`](vdivss.md) -- divides.
- [`vfmadd231ss`](vfmadd231ss.md) -- fused multiply-add.
