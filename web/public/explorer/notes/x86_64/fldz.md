# `fldz` -- **L**oa**d** +0.0

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                            |
| ------- | ----------- | -------------------------------------- |
| `D9 EE` | `FLDZ`      | Push +0.0 onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load +0.0"; the SDM doesn't spell out the leading F or the Z.

Pushed and read back with `fstp tbyte ptr`, in the double extended-precision fields:

```
RC                   sign  exponent         significand
any                     0     0000H   0000000000000000H
```

Positive zero is all zero bits, the sign included. Every RC setting gives this same encoding.

## Related

- [`fld1`](fld1.md) -- pushes +1.0.
- [`fldpi`](fldpi.md), [`fldl2e`](fldl2e.md), [`fldl2t`](fldl2t.md), [`fldlg2`](fldlg2.md),
  [`fldln2`](fldln2.md) -- push the entry's other constants.
- [`ftst`](ftst.md) -- compares ST(0) with 0.0.
