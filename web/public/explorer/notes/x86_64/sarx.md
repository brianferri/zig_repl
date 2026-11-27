# `sarx` -- **S**hift **A**rithmetic **R**ight Without Affecting Flags (**X**)

[SARX/SHLX/SHRX -- Shift Without Affecting Flags](sdm/sarx.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                                       |
| ------------------------- | ------------------------ | ----- | --------------------------------------------------------------------------------- |
| `VEX.LZ.F3.0F38.W0 F7 /r` | `SARX r32a, r/m32, r32b` | BMI2  | Shift r/m32 arithmetically right with count specified in r32b and load into r32a. |
| `VEX.LZ.F3.0F38.W1 F7 /r` | `SARX r64a, r/m64, r64b` | BMI2  | Shift r/m64 arithmetically right with count specified in r64b and load into r64a. |

The entry's description names it the shift arithmetic right; the SDM doesn't spell out the X. The
forms it adds to MUL, SAR, SHL, SHR and ROR all end in X, and all are titled Without Affecting
Flags.

For `sarx eax, ebx, ecx` with `ebx = 0x80000010` and `ecx = 36`, a hex digit at a time:

```
hex digit                7   6   5   4   3   2   1   0
ebx = 0x80000010         8   0   0   0   0   0   1   0
                  ------------------------------------
sarx eax, ebx, ecx       f   8   0   0   0   0   0   1
```

The count is masked to 5 bits, so 36 shifts by 4, and copies of the sign bit fill the top digit.
The flags stay as they were.

## Related

- [`sar`](sar.md) -- the flag-setting shift.
- [`shrx`](shrx.md) -- shifts right logically.
- [`shlx`](shlx.md) -- shifts left.
