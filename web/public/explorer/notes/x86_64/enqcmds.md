# `enqcmds` -- **Enq**ueue **C**o**m**man**d** **S**upervisor

[ENQCMDS -- Enqueue Command Supervisor](sdm/enqcmds.md)

## Opcodes

| Opcode                      | Instruction             | CPUID  | Description                                                                                                                                                         |
| --------------------------- | ----------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 38 F8 !(11):rrr:bbb` | `ENQCMDS r32/r64, m512` | ENQCMD | Atomically enqueue 64-byte command with PASID from source memory operand to destination offset in ES segment specified in register operand as offset in ES segment. |

## Related

- [`enqcmd`](enqcmd.md) -- the user form, which takes the PASID from the IA32_PASID MSR.
