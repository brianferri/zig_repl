# `vmovdqu` -- **V**EX-Encoded **Mov**e **D**ouble **Q**uadword, **U**naligned

[MOVDQU,VMOVDQU8/16/32/64 -- Move Unaligned Packed Integer Values](sdm/movdqu.md)

## Opcodes

| Opcode                    | Instruction               | CPUID | Description                                                  |
| ------------------------- | ------------------------- | ----- | ------------------------------------------------------------ |
| `VEX.128.F3.0F.WIG 6F /r` | `VMOVDQU xmm1, xmm2/m128` | AVX   | Move unaligned packed integer values from xmm2/m128 to xmm1. |
| `VEX.128.F3.0F.WIG 7F /r` | `VMOVDQU xmm2/m128, xmm1` | AVX   | Move unaligned packed integer values from xmm1 to xmm2/m128. |
| `VEX.256.F3.0F.WIG 6F /r` | `VMOVDQU ymm1, ymm2/m256` | AVX   | Move unaligned packed integer values from ymm2/m256 to ymm1. |
| `VEX.256.F3.0F.WIG 7F /r` | `VMOVDQU ymm2/m256, ymm1` | AVX   | Move unaligned packed integer values from ymm1 to ymm2/m256. |

The entry title gives "Move Unaligned", the SDM's operand type codes give the `DQ`: "dq
Double-quadword, regardless of operand-size attribute." (Volume 2D, section A.2.2, page A-2), and
the `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The EVEX forms in the same entry are separate mnemonics, `VMOVDQU8` to
`VMOVDQU64`.

## Related

- [`movdqu`](movdqu.md) -- the legacy SSE2 form.
- [`vmovdqa`](vmovdqa.md) -- the aligned move.
- [`vlddqu`](vlddqu.md) -- an unaligned integer load.
- [`vmovups`](vmovups.md) -- moves unaligned packed single precision values.
