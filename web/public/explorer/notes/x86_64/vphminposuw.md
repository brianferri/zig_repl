# `vphminposuw` -- **V**EX-Encoded **P**acked **H**orizontal **Min**imum of **U**nsigned **W**ords

[PHMINPOSUW -- Packed Horizontal Word Minimum](sdm/phminposuw.md)

## Opcodes

| Opcode                      | Instruction                   | CPUID | Description                                                                                                                              |
| --------------------------- | ----------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 41 /r` | `VPHMINPOSUW xmm1, xmm2/m128` | AVX   | Find the minimum unsigned word in xmm2/m128 and place its value in the low word of xmm1 and its index in the second-lowest word of xmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `UW` comes from the row's "minimum unsigned word"; the SDM doesn't spell out
the `POS`, and the row stores the minimum's "index in the second-lowest word of xmm1".

For `vphminposuw xmm1, xmm2`, word 0 on the right, values read as unsigned:

```
xmm2    5000    12   300 65535    12  7000    40   900
      ------------------------------------------------
xmm1       0     0     0     0     0     0     3    12
```

The minimum 12 appears at words 3 and 6; the Operation replaces the minimum only on a strictly
smaller word, so the index is 3, the lower one. The index fills bits 18:16 and every bit above is
cleared.

## Related

- [`phminposuw`](phminposuw.md) -- the legacy SSE4.1 form.
- [`vpminuw`](vpminuw.md) -- the minimum of corresponding unsigned words of two sources.
