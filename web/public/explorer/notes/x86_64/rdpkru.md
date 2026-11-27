# `rdpkru` -- **R**ea**d** **P**rotection **K**ey **R**ights for **U**ser Pages

[RDPKRU -- Read Protection Key Rights for User Pages](sdm/rdpkru.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description          |
| ------------- | ----------- | ----- | -------------------- |
| `NP 0F 01 EE` | `RDPKRU`    | OSPKE | Reads PKRU into EAX. |

## Related

- [`wrpkru`](wrpkru.md) -- writes PKRU from EAX.
