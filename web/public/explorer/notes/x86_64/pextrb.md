# `pextrb` -- **P**acked **Extr**act **B**yte

[PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword](sdm/pextrb.md)

## Opcodes

| Opcode              | Instruction                 | CPUID  | Description                                                                                                                                 |
| ------------------- | --------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 14 /r ib` | `PEXTRB reg/m8, xmm2, imm8` | SSE4_1 | Extract a byte integer value from xmm2 at the source byte offset specified by imm8 into reg or m8. The upper bits of r32 or r64 are zeroed. |

The SDM titles it Extract Byte and doesn't spell out the leading P, which its packed-integer
instructions carry (Packed Shuffle Bytes, Packed Absolute Value).

The low four bits of the immediate pick the byte. For `pextrb reg, xmm2, 0x0b` with a 32-bit
`reg`, byte 0 on the right:

```
element        15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm2          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
            --------------------------------------------------------------------------------
r32                                                                         0    0    0  a11
```

Byte 11 lands in bits 7:0 and the bits above it are zeroed.

## Related

- [`vpextrb`](vpextrb.md) -- the VEX form.
- [`pextrw`](pextrw.md), [`pextrd`](pextrd.md), [`pextrq`](pextrq.md) -- the word, doubleword and
  quadword versions.
- [`pinsrb`](pinsrb.md) -- inserts a byte.
