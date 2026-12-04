# `imul` -- Signed **Mul**tiply

[IMUL -- Signed Multiply](sdm/imul.md)

## Opcodes

| Opcode             | Instruction              | Description                                                  |
| ------------------ | ------------------------ | ------------------------------------------------------------ |
| `F6 /5`            | `IMUL r/m8`              | AX:= AL * r/m byte.                                          |
| `F7 /5`            | `IMUL r/m16`             | DX:AX := AX * r/m word.                                      |
| `F7 /5`            | `IMUL r/m32`             | EDX:EAX := EAX * r/m32.                                      |
| `REX.W + F7 /5`    | `IMUL r/m64`             | RDX:RAX := RAX * r/m64.                                      |
| `0F AF /r`         | `IMUL r16, r/m16`        | Word register := word register * r/m16.                      |
| `0F AF /r`         | `IMUL r32, r/m32`        | Doubleword register := doubleword register * r/m32.          |
| `REX.W + 0F AF /r` | `IMUL r64, r/m64`        | Quadword register := Quadword register * r/m64.              |
| `6B /r ib`         | `IMUL r16, r/m16, imm8`  | Word register := r/m16 * sign-extended immediate byte.       |
| `6B /r ib`         | `IMUL r32, r/m32, imm8`  | Doubleword register := r/m32 * sign-extended immediate byte. |
| `REX.W + 6B /r ib` | `IMUL r64, r/m64, imm8`  | Quadword register := r/m64 * sign-extended immediate byte.   |
| `69 /r iw`         | `IMUL r16, r/m16, imm16` | Word register := r/m16 * immediate word.                     |
| `69 /r id`         | `IMUL r32, r/m32, imm32` | Doubleword register := r/m32 * immediate doubleword.         |
| `REX.W + 69 /r id` | `IMUL r64, r/m64, imm32` | Quadword register := r/m64 * immediate doubleword.           |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit form carries that note in the SDM. The entry's title names the instruction Signed
Multiply and doesn't spell out the I.

The one-operand form stores the whole product, twice the operand size. The two- and
three-operand forms store only the low half, and the entry says they "may also be used with
unsigned operands because the lower half of the product is the same regardless if the operands are
signed or unsigned". Zig's wrapping `*%` returns that low half:

```zig
.{ @as(u8, 200) *% 3, @as(u8, @bitCast(@as(i8, -56) *% 3)) }
```

For the example's byte 0xc8 times 3, with the one-operand forms, which store the whole product in
`ax`:

```
                     ah     al
al                        0xc8
cl                        0x03
            ------------------
mul cl             0x02   0x58
imul cl            0xff   0x58
```

As an unsigned byte 0xc8 is 200, and `mul` stores 600 = 0x0258; as a signed byte it is -56, and
`imul` stores -168 = 0xff58. The low bytes agree, 0x58 = 88, the example's `*%` result.

## Related

- [`mul`](mul.md) -- the unsigned counterpart.
- [`mulx`](mulx.md) -- multiplies unsigned integers and leaves the flags unchanged.
- [`idiv`](idiv.md) -- divides signed integers.
