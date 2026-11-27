# `fldln2` -- **L**oa**d** **L**oge **2**

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                              |
| ------- | ----------- | ---------------------------------------- |
| `D9 ED` | `FLDLN2`    | Push loge 2 onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load loge 2"; the SDM doesn't spell out the leading F or the N.

Pushed after `fldcw` with each setting of the RC field and read back with `fstp tbyte ptr`, in the
double extended-precision fields:

```
RC                   sign  exponent         significand
00B to nearest          0     3FFEH   B17217F7D1CF79ACH
01B down                0     3FFEH   B17217F7D1CF79ABH
10B up                  0     3FFEH   B17217F7D1CF79ACH
11B toward zero         0     3FFEH   B17217F7D1CF79ABH
```

The 66-bit internal constant lies between two 64-bit significands, and the RC field picks one; only
the last hex digit changes.

## Related

- [`fldl2e`](fldl2e.md) -- pushes log2 e, the reciprocal of this constant.
- [`fldlg2`](fldlg2.md) -- pushes log10 2.
- [`fld1`](fld1.md), [`fldz`](fldz.md), [`fldpi`](fldpi.md), [`fldl2t`](fldl2t.md) -- push the
  entry's other constants.
- [`fyl2x`](fyl2x.md) -- multiplies by a base-2 logarithm, which this constant converts to a
  natural one.
