# `pinsrb` -- **P**acked **Ins**e**r**t **B**yte

[PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword](sdm/pinsrb.md)

## Opcodes

| Opcode              | Instruction                 | CPUID  | Description                                                                                             |
| ------------------- | --------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 20 /r ib` | `PINSRB xmm1, r32/m8, imm8` | SSE4_1 | Insert a byte integer value from r32/m8 into xmm1 at the destination element in xmm1 specified by imm8. |

The SDM titles it Insert Byte and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

The low four bits of the immediate pick the byte to replace. For `pinsrb xmm1, r32, 6`, byte 0 on
the right:

```
element        15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm1          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
r32                                                                        r3   r2   r1   r0
            --------------------------------------------------------------------------------
xmm1          a15  a14  a13  a12  a11  a10   a9   a8   a7   r0   a5   a4   a3   a2   a1   a0
```

Only the low byte of `r32` is read, and the other 15 bytes of `xmm1` stay as they were.

## Related

- [`vpinsrb`](vpinsrb.md) -- the VEX form.
- [`pinsrw`](pinsrw.md), [`pinsrd`](pinsrd.md), [`pinsrq`](pinsrq.md) -- the word, doubleword and
  quadword versions.
- [`pextrb`](pextrb.md) -- extracts a byte.
