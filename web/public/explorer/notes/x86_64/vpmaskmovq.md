# `vpmaskmovq` -- **V**EX **P**acked Integer **Mask**ed **Mov**e, **Q**words

[VPMASKMOV -- Conditional SIMD Integer Packed Loads and Stores](sdm/vpmaskmov.md)

## Opcodes

| Opcode                     | Instruction                   | CPUID | Description                                                                     |
| -------------------------- | ----------------------------- | ----- | ------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W1 8C /r` | `VPMASKMOVQ xmm1, xmm2, m128` | AVX2  | Conditionally load qword values from m128 using mask in xmm2 and store in xmm1. |
| `VEX.256.66.0F38.W1 8C /r` | `VPMASKMOVQ ymm1, ymm2, m256` | AVX2  | Conditionally load qword values from m256 using mask in ymm2 and store in ymm1. |
| `VEX.128.66.0F38.W1 8E /r` | `VPMASKMOVQ m128, xmm1, xmm2` | AVX2  | Conditionally store qword values from xmm2 using mask in xmm1.                  |
| `VEX.256.66.0F38.W1 8E /r` | `VPMASKMOVQ m256, ymm1, ymm2` | AVX2  | Conditionally store qword values from ymm2 using mask in ymm1.                  |

The entry title describes conditional packed integer loads and stores, and its description says the
move happens by "the mask bits associated with each data element"; the SDM doesn't spell the name
out further. The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are
valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The mask bit of each element is its most significant bit. A load sets the masked-off elements to
zero; a store leaves their memory unmodified.
For the load `vpmaskmovq ymm1, ymm2, m256` with `ymm2` in hex, lane 0 on the right:

```
lane                         3                 2                 1                 0
ymm2          7fffffffffffffff  8000000000000000  0000000000000000  ffffffffffffffff
sign bit                     0                 1                 0                 1
m256                        m3                m2                m1                m0
            ------------------------------------------------------------------------
ymm1                         0                m2                 0                m0
```

## Related

- [`vpmaskmovd`](vpmaskmovd.md) -- the doubleword version.
- [`vmaskmovpd`](vmaskmovpd.md) -- the double precision version.
