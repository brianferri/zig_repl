# `phminposuw` -- **P**acked **H**orizontal **Min**imum and **Pos**ition, **U**nsigned **W**ords

[PHMINPOSUW -- Packed Horizontal Word Minimum](sdm/phminposuw.md)

## Opcodes

| Opcode           | Instruction                  | CPUID  | Description                                                                                                                              |
| ---------------- | ---------------------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 41 /r` | `PHMINPOSUW xmm1, xmm2/m128` | SSE4_1 | Find the minimum unsigned word in xmm2/m128 and place its value in the low word of xmm1 and its index in the second-lowest word of xmm1. |

The entry title gives Packed Horizontal Word Minimum, and the opcode table adds that the words are
unsigned and that the minimum's index is returned too. The SDM doesn't spell out the POS; it reads
as the position, the index the instruction returns.

For `phminposuw xmm1, xmm2`, word 0 on the right:

```
word               7       6       5       4       3       2       1       0
xmm2             900       7     300       7    5000   65535      40    1000
            ----------------------------------------------------------------
xmm1               0       0       0       0       0       0       4       7
```

Word 0 gets the minimum, 7, and bits 18 to 16, the low bits of word 1, get its index; the rest of
`xmm1` is zeroed. Words 4 and 6 both hold 7, and the scan from word 0 replaces the minimum only on
a strictly smaller word, so index 4 is returned.

## Related

- [`vphminposuw`](vphminposuw.md) -- the VEX form.
- [`pminuw`](pminuw.md) -- the element-wise unsigned word minimum of two operands.
