# `vpsignb` -- **V**EX-Encoded **P**acked **SIGN** of **B**yte Integers

[PSIGNB/PSIGNW/PSIGND -- Packed SIGN](sdm/psignb.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                                                                         |
| --------------------------- | ------------------------------- | ----- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 08 /r` | `VPSIGNB xmm1, xmm2, xmm3/m128` | AVX   | Negate/zero/preserve packed byte integers in xmm2 depending on the corresponding sign in xmm3/m128. |
| `VEX.256.66.0F38.WIG 08 /r` | `VPSIGNB ymm1, ymm2, ymm3/m256` | AVX2  | Negate packed byte integers in ymm2 if the corresponding sign in ymm3/m256 is less than zero.       |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "packed byte integers", give the
rest.

For `vpsignb xmm1, xmm2, xmm3`, byte 0 on the right, values read as signed; the sign of each byte
of `xmm3` decides what happens to the byte of `xmm2`:

```
xmm2      8    7    6    5    4    3    2    1  100   -7   -7   -7 -100    5    5    5
xmm3     -1    1   -1    1   -1    1   -1    1    0   50    0  -50   -1    9    0   -1
      --------------------------------------------------------------------------------
xmm1     -8    7   -6    5   -4    3   -2    1    0   -7    0    7  100    5    0   -5
```

A negative control negates (byte 0: 5 becomes -5), a zero control gives 0 (byte 1), and a
positive control preserves the byte (byte 2). Only the sign of the control counts.

## Related

- [`psignb`](psignb.md) -- the legacy SSSE3 form.
- [`vpsignw`](vpsignw.md), [`vpsignd`](vpsignd.md) -- the word and doubleword forms.
- [`vpabsb`](vpabsb.md) -- the absolute value of packed bytes.
