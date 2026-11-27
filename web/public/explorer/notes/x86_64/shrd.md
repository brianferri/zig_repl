# `shrd` -- **Sh**ift **R**ight, **D**ouble Precision

[SHRD -- Double Precision Shift Right](sdm/shrd.md)

## Opcodes

| Opcode                | Instruction             | Description                                                                     |
| --------------------- | ----------------------- | ------------------------------------------------------------------------------- |
| `0F AC /r ib`         | `SHRD r/m16, r16, imm8` | Shift r/m16 to right imm8 places while shifting bits from r16 in from the left. |
| `0F AD /r`            | `SHRD r/m16, r16, CL`   | Shift r/m16 to right CL places while shifting bits from r16 in from the left.   |
| `0F AC /r ib`         | `SHRD r/m32, r32, imm8` | Shift r/m32 to right imm8 places while shifting bits from r32 in from the left. |
| `REX.W + 0F AC /r ib` | `SHRD r/m64, r64, imm8` | Shift r/m64 to right imm8 places while shifting bits from r64 in from the left. |
| `0F AD /r`            | `SHRD r/m32, r32, CL`   | Shift r/m32 to right CL places while shifting bits from r32 in from the left.   |
| `REX.W + 0F AD /r`    | `SHRD r/m64, r64, CL`   | Shift r/m64 to right CL places while shifting bits from r64 in from the left.   |

For `shrd ax, bx, 4` with `ax = 0x1234` and `bx = 0xabcd`, a hex digit at a time:

```
                   [       bx      ]   [       ax      ]
hex digit            3   2   1   0       3   2   1   0
before               a   b   c   d       1   2   3   4
              ----------------------------------------
shrd ax, bx, 4       a   b   c   d       d   1   2   3
```

`ax` shifts right four bits and the low four bits of `bx` fill the space at the top: `ax` is 0xd123
and `bx` keeps its value. CF holds the last bit shifted out of `ax`, bit 3, which is 0.

## Related

- [`shld`](shld.md) -- shifts left, filling from the right.
- [`shr`](shr.md) -- shifts right, filling with zeros.
