# `psrldq` -- **S**hift **R**ight **L**ogical, **D**ouble **Q**uadword

[PSRLDQ -- Shift Double Quadword Right Logical](sdm/psrldq.md)

## Opcodes

| Opcode           | Instruction         | CPUID | Description                                    |
| ---------------- | ------------------- | ----- | ---------------------------------------------- |
| `66 0F 73 /3 ib` | `PSRLDQ xmm1, imm8` | SSE2  | Shift xmm1 right by imm8 while shifting in 0s. |

The name puts "right logical" before "double quadword", the reverse of the SDM's title, and the
SDM doesn't spell out the `p`.

The count is in bytes: the register moves as one 128-bit value, `imm8 x 8` bits at a time. For
`psrldq xmm1, 3`, byte 0 on the right:

```
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
      ----------------------------------------------------------------
xmm1     0   0   0 a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3
```

Bytes 0 to 2 fall off the bottom, and zero bytes fill bytes 13 to 15. A count above 15 clears the
register.

## Related

- [`vpsrldq`](vpsrldq.md) -- the VEX and EVEX forms.
- [`pslldq`](pslldq.md) -- shifts left.
- [`psrlq`](psrlq.md) -- shifts each quadword right by a count of bits.
