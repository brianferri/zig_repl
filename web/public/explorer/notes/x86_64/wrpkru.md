# `wrpkru` -- **Wr**ite Data to **P**rotection **K**ey **R**ights for **U**ser Pages

[WRPKRU -- Write Data to User Page Key Register](sdm/wrpkru.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description           |
| ------------- | ----------- | ----- | --------------------- |
| `NP 0F 01 EF` | `WRPKRU`    | OSPKE | Writes EAX into PKRU. |

The SDM titles it Write Data to User Page Key Register; the title of the [`rdpkru`](rdpkru.md)
entry, Read Protection Key Rights for User Pages, spells PKRU out.

## Related

- [`rdpkru`](rdpkru.md) -- reads PKRU into EAX.
