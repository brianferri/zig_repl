# `movsb` -- **Mov**e **S**tring **B**yte

[MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String](sdm/movs.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                                |
| ------ | ----------- | -------------------------------------------------------------------------------------------------------------------------- |
| `A4`   | `MOVSB`     | For legacy mode, Move byte from address DS:(E)SI to ES:(E)DI. For 64-bit mode move byte from address (R\|E)SI to (R\|E)DI. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls these
the "move string" instructions and names MOVSB the "byte move".

For `movsb` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before movsb               after movsb
0x3001     0x00                       0x00                <- rdi
0x3000     0x00             <- rdi    0x41
0x2001     0x42                       0x42                <- rsi
0x2000     0x41             <- rsi    0x41
```

The byte at `rsi`, 0x41, is copied to `rdi`, and with DF=0 both registers step up by 1 to the next
byte.

## Related

- [`movs`](movs.md) -- the same move, with the size given by the operands.
- [`movsw`](movsw.md), [`movsd`](movsd.md), [`movsq`](movsq.md) -- move a word, doubleword or
  quadword.
- [`stosb`](stosb.md) -- stores AL into a string.
