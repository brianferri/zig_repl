# `packusdw` -- **Pack** With **U**nsigned **S**aturation, **D**oublewords to **W**ords

[PACKUSDW -- Pack With Unsigned Saturation](sdm/packusdw.md)

## Opcodes

| Opcode           | Instruction                | CPUID  | Description                                                                                                                                                                          |
| ---------------- | -------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `66 0F 38 2B /r` | `PACKUSDW xmm1, xmm2/m128` | SSE4_1 | Convert 4 packed signed doubleword integers from xmm1 and 4 packed signed doubleword integers from xmm2/m128 into 8 packed unsigned word integers in xmm1 using unsigned saturation. |

The entry title gives the name up to the S; the D and W are the doublewords it reads and the words
it writes, as the opcode-table description says.

For `packusdw xmm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm1             70000              -5           65535            1000
xmm2            -70000           65536             300               0
      ----------------------------------------------------------------
xmm1         0   65535     300       0   65535       0   65535    1000
```

Words 0 to 3 come from xmm1 and words 4 to 7 from xmm2, each signed doubleword clamped to 0..65535:
-5 and -70000 become 0, 70000 and 65536 become 65535.

## Related

- [`vpackusdw`](vpackusdw.md) -- the VEX form.
- [`packssdw`](packssdw.md) -- packs doublewords to words with signed saturation.
- [`packuswb`](packuswb.md) -- packs words to bytes with unsigned saturation.
