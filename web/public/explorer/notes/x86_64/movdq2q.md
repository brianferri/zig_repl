# `movdq2q` -- **Mov**e Quadword from XMM to (**2**) MMX Technology Register

[MOVDQ2Q -- Move Quadword from XMM to MMX Technology Register](sdm/movdq2q.md)

## Opcodes

| Opcode        | Instruction       | Description                                 |
| ------------- | ----------------- | ------------------------------------------- |
| `F2 0F D6 /r` | `MOVDQ2Q mm, xmm` | Move low quadword from xmm to mmx register. |

The SDM doesn't spell out the `dq` or the `q`.

For `movdq2q mm, xmm`, quadword 0 on the right, only the low quadword crosses over:

```
quadword       1   0
xmm           a1  a0
            --------
mm                a0
```

The high quadword of `xmm` doesn't reach `mm`, which is 64 bits wide.

## Related

- [`movq2dq`](movq2dq.md) -- moves a quadword the other way, from an MMX register to an XMM
  register.
- [`movq`](movq.md) -- moves a quadword between registers and memory.
