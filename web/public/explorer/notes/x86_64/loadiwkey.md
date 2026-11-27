# `loadiwkey` -- **Load** **I**nternal **W**rapping **Key** With Key Locker

[LOADIWKEY -- Load Internal Wrapping Key With Key Locker](sdm/loadiwkey.md)

## Opcodes

| Opcode                   | Instruction                           | CPUID      | Description                                           |
| ------------------------ | ------------------------------------- | ---------- | ----------------------------------------------------- |
| `F3 0F 38 DC 11:rrr:bbb` | `LOADIWKEY xmm1, xmm2, <EAX>, <XMM0>` | KEY_LOCKER | Load internal wrapping key from xmm1, xmm2, and XMM0. |

## Related

- [`encodekey128`](encodekey128.md), [`encodekey256`](encodekey256.md) -- wrap keys with the
  loaded key.
- [`aesenc128kl`](aesenc128kl.md), [`aesdec128kl`](aesdec128kl.md) -- unwrap handles with it.
