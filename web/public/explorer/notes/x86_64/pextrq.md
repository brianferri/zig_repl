# `pextrq` -- **P**acked **Extr**act **Q**word

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode                    | Instruction                | CPUID  | Description                                                                                      |
| ------------------------- | -------------------------- | ------ | ------------------------------------------------------------------------------------------------ |
| `66 REX.W 0F 3A 16 /r ib` | `PEXTRQ r/m64, xmm2, imm8` | SSE4_1 | Extract a qword integer value from xmm2 at the source qword offset specified by imm8 into r/m64. |

The SDM titles it Extract Qword and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

It shares the opcode of [`pextrd`](pextrd.md); REX.W selects the quadword.

Bit 0 of the immediate picks the quadword. For `pextrq r64, xmm2, 1`, quadword 0 on the right:

```
element        1   0
xmm2          a1  a0
            --------
r64               a1
```

## Related

- [`vpextrq`](vpextrq.md) -- the VEX form.
- [`pextrd`](pextrd.md) -- the same opcode, with REX.W clear.
- [`pinsrq`](pinsrq.md) -- inserts a quadword.
- [`movq`](movq.md) -- moves the low quadword.
