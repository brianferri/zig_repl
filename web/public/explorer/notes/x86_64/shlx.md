# `shlx` -- **Sh**ift Logical **L**eft Without Affecting Flags (**X**)

[SARX/SHLX/SHRX -- Shift Without Affecting Flags](sdm/sarx.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                                 |
| ------------------------- | ------------------------ | ----- | --------------------------------------------------------------------------- |
| `VEX.LZ.66.0F38.W0 F7 /r` | `SHLX r32a, r/m32, r32b` | BMI2  | Shift r/m32 logically left with count specified in r32b and load into r32a. |
| `VEX.LZ.66.0F38.W1 F7 /r` | `SHLX r64a, r/m64, r64b` | BMI2  | Shift r/m64 logically left with count specified in r64b and load into r64a. |

The entry's description names it the logical shift left; the SDM doesn't spell out the X. The
forms it adds to MUL, SAR, SHL, SHR and ROR all end in X, and all are titled Without Affecting
Flags.

For `shlx eax, ebx, ecx` with `ebx = 0x12345678` and `ecx = 8`, a hex digit at a time:

```
hex digit                7   6   5   4   3   2   1   0
ebx = 0x12345678         1   2   3   4   5   6   7   8
                  ------------------------------------
shlx eax, ebx, ecx       3   4   5   6   7   8   0   0
```

Two digits leave at the top and zeros fill digits 1 and 0. The flags stay as they were.

## Related

- [`shl`](shl.md) -- the flag-setting shift.
- [`shrx`](shrx.md), [`sarx`](sarx.md) -- shift right.
