# `lahf` -- **L**oad **AH** From Status **F**lags

[LAHF -- Load Status Flags Into AH Register](sdm/lahf.md)

## Opcodes

| Opcode | Instruction | Description                               |
| ------ | ----------- | ----------------------------------------- |
| `9F`   | `LAHF`      | Load: AH := EFLAGS(SF:ZF:0:AF:0:PF:1:CF). |

> Invalid if CPUID.80000001H:ECX.LAHF_SAHF_64 is enumerated as 0.

The row's 64-bit mode column carries that note in the SDM. The entry's title is "Load Status
Flags Into AH Register"; the heading puts the words in the mnemonic's order.

## Related

- [`sahf`](sahf.md) -- stores AH into the flags.
- [`pushfq`](pushfq.md) -- pushes the whole flags register.
