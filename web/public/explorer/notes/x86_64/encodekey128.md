# `encodekey128` -- **Encode** **Key**, **128**-Bit, With Key Locker

[ENCODEKEY128 -- Encode 128-Bit Key With Key Locker](sdm/encodekey128.md)

## Opcodes

| Opcode                   | Instruction                                 | CPUID  | Description                                                                      |
| ------------------------ | ------------------------------------------- | ------ | -------------------------------------------------------------------------------- |
| `F3 0F 38 FA 11:rrr:bbb` | `ENCODEKEY128 r32, r32, <XMM0-2>, <XMM4-6>` | AESKLE | Wrap a 128-bit AES key from XMM0 into a key handle and output handle in XMM0--2. |

The handle it produces is what [`aesenc128kl`](aesenc128kl.md) and the other 128-bit Key Locker
instructions take as their key operand.

## Related

- [`encodekey256`](encodekey256.md) -- wraps a 256-bit key.
- [`loadiwkey`](loadiwkey.md) -- loads the internal wrapping key it wraps with.
- [`aesenc128kl`](aesenc128kl.md), [`aesdec128kl`](aesdec128kl.md) -- use the handle.
