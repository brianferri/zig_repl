# `pinsrq` -- **P**acked **Ins**e**r**t **Q**word

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode                    | Instruction                | CPUID  | Description                                                                                         |
| ------------------------- | -------------------------- | ------ | --------------------------------------------------------------------------------------------------- |
| `66 REX.W 0F 3A 22 /r ib` | `PINSRQ xmm1, r/m64, imm8` | SSE4_1 | Insert a qword integer value from r/m64 into the xmm1 at the destination element specified by imm8. |

The SDM titles it Insert Qword and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

It shares the opcode of [`pinsrd`](pinsrd.md); REX.W selects the quadword.

Bit 0 of the immediate picks the quadword to replace. For `pinsrq xmm1, r64, 1`, quadword 0 on
the right:

```
element        1   0
xmm1          a1  a0
r64               r0
            --------
xmm1          r0  a0
```

## Related

- [`vpinsrq`](vpinsrq.md) -- the VEX form.
- [`pinsrd`](pinsrd.md) -- the same opcode, with REX.W clear.
- [`pextrq`](pextrq.md) -- extracts a quadword.
