# `pextrd` -- **P**acked **Extr**act **D**word

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode              | Instruction                | CPUID  | Description                                                                                      |
| ------------------- | -------------------------- | ------ | ------------------------------------------------------------------------------------------------ |
| `66 0F 3A 16 /r ib` | `PEXTRD r/m32, xmm2, imm8` | SSE4_1 | Extract a dword integer value from xmm2 at the source dword offset specified by imm8 into r/m32. |

The SDM titles it Extract Dword and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

The low two bits of the immediate pick the doubleword. For `pextrd r32, xmm2, 2`, doubleword 0
on the right:

```
element        3   2   1   0
xmm2          a3  a2  a1  a0
            ----------------
r32                       a2
```

## Related

- [`vpextrd`](vpextrd.md) -- the VEX form.
- [`pextrb`](pextrb.md), [`pextrw`](pextrw.md), [`pextrq`](pextrq.md) -- the byte, word and
  quadword versions.
- [`pinsrd`](pinsrd.md) -- inserts a doubleword.
- [`extractps`](extractps.md) -- extracts a single precision element.
