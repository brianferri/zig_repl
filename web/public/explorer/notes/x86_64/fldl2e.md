# `fldl2e` -- **L**oa**d** **L**og**2** **e**

[FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant](sdm/fld1.md)

## Opcodes

| Opcode  | Instruction | Description                              |
| ------- | ----------- | ---------------------------------------- |
| `D9 EA` | `FLDL2E`    | Push log2 e onto the FPU register stack. |

> * See IA-32 Architecture Compatibility section below.

The entry's Opcode column carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.5, lists it
as "Load log2 e"; the SDM doesn't spell out the leading F.

Pushed after `fldcw` with each setting of the RC field and read back with `fstp tbyte ptr`, in the
double extended-precision fields:

```
RC                   sign  exponent         significand
00B to nearest          0     3FFFH   B8AA3B295C17F0BCH
01B down                0     3FFFH   B8AA3B295C17F0BBH
10B up                  0     3FFFH   B8AA3B295C17F0BCH
11B toward zero         0     3FFFH   B8AA3B295C17F0BBH
```

The 66-bit internal constant lies between two 64-bit significands, and the RC field picks one; only
the last hex digit changes.

## Related

- [`fldln2`](fldln2.md) -- pushes loge 2, the reciprocal of this constant.
- [`fldl2t`](fldl2t.md) -- pushes log2 10.
- [`fld1`](fld1.md), [`fldz`](fldz.md), [`fldpi`](fldpi.md), [`fldlg2`](fldlg2.md) -- push the
  entry's other constants.
- [`fyl2x`](fyl2x.md) -- multiplies by a base-2 logarithm.
