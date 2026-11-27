# `vmaskmovps` -- **V**EX-Encoded **Mask** Conditional **Mov**e, **P**acked **S**ingle Precision Values

[VMASKMOV -- Conditional SIMD Packed Loads and Stores](sdm/vmaskmov.md)

## Opcodes

| Opcode                     | Instruction                   | CPUID | Description                                                                                       |
| -------------------------- | ----------------------------- | ----- | ------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 2C /r` | `VMASKMOVPS xmm1, xmm2, m128` | AVX   | Conditionally load packed single precision values from m128 using mask in xmm2 and store in xmm1. |
| `VEX.256.66.0F38.W0 2C /r` | `VMASKMOVPS ymm1, ymm2, m256` | AVX   | Conditionally load packed single precision values from m256 using mask in ymm2 and store in ymm1. |
| `VEX.128.66.0F38.W0 2E /r` | `VMASKMOVPS m128, xmm1, xmm2` | AVX   | Conditionally store packed single precision values from xmm2 using mask in xmm1.                  |
| `VEX.256.66.0F38.W0 2E /r` | `VMASKMOVPS m256, ymm1, ymm2` | AVX   | Conditionally store packed single precision values from ymm2 using mask in ymm1.                  |

The entry's description gives the name ("Conditionally moves packed data elements [...] depending on
the mask bits associated with each data element"), and the rows' descriptions give the packed single
precision values. The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands
are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The mask bit of each element is its most significant bit in the mask operand. A load sets the
elements with a clear mask bit to zero, and a store leaves them unmodified in memory.
For the load `vmaskmovps xmm1, xmm2, m128` with `xmm2` in hex, lane 0 on the right:

```
lane                 3         2         1         0
xmm2          7fffffff  80000000  00000000  ffffffff
sign bit             0         1         0         1
m128                m3        m2        m1        m0
            ----------------------------------------
xmm1                 0        m2         0        m0
```

## Related

- [`vmaskmovpd`](vmaskmovpd.md) -- moves double precision values.
- [`vpmaskmovd`](vpmaskmovd.md) -- moves doubleword integers.
- [`vmovups`](vmovups.md) -- moves every element.
