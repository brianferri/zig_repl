# `fbstp` -- **B**CD **St**ore and **P**op

[FBSTP -- Store BCD Integer and Pop](sdm/fbstp.md)

## Opcodes

| Opcode  | Instruction    | Description                          |
| ------- | -------------- | ------------------------------------ |
| `DF /6` | `FBSTP m80bcd` | Store ST(0) in m80bcd and pop ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Store BCD and pop"; the SDM doesn't spell out the leading F.

For `fbstp tbyte ptr [m]` with ST(0) = 1234.5 under the default control word 037FH, which rounds to
nearest, byte 0 on the right:

```
byte       9   8   7   6   5   4   3   2   1   0
m         00  00  00  00  00  00  00  00  12  34
```

1234.5 rounds to the even 1234, two decimal digits per byte, and the sign bit, bit 7 of byte 9,
stays 0 for a positive value. Then the stack pops.

## Related

- [`fbld`](fbld.md) -- loads a BCD value.
- [`fistp`](fistp.md) -- stores an integer and pops.
- [`fstp`](fstp.md) -- stores a floating-point value and pops.
