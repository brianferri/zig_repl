# `vmovdqa` -- **V**EX-Encoded **Mov**e **D**ouble **Q**uadword, **A**ligned

[MOVDQA,VMOVDQA32/64 -- Move Aligned Packed Integer Values](sdm/movdqa.md)

## Opcodes

| Opcode                    | Instruction               | CPUID | Description                                               |
| ------------------------- | ------------------------- | ----- | --------------------------------------------------------- |
| `VEX.128.66.0F.WIG 6F /r` | `VMOVDQA xmm1, xmm2/m128` | AVX   | Move aligned packed integer values from xmm2/mem to xmm1. |
| `VEX.128.66.0F.WIG 7F /r` | `VMOVDQA xmm2/m128, xmm1` | AVX   | Move aligned packed integer values from xmm1 to xmm2/mem. |
| `VEX.256.66.0F.WIG 6F /r` | `VMOVDQA ymm1, ymm2/m256` | AVX   | Move aligned packed integer values from ymm2/mem to ymm1. |
| `VEX.256.66.0F.WIG 7F /r` | `VMOVDQA ymm2/m256, ymm1` | AVX   | Move aligned packed integer values from ymm1 to ymm2/mem. |

The entry title gives "Move Aligned", the SDM's operand type codes give the `DQ`: "dq
Double-quadword, regardless of operand-size attribute." (Volume 2D, section A.2.2, page A-2), and
the `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The EVEX forms in the same entry are separate mnemonics, `VMOVDQA32` and
`VMOVDQA64`.

## Related

- [`movdqa`](movdqa.md) -- the legacy SSE2 form.
- [`vmovdqu`](vmovdqu.md) -- the unaligned move.
- [`vmovaps`](vmovaps.md) -- moves aligned packed single precision values.
- [`vmovapd`](vmovapd.md) -- moves aligned packed double precision values.
