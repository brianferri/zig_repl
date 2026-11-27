# `fldpi` -- **L**oa**d** **Pi**

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                          |
| ------- | ----------- | ------------------------------------ |
| `D9 EB` | `FLDPI`     | Push pi onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load pi"; the SDM doesn't spell out the leading F.

Pushed after `fldcw` with each setting of the RC field and read back with `fstp tbyte ptr`, in the
double extended-precision fields:

```
RC                   sign  exponent         significand
00B to nearest          0     4000H   C90FDAA22168C235H
01B down                0     4000H   C90FDAA22168C234H
10B up                  0     4000H   C90FDAA22168C235H
11B toward zero         0     4000H   C90FDAA22168C234H
```

The 66-bit internal constant lies between two 64-bit significands, and the RC field picks one; only
the last hex digit changes.

## Related

- [`fld1`](fld1.md), [`fldz`](fldz.md), [`fldl2e`](fldl2e.md), [`fldl2t`](fldl2t.md),
  [`fldlg2`](fldlg2.md), [`fldln2`](fldln2.md) -- push the entry's other constants.
- [`fsin`](fsin.md), [`fcos`](fcos.md), [`fptan`](fptan.md) -- take arguments in radians.
