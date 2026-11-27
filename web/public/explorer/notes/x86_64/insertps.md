# `insertps` -- **Insert** Into **P**acked **S**ingle Precision Floats

[INSERTPS -- Insert Scalar Single Precision Floating-Point Value](sdm/insertps.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                                                                                                    |
| ------------------- | ------------------------------- | ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 21 /r ib` | `INSERTPS xmm1, xmm2/m32, imm8` | SSE4_1 | Insert a single precision floating-point value selected by imm8 from xmm2/m32 into xmm1 at the specified destination element specified by imm8 and zero out destination elements in xmm1 as indicated in imm8. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-65).

The immediate holds three fields: bits 7:6 pick the source element, bits 5:4 the destination
element it replaces, and bits 3:0 the destination elements set to zero afterward.
For `insertps xmm1, xmm2, 0x98`, imm8 = 10 01 1000 in binary, lane 0 on the right:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
xmm2          b3  b2  b1  b0
            ----------------
xmm1           0  a2  b2  a0
```

Bits 7:6 = 2 take element 2 of `xmm2`, bits 5:4 = 1 put it in lane 1, and bits 3:0 = 1000 zero
lane 3. With an `m32` source, the source select is 0 and the value in memory is inserted.

## Related

- [`vinsertps`](vinsertps.md) -- the VEX form.
- [`extractps`](extractps.md) -- extracts a single precision value.
- [`pinsrd`](pinsrd.md) -- inserts a doubleword from a general-purpose register.
