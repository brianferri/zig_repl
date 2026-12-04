# `pmaxsw` -- **P**acked **Max**imum of **S**igned **W**ord Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                         |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------- |
| `NP 0F EE /r` | `PMAXSW mm1, mm2/m64`    | SSE   | Compare signed word integers in mm2/m64 and mm1 and return maximum values.                          |
| `66 0F EE /r` | `PMAXSW xmm1, xmm2/m128` | SSE2  | Compare packed signed word integers in xmm2/m128 and xmm1 and stores maximum packed values in xmm1. |

The SDM marks the `mm` row with footnote 1, and this entry doesn't print the footnote.

The name reads the SDM's title, "Maximum of Packed Signed Integers", with "packed" first, where
the mnemonic puts its `p`, and the word size its rows give.

For `pmaxsw xmm1, xmm2`, the low four words, word 0 on the right:

```
word               3       2       1       0
xmm1              -1     300  -32768       5
xmm2               1    -300   32767       5
            --------------------------------
xmm1               1     300   32767       5
```

Word 3 of `xmm1` contains the bits `ffff`. Read as signed it is -1 and loses to 1;
[`pmaxuw`](pmaxuw.md) reads the same bits as 65535 and returns them.

## Related

- [`vpmaxsw`](vpmaxsw.md) -- the VEX and EVEX forms.
- [`pminsw`](pminsw.md) -- the minimum.
- [`pmaxuw`](pmaxuw.md) -- the unsigned counterpart.
- [`pmaxsb`](pmaxsb.md), [`pmaxsd`](pmaxsd.md) -- the byte and doubleword sizes.
