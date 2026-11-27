# `wrssq` -- **Wr**ite to **S**hadow **S**tack

[WRSSD/WRSSQ -- Write to Shadow Stack](sdm/wrssd.md)

## Opcodes

| Opcode                         | Instruction      | CPUID  | Description                    |
| ------------------------------ | ---------------- | ------ | ------------------------------ |
| `REX.W 0F 38 F6 !(11):rrr:bbb` | `WRSSQ m64, r64` | CET_SS | Write 8 bytes to shadow stack. |

The SDM names it Write to Shadow Stack and doesn't spell out the final "q"; this form writes 8
bytes.

## Related

- [`wrssd`](wrssd.md) -- writes 4 bytes.
- [`wrussq`](wrussq.md) -- writes 8 bytes to a user shadow stack.
- [`rdsspq`](rdsspq.md) -- reads the shadow stack pointer.
