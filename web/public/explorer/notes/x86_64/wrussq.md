# `wrussq` -- **Wr**ite to **U**ser **S**hadow **S**tack

[WRUSSD/WRUSSQ -- Write to User Shadow Stack](sdm/wrussd.md)

## Opcodes

| Opcode                            | Instruction       | CPUID  | Description                    |
| --------------------------------- | ----------------- | ------ | ------------------------------ |
| `66 REX.W 0F 38 F5 !(11):rrr:bbb` | `WRUSSQ m64, r64` | CET_SS | Write 8 bytes to shadow stack. |

The SDM names it Write to User Shadow Stack and doesn't spell out the final "q"; this form writes
8 bytes.

## Related

- [`wrussd`](wrussd.md) -- writes 4 bytes.
- [`wrssq`](wrssq.md) -- writes 8 bytes to the shadow stack.
