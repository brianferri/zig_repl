# `pcmpeqq` -- **P**acked **C**o**mp**are for **Eq**ual, **Q**word Data

[PCMPEQQ -- Compare Packed Qword Data for Equal](sdm/pcmpeqq.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                               |
| ---------------- | ------------------------- | ------ | --------------------------------------------------------- |
| `66 0F 38 29 /r` | `PCMPEQQ xmm1, xmm2/m128` | SSE4_1 | Compare packed qwords in xmm2/m128 and xmm1 for equality. |

Each quadword of `xmm1` becomes all ones where the two are equal and all zeros where they differ.
For `pcmpeqq xmm1, xmm2`, in hex, quadword 0 on the right:

```
qword                          1                   0
xmm1            0000000000000005    ffffffffffffffff
xmm2            0000000000000005    0000000000000001
            ----------------------------------------
xmm1            ffffffffffffffff    0000000000000000
```

## Related

- [`vpcmpeqq`](vpcmpeqq.md) -- the VEX form.
- [`pcmpeqd`](pcmpeqd.md), [`pcmpeqw`](pcmpeqw.md), [`pcmpeqb`](pcmpeqb.md) -- the doubleword,
  word and byte versions.
- [`pcmpgtq`](pcmpgtq.md) -- compares quadwords for signed greater than.
