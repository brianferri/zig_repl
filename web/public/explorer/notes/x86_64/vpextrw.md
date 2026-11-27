# `vpextrw` -- **V**EX-Encoded **Extr**act **W**ord

[PEXTRW -- Extract Word](sdm/pextrw.md)

## Opcodes

| Opcode                          | Instruction                   | CPUID               | Description                                                                                                                                         |
| ------------------------------- | ----------------------------- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.W0 C5 /r ib`     | `VPEXTRW reg, xmm1, imm8`     | AVX                 | Extract the word specified by imm8 from xmm1 and move it to reg, bits 15:0. Zero-extend the result. The upper bits of r64/r32 is filled with zeros. |
| `VEX.128.66.0F3A.W0 15 /r ib`   | `VPEXTRW reg/m16, xmm2, imm8` | AVX                 | Extract a word integer value from xmm2 at the source word offset specified by imm8 into reg or m16. The upper bits of r64/r32 is filled with zeros. |
| `EVEX.128.66.0F.WIG C5 /r ib`   | `VPEXTRW reg, xmm1, imm8`     | AVX512BW OR AVX10.1 | Extract the word specified by imm8 from xmm1 and move it to reg, bits 15:0. Zero-extend the result. The upper bits of r64/r32 is filled with zeros. |
| `EVEX.128.66.0F3A.WIG 15 /r ib` | `VPEXTRW reg/m16, xmm2, imm8` | AVX512BW OR AVX10.1 | Extract a word integer value from xmm2 at the source word offset specified by imm8 into reg or m16. The upper bits of r64/r32 is filled with zeros. |

The first VEX row carries the second footnote, on its mode column:

> 2. In 64-bit mode, VEX.W1 is ignored for VPEXTRW (similar to legacy REX.W=1 prefix in PEXTRW).

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low three bits of the immediate pick the word. For `vpextrw reg, xmm1, 5` with a 32-bit
`reg`, word 0 on the right:

```
element        7   6   5   4   3   2   1   0
xmm1          a7  a6  a5  a4  a3  a2  a1  a0
            --------------------------------
r32                                    0  a5
```

Word 5 lands in bits 15:0 and the bits above it are zeroed.

## Related

- [`pextrw`](pextrw.md) -- the legacy form.
- [`vpextrb`](vpextrb.md), [`vpextrd`](vpextrd.md), [`vpextrq`](vpextrq.md) -- extract other
  element sizes.
- [`vpinsrw`](vpinsrw.md) -- inserts a word.
