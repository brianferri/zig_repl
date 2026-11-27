# `vtestpd` -- **V**EX-Encoded Bit **Test** of **P**acked **D**ouble Precision Floating-Point Values

[VTESTPD/VTESTPS -- Packed Bit Test](sdm/vtestpd.md)

## Opcodes

| Opcode                     | Instruction               | CPUID | Description                                                                                         |
| -------------------------- | ------------------------- | ----- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 0F /r` | `VTESTPD xmm1, xmm2/m128` | AVX   | Set ZF and CF depending on sign bit AND and ANDN of packed double precision floating-point sources. |
| `VEX.256.66.0F38.W0 0F /r` | `VTESTPD ymm1, ymm2/m256` | AVX   | Set ZF and CF depending on sign bit AND and ANDN of packed double precision floating-point sources. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title, "Packed Bit Test", and the rows' description, "packed double
precision floating-point sources", give the rest.

For `vtestpd ymm1, ymm2`, lane 0 on the right, only the sign bit of each lane takes part:

```
lane                     3     2     1     0
ymm1                    -4     3    -2    -1
ymm1 sign                1     0     1     1
ymm2                    -1     3     2  -0.5
ymm2 sign                1     0     0     1
                    ------------------------
ymm2 AND ymm1            1     0     0     1
ymm2 AND NOT ymm1        0     0     0     0
```

Lanes 0 and 3 are negative in both, so ZF = 0; every negative lane of `ymm2` is negative in
`ymm1` too, so CF = 1. Both registers stay as they were.

## Related

- [`vtestps`](vtestps.md) -- tests the sign bits of single precision elements.
- [`vptest`](vptest.md) -- tests all the bits.
