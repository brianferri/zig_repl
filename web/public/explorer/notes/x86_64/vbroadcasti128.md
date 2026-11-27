# `vbroadcasti128` -- **V**EX **Broadcast** **I**nteger **128** Bits

[VPBROADCAST -- Load Integer and Broadcast](sdm/vpbroadcast.md)

## Opcodes

| Opcode                     | Instruction                 | CPUID | Description                                                                 |
| -------------------------- | --------------------------- | ----- | --------------------------------------------------------------------------- |
| `VEX.256.66.0F38.W0 5A /r` | `VBROADCASTI128 ymm1, m128` | AVX2  | Broadcast 128 bits of integer data in mem to low and high 128-bits in ymm1. |

The name follows the opcode-table description. The `V` stands for the VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vbroadcasti128 ymm1, m128`, drawn as quadwords with quadword 0 on the right, the 128 bits in
memory fill both halves:

```
quadword       3   2   1   0
m128                  a1  a0
            ----------------
ymm1          a1  a0  a1  a0
```

## Related

- [`vbroadcastf128`](vbroadcastf128.md) -- the floating-point version.
- [`vinserti128`](vinserti128.md) -- inserts 128 bits into one half.
- [`vpbroadcastq`](vpbroadcastq.md) -- broadcasts one quadword.
