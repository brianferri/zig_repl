# `idiv` -- Signed **Div**ide

[IDIV -- Signed Divide](sdm/idiv.md)

## Opcodes

| Opcode          | Instruction  | Description                                                                              |
| --------------- | ------------ | ---------------------------------------------------------------------------------------- |
| `F6 /7`         | `IDIV r/m8`  | Signed divide AX by r/m8, with result stored in: AL := Quotient, AH := Remainder.        |
| `F7 /7`         | `IDIV r/m16` | Signed divide DX:AX by r/m16, with result stored in AX := Quotient, DX := Remainder.     |
| `F7 /7`         | `IDIV r/m32` | Signed divide EDX:EAX by r/m32, with result stored in EAX := Quotient, EDX := Remainder. |
| `REX.W + F7 /7` | `IDIV r/m64` | Signed divide RDX:RAX by r/m64, with result stored in RAX := Quotient, RDX := Remainder. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit form carries that note in the SDM. The entry's title names the instruction Signed
Divide and doesn't spell out the I.

The entry says "Non-integral results are truncated (chopped) towards 0", so the remainder takes
the sign of the dividend. Zig's `@divTrunc` and `@rem` round the same way:

```zig
.{ @divTrunc(@as(i8, -7), 2), @rem(@as(i8, -7), 2) }
```

For the example's -7 divided by 2, `cbw` sign-extends `al` into `ax`, then `idiv cl` divides `ax`
by `cl = 2`:

```
                     ah     al
al = -7                   0xf9
cbw                0xff   0xf9
            ------------------
idiv cl            0xff   0xfd
```

The quotient, -3 = 0xfd, lands in `al`; the remainder, -1 = 0xff, takes the sign of the dividend and
lands in `ah`.

## Related

- [`div`](div.md) -- the unsigned counterpart.
- [`cwd`](cwd.md), [`cdq`](cdq.md), [`cqo`](cqo.md) -- sign-extend the dividend into DX, EDX or
  RDX.
- [`imul`](imul.md) -- multiplies signed integers.
