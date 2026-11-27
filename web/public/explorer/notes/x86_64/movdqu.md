# `movdqu` -- **Mov**e **U**naligned Packed Integer Values

[MOVDQU,VMOVDQU8/16/32/64 -- Move Unaligned Packed Integer Values](sdm/movdqu.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                  |
| ------------- | ------------------------ | ----- | ------------------------------------------------------------ |
| `F3 0F 6F /r` | `MOVDQU xmm1, xmm2/m128` | SSE2  | Move unaligned packed integer values from xmm2/m128 to xmm1. |
| `F3 0F 7F /r` | `MOVDQU xmm2/m128, xmm1` | SSE2  | Move unaligned packed integer values from xmm1 to xmm2/m128. |

The SDM doesn't spell out the `dq`.

## Related

- [`vmovdqu`](vmovdqu.md) -- the VEX form.
- [`movdqa`](movdqa.md) -- moves the same values to and from aligned memory.
- [`movupd`](movupd.md), [`movups`](movups.md) -- move unaligned packed floating-point values.
