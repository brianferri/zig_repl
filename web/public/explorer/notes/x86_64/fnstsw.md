# `fnstsw` -- **F**PU **N**on-waiting **St**ore **S**tatus **W**ord

[FSTSW/FNSTSW -- Store x87 FPU Status Word](sdm/fstsw.md)

## Opcodes

| Opcode  | Instruction     | Description                                                                                           |
| ------- | --------------- | ----------------------------------------------------------------------------------------------------- |
| `DD /7` | `FNSTSW m2byte` | Store FPU status word at m2byte without checking for pending unmasked floating-point exceptions.      |
| `DF E0` | `FNSTSW AX`     | Store FPU status word in AX register without checking for pending unmasked floating-point exceptions. |

> 1. See IA-32 Architecture Compatibility section below.

Both FNSTSW rows carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU status word without checking error conditions"; Section 8.3.12 calls the forms with
the "FN" prefix the non-waiting versions.

The SDM describes the `FNSTSW AX` form as used primarily in conditional branching, after an FPU
comparison or an FPREM, FPREM1 or FXAM instruction, where the branch depends on the condition code
flags.

After `fcom st(1)` with ST(0) = 2.0 and ST(1) = 8.0, `fnstsw ax` copies the status word 3100H into
AX, and `sahf` loads AH into the flags:

```
AH bit                 7   6   5   4   3   2   1   0
status word bit       15  14  13  12  11  10   9   8
status word            B  C3  [  TOP   ]  C2  C1  C0
AH = 31H               0   0   1   1   0   0   0   1
                ------------------------------------
EFLAGS after sahf     SF  ZF   0  AF   0  PF   1  CF
                       0   0   0   1   0   0   1   1
```

C0 lands in CF, C2 in PF and C3 in ZF, so `jb` jumps for ST(0) < ST(1). Bit 12, part of TOP, lands
in AF.

## Related

- [`fstsw`](fstsw.md) -- the waiting form, which checks for pending exceptions first.
- [`fcom`](fcom.md), [`fucom`](fucom.md), [`ftst`](ftst.md), [`fxam`](fxam.md) -- set the
  condition code flags this one copies out.
- [`sahf`](sahf.md) -- loads AH into the status flags.
- [`fcomi`](fcomi.md) -- compares and sets EFLAGS directly.
