# `vpextrb` -- **V**EX-Encoded **Extr**act **B**yte

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode                          | Instruction                  | CPUID               | Description                                                                                                                                        |
| ------------------------------- | ---------------------------- | ------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 14 /r ib`   | `VPEXTRB reg/m8, xmm2, imm8` | AVX                 | Extract a byte integer value from xmm2 at the source byte offset specified by imm8 into reg or m8. The upper bits of r64/r32 is filled with zeros. |
| `EVEX.128.66.0F3A.WIG 14 /r ib` | `VPEXTRB reg/m8, xmm2, imm8` | AVX512BW OR AVX10.1 | Extract a byte integer value from xmm2 at the source byte offset specified by imm8 into reg or m8. The upper bits of r64/r32 is filled with zeros. |

The VEX row carries the first footnote, on its mode column:

> 1. In 64-bit mode, VEX.W1 is ignored for VPEXTRB (similar to legacy REX.W=1 prefix in PEXTRB).

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low four bits of the immediate pick the byte. For `vpextrb reg, xmm2, 0x0b` with a 32-bit
`reg`, byte 0 on the right:

```
element        15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm2          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
            --------------------------------------------------------------------------------
r32                                                                         0    0    0  a11
```

Byte 11 lands in bits 7:0 and the bits above it are zeroed.

## Related

- [`pextrb`](pextrb.md) -- the legacy SSE4.1 form.
- [`vpextrw`](vpextrw.md), [`vpextrd`](vpextrd.md), [`vpextrq`](vpextrq.md) -- extract wider
  elements.
- [`vpinsrb`](vpinsrb.md) -- inserts a byte.
