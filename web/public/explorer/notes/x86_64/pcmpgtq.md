# `pcmpgtq` -- **P**acked **C**o**mp**are for **G**reater **T**han, **Q**uadwords

[PCMPGTQ -- Compare Packed Data for Greater Than](sdm/pcmpgtq.md)

## Opcodes

| Opcode           | Instruction              | CPUID  | Description                                                          |
| ---------------- | ------------------------ | ------ | -------------------------------------------------------------------- |
| `66 0F 38 37 /r` | `PCMPGTQ xmm1,xmm2/m128` | SSE4_2 | Compare packed signed qwords in xmm2/m128 and xmm1 for greater than. |

The entry title gives the name up to the T; the Q is the signed qwords the opcode table compares.

Each quadword of `xmm1` becomes all ones where it is greater than the one in `xmm2` and all zeros
otherwise. For `pcmpgtq xmm1, xmm2`, in hex, quadword 0 on the right:

```
qword                          1                   0
xmm1            ffffffffffffffff    0000000000000002
xmm2            0000000000000001    0000000000000001
            ----------------------------------------
xmm1            0000000000000000    ffffffffffffffff
```

The compare is signed: quadword 1 of `xmm1` is -1, which is less than 1.

## Related

- [`vpcmpgtq`](vpcmpgtq.md) -- the VEX form.
- [`pcmpgtd`](pcmpgtd.md), [`pcmpgtw`](pcmpgtw.md), [`pcmpgtb`](pcmpgtb.md) -- the doubleword,
  word and byte versions.
- [`pcmpeqq`](pcmpeqq.md) -- compares quadwords for equality.
