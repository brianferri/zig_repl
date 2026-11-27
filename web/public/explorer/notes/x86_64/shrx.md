# `shrx` -- **Sh**ift Logical **R**ight Without Affecting Flags (**X**)

[SARX/SHLX/SHRX -- Shift Without Affecting Flags](sdm/sarx.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                                  |
| ------------------------- | ------------------------ | ----- | ---------------------------------------------------------------------------- |
| `VEX.LZ.F2.0F38.W0 F7 /r` | `SHRX r32a, r/m32, r32b` | BMI2  | Shift r/m32 logically right with count specified in r32b and load into r32a. |
| `VEX.LZ.F2.0F38.W1 F7 /r` | `SHRX r64a, r/m64, r64b` | BMI2  | Shift r/m64 logically right with count specified in r64b and load into r64a. |

The entry's description names it the shift logical right; the SDM doesn't spell out the X. The
forms it adds to MUL, SAR, SHL, SHR and ROR all end in X, and all are titled Without Affecting
Flags.

For `shrx eax, ebx, ecx` with `ebx = 0x80000010` and `ecx = 4`, a hex digit at a time:

```
hex digit                7   6   5   4   3   2   1   0
ebx = 0x80000010         8   0   0   0   0   0   1   0
                  ------------------------------------
shrx eax, ebx, ecx       0   8   0   0   0   0   0   1
```

Digit 0 leaves at the bottom and zeros fill the top digit. The flags stay as they were.

## Related

- [`shr`](shr.md) -- the flag-setting shift.
- [`sarx`](sarx.md) -- shifts right arithmetically.
- [`shlx`](shlx.md) -- shifts left.
