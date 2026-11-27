# `movsq` -- **Mov**e **S**tring **Q**uadword

[MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String](sdm/movs.md)

## Opcodes

| Opcode       | Instruction | Description                                   |
| ------------ | ----------- | --------------------------------------------- |
| `REX.W + A5` | `MOVSQ`     | Move qword from address (R\|E)SI to (R\|E)DI. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls these
the "move string" instructions, and its table describes MOVSQ as moving a qword.

For `movsq` with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before movsq                   after movsq
0x3008     0x0000000000000000             0x0000000000000000      <- rdi
0x3000     0x0000000000000000   <- rdi    0x4847464544434241
0x2008     0x504f4e4d4c4b4a49             0x504f4e4d4c4b4a49      <- rsi
0x2000     0x4847464544434241   <- rsi    0x4847464544434241
```

The quadword at `rsi` is copied to `rdi`, and with DF=0 both registers step up by 8 to the next
quadword.

## Related

- [`movs`](movs.md) -- the same move, with the size given by the operands.
- [`movsb`](movsb.md), [`movsw`](movsw.md), [`movsd`](movsd.md) -- move a byte, word or
  doubleword.
- [`stosq`](stosq.md) -- stores RAX into a string.
