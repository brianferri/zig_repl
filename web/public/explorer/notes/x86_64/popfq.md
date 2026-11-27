# `popfq` -- **Pop** **F**lags **Q**uadword

[POPF/POPFD/POPFQ -- Pop Stack Into EFLAGS Register](sdm/popf.md)

## Opcodes

| Opcode | Instruction | Description                                   |
| ------ | ----------- | --------------------------------------------- |
| `9D`   | `POPFQ`     | Pop top of stack and zero-extend into RFLAGS. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls POPF
"pop flags" and says "In 64-bit mode, the mnemonic assigned is POPFQ", which pops 64 bits, a
quadword. The reserved bits of RFLAGS, the upper 32 among them, don't change.

## Related

- [`popf`](popf.md), [`popfd`](popfd.md) -- the same opcode at 16 and 32 bits.
- [`pushfq`](pushfq.md) -- the reverse: pushes RFLAGS.
- [`pop`](pop.md) -- pops into a register or memory.
