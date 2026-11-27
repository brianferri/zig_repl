# `vpinsrq` -- **V**EX-Encoded **Ins**e**r**t **Q**word

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode                         | Instruction                         | CPUID               | Description                                                                                         |
| ------------------------------ | ----------------------------------- | ------------------- | --------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W1 22 /r ib`  | `VPINSRQ xmm1, xmm2, r/m64, imm8`   | AVX                 | Insert a qword integer value from r64/m64 and rest from xmm2 into xmm1 at the qword offset in imm8. |
| `EVEX.128.66.0F3A.W1 22 /r ib` | `VPINSRQ xmm1, xmm2, r64/m64, imm8` | AVX512DQ OR AVX10.1 | Insert a qword integer value from r64/m64 and rest from xmm2 into xmm1 at the qword offset in imm8. |

Both rows carry the second footnote, on their mode column:

> 2. VEX.W/EVEX.W in non-64 bit is ignored; the instructions behaves as if the W0 version is used.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

Bit 0 of the immediate picks the quadword to replace. For `vpinsrq xmm1, xmm2, r64, 1`, quadword
0 on the right:

```
element        1   0
xmm2          a1  a0
r64               r0
            --------
xmm1          r0  a0
```

Quadword 0 comes from `xmm2`, and bits 128 and up of the full register are zeroed.

## Related

- [`pinsrq`](pinsrq.md) -- the legacy SSE4.1 form.
- [`vpinsrb`](vpinsrb.md), [`vpinsrw`](vpinsrw.md), [`vpinsrd`](vpinsrd.md) -- insert narrower
  elements.
- [`vpextrq`](vpextrq.md) -- extracts a qword.
