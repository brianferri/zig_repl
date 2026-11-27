# `vcomiss` -- **V**EX-Encoded **Com**pare **S**calar Ordered **S**ingle Precision Floating-Point Values and Set EFLAGS

[COMISS -- Compare Scalar Ordered Single Precision Floating-Point Values and Set
EFLAGS](sdm/comiss.md)

## Opcodes

| Opcode                  | Instruction                   | CPUID              | Description                                                                                                     |
| ----------------------- | ----------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.0F.WIG 2F /r`  | `VCOMISS xmm1, xmm2/m32`      | AVX                | Compare low single precision floating-point values in xmm1 and xmm2/mem32 and set the EFLAGS flags accordingly. |
| `EVEX.LLIG.0F.W0 2F /r` | `VCOMISS xmm1, xmm2/m32{sae}` | AVX512F OR AVX10.1 | Compare low single precision floating-point values in xmm1 and xmm2/mem32 and set the EFLAGS flags accordingly. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `I` in the mnemonic.

For `vcomiss xmm1, xmm2`, the low single precision values of each pair set ZF, PF and CF:

```
              xmm1  xmm2    ZF    PF    CF
            ------------------------------
greater        2.5   1.5     0     0     0
less           1.5   2.5     0     0     1
equal          1.5   1.5     1     0     0
unordered      NaN   1.5     1     1     1
```

`ja` (CF = 0 and ZF = 0) jumps only for greater, `je` (ZF = 1) for equal and unordered, and `jp`
(PF = 1) only for unordered.

## Related

- [`comiss`](comiss.md) -- the legacy SSE form.
- [`vucomiss`](vucomiss.md) -- signals an invalid operation only for an SNaN.
- [`vcomisd`](vcomisd.md) -- the double precision form.
- [`vcmpss`](vcmpss.md) -- compares into a mask with a predicate.
