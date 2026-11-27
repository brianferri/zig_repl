# `vpextrd` -- **V**EX-Encoded **Extr**act **D**word

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode                         | Instruction                   | CPUID               | Description                                                                                        |
| ------------------------------ | ----------------------------- | ------------------- | -------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 16 /r ib`  | `VPEXTRD r32/m32, xmm2, imm8` | AVX                 | Extract a dword integer value from xmm2 at the source dword offset specified by imm8 into r32/m32. |
| `EVEX.128.66.0F3A.W0 16 /r ib` | `VPEXTRD r32/m32, xmm2, imm8` | AVX512DQ OR AVX10.1 | Extract a dword integer value from xmm2 at the source dword offset specified by imm8 into r32/m32. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low two bits of the immediate pick the doubleword. For `vpextrd r32, xmm2, 2`, doubleword 0
on the right:

```
element        3   2   1   0
xmm2          a3  a2  a1  a0
            ----------------
r32                       a2
```

## Related

- [`pextrd`](pextrd.md) -- the legacy SSE4.1 form.
- [`vpextrb`](vpextrb.md), [`vpextrw`](vpextrw.md), [`vpextrq`](vpextrq.md) -- extract other
  element sizes.
- [`vpinsrd`](vpinsrd.md) -- inserts a dword.
- [`vextractps`](vextractps.md) -- extracts a single precision value.
