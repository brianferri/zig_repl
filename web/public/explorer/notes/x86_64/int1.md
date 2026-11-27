# `int1` -- Call to **Int**errupt Procedure **1**

[INT n/INTO/INT3/INT1 -- Call to Interrupt Procedure](sdm/int.md)

## Opcodes

| Opcode | Instruction | Description          |
| ------ | ----------- | -------------------- |
| `F1`   | `INT1`      | Generate debug trap. |

The 1 is the vector: the entry calls CD01 the "normal" 2-byte opcode for INT 1, and says INT1
"generates a debug exception (#DB) without setting any bits in DR6". It adds that the mnemonic
ICEBP has also been used for opcode F1, and that Intel recommends INT3 for software breakpoints.

## Related

- [`int3`](int3.md) -- the breakpoint exception.
- [`int`](int.md) -- interrupts with any vector.
- [`into`](into.md) -- the overflow exception.
