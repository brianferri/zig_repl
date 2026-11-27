# `movups` -- **Mov**e **U**naligned **P**acked **S**ingle Precision Floating-Point Values

[MOVUPS -- Move Unaligned Packed Single Precision Floating-Point Values](sdm/movups.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                  |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------- |
| `NP 0F 10 /r` | `MOVUPS xmm1, xmm2/m128` | SSE   | Move unaligned packed single precision floating-point from xmm2/mem to xmm1. |
| `NP 0F 11 /r` | `MOVUPS xmm2/m128, xmm1` | SSE   | Move unaligned packed single precision floating-point from xmm1 to xmm2/mem. |

## Related

- [`vmovups`](vmovups.md) -- the VEX and EVEX forms.
- [`movaps`](movaps.md) -- moves from or to aligned memory.
- [`movupd`](movupd.md) -- moves unaligned packed double precision values.
- [`movdqu`](movdqu.md) -- moves unaligned packed integers.
