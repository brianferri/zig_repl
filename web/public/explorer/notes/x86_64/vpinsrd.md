# `vpinsrd` -- **V**EX-Encoded **Ins**e**r**t **D**word

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode                         | Instruction                         | CPUID               | Description                                                                                         |
| ------------------------------ | ----------------------------------- | ------------------- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 22 /r ib`  | `VPINSRD xmm1, xmm2, r/m32, imm8`   | AVX                 | Insert a dword integer value from r32/m32 and rest from xmm2 into xmm1 at the dword offset in imm8. |
| `EVEX.128.66.0F3A.W0 22 /r ib` | `VPINSRD xmm1, xmm2, r32/m32, imm8` | AVX512DQ OR AVX10.1 | Insert a dword integer value from r32/m32 and rest from xmm2 into xmm1 at the dword offset in imm8. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The low two bits of the immediate pick the doubleword to replace. For
`vpinsrd xmm1, xmm2, r32, 2`, doubleword 0 on the right:

```
element        3   2   1   0
xmm2          a3  a2  a1  a0
r32                       r0
            ----------------
xmm1          a3  r0  a1  a0
```

The other doublewords come from `xmm2`, and bits 128 and up of the full register are zeroed.

## Related

- [`pinsrd`](pinsrd.md) -- the legacy SSE4.1 form.
- [`vpinsrb`](vpinsrb.md), [`vpinsrw`](vpinsrw.md), [`vpinsrq`](vpinsrq.md) -- insert other
  element sizes.
- [`vpextrd`](vpextrd.md) -- extracts a dword.
- [`vinsertps`](vinsertps.md) -- inserts a single precision value.
