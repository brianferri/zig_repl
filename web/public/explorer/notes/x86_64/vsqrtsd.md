# `vsqrtsd` -- **V**EX-Encoded **Sq**uare **R**oo**t** of **S**calar **D**ouble Precision Floating-Point Value

[SQRTSD -- Compute Square Root of Scalar Double Precision Floating-Point Value](sdm/sqrtsd.md)

| Opcode                    | Instruction                                | CPUID              | Description                                                                                                                                                                                                                                |
| ------------------------- | ------------------------------------------ | ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.WIG 51/r`  | `VSQRTSD xmm1,xmm2, xmm3/m64`              | AVX                | Computes square root of the low double precision floating-point value in xmm3/m64 and stores the results in xmm1. Also, upper double precision floating-point value (bits[127:64]) from xmm2 is copied to xmm1[127:64].                    |
| `EVEX.LLIG.F2.0F.W1 51/r` | `VSQRTSD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Computes square root of the low double precision floating-point value in xmm3/m64 and stores the results in xmm1 under writemask k1. Also, upper double precision floating-point value (bits[127:64]) from xmm2 is copied to xmm1[127:64]. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsqrtsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane             1     0
xmm2          -1.5     8
xmm3             2  2.25
            ------------
xmm1          -1.5   1.5
```

Lane 0 is the square root of the `xmm3` value, lane 1 is copied from `xmm2`, and the destination
register's bits above 127 are zeroed.

## Related

- [`sqrtsd`](sqrtsd.md) -- the legacy SSE2 form.
- [`vsqrtss`](vsqrtss.md) -- the single precision form.
- [`vsqrtpd`](vsqrtpd.md) -- computes the square root of every element.
