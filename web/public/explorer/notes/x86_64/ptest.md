# `ptest` -- **P**acked **Test**: Logical Compare

[PTEST -- Logical Compare](sdm/ptest.md)

## Opcodes

| Opcode           | Instruction             | CPUID  | Description                                                                                       |
| ---------------- | ----------------------- | ------ | ------------------------------------------------------------------------------------------------- |
| `66 0F 38 17 /r` | `PTEST xmm1, xmm2/m128` | SSE4_1 | Set ZF if xmm2/m128 AND xmm1 result is all 0s. Set CF if xmm2/m128 AND NOT xmm1 result is all 0s. |

The SDM titles it Logical Compare, the title of [`test`](test.md) too, and doesn't spell out the
leading P, which its packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute
Value).

Like TEST, it writes only the flags: ZF is set when the AND of the two operands is zero, and CF
when the source AND NOT the destination is zero, that is, when every set bit of the source is also
set in the destination.

For `ptest xmm1, xmm2` in hex, where every set bit of `xmm2` is also set in `xmm1`:

```
dword                        3         2         1         0
xmm1                  000000ff  0000ffff  00000000  f0f0f0f0
xmm2                  0000000f  00000f00  00000000  30303030
                    ----------------------------------------
xmm2 AND xmm1         0000000f  00000f00  00000000  30303030
xmm2 AND NOT xmm1     00000000  00000000  00000000  00000000
```

The AND isn't zero, so ZF = 0; the AND NOT is zero, so CF = 1. Both registers stay as they were.

## Related

- [`vptest`](vptest.md) -- the VEX form.
- [`test`](test.md) -- the general-purpose register version.
- [`vtestps`](vtestps.md), [`vtestpd`](vtestpd.md) -- test only the sign bits.
- [`pcmpeqq`](pcmpeqq.md) -- compares elements into a mask.
