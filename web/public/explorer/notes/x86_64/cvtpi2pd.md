# `cvtpi2pd` -- **C**on**v**er**t** **P**acked Dword **I**ntegers to (**2**) **P**acked **D**ouble Precision Floating-Point Values

[CVTPI2PD -- Convert Packed Dword Integers to Packed Double Precision Floating-Point
Values](sdm/cvtpi2pd.md)

## Opcodes

| Opcode        | Instruction            | Description                                                                                                              |
| ------------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `66 0F 2A /r` | `CVTPI2PD xmm, mm/m64` | Convert two packed signed doubleword integers from mm/mem64 to two packed double precision floating-point values in xmm. |

> Operation is different for different operand sets; see the Description section.

The `CVTPI2PD xmm, mm/m64` row carries that note in the SDM: with an `mm` source the instruction
switches the x87 FPU to MMX technology operation, and with an `m64` source it doesn't.

For `cvtpi2pd xmm, mm`, each value drawn across the bytes it occupies, byte 0 on the right:

```
mm                              2147483647          -7
      ------------------------------------------------
xmm                 2147483647                      -7
```

The two doublewords of mm widen into the two doubles that fill xmm.

## Related

- [`cvtpd2pi`](cvtpd2pi.md) -- converts back, rounding.
- [`cvttpd2pi`](cvttpd2pi.md) -- converts back, truncating.
- [`cvtdq2pd`](cvtdq2pd.md) -- converts doublewords from an XMM register.
- [`cvtpi2ps`](cvtpi2ps.md) -- converts to single precision.
