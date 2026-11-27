# `lodsq` -- **Lo**a**d** **S**tring **Q**uadword

[LODS/LODSB/LODSW/LODSD/LODSQ -- Load String](sdm/lods.md)

## Opcodes

| Opcode       | Instruction | Description                           |
| ------------ | ----------- | ------------------------------------- |
| `REX.W + AD` | `LODSQ`     | Load qword at address (R)SI into RAX. |

The entry calls these the "load string" instructions and says "LODS/LODSQ load the quadword at
address (R)SI into RAX".

For `lodsq` with DF=0 and `rsi = 0x2000`, higher addresses on top:

```
address    before lodsq                   after lodsq
0x2008     0x504f4e4d4c4b4a49             0x504f4e4d4c4b4a49      <- rsi
0x2000     0x4847464544434241   <- rsi    0x4847464544434241

rax        0x0000000000000000             0x4847464544434241
```

The quadword at `rsi` is loaded into `rax`, and with DF=0 `rsi` steps up by 8 to the next
quadword.

## Related

- [`lods`](lods.md) -- the same load, with the size given by the operand.
- [`lodsb`](lodsb.md), [`lodsw`](lodsw.md), [`lodsd`](lodsd.md) -- load a byte, word or
  doubleword.
- [`stosq`](stosq.md) -- stores RAX into a string.
