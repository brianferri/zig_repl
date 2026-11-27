# `fldcw` -- **F**PU **L**oa**d** **C**ontrol **W**ord

[FLDCW -- Load x87 FPU Control Word](sdm/fldcw.md)

## Opcodes

| Opcode  | Instruction    | Description                        |
| ------- | -------------- | ---------------------------------- |
| `D9 /5` | `FLDCW m2byte` | Load FPU control word from m2byte. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Load FPU control word".

For `fldcw` loading 0F7FH over the default 037FH, and an `fistp` of 2.7 afterwards:

```
bit       15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
field                  X  [ RC ]  [ PC ]          PM  UM  OM  ZM  DM  IM
037FH      0   0   0   0   0   0   1   1   0   1   1   1   1   1   1   1
0F7FH      0   0   0   0   1   1   1   1   0   1   1   1   1   1   1   1
```

RC goes from 00B, round to nearest, to 11B, round toward zero, so the `fistp` stores 2 where 037FH
stores 3.

## Related

- [`fstcw`](fstcw.md), [`fnstcw`](fnstcw.md) -- store the control word.
- [`fldenv`](fldenv.md) -- loads the whole environment, the control word included.
- [`fclex`](fclex.md), [`fnclex`](fnclex.md) -- clear pending exceptions before a new control
  word unmasks them.
