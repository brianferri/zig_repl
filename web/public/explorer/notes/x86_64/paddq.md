# `paddq` -- **P**acked **Add** of **Q**uadword Integers

[PADDB/PADDW/PADDD/PADDQ -- Add Packed Integers](sdm/paddb.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                           |
| ------------- | ----------------------- | ----- | ----------------------------------------------------- |
| `NP 0F D4 /r` | `PADDQ mm, mm/m64`      | SSE2  | Add packed quadword integers from mm/m64 and mm.      |
| `66 0F D4 /r` | `PADDQ xmm1, xmm2/m128` | SSE2  | Add packed quadword integers from xmm2/m128 and xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's row, "Add packed quadword integers", with "packed" first, where the
mnemonic puts its `p`.

For `paddq xmm1, xmm2`, in hex, quadword 0 on the right:

```
qword                          1                   0
xmm1            ffffffffffffffff    00000000ffffffff
xmm2            0000000000000001    0000000000000001
            ----------------------------------------
xmm1            0000000000000000    0000000100000000
```

In quadword 0 the carry out of bit 31 moves into bit 32, inside the same quadword. In quadword 1
the carry out of bit 63 is dropped, and the sum wraps to 0.

## Related

- [`vpaddq`](vpaddq.md) -- the VEX and EVEX forms.
- [`paddd`](paddd.md) -- adds packed doublewords.
- [`psubq`](psubq.md) -- subtracts packed quadwords.
