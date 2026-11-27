# `movaps` -- **Mov**e **A**ligned **P**acked **S**ingle Precision Floating-Point Values

[MOVAPS -- Move Aligned Packed Single Precision Floating-Point Values](sdm/movaps.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                       |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------- |
| `NP 0F 28 /r` | `MOVAPS xmm1, xmm2/m128` | SSE   | Move aligned packed single precision floating-point values from xmm2/mem to xmm1. |
| `NP 0F 29 /r` | `MOVAPS xmm2/m128, xmm1` | SSE   | Move aligned packed single precision floating-point values from xmm1 to xmm2/mem. |

## Related

- [`vmovaps`](vmovaps.md) -- the VEX and EVEX forms.
- [`movups`](movups.md) -- moves from or to unaligned memory.
- [`movapd`](movapd.md) -- moves aligned packed double precision values.
- [`movdqa`](movdqa.md) -- moves aligned packed integers.
