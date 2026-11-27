# `vlddqu` -- **V**EX-Encoded **L**oa**d** **D**ouble **Q**uadword, **U**naligned

[LDDQU -- Load Unaligned Integer 128 Bits](sdm/lddqu.md)

## Opcodes

| Opcode                    | Instruction         | CPUID | Description                                            |
| ------------------------- | ------------------- | ----- | ------------------------------------------------------ |
| `VEX.128.F2.0F.WIG F0 /r` | `VLDDQU xmm1, m128` | AVX   | Load unaligned packed integer values from mem to xmm1. |
| `VEX.256.F2.0F.WIG F0 /r` | `VLDDQU ymm1, m256` | AVX   | Load unaligned packed integer values from mem to ymm1. |

The entry title gives "Load Unaligned", the legacy form's row gives the rest ("Load unaligned data
from mem and return double quadword in xmm1."), and the `V` stands for its VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`lddqu`](lddqu.md) -- the legacy SSE3 form.
- [`vmovdqu`](vmovdqu.md) -- the unaligned move it is functionally similar to.
