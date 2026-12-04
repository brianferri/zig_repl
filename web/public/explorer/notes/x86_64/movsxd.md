# `movsxd` -- **Mov**e With **S**ign-E**x**tension, **D**oubleword

[MOVSX/MOVSXD -- Move With Sign-Extension](sdm/movsx.md)

## Opcodes

| Opcode          | Instruction         | Description                                        |
| --------------- | ------------------- | -------------------------------------------------- |
| `63 /r`         | `MOVSXD r16, r/m16` | Move word to word with sign-extension.             |
| `63 /r`         | `MOVSXD r32, r/m32` | Move doubleword to doubleword with sign-extension. |
| `REX.W + 63 /r` | `MOVSXD r64, r/m32` | Move doubleword to quadword with sign-extension.   |

> The use of MOVSXD without REX.W in 64-bit mode is discouraged. Regular MOV should be used
> instead of using MOVSXD without REX.W.

The two `63 /r` rows carry that note in the SDM.

The D is the doubleword source: the SDM's table describes the `REX.W` form as "Move doubleword to
quadword with sign-extension". An `i32` widened to an `i64` has the same value, its high bits filled
with the sign bit:

```zig
@as(u64, @bitCast(@as(i64, @as(i32, -2)))) == 0xffff_ffff_ffff_fffe
```

For `movsxd rax, ecx` with `ecx = 0xfffffffe`, the example's -2:

```
dword                       1            0
ecx                             0xfffffffe
              ----------------------------
movsxd rax, ecx    0xffffffff   0xfffffffe
```

Bit 31 of `ecx` is 1, so the upper doubleword fills with ones, and `rax` is 0xfffffffffffffffe,
still -2.

## Related

- [`movsx`](movsx.md) -- sign extends a byte or a word.
- [`mov`](mov.md) -- what the SDM recommends for the two `63 /r` rows.
- [`cdqe`](cdqe.md) -- sign extends EAX into RAX.
