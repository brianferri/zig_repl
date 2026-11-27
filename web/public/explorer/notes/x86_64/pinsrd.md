# `pinsrd` -- **P**acked **Ins**e**r**t **D**word

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode              | Instruction                | CPUID  | Description                                                                                         |
| ------------------- | -------------------------- | ------ | --------------------------------------------------------------------------------------------------- |
| `66 0F 3A 22 /r ib` | `PINSRD xmm1, r/m32, imm8` | SSE4_1 | Insert a dword integer value from r/m32 into the xmm1 at the destination element specified by imm8. |

The SDM titles it Insert Dword and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

The low two bits of the immediate pick the doubleword to replace. For `pinsrd xmm1, r32, 2`,
doubleword 0 on the right:

```
element        3   2   1   0
xmm1          a3  a2  a1  a0
r32                       r0
            ----------------
xmm1          a3  r0  a1  a0
```

## Related

- [`vpinsrd`](vpinsrd.md) -- the VEX form.
- [`pinsrb`](pinsrb.md), [`pinsrw`](pinsrw.md), [`pinsrq`](pinsrq.md) -- the byte, word and
  quadword versions.
- [`pextrd`](pextrd.md) -- extracts a doubleword.
- [`insertps`](insertps.md) -- inserts a single precision element.
