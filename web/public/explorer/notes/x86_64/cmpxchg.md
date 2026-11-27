# `cmpxchg` -- **C**o**mp**are and E**xch**an**g**e

[CMPXCHG -- Compare and Exchange](sdm/cmpxchg.md)

## Opcodes

| Opcode            | Instruction          | Description                                                                                                       |
| ----------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `0F B0/r`         | `CMPXCHG r/m8, r8`   | Compare AL with r/m8. If equal, ZF is set and r8 is loaded into r/m8. Else, clear ZF and load r/m8 into AL.       |
| `0F B1/r`         | `CMPXCHG r/m16, r16` | Compare AX with r/m16. If equal, ZF is set and r16 is loaded into r/m16. Else, clear ZF and load r/m16 into AX.   |
| `0F B1/r`         | `CMPXCHG r/m32, r32` | Compare EAX with r/m32. If equal, ZF is set and r32 is loaded into r/m32. Else, clear ZF and load r/m32 into EAX. |
| `REX.W + 0F B1/r` | `CMPXCHG r/m64, r64` | Compare RAX with r/m64. If equal, ZF is set and r64 is loaded into r/m64. Else, clear ZF and load r/m64 into RAX. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

> See the IA-32 Architecture Compatibility section below.

The 8-bit form carries the first note in the SDM, and the legacy-mode column of the first three
rows the second; the section says the instruction isn't supported on Intel processors earlier
than the Intel486. The entry adds that with a LOCK prefix the instruction executes atomically.

For `cmpxchg [rdi], ecx` with `eax = 5` and `ecx = 9`, once with 5 at `rdi` and once with 7:

```
                      eax    [rdi]    ecx    ZF
before                  5        5      9
cmpxchg [rdi], ecx      5        9      9     1

before                  5        7      9
cmpxchg [rdi], ecx      7        7      9     0
```

When memory matches `eax`, memory receives `ecx` and ZF=1. When it differs, `eax` receives the
value in memory, memory is written back with the value it held, and ZF=0.

## Related

- [`cmpxchg8b`](cmpxchg8b.md), [`cmpxchg16b`](cmpxchg16b.md) -- compare and exchange 8 or 16
  bytes.
- [`xchg`](xchg.md) -- exchanges unconditionally.
- [`xadd`](xadd.md) -- exchanges and adds.
