# `scasq` -- **Sca**n **S**tring, **Q**uadword

[SCAS/SCASB/SCASW/SCASD -- Scan String](sdm/scas.md)

## Opcodes

| Opcode       | Instruction | Description                                                    |
| ------------ | ----------- | -------------------------------------------------------------- |
| `REX.W + AF` | `SCASQ`     | Compare RAX with quadword at RDI or EDI then set status flags. |

The SDM's description names it: "The 64-bit no-operand mnemonic is SCASQ." Its row compares RAX
with a quadword.

For `scasq` with DF=0, `rax = 0x4847464544434241` and `rdi = 0x3000`, higher addresses on top:

```
address    before scasq                   after scasq
0x3008     0x504f4e4d4c4b4a49             0x504f4e4d4c4b4a49      <- rdi
0x3000     0x4847464544434242   <- rdi    0x4847464544434242

rax        0x4847464544434241             0x4847464544434241
ZF                                        0
CF                                        1
```

`rax` minus the quadword at `rdi` borrows in the low byte, 0x41 - 0x42, so ZF=0 and CF=1. Neither
changes, and with DF=0 `rdi` steps up by 8 to the next quadword.

## Related

- [`scas`](scas.md) -- the explicit-operand form of the same opcode.
- [`scasb`](scasb.md), [`scasw`](scasw.md), [`scasd`](scasd.md) -- the other sizes.
- [`stosq`](stosq.md) -- stores RAX into the string.
