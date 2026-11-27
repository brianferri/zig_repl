# `sar` -- **S**hift **A**rithmetic **R**ight

[SAL/SAR/SHL/SHR -- Shift](sdm/sal.md)

## Opcodes

| Opcode             | Instruction       | Description                           |
| ------------------ | ----------------- | ------------------------------------- |
| `D0 /7`            | `SAR r/m8, 1`     | Signed divide r/m8 by 2, once.        |
| `D2 /7`            | `SAR r/m8, CL`    | Signed divide r/m8 by 2, CL times.    |
| `C0 /7 ib`         | `SAR r/m8, imm8`  | Signed divide r/m8 by 2, imm8 times.  |
| `D1 /7`            | `SAR r/m16,1`     | Signed divide r/m16 by 2, once.       |
| `D3 /7`            | `SAR r/m16, CL`   | Signed divide r/m16 by 2, CL times.   |
| `C1 /7 ib`         | `SAR r/m16, imm8` | Signed divide r/m16 by 2, imm8 times. |
| `D1 /7`            | `SAR r/m32, 1`    | Signed divide r/m32 by 2, once.       |
| `REX.W + D1 /7`    | `SAR r/m64, 1`    | Signed divide r/m64 by 2, once.       |
| `D3 /7`            | `SAR r/m32, CL`   | Signed divide r/m32 by 2, CL times.   |
| `REX.W + D3 /7`    | `SAR r/m64, CL`   | Signed divide r/m64 by 2, CL times.   |
| `C1 /7 ib`         | `SAR r/m32, imm8` | Signed divide r/m32 by 2, imm8 times. |
| `REX.W + C1 /7 ib` | `SAR r/m64, imm8` | Signed divide r/m64 by 2, imm8 times  |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

> 3. Not the same form of division as IDIV; rounding is toward negative infinity.

The SDM puts note 1 on the Opcode column of its table. That section says the 8086 leaves the shift
count unmasked, and every later IA-32 processor masks it to 5 bits. Note 2 marks the 8-bit register
forms, and note 3 marks every row's description.

The SDM's description gives the name: "The shift arithmetic right (SAR) and shift logical right
(SHR) instructions shift the bits of the destination operand to the right".

The SAR instruction fills the vacated top bits with the sign of the original value, which is what
`>>` does to a signed integer. The SDM's own example shifts -9 right by two bits and gets -3, where
dividing by 4 with IDIV gives -2:

```zig
@as(i8, -9) >> 2
```

For `sar al, 2` with `al = 0xf7`, the byte the example's -9 holds:

```
bit              7   6   5   4   3   2   1   0      CF
al = 0xf7        1   1   1   1   0   1   1   1
          --------------------------------------------
sar al, 2        1   1   1   1   1   1   0   1       1
```

Copies of the sign bit fill bits 7 and 6, so `al` is 0xfd, which is -3. CF holds the last bit
shifted out, bit 1 of the original.

## Related

- [`shr`](shr.md) -- the unsigned counterpart, filling with zeros.
- [`sal`](sal.md) -- shifts left.
- [`idiv`](idiv.md) -- signed division, rounding toward zero.
- [`shrd`](shrd.md) -- shifts right, filling from a second register.
