# `pushfq` -- **Push** **F**lags **Q**uadword

[PUSHF/PUSHFD/PUSHFQ -- Push EFLAGS Register Onto the Stack](sdm/pushf.md)

## Opcodes

| Opcode | Instruction | Description  |
| ------ | ----------- | ------------ |
| `9C`   | `PUSHFQ`    | Push RFLAGS. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls PUSHF
"push flags" and PUSHFD "push flags double"; in 64-bit mode the instruction decrements RSP by 8 and
pushes RFLAGS, a quadword. The VM and RF flags (bits 16 and 17) are cleared in the copy on the
stack.

## Related

- [`popfq`](popfq.md) -- the reverse: pops into RFLAGS.
- [`push`](push.md) -- pushes a register, memory or an immediate.
- [`lahf`](lahf.md) -- copies five of the flags into AH.
