# `enqcmd` -- **Enq**ueue **C**o**m**man**d**

[ENQCMD -- Enqueue Command](sdm/enqcmd.md)

## Opcodes

| Opcode                      | Instruction            | CPUID  | Description                                                                                                                                                   |
| --------------------------- | ---------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `F2 0F 38 F8 !(11):rrr:bbb` | `ENQCMD r32/r64, m512` | ENQCMD | Atomically enqueue 64-byte user command from source memory operand to destination offset in ES segment specified in register operand as offset in ES segment. |

## Related

- [`enqcmds`](enqcmds.md) -- the supervisor form, which takes the PASID from the source.
