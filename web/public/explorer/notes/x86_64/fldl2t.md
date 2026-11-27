# `fldl2t` -- **L**oa**d** **L**og**2** 10

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                               |
| ------- | ----------- | ----------------------------------------- |
| `D9 E9` | `FLDL2T`    | Push log2 10 onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load log2 10"; the SDM doesn't spell out the leading F or the T.

Pushed after `fldcw` with each setting of the RC field and read back with `fstp tbyte ptr`, in the
double extended-precision fields:

```
RC                   sign  exponent         significand
00B to nearest          0     4000H   D49A784BCD1B8AFEH
01B down                0     4000H   D49A784BCD1B8AFEH
10B up                  0     4000H   D49A784BCD1B8AFFH
11B toward zero         0     4000H   D49A784BCD1B8AFEH
```

The 66-bit internal constant lies between two 64-bit significands, and the RC field picks one; only
the last hex digit changes.

## Related

- [`fldlg2`](fldlg2.md) -- pushes log10 2, the reciprocal of this constant.
- [`fldl2e`](fldl2e.md) -- pushes log2 e.
- [`fld1`](fld1.md), [`fldz`](fldz.md), [`fldpi`](fldpi.md), [`fldln2`](fldln2.md) -- push the
  entry's other constants.
