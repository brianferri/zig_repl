# `shr` -- **Sh**ift Logical **R**ight

[SAL/SAR/SHL/SHR -- Shift](sdm/sal.md)

## Opcodes

| Opcode             | Instruction       | Description                             |
| ------------------ | ----------------- | --------------------------------------- |
| `D0 /5`            | `SHR r/m8,1`      | Unsigned divide r/m8 by 2, once.        |
| `D2 /5`            | `SHR r/m8, CL`    | Unsigned divide r/m8 by 2, CL times.    |
| `C0 /5 ib`         | `SHR r/m8, imm8`  | Unsigned divide r/m8 by 2, imm8 times.  |
| `D1 /5`            | `SHR r/m16, 1`    | Unsigned divide r/m16 by 2, once.       |
| `D3 /5`            | `SHR r/m16, CL`   | Unsigned divide r/m16 by 2, CL times    |
| `C1 /5 ib`         | `SHR r/m16, imm8` | Unsigned divide r/m16 by 2, imm8 times. |
| `D1 /5`            | `SHR r/m32, 1`    | Unsigned divide r/m32 by 2, once.       |
| `REX.W + D1 /5`    | `SHR r/m64, 1`    | Unsigned divide r/m64 by 2, once.       |
| `D3 /5`            | `SHR r/m32, CL`   | Unsigned divide r/m32 by 2, CL times.   |
| `REX.W + D3 /5`    | `SHR r/m64, CL`   | Unsigned divide r/m64 by 2, CL times.   |
| `C1 /5 ib`         | `SHR r/m32, imm8` | Unsigned divide r/m32 by 2, imm8 times. |
| `REX.W + C1 /5 ib` | `SHR r/m64, imm8` | Unsigned divide r/m64 by 2, imm8 times. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table. That section says the 8086 leaves the shift
count unmasked, and every later IA-32 processor masks it to 5 bits. Note 2 marks the 8-bit register
forms.

The SDM's description gives the name: "The shift arithmetic right (SAR) and shift logical right
(SHR) instructions shift the bits of the destination operand to the right".

The SHR instruction clears the vacated top bits, which is what `>>` does to an unsigned integer:

```zig
@as(u8, 0x80) >> 7
```

For `shr al, 7` with the example's `al = 0x80`:

```
bit              7   6   5   4   3   2   1   0      CF
al = 0x80        1   0   0   0   0   0   0   0
          --------------------------------------------
shr al, 7        0   0   0   0   0   0   0   1       0
```

Bit 7 moves down to bit 0 and zeros fill the seven bits above it. CF holds the last bit shifted
out, bit 6 of the original, which is 0.

## Related

- [`sar`](sar.md) -- the signed counterpart, copying the sign bit in.
- [`shl`](shl.md) -- shifts left.
- [`shrd`](shrd.md) -- shifts right, filling from a second register.
