# `pshufw` -- **P**acked **Shuf**fle of **W**ords

[PSHUFW -- Shuffle Packed Words](sdm/pshufw.md)

## Opcodes

| Opcode           | Instruction                 | Description                                                                             |
| ---------------- | --------------------------- | --------------------------------------------------------------------------------------- |
| `NP 0F 70 /r ib` | `PSHUFW mm1, mm2/m64, imm8` | Shuffle the words in mm2/m64 based on the encoding in imm8 and store the result in mm1. |

The name reads the SDM's title, "Shuffle Packed Words", with "packed" first, where the mnemonic
puts its `p`.

For `pshufw mm1, mm2, 0x5a`, word 0 on the right, each two-bit field of imm8 (binary
01 01 10 10) is the index of the word of `mm2` its result takes:

```
word             3     2     1     0
mm2             a3    a2    a1    a0
imm8            01    01    10    10
            ------------------------
mm1             a1    a1    a2    a2
```

Two fields can name the same word, so a word can appear twice and another not at all.

## Related

- [`pshufd`](pshufd.md) -- shuffles doublewords in an XMM register.
- [`pshuflw`](pshuflw.md), [`pshufhw`](pshufhw.md) -- shuffle the low or high words of an XMM
  register.
- [`pshufb`](pshufb.md) -- shuffles bytes.
