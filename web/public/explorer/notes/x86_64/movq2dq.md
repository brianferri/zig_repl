# `movq2dq` -- **Mov**e **Q**uadword from MMX Technology to (**2**) XMM Register

[MOVQ2DQ -- Move Quadword from MMX Technology to XMM Register](sdm/movq2dq.md)

## Opcodes

| Opcode        | Instruction       | CPUID | Description                                    |
| ------------- | ----------------- | ----- | ---------------------------------------------- |
| `F3 0F D6 /r` | `MOVQ2DQ xmm, mm` | SSE2  | Move quadword from mmx to low quadword of xmm. |

The SDM doesn't spell out the `dq`.

For `movq2dq xmm, mm`, quadword 0 on the right, the 64 bits of `mm` fill the low quadword:

```
quadword       1   0
mm                m0
            --------
xmm            0  m0
```

The high quadword of `xmm` is zeroed.

## Related

- [`movdq2q`](movdq2q.md) -- moves a quadword the other way, from an XMM register to an MMX
  register.
- [`movq`](movq.md) -- moves a quadword between registers and memory.
