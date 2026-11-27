# `scas` -- **Sca**n **S**tring

[SCAS/SCASB/SCASW/SCASD -- Scan String](sdm/scas.md)

## Opcodes

| Opcode       | Instruction | Description                                                          |
| ------------ | ----------- | -------------------------------------------------------------------- |
| `AE`         | `SCAS m8`   | Compare AL with byte at ES:(E)DI or RDI, then set status flags.      |
| `AF`         | `SCAS m16`  | Compare AX with word at ES:(E)DI or RDI, then set status flags.      |
| `AF`         | `SCAS m32`  | Compare EAX with doubleword at ES(E)DI or RDI then set status flags. |
| `REX.W + AF` | `SCAS m64`  | Compare RAX with quadword at RDI or EDI then set status flags.       |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

The `m8`, `m16` and `m32` rows carry that note in the SDM.

The SDM calls this the explicit-operand form: "The explicit-operand form (specified using the SCAS
mnemonic) allows a memory operand to be specified explicitly." The operand only gives the size;
"The location is always specified by ES:(E)DI."

For the byte form, `SCAS m8`, with DF=1, `al = 0x41` and `rdi = 0x3001`, higher addresses on top:

```
address    before scas                after scas
0x3001     0x41             <- rdi    0x41
0x3000     0x42                       0x42                <- rdi

al         0x41                       0x41
ZF                                    1
CF                                    0
```

`al` minus the byte at `rdi` is 0, so ZF=1. Neither changes, and with DF=1 `rdi` steps down by 1.

## Related

- [`scasb`](scasb.md), [`scasw`](scasw.md), [`scasd`](scasd.md), [`scasq`](scasq.md) -- the
  no-operands forms, one per size.
- [`cmps`](cmps.md) -- compares two strings in memory.
- [`stos`](stos.md) -- stores a register into the string.
