# `cvtdq2pd` -- **C**on**v**er**t** Packed **D**oubleword Integers to (**2**) **P**acked **D**ouble Precision Floating-Point Values

[CVTDQ2PD -- Convert Packed Doubleword Integers to Packed Double Precision
Floating-Point Values](sdm/cvtdq2pd.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                               |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F E6 /r` | `CVTDQ2PD xmm1, xmm2/m64` | SSE2  | Convert two packed signed doubleword integers from xmm2/mem to two packed double precision floating-point values in xmm1. |

The SDM doesn't spell out the `q` in `cvtdq2pd`.

For `cvtdq2pd xmm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2             9           8  2147483647          -1
      ------------------------------------------------
xmm1                2147483647                      -1
```

Only the two low doublewords are read, and each widens into a double that fills 8 bytes.

## Related

- [`vcvtdq2pd`](vcvtdq2pd.md) -- the VEX and EVEX forms.
- [`cvtpd2dq`](cvtpd2dq.md) -- converts back, rounding.
- [`cvttpd2dq`](cvttpd2dq.md) -- converts back, truncating.
- [`cvtdq2ps`](cvtdq2ps.md) -- converts to single precision.
- [`cvtpi2pd`](cvtpi2pd.md) -- converts doublewords from an MMX register.
