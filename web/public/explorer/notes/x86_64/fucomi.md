# `fucomi` -- **F**loating-Point **U**nordered **Com**pare and Set EFLAGS

[FCOMI/FCOMIP/FUCOMI/FUCOMIP -- Compare Floating-Point Values and Set EFLAGS](sdm/fcomi.md)

## Opcodes

| Opcode    | Instruction        | Description                                                                           |
| --------- | ------------------ | ------------------------------------------------------------------------------------- |
| `DB E8+i` | `FUCOMI ST, ST(i)` | Compare ST(0) with ST(i), check for ordered values, and set status flags accordingly. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Unordered compare floating-point and set EFLAGS"; the SDM doesn't spell out the I.

The entry's Table 3-24 gives the result in EFLAGS: CF=1 when ST(0) < ST(i), ZF=1 when they are
equal, and ZF, PF and CF all set when they are unordered. Where FCOMI raises #IA for a NaN of any
kind, FUCOMI raises it only for an SNaN or an unsupported format.

For `fucomi st, st(1)` with a quiet NaN in ST(0) and 2.0 in ST(1), and the jumps that read its
flags:

```
after fucomi          ZF = 1   PF = 1   CF = 1
jp  (PF=1)            jumps
jb  (CF=1)            jumps
je  (ZF=1)            jumps
```

Unordered sets all three flags, so `jb` and `je` jump too; a `jp` placed first catches the NaN case.

## Related

- [`fucomip`](fucomip.md) -- compares and pops.
- [`fcomi`](fcomi.md) -- raises #IA for QNaNs too.
- [`fucom`](fucom.md) -- sets the FPU condition codes C0, C2 and C3.
- [`ucomisd`](ucomisd.md), [`ucomiss`](ucomiss.md) -- the SSE unordered compares, which set
  EFLAGS the same way.
- [`fcmovu`](fcmovu.md) -- moves on PF=1.
