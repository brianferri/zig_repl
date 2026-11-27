# `vsqrtss` -- **V**EX-Encoded **Sq**uare **R**oo**t** of **S**calar **S**ingle Precision Value

[SQRTSS -- Compute Square Root of Scalar Single Precision Value](sdm/sqrtss.md)

| Opcode                     | Instruction                                | CPUID              | Description                                                                                                                                                                                                                                  |
| -------------------------- | ------------------------------------------ | ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 51 /r`  | `VSQRTSS xmm1, xmm2, xmm3/m32`             | AVX                | Computes square root of the low single precision floating-point value in xmm3/m32 and stores the results in xmm1. Also, upper single precision floating-point values (bits[127:32]) from xmm2 are copied to xmm1[127:32].                    |
| `EVEX.LLIG.F3.0F.W0 51 /r` | `VSQRTSS xmm1 {k1}{z}, xmm2, xmm3/m32{er}` | AVX512F OR AVX10.1 | Computes square root of the low single precision floating-point value in xmm3/m32 and stores the results in xmm1 under writemask k1. Also, upper single precision floating-point values (bits[127:32]) from xmm2 are copied to xmm1[127:32]. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsqrtss xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane               3       2       1       0
xmm2               3       2       1       5
xmm3               0       0       0  0.0625
            --------------------------------
xmm1               3       2       1    0.25
```

Lane 0 is the square root of the `xmm3` value, lanes 1 to 3 are copied from `xmm2`, and the
destination register's bits above 127 are zeroed.

## Related

- [`sqrtss`](sqrtss.md) -- the legacy SSE form.
- [`vsqrtsd`](vsqrtsd.md) -- the double precision form.
- [`vsqrtps`](vsqrtps.md) -- computes the square root of every element.
