# `vpsignw` -- **V**EX-Encoded **P**acked **SIGN** of **W**ord Integers

[PSIGNB/PSIGNW/PSIGND -- Packed SIGN](sdm/psignb.md)

## Opcodes

| Opcode                      | Instruction                     | CPUID | Description                                                                                         |
| --------------------------- | ------------------------------- | ----- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 09 /r` | `VPSIGNW xmm1, xmm2, xmm3/m128` | AVX   | Negate/zero/preserve packed word integers in xmm2 depending on the corresponding sign in xmm3/m128. |
| `VEX.256.66.0F38.WIG 09 /r` | `VPSIGNW ymm1, ymm2, ymm3/m256` | AVX2  | Negate packed 16-bit integers in ymm2 if the corresponding sign in ymm3/m256 is less than zero.     |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "packed word integers", give the
rest.

For `vpsignw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed; the sign of each word
of `xmm3` decides what happens to the word of `xmm2`:

```
xmm2     100    -7    -7    -7 -3000   500   500   500
xmm3       0    50     0   -50    -1     9     0    -1
      ------------------------------------------------
xmm1       0    -7     0     7  3000   500     0  -500
```

A negative control negates (word 0), a zero control gives 0 (word 1), and a positive control
preserves the word (word 2).

## Related

- [`psignw`](psignw.md) -- the legacy SSSE3 form.
- [`vpsignb`](vpsignb.md), [`vpsignd`](vpsignd.md) -- the byte and doubleword forms.
- [`vpabsw`](vpabsw.md) -- the absolute value of packed words.
