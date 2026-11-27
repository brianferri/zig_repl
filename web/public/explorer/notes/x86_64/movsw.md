# `movsw` -- **Mov**e **S**tring **W**ord

[MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String](sdm/movs.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                              |
| ------ | ----------- | ------------------------------------------------------------------------------------------------------------------------ |
| `A5`   | `MOVSW`     | For legacy mode, move word from address DS:(E)SI to ES:(E)DI. For 64-bit mode move word at address (R\|E)SI to (R\|E)DI. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls these
the "move string" instructions and names MOVSW the "word move".

For `movsw` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before movsw               after movsw
0x3002     0x0000                     0x0000              <- rdi
0x3000     0x0000           <- rdi    0x4241
0x2002     0x4443                     0x4443              <- rsi
0x2000     0x4241           <- rsi    0x4241
```

The word at `rsi`, 0x4241, is copied to `rdi`, and with DF=0 both registers step up by 2 to the
next word.

## Related

- [`movs`](movs.md) -- the same move, with the size given by the operands.
- [`movsb`](movsb.md), [`movsd`](movsd.md), [`movsq`](movsq.md) -- move a byte, doubleword or
  quadword.
- [`stosw`](stosw.md) -- stores AX into a string.
