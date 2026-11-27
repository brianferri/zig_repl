# `vptest` -- **V**EX-Encoded Logical Compare

[PTEST -- Logical Compare](sdm/ptest.md)

## Opcodes

| Opcode                      | Instruction              | CPUID | Description                                                 |
| --------------------------- | ------------------------ | ----- | ----------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 17 /r` | `VPTEST xmm1, xmm2/m128` | AVX   | Set ZF and CF depending on bitwise AND and ANDN of sources. |
| `VEX.256.66.0F38.WIG 17 /r` | `VPTEST ymm1, ymm2/m256` | AVX   | Set ZF and CF depending on bitwise AND and ANDN of sources. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM names the rest "Logical Compare" and doesn't spell out the letters of
`PTEST`.

For `vptest ymm1, ymm2` in hex, where `ymm1` and `ymm2` don't share any set bit:

```
dword                        7         6         5         4         3         2         1         0
ymm1                  0000ffff  00000000  00ff00ff  00000000  0f0f0f0f  00000000  00000000  80000000
ymm2                  ffff0000  00000000  ff00ff00  00000000  00000010  00000001  00000000  7fffffff
                    --------------------------------------------------------------------------------
ymm2 AND ymm1         00000000  00000000  00000000  00000000  00000000  00000000  00000000  00000000
ymm2 AND NOT ymm1     ffff0000  00000000  ff00ff00  00000000  00000010  00000001  00000000  7fffffff
```

The AND is zero, so ZF = 1; the AND NOT isn't, so CF = 0. Both registers stay as they were.

## Related

- [`ptest`](ptest.md) -- the legacy SSE4.1 form.
- [`vtestps`](vtestps.md), [`vtestpd`](vtestpd.md) -- set ZF and CF from the sign bits of
  single or double precision elements.
- [`test`](test.md) -- the general-purpose logical compare.
