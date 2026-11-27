# `fcomi` -- **F**loating-Point **Com**pare and Set EFLAGS

[FCOMI/FCOMIP/FUCOMI/FUCOMIP -- Compare Floating-Point Values and Set EFLAGS](sdm/fcomi.md)

## Opcodes

| Opcode    | Instruction       | Description                                                |
| --------- | ----------------- | ---------------------------------------------------------- |
| `DB F0+i` | `FCOMI ST, ST(i)` | Compare ST(0) with ST(i) and set status flags accordingly. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare floating-point and set EFLAGS"; the SDM doesn't spell out the I.

The entry's table of results:

| Comparison Results* | ZF  | PF  | CF  |
| ------------------- | --- | --- | --- |
| ST0 > ST(i)         | 0   | 0   | 0   |
| ST0 < ST(i)         | 0   | 0   | 1   |
| ST0 = ST(i)         | 1   | 0   | 0   |
| Unordered**         | 1   | 1   | 1   |

> * See the IA-32 Architecture Compatibility section below.

> ** Flags not set if unmasked invalid-arithmetic-operand (#IA) exception is generated.

The section the first note points to reads:

> The FCOMI/FCOMIP/FUCOMI/FUCOMIP instructions were introduced to the IA-32 Architecture in the P6
> family processors and are not available in earlier IA-32 processors.

Volume 1, Section 8.3.6, gives the reason for setting EFLAGS:

> The FCOMI and FCOMIP instructions allow condition branch instructions (Jcc) to be executed
> directly from the results of their comparison.

For `fcomi st, st(1)` with ST(0) = 2.0 and ST(1) = 8.0, and the jumps that read its flags:

```
after fcomi           ZF = 0   PF = 0   CF = 1
jb  (CF=1)            jumps
jae (CF=0)            falls through
ja  (CF=0 and ZF=0)   falls through
jbe (CF=1 or ZF=1)    jumps
```

The result arrives in CF and ZF, so the above and below jumps, the conditions the SDM names for
unsigned integers, read it.

## Related

- [`fcomip`](fcomip.md) -- compares and pops.
- [`fucomi`](fucomi.md) -- raises #IA only for SNaNs and unsupported formats.
- [`fcom`](fcom.md) -- compares and sets the FPU condition codes C0, C2 and C3.
- [`fcmovb`](fcmovb.md) -- moves on CF=1.
