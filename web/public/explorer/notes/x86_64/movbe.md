# `movbe` -- **Mov**e Data After Swapping **B**yt**e**s

[MOVBE -- Move Data After Swapping Bytes](sdm/movbe.md)

## Opcodes

| Opcode                    | Instruction      | CPUID | Description                                |
| ------------------------- | ---------------- | ----- | ------------------------------------------ |
| `NFx 0F 38 F0 /r`         | `MOVBE r16, m16` | MOVBE | Reverse byte order in m16 and move to r16. |
| `NFx 0F 38 F0 /r`         | `MOVBE r32, m32` | MOVBE | Reverse byte order in m32 and move to r32. |
| `NFx REX.W + 0F 38 F0 /r` | `MOVBE r64, m64` | MOVBE | Reverse byte order in m64 and move to r64. |
| `NFx 0F 38 F1 /r`         | `MOVBE m16, r16` | MOVBE | Reverse byte order in r16 and move to m16. |
| `NFx 0F 38 F1 /r`         | `MOVBE m32, r32` | MOVBE | Reverse byte order in r32 and move to m32. |
| `NFx REX.W + 0F 38 F1 /r` | `MOVBE m64, r64` | MOVBE | Reverse byte order in r64 and move to m64. |

The byte swap is the one `@byteSwap` performs; a 4-byte value comes out with its bytes in the
opposite order:

```zig
@byteSwap(@as(u32, 0x11223344)) == 0x44332211
```

For the 4 bytes at `rdi`, byte 0 at `rdi` and byte 3 at `rdi + 3`, loaded by `mov` and by
`movbe`:

```
byte                     3     2     1     0
memory at rdi         0x11  0x22  0x33  0x44
                ----------------------------
mov eax, [rdi]        0x11  0x22  0x33  0x44
movbe eax, [rdi]      0x44  0x33  0x22  0x11
```

MOV leaves the bytes in their order, so `eax` is 0x11223344; MOVBE swaps them, so `eax` is
0x44332211, the example's byte swap.

## Related

- [`bswap`](bswap.md) -- reverses the byte order of a register in place.
- [`mov`](mov.md) -- moves the bytes in their order.
