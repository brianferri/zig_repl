# `encodekey256` -- **Encode** **Key**, **256**-Bit, With Key Locker

[ENCODEKEY256 -- Encode 256-Bit Key With Key Locker](sdm/encodekey256.md)

## Opcodes

| Opcode                   | Instruction                      | CPUID  | Description                                                                      |
| ------------------------ | -------------------------------- | ------ | -------------------------------------------------------------------------------- |
| `F3 0F 38 FB 11:rrr:bbb` | `ENCODEKEY256 r32, r32 <XMM0-6>` | AESKLE | Wrap a 256-bit AES key from XMM1:XMM0 into a key handle and store it in XMM0--3. |

The handle it produces is what [`aesenc256kl`](aesenc256kl.md) and the other 256-bit Key Locker
instructions take as their key operand.

## Related

- [`encodekey128`](encodekey128.md) -- wraps a 128-bit key.
- [`loadiwkey`](loadiwkey.md) -- loads the internal wrapping key it wraps with.
- [`aesenc256kl`](aesenc256kl.md), [`aesdec256kl`](aesdec256kl.md) -- use the handle.
