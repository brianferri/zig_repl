# `fbld` -- **B**CD **L**oa**d**

[FBLD -- Load Binary Coded Decimal](sdm/fbld.md)

## Opcodes

| Opcode  | Instruction   | Description                                                      |
| ------- | ------------- | ---------------------------------------------------------------- |
| `DF /4` | `FBLD m80bcd` | Convert BCD value to floating-point and push onto the FPU stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Load BCD"; the SDM doesn't spell out the leading F.

For `fbld tbyte ptr [m]` with the packed BCD integer -1234 in memory, byte 0 on the right:

```
byte       9   8   7   6   5   4   3   2   1   0
m         80  00  00  00  00  00  00  00  12  34
```

Each of bytes 0 to 8 contains two decimal digits, the more significant one in the upper four bits,
and bit 7 of byte 9 is the sign. FBLD pushes -1234.0.

## Related

- [`fbstp`](fbstp.md) -- stores ST(0) as BCD and pops.
- [`fild`](fild.md) -- loads an integer.
- [`fld`](fld.md) -- loads a floating-point value.
