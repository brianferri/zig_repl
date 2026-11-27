# `vpmovmskb` -- **V**EX-Encoded **Mov**e **M**a**sk** of **B**ytes

[PMOVMSKB -- Move Byte Mask](sdm/pmovmskb.md)

| Opcode                    | Instruction           | CPUID | Description                                                                          |
| ------------------------- | --------------------- | ----- | ------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG D7 /r` | `VPMOVMSKB reg, xmm1` | AVX   | Move a byte mask of xmm1 to reg. The upper bits of r32 or r64 are filled with zeros. |
| `VEX.256.66.0F.WIG D7 /r` | `VPMOVMSKB reg, ymm1` | AVX2  | Move a 32-bit mask of ymm1 to reg. The upper bits of r64 are filled with zeros.      |

The entry title names the instruction ("Move Byte Mask", reordered here to follow the letters), and
the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the operands are valid
and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `P`.

The mask holds one bit per byte: the instruction "Creates a mask made up of the most significant
bit of each byte of the source operand (second operand)".

For `vpmovmskb eax, ymm1`, bytes in hex, byte 0 on the right, with bit i of eax under byte i:

```
ymm1 80 fd 66 99 02 01 c0 00 a0 10 ff ff 7f 00 81 80 0f f0 11 ee 55 aa 09 90 3c c3 fe 01 7f 80 00 ff
    ------------------------------------------------------------------------------------------------
eax   1  1  0  1  0  0  1  0  1  0  1  1  0  0  1  1  0  1  0  1  0  1  0  1  0  1  1  0  0  1  0  1
```

Bit i of eax is bit 7 of byte i, so the 32 bytes of ymm1 fill all of eax: eax = d2b35565H.

## Related

- [`pmovmskb`](pmovmskb.md) -- the legacy form.
- [`vmovmskps`](vmovmskps.md), [`vmovmskpd`](vmovmskpd.md) -- the sign masks of single and double
  precision values.
