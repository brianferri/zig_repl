# `mulx` -- Unsigned **Mul**tiply Without Affecting Flags (**X**)

[MULX -- Unsigned Multiply Without Affecting Flags](sdm/mulx.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                             |
| ------------------------- | ------------------------ | ----- | ----------------------------------------------------------------------- |
| `VEX.LZ.F2.0F38.W0 F6 /r` | `MULX r32a, r32b, r/m32` | BMI2  | Unsigned multiply of r/m32 with EDX without affecting arithmetic flags. |
| `VEX.LZ.F2.0F38.W1 F6 /r` | `MULX r64a, r64b, r/m64` | BMI2  | Unsigned multiply of r/m64 with RDX without affecting arithmetic flags. |

The SDM doesn't spell out the X. The forms it adds to MUL, SAR, SHL, SHR and ROR all end in X, and
all are titled Without Affecting Flags.

The first operand receives the high half of the product and the second the low half; one factor
is always EDX or RDX.

For `mulx r8d, r9d, ecx` with `edx = 0xffffffff` and `ecx = 0xffffffff`:

```
                             r8d          r9d
edx                                0xffffffff
ecx                                0xffffffff
                -----------------------------
mulx r8d, r9d, ecx    0xfffffffe   0x00000001
```

The product is the one [`mul`](mul.md) leaves in `edx:eax`. Here `edx` keeps its value, the halves
go to the two named registers, and the flags stay as they were.

## Related

- [`mul`](mul.md) -- the flag-setting multiply, with its result in EDX:EAX or RDX:RAX.
- [`adcx`](adcx.md), [`adox`](adox.md) -- the additions it is meant to interleave with.
- [`imul`](imul.md) -- the signed multiply.
