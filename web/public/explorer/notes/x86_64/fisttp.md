# `fisttp` -- **F**PU **I**nteger **St**ore With **T**runcation and **P**op

[FISTTP -- Store Integer With Truncation](sdm/fisttp.md)

## Opcodes

| Opcode  | Instruction     | Description                            |
| ------- | --------------- | -------------------------------------- |
| `DF /1` | `FISTTP m16int` | Store ST(0) in m16int with truncation. |
| `DB /1` | `FISTTP m32int` | Store ST(0) in m32int with truncation. |
| `DD /1` | `FISTTP m64int` | Store ST(0) in m64int with truncation. |

The SDM titles it Store Integer With Truncation, and its Appendix B (Table B-31, Volume 2D, page
B-57) describes it as "Store ST in int16 (chop) and pop". The SDM doesn't spell out the leading F,
which every x87 FPU mnemonic carries.

Its Table 3-30 maps every finite value between -1 and +1 to 0: the conversion chops toward zero,
where FIST and FISTP round by the RC field of the FPU control word.

The Operation is `DEST := ST;` then `pop ST;`. For `fisttp m32int` with -2.75 in ST(0) and 7.5
under it:

```
location   before fisttp      after fisttp
ST(0)      -2.75              7.5
ST(1)      7.5
m32int                        -2
```

-2.75 chops toward zero to -2 in memory, and the pop moves 7.5 up to ST(0).

## Related

- [`fistp`](fistp.md) -- stores and pops, rounding by the control word.
- [`fist`](fist.md) -- stores and leaves the register stack as it is.
- [`cvttsd2si`](cvttsd2si.md), [`cvttss2si`](cvttss2si.md) -- truncating conversions from SSE
  registers.
