# `fprem` -- **P**artial **Rem**ainder

[FPREM -- Partial Remainder](sdm/fprem.md)

## Opcodes

| Opcode  | Instruction | Description                                                             |
| ------- | ----------- | ----------------------------------------------------------------------- |
| `D9 F8` | `FPREM`     | Replace ST(0) with the remainder obtained from dividing ST(0) by ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Partial remainder"; the SDM doesn't spell out the leading F.

Q is the quotient truncated toward zero, and the remainder takes the sign of the dividend: the
pairing the langref gives for
[`@divTrunc` and `@rem`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5442).
The SDM calls it "partial" because one execution reduces the exponent of ST(0) by at most 63; the
instruction sets C2 when the reduction is incomplete and clears it when it is done.

For `fprem` with ST(0) = 18.0 and ST(1) = 5.0:

```
register  before fprem          after fprem
R7             5.0  ST(1)            5.0  ST(1)
R6            18.0  ST(0)            3.0  ST(0)
TOP              6                     6
C2                                     0
C0 C3 C1                           0 1 1
```

18 / 5 truncates to Q = 3, 011B, and 18 - 5 x 3 = 3. C2 = 0 says the reduction is complete.

## Related

- [`fprem1`](fprem1.md) -- the IEEE remainder, which rounds the quotient to the nearest integer.
- [`fdiv`](fdiv.md) -- divides.
- [`fnstsw`](fnstsw.md) -- copies out C2 to test for completion.
