# `wrssd` -- **Wr**ite to **S**hadow **S**tack

[WRSSD/WRSSQ -- Write to Shadow Stack](sdm/wrssd.md)

## Opcodes

| Opcode                   | Instruction      | CPUID  | Description                    |
| ------------------------ | ---------------- | ------ | ------------------------------ |
| `0F 38 F6 !(11):rrr:bbb` | `WRSSD m32, r32` | CET_SS | Write 4 bytes to shadow stack. |

The SDM names it Write to Shadow Stack and doesn't spell out the final "d"; this form writes 4
bytes.

## Related

- [`wrssq`](wrssq.md) -- writes 8 bytes.
- [`wrussd`](wrussd.md) -- writes 4 bytes to a user shadow stack.
- [`rdsspd`](rdsspd.md) -- reads the shadow stack pointer.
