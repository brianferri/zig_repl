# `fstsw` -- **F**PU **St**ore **S**tatus **W**ord

[FSTSW/FNSTSW -- Store x87 FPU Status Word](sdm/fstsw.md)

## Opcodes

| Opcode     | Instruction    | Description                                                                                         |
| ---------- | -------------- | --------------------------------------------------------------------------------------------------- |
| `9B DD /7` | `FSTSW m2byte` | Store FPU status word at m2byte after checking for pending unmasked floating-point exceptions.      |
| `9B DF E0` | `FSTSW AX`     | Store FPU status word in AX register after checking for pending unmasked floating-point exceptions. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU status word after checking error conditions".

The `9B` that starts the opcode is WAIT: the SDM says the assembler issues an FWAIT followed by an
FNSTSW for this mnemonic.

After `fcom st(1)` with ST(0) = 2.0 and ST(1) = 8.0, `fstsw ax` copies the status word 3100H into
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

- [`fnstsw`](fnstsw.md) -- the non-waiting form.
- [`fstcw`](fstcw.md) -- stores the control word.
- [`fcom`](fcom.md), [`fucom`](fucom.md), [`fxam`](fxam.md) -- set the condition code flags this
  one copies out.
