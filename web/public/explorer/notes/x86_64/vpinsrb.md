# `vpinsrb` -- **V**EX-Encoded **Ins**e**r**t **B**yte

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode                          | Instruction                        | CPUID               | Description                                                                                     |
| ------------------------------- | ---------------------------------- | ------------------- | ----------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 20 /r ib`   | `VPINSRB xmm1, xmm2, r32/m8, imm8` | AVX                 | Merge a byte integer value from r32/m8 and rest from xmm2 into xmm1 at the byte offset in imm8. |
| `EVEX.128.66.0F3A.WIG 20 /r ib` | `VPINSRB xmm1, xmm2, r32/m8, imm8` | AVX512BW OR AVX10.1 | Merge a byte integer value from r32/m8 and rest from xmm2 into xmm1 at the byte offset in imm8. |

The VEX row carries the first footnote, on its mode column:

> 1. In 64-bit mode, VEX.W1 is ignored for VPINSRB (similar to legacy REX.W=1 prefix with PINSRB).

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low four bits of the immediate pick the byte to replace. For `vpinsrb xmm1, xmm2, r32, 6`,
byte 0 on the right:

```
element        15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm2          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
r32                                                                        r3   r2   r1   r0
            --------------------------------------------------------------------------------
xmm1          a15  a14  a13  a12  a11  a10   a9   a8   a7   r0   a5   a4   a3   a2   a1   a0
```

The other 15 bytes come from `xmm2`, and bits 128 and up of the full register are zeroed.

## Related

- [`pinsrb`](pinsrb.md) -- the legacy SSE4.1 form.
- [`vpinsrw`](vpinsrw.md), [`vpinsrd`](vpinsrd.md), [`vpinsrq`](vpinsrq.md) -- insert wider
  elements.
- [`vpextrb`](vpextrb.md) -- extracts a byte.
