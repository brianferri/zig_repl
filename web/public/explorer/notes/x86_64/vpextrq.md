# `vpextrq` -- **V**EX-Encoded **Extr**act **Q**word

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode                         | Instruction                   | CPUID               | Description                                                                                        |
| ------------------------------ | ----------------------------- | ------------------- | -------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W1 16 /r ib`  | `VPEXTRQ r64/m64, xmm2, imm8` | AVX                 | Extract a qword integer value from xmm2 at the source dword offset specified by imm8 into r64/m64. |
| `EVEX.128.66.0F3A.W1 16 /r ib` | `VPEXTRQ r64/m64, xmm2, imm8` | AVX512DQ OR AVX10.1 | Extract a qword integer value from xmm2 at the source dword offset specified by imm8 into r64/m64. |

Both rows carry the second footnote, on their mode column:

> 2. VEX.W/EVEX.W in non-64 bit is ignored; the instructions behaves as if the W0 version is used.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

Bit 0 of the immediate picks the quadword. For `vpextrq r64, xmm2, 1`, quadword 0 on the right:

```
element        1   0
xmm2          a1  a0
            --------
r64               a1
```

## Related

- [`pextrq`](pextrq.md) -- the legacy SSE4.1 form.
- [`vpextrb`](vpextrb.md), [`vpextrw`](vpextrw.md), [`vpextrd`](vpextrd.md) -- extract narrower
  elements.
- [`vpinsrq`](vpinsrq.md) -- inserts a qword.
