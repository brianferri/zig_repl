# `vaddsd` -- **V**EX-Encoded **Add** **S**calar **D**ouble Precision Floating-Point Values

[ADDSD -- Add Scalar Double Precision Floating-Point Values](sdm/addsd.md)

## Opcodes

| Opcode                     | Instruction                               | CPUID              | Description                                                                                                             |
| -------------------------- | ----------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.WIG 58 /r`  | `VADDSD xmm1, xmm2, xmm3/m64`             | AVX                | Add the low double precision floating-point value from xmm3/mem to xmm2 and store the result in xmm1.                   |
| `EVEX.LLIG.F2.0F.W1 58 /r` | `VADDSD xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Add the low double precision floating-point value from xmm3/m64 to xmm2 and store the result in xmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddsd xmm1, xmm2, xmm3`, lane 0 on the right:

```
lane               1       0
xmm2             6.5      -1
xmm3               3  -0.125
            ----------------
xmm1             6.5  -1.125
```

Lane 0 is the sum, lane 1 is copied from `xmm2`, and the destination register's bits above 127 are
zeroed.

## Related

- [`addsd`](addsd.md) -- the legacy SSE2 form.
- [`vaddss`](vaddss.md) -- adds the lowest single precision value.
- [`vaddpd`](vaddpd.md) -- adds every element.
- [`vsubsd`](vsubsd.md) -- subtracts.
