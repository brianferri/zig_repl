# `vpsignd` -- **V**EX-Encoded **P**acked **SIGN** of **D**oubleword Integers

[PSIGNB/PSIGNW/PSIGND -- Packed SIGN](sdm/psignb.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                                                                               |
| --------------------------- | ------------------------------- | ----- | --------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 0A /r` | `VPSIGND xmm1, xmm2, xmm3/m128` | AVX   | Negate/zero/preserve packed doubleword integers in xmm2 depending on the corresponding sign in xmm3/m128. |
| `VEX.256.66.0F38.WIG 0A /r` | `VPSIGND ymm1, ymm2, ymm3/m256` | AVX2  | Negate packed doubleword integers in ymm2 if the corresponding sign in ymm3/m256 is less than zero.       |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "packed doubleword integers", give
the rest.

For the AVX2 form `vpsignd ymm1, ymm2, ymm3`, doubleword 0 on the right, values read as signed;
the sign of each doubleword of `ymm3` decides what happens to the doubleword of `ymm2`:

```
ymm2     42  100   -7   -7   -7  500  500  500
ymm3     -3    0   50    0  -50    9    0   -1
      ----------------------------------------
ymm1    -42    0   -7    0    7  500    0 -500
```

A negative control negates (doubleword 0), a zero control gives 0 (doubleword 1), and a positive
control preserves the doubleword (doubleword 2).

## Related

- [`psignd`](psignd.md) -- the legacy SSSE3 form.
- [`vpsignb`](vpsignb.md), [`vpsignw`](vpsignw.md) -- the byte and word forms.
- [`vpabsd`](vpabsd.md) -- the absolute value of packed doublewords.
