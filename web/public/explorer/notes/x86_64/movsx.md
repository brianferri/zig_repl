# `movsx` -- **Mov**e With **S**ign-E**x**tension

[MOVSX/MOVSXD -- Move With Sign-Extension](sdm/movsx.md)

## Opcodes

| Opcode             | Instruction        | Description                                   |
| ------------------ | ------------------ | --------------------------------------------- |
| `0F BE /r`         | `MOVSX r16, r/m8`  | Move byte to word with sign-extension.        |
| `0F BE /r`         | `MOVSX r32, r/m8`  | Move byte to doubleword with sign-extension.  |
| `REX.W + 0F BE /r` | `MOVSX r64, r/m8`  | Move byte to quadword with sign-extension.    |
| `0F BF /r`         | `MOVSX r32, r/m16` | Move word to doubleword, with sign-extension. |
| `REX.W + 0F BF /r` | `MOVSX r64, r/m16` | Move word to quadword with sign-extension.    |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `r/m8` rows carry that note in the SDM.

Sign extension fills the new high bits with copies of the sign bit, so a signed value keeps its
value when it widens, the way an `i8` coerces to an `i32`:

```zig
@as(u32, @bitCast(@as(i32, @as(i8, -2)))) == 0xffff_fffe
```

For `movsx eax, cl` with `cl = 0xfe`, the example's -2:

```
byte                  3      2      1      0
cl                                      0xfe
              ------------------------------
movsx eax, cl      0xff   0xff   0xff   0xfe
```

Bit 7 of `cl`, the sign bit, is 1, so bytes 1 to 3 fill with 0xff: `eax` is 0xfffffffe, still -2.

## Related

- [`movsxd`](movsxd.md) -- sign extends a doubleword.
- [`movzx`](movzx.md) -- the unsigned counterpart, filling with zeros.
- [`cbw`](cbw.md), [`cwde`](cwde.md), [`cdqe`](cdqe.md) -- sign extend the accumulator in place.
