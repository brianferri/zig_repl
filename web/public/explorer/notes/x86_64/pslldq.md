# `pslldq` -- **S**hift **L**eft **L**ogical, **D**ouble **Q**uadword

[PSLLDQ -- Shift Double Quadword Left Logical](sdm/pslldq.md)

## Opcodes

| Opcode           | Instruction         | CPUID | Description                                         |
| ---------------- | ------------------- | ----- | --------------------------------------------------- |
| `66 0F 73 /7 ib` | `PSLLDQ xmm1, imm8` | SSE2  | Shift xmm1 left by imm8 bytes while shifting in 0s. |

The name puts "left logical" before "double quadword", the reverse of the SDM's title, and the SDM
doesn't spell out the `p`.

The count is in bytes: the register moves as one 128-bit value, `imm8 x 8` bits at a time. For
`pslldq xmm1, 3`, byte 0 on the right:

```
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
      ----------------------------------------------------------------
xmm1   a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0   0   0   0
```

Bytes 13 to 15 fall off the top, and zero bytes fill bytes 0 to 2. A count above 15 clears the
register.

## Related

- [`vpslldq`](vpslldq.md) -- the VEX and EVEX forms.
- [`psrldq`](psrldq.md) -- shifts right.
- [`psllq`](psllq.md) -- shifts each quadword left by a count of bits.
