# `movdqa` -- **Mov**e **A**ligned Packed Integer Values

[MOVDQA,VMOVDQA32/64 -- Move Aligned Packed Integer Values](sdm/movdqa.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                               |
| ------------- | ------------------------ | ----- | --------------------------------------------------------- |
| `66 0F 6F /r` | `MOVDQA xmm1, xmm2/m128` | SSE2  | Move aligned packed integer values from xmm2/mem to xmm1. |
| `66 0F 7F /r` | `MOVDQA xmm2/m128, xmm1` | SSE2  | Move aligned packed integer values from xmm1 to xmm2/mem. |

The SDM doesn't spell out the `dq`.

## Related

- [`vmovdqa`](vmovdqa.md) -- the VEX form.
- [`movdqu`](movdqu.md) -- moves the same values to and from unaligned memory.
- [`movapd`](movapd.md), [`movaps`](movaps.md) -- move aligned packed floating-point values.
