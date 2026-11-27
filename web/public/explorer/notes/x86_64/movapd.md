# `movapd` -- **Mov**e **A**ligned **P**acked **D**ouble Precision Floating-Point Values

[MOVAPD -- Move Aligned Packed Double Precision Floating-Point Values](sdm/movapd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                       |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------- |
| `66 0F 28 /r` | `MOVAPD xmm1, xmm2/m128` | SSE2  | Move aligned packed double precision floating-point values from xmm2/mem to xmm1. |
| `66 0F 29 /r` | `MOVAPD xmm2/m128, xmm1` | SSE2  | Move aligned packed double precision floating-point values from xmm1 to xmm2/mem. |

## Related

- [`vmovapd`](vmovapd.md) -- the VEX and EVEX forms.
- [`movupd`](movupd.md) -- moves the same values to and from unaligned memory.
- [`movaps`](movaps.md) -- moves packed single precision values.
- [`movdqa`](movdqa.md) -- moves aligned packed integers.
