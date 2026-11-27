# `int3` -- Call to **Int**errupt Procedure **3**

[INT n/INTO/INT3/INT1 -- Call to Interrupt Procedure](sdm/int.md)

## Opcodes

| Opcode | Instruction | Description               |
| ------ | ----------- | ------------------------- |
| `CC`   | `INT3`      | Generate breakpoint trap. |

The 3 is the vector: the entry calls CD03 the "normal" 2-byte opcode for INT 3, and says INT3 "is
intended for calling the debug exception handler with a breakpoint exception (#BP)". Being one
byte, it "can replace the first byte of any instruction at which a breakpoint is desired".

## Related

- [`int1`](int1.md) -- the debug exception.
- [`int`](int.md) -- interrupts with any vector.
- [`ud2`](ud2.md) -- raises the invalid opcode exception.
