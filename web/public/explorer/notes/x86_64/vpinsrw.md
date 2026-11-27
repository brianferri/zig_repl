# `vpinsrw` -- **V**EX-Encoded **Ins**e**r**t **W**ord

[PINSRW -- Insert Word](sdm/pinsrw.md)

## Opcodes

| Opcode                        | Instruction                         | CPUID               | Description                                                                                                     |
| ----------------------------- | ----------------------------------- | ------------------- | --------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.W0 C4 /r ib`   | `VPINSRW xmm1, xmm2, r32/m16, imm8` | AVX                 | Insert the word from r32/m16 at the offset indicated by imm8 into the value from xmm2 and store result in xmm1. |
| `EVEX.128.66.0F.WIG C4 /r ib` | `VPINSRW xmm1, xmm2, r32/m16, imm8` | AVX512BW OR AVX10.1 | Insert the word from r32/m16 at the offset indicated by imm8 into the value from xmm2 and store result in xmm1. |

The VEX row carries the second footnote, on its mode column:

> 2. In 64-bit mode, VEX.W1 is ignored for VPINSRW (similar to legacy REX.W=1 prefix in PINSRW).

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low three bits of the immediate pick the word to replace. For `vpinsrw xmm1, xmm2, r32, 3`,
word 0 on the right:

```
element        7   6   5   4   3   2   1   0
xmm2          a7  a6  a5  a4  a3  a2  a1  a0
r32                                   r1  r0
            --------------------------------
xmm1          a7  a6  a5  a4  r0  a2  a1  a0
```

The other seven words come from `xmm2`, and bits 128 and up of the full register are zeroed.

## Related

- [`pinsrw`](pinsrw.md) -- the legacy form.
- [`vpinsrb`](vpinsrb.md), [`vpinsrd`](vpinsrd.md), [`vpinsrq`](vpinsrq.md) -- insert other
  element sizes.
- [`vpextrw`](vpextrw.md) -- extracts a word.
