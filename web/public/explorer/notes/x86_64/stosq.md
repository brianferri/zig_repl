# `stosq` -- **Sto**re **S**tring, **Q**uadword

[STOS/STOSB/STOSW/STOSD/STOSQ -- Store String](sdm/stos.md)

## Opcodes

| Opcode       | Instruction | Description                      |
| ------------ | ----------- | -------------------------------- |
| `REX.W + AB` | `STOSQ`     | Store RAX at address RDI or EDI. |

The SDM's description names it: "The promoted no-operand mnemonic is STOSQ. STOSQ (and its explicit
operands variant) store a quadword from the RAX register into the destination addressed by RDI or
EDI."

For `stosq` with DF=0, `rax = 0x4847464544434241` and `rdi = 0x3000`, higher addresses on top:

```
address    before stosq                   after stosq
0x3008     0x0000000000000000             0x0000000000000000      <- rdi
0x3000     0x0000000000000000   <- rdi    0x4847464544434241

rax        0x4847464544434241             0x4847464544434241
```

`rax` is stored at `rdi`, and with DF=0 `rdi` steps up by 8 to the next quadword.

## Related

- [`stos`](stos.md) -- the explicit-operands form of the same opcode.
- [`stosb`](stosb.md), [`stosw`](stosw.md), [`stosd`](stosd.md) -- the other sizes.
- [`scasq`](scasq.md) -- compares RAX with the string.
