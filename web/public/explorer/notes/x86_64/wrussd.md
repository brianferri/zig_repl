# `wrussd` -- **Wr**ite to **U**ser **S**hadow **S**tack

[WRUSSD/WRUSSQ -- Write to User Shadow Stack](sdm/wrussd.md)

## Opcodes

| Opcode                      | Instruction       | CPUID  | Description                    |
| --------------------------- | ----------------- | ------ | ------------------------------ |
| `66 0F 38 F5 !(11):rrr:bbb` | `WRUSSD m32, r32` | CET_SS | Write 4 bytes to shadow stack. |

The SDM names it Write to User Shadow Stack and doesn't spell out the final "d"; this form writes
4 bytes.

## Related

- [`wrussq`](wrussq.md) -- writes 8 bytes.
- [`wrssd`](wrssd.md) -- writes 4 bytes to the shadow stack.
