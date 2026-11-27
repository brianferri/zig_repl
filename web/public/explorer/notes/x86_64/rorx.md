# `rorx` -- **Ro**tate **R**ight Logical Without Affecting Flags (**X**)

[RORX -- Rotate Right Logical Without Affecting Flags](sdm/rorx.md)

## Opcodes

| Opcode                       | Instruction             | CPUID | Description                                                                                |
| ---------------------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------ |
| `VEX.LZ.F2.0F3A.W0 F0 /r ib` | `RORX r32, r/m32, imm8` | BMI2  | Rotate 32-bit r/m32 right imm8 times and load into r32 without affecting arithmetic flags. |
| `VEX.LZ.F2.0F3A.W1 F0 /r ib` | `RORX r64, r/m64, imm8` | BMI2  | Rotate 64-bit r/m64 right imm8 times and load into r64 without affecting arithmetic flags. |

The SDM doesn't spell out the X. The forms it adds to MUL, SAR, SHL, SHR and ROR all end in X, and
all are titled Without Affecting Flags.

For `rorx eax, ebx, 8` with `ebx = 0x11223344`, a hex digit at a time:

```
hex digit                7   6   5   4   3   2   1   0
ebx = 0x11223344         1   1   2   2   3   3   4   4
                  ------------------------------------
rorx eax, ebx, 8         4   4   1   1   2   2   3   3
```

The low byte, 0x44, comes back in at the top. The flags stay as they were.

## Related

- [`ror`](ror.md) -- the flag-setting rotate.
- [`shrx`](shrx.md), [`shlx`](shlx.md), [`sarx`](sarx.md) -- shift, leaving the flags unaffected.
