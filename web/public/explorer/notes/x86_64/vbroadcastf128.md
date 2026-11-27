# `vbroadcastf128` -- **V**EX-Encoded **Broadcast** of **F**loating-Point Data, **128** Bits

[VBROADCAST -- Load with Broadcast Floating-Point Data](sdm/vbroadcast.md)

## Opcodes

| Opcode                     | Instruction                 | CPUID | Description                                                                        |
| -------------------------- | --------------------------- | ----- | ---------------------------------------------------------------------------------- |
| `VEX.256.66.0F38.W0 1A /r` | `VBROADCASTF128 ymm1, m128` | AVX   | Broadcast 128 bits of floating-point data in mem to low and high 128-bits in ymm1. |

The row's description, "Broadcast 128 bits of floating-point data", names the operation, with the
width after the data type in the mnemonic, and the `V` stands for the VEX prefix: "If the VEX prefix
is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The entry says "If VBROADCASTSD or VBROADCASTF128 is encoded with VEX.L= 0, an attempt to execute
the instruction encoded with VEX.L= 0 will cause an #UD exception."

For `vbroadcastf128 ymm1, m128`, drawn as doublewords with doubleword 0 on the right, the 128 bits
in memory fill both halves:

```
dword          7   6   5   4   3   2   1   0
m128                          a3  a2  a1  a0
            --------------------------------
ymm1          a3  a2  a1  a0  a3  a2  a1  a0
```

## Related

- [`vbroadcasti128`](vbroadcasti128.md) -- the integer form.
- [`vinsertf128`](vinsertf128.md) -- inserts 128 bits into one half.
- [`vbroadcastss`](vbroadcastss.md), [`vbroadcastsd`](vbroadcastsd.md) -- broadcast one element.
