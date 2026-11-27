# `sahf` -- **S**tore **AH** Into **F**lags

[SAHF -- Store AH Into Flags](sdm/sahf.md)

## Opcodes

| Opcode | Instruction | Description                                                    |
| ------ | ----------- | -------------------------------------------------------------- |
| `9E`   | `SAHF`      | Loads SF, ZF, AF, PF, and CF from AH into the EFLAGS register. |

> Invalid if CPUID.80000001H:ECX.LAHF_SAHF_64 is enumerated as 0.

The SDM puts that note on the row's 64-Bit Mode column, which says Valid.

## Related

- [`lahf`](lahf.md) -- the reverse: loads the flags into AH.
- [`popfq`](popfq.md) -- loads all of RFLAGS from the stack.
