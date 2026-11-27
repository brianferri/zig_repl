# `vtestps` -- **V**EX-Encoded Bit **Test** of **P**acked **S**ingle Precision Floating-Point Values

[VTESTPD/VTESTPS -- Packed Bit Test](sdm/vtestpd.md)

## Opcodes

| Opcode                     | Instruction               | CPUID | Description                                                                                         |
| -------------------------- | ------------------------- | ----- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 0E /r` | `VTESTPS xmm1, xmm2/m128` | AVX   | Set ZF and CF depending on sign bit AND and ANDN of packed single precision floating-point sources. |
| `VEX.256.66.0F38.W0 0E /r` | `VTESTPS ymm1, ymm2/m256` | AVX   | Set ZF and CF depending on sign bit AND and ANDN of packed single precision floating-point sources. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title, "Packed Bit Test", and the rows' description, "packed single
precision floating-point sources", give the rest.

For `vtestps ymm1, ymm2`, lane 0 on the right, only the sign bit of each lane takes part:

```
lane                   7   6   5   4   3   2   1   0
ymm1                   8  -7   6  -5   4  -3   2  -1
ymm1 sign              0   1   0   1   0   1   0   1
ymm2                  -8   7  -6   5  -4   3  -2   1
ymm2 sign              1   0   1   0   1   0   1   0
                    --------------------------------
ymm2 AND ymm1          0   0   0   0   0   0   0   0
ymm2 AND NOT ymm1      1   0   1   0   1   0   1   0
```

No lane is negative in both, so ZF = 1; `ymm2` has negative lanes where `ymm1` is positive, so
CF = 0. Both registers stay as they were.

## Related

- [`vtestpd`](vtestpd.md) -- tests the sign bits of double precision elements.
- [`vptest`](vptest.md) -- tests all the bits.
