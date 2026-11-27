# `leave` -- High Level Procedure Exit

[LEAVE -- High Level Procedure Exit](sdm/leave.md)

## Opcodes

| Opcode | Instruction | Description                   |
| ------ | ----------- | ----------------------------- |
| `C9`   | `LEAVE`     | Set SP to BP, then pop BP.    |
| `C9`   | `LEAVE`     | Set ESP to EBP, then pop EBP. |
| `C9`   | `LEAVE`     | Set RSP to RBP, then pop RBP. |

The mnemonic is the plain word; the SDM doesn't expand it. The entry says a RET "is commonly
executed following a LEAVE instruction".

For the frame `enter 16, 0` builds, higher addresses on top and each address counted from `rbp`
before the LEAVE:

```
address    before leave               after leave
rbp + 8    return address             return address      <- rsp
rbp        rbp's old value  <- rbp    rbp's old value
rbp - 8    locals                     locals
rbp - 16   locals           <- rsp    locals
```

LEAVE copies `rbp` into `rsp`, which releases the locals, then pops the saved value back into
`rbp`. `rsp` points at the return address, ready for `ret`.

## Related

- [`enter`](enter.md) -- sets up the frame LEAVE releases.
- [`ret`](ret.md) -- returns after the frame is gone.
- [`mov`](mov.md), [`pop`](pop.md) -- the two steps LEAVE combines.
