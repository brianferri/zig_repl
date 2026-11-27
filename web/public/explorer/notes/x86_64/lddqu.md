# `lddqu` -- **L**oa**d** **D**ouble **Q**uadword, **U**naligned

[LDDQU -- Load Unaligned Integer 128 Bits](sdm/lddqu.md)

## Opcodes

| Opcode        | Instruction       | CPUID | Description                                                      |
| ------------- | ----------------- | ----- | ---------------------------------------------------------------- |
| `F2 0F F0 /r` | `LDDQU xmm1, mem` | SSE3  | Load unaligned data from mem and return double quadword in xmm1. |

The entry title gives Load and Unaligned; the opcode-table description names the loaded 128 bits a
double quadword, the `dq`.

## Related

- [`vlddqu`](vlddqu.md) -- the VEX form.
- [`movdqu`](movdqu.md) -- the unaligned load it is functionally similar to.
- [`movdqa`](movdqa.md) -- the aligned load.
