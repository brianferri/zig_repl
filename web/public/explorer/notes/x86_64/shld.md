# `shld` -- **Sh**ift **L**eft, **D**ouble Precision

[SHLD -- Double Precision Shift Left](sdm/shld.md)

## Opcodes

| Opcode                | Instruction             | Description                                                                     |
| --------------------- | ----------------------- | ------------------------------------------------------------------------------- |
| `0F A4 /r ib`         | `SHLD r/m16, r16, imm8` | Shift r/m16 to left imm8 places while shifting bits from r16 in from the right. |
| `0F A5 /r`            | `SHLD r/m16, r16, CL`   | Shift r/m16 to left CL places while shifting bits from r16 in from the right.   |
| `0F A4 /r ib`         | `SHLD r/m32, r32, imm8` | Shift r/m32 to left imm8 places while shifting bits from r32 in from the right. |
| `REX.W + 0F A4 /r ib` | `SHLD r/m64, r64, imm8` | Shift r/m64 to left imm8 places while shifting bits from r64 in from the right. |
| `0F A5 /r`            | `SHLD r/m32, r32, CL`   | Shift r/m32 to left CL places while shifting bits from r32 in from the right.   |
| `REX.W + 0F A5 /r`    | `SHLD r/m64, r64, CL`   | Shift r/m64 to left CL places while shifting bits from r64 in from the right.   |

For `shld ax, bx, 4` with `ax = 0x1234` and `bx = 0xabcd`, a hex digit at a time:

```
                   [       ax      ]   [       bx      ]
hex digit            3   2   1   0       3   2   1   0
before               1   2   3   4       a   b   c   d
              ----------------------------------------
shld ax, bx, 4       2   3   4   a       a   b   c   d
```

`ax` shifts left four bits and the top four bits of `bx` fill the space: `ax` is 0x234a and `bx`
keeps its value. CF holds the last bit shifted out of `ax`, bit 12, which is 1.

## Related

- [`shrd`](shrd.md) -- shifts right, filling from the left.
- [`shl`](shl.md) -- shifts left, filling with zeros.
