# `movupd` -- **Mov**e **U**naligned **P**acked **D**ouble Precision Floating-Point Values

[MOVUPD -- Move Unaligned Packed Double Precision Floating-Point Values](sdm/movupd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                  |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------- |
| `66 0F 10 /r` | `MOVUPD xmm1, xmm2/m128` | SSE2  | Move unaligned packed double precision floating-point from xmm2/mem to xmm1. |
| `66 0F 11 /r` | `MOVUPD xmm2/m128, xmm1` | SSE2  | Move unaligned packed double precision floating-point from xmm1 to xmm2/mem. |

## Related

- [`vmovupd`](vmovupd.md) -- the VEX and EVEX forms.
- [`movapd`](movapd.md) -- moves the same values to and from aligned memory.
- [`movups`](movups.md) -- moves packed single precision values.
- [`movdqu`](movdqu.md) -- moves unaligned packed integers.
