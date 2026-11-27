# `vcomisd` -- **V**EX-Encoded **Com**pare **S**calar Ordered **D**ouble Precision Floating-Point Values and Set EFLAGS

[COMISD -- Compare Scalar Ordered Double Precision Floating-Point Values and Set
EFLAGS](sdm/comisd.md)

## Opcodes

| Opcode                     | Instruction                   | CPUID              | Description                                                                                                     |
| -------------------------- | ----------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.66.0F.WIG 2F /r`  | `VCOMISD xmm1, xmm2/m64`      | AVX                | Compare low double precision floating-point values in xmm1 and xmm2/mem64 and set the EFLAGS flags accordingly. |
| `EVEX.LLIG.66.0F.W1 2F /r` | `VCOMISD xmm1, xmm2/m64{sae}` | AVX512F OR AVX10.1 | Compare low double precision floating-point values in xmm1 and xmm2/mem64 and set the EFLAGS flags accordingly. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `I` in the mnemonic.

The SDM's Operation section sets ZF, PF and CF to 111 for unordered, 000 for greater than, 001
for less than and 100 for equal, and clears OF, AF and SF.

For `vcomisd xmm1, xmm2`, with the low double precision values of each pair:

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

- [`comisd`](comisd.md) -- the legacy SSE2 form.
- [`vucomisd`](vucomisd.md) -- signals an invalid operation only for an SNaN.
- [`vcomiss`](vcomiss.md) -- the single precision form.
- [`vcmpsd`](vcmpsd.md) -- compares into a mask with a predicate.
