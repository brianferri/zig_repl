# `xgetbv` -- E**x**tended Control Register, **Get** **V**alue

[XGETBV -- Get Value of Extended Control Register](sdm/xgetbv.md)

## Opcodes

| Opcode        | Instruction | Description                                 |
| ------------- | ----------- | ------------------------------------------- |
| `NP 0F 01 D0` | `XGETBV`    | Reads an XCR specified by ECX into EDX:EAX. |

The SDM names it Get Value of Extended Control Register and doesn't spell out the "b" in the
mnemonic.

## Related

- [`rdmsr`](rdmsr.md) -- reads the model specific register ECX names into EDX:EAX.
