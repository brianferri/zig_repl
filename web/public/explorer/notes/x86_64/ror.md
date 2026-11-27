# `ror` -- **Ro**tate **R**ight

[RCL/RCR/ROL/ROR -- Rotate](sdm/rcl.md)

## Opcodes

| Opcode             | Instruction       | Description                                                |
| ------------------ | ----------------- | ---------------------------------------------------------- |
| `D0 /1`            | `ROR r/m8, 1`     | Rotate 8 bits r/m8 right once.                             |
| `D2 /1`            | `ROR r/m8, CL`    | Rotate 8 bits r/m8 right CL times.                         |
| `C0 /1 ib`         | `ROR r/m8, imm8`  | Rotate 8 bits r/m16 right imm8 times.                      |
| `D1 /1`            | `ROR r/m16, 1`    | Rotate 16 bits r/m16 right once.                           |
| `D3 /1`            | `ROR r/m16, CL`   | Rotate 16 bits r/m16 right CL times.                       |
| `C1 /1 ib`         | `ROR r/m16, imm8` | Rotate 16 bits r/m16 right imm8 times.                     |
| `D1 /1`            | `ROR r/m32, 1`    | Rotate 32 bits r/m32 right once.                           |
| `REX.W + D1 /1`    | `ROR r/m64, 1`    | Rotate 64 bits r/m64 right once. Uses a 6 bit count.       |
| `D3 /1`            | `ROR r/m32, CL`   | Rotate 32 bits r/m32 right CL times.                       |
| `REX.W + D3 /1`    | `ROR r/m64, CL`   | Rotate 64 bits r/m64 right CL times. Uses a 6 bit count.   |
| `C1 /1 ib`         | `ROR r/m32, imm8` | Rotate 32 bits r/m32 right imm8 times.                     |
| `REX.W + C1 /1 ib` | `ROR r/m64, imm8` | Rotate 64 bits r/m64 right imm8 times. Uses a 6 bit count. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table and note 2 on the `r/m8` rows. The section
note 1 points to says the 8086 doesn't mask the rotation count. The `C0 /1 ib` row's "r/m16" is
the SDM's own text.

The least-significant bit comes back in as the most-significant bit, and CF receives a copy of
it. `std.math.rotr` rotates the same way:

```zig
@import("std").math.rotr(u8, 0b1000_0001, 1) == 0b1100_0000
```

For `ror al, 1` with the example's `al = 0x81`:

```
bit              7   6   5   4   3   2   1   0      CF
al = 0x81        1   0   0   0   0   0   0   1
          --------------------------------------------
ror al, 1        1   1   0   0   0   0   0   0       1
```

Bit 0 comes back in as bit 7, and CF receives a copy of it: `al` is 0xc0.

## Related

- [`rol`](rol.md) -- rotates left.
- [`rcr`](rcr.md) -- rotates right through CF.
- [`rorx`](rorx.md) -- rotates right, leaving the flags unchanged.
- [`shr`](shr.md) -- shifts right, dropping the bits that leave.
