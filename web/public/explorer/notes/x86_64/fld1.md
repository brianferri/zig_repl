# `fld1` -- **L**oa**d** +**1**.0

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                            |
| ------- | ----------- | -------------------------------------- |
| `D9 E8` | `FLD1`      | Push +1.0 onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load +1.0"; the SDM doesn't spell out the leading F.

Pushed and read back with `fstp tbyte ptr`, in the double extended-precision fields:

```
RC                   sign  exponent         significand
any                     0     3FFFH   8000000000000000H
```

3FFFH is the biased exponent of 2^0, and only bit 63 of the significand, the integer bit, is set.
Every RC setting gives this same encoding.

## Related

- [`fldz`](fldz.md) -- pushes +0.0.
- [`fldpi`](fldpi.md), [`fldl2e`](fldl2e.md), [`fldl2t`](fldl2t.md), [`fldlg2`](fldlg2.md),
  [`fldln2`](fldln2.md) -- push the entry's other constants.
- [`fld`](fld.md) -- pushes a value from memory or a register.
