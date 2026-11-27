# `rol` -- **Ro**tate **L**eft

[RCL/RCR/ROL/ROR -- Rotate](sdm/rcl.md)

## Opcodes

| Opcode             | Instruction       | Description                                               |
| ------------------ | ----------------- | --------------------------------------------------------- |
| `D0 /0`            | `ROL r/m8, 1`     | Rotate 8 bits r/m8 left once.                             |
| `D2 /0`            | `ROL r/m8, CL`    | Rotate 8 bits r/m8 left CL times.                         |
| `C0 /0 ib`         | `ROL r/m8, imm8`  | Rotate 8 bits r/m8 left imm8 times.                       |
| `D1 /0`            | `ROL r/m16, 1`    | Rotate 16 bits r/m16 left once.                           |
| `D3 /0`            | `ROL r/m16, CL`   | Rotate 16 bits r/m16 left CL times.                       |
| `C1 /0 ib`         | `ROL r/m16, imm8` | Rotate 16 bits r/m16 left imm8 times.                     |
| `D1 /0`            | `ROL r/m32, 1`    | Rotate 32 bits r/m32 left once.                           |
| `REX.W + D1 /0`    | `ROL r/m64, 1`    | Rotate 64 bits r/m64 left once. Uses a 6 bit count.       |
| `D3 /0`            | `ROL r/m32, CL`   | Rotate 32 bits r/m32 left CL times.                       |
| `REX.W + D3 /0`    | `ROL r/m64, CL`   | Rotate 64 bits r/m64 left CL times. Uses a 6 bit count.   |
| `C1 /0 ib`         | `ROL r/m32, imm8` | Rotate 32 bits r/m32 left imm8 times.                     |
| `REX.W + C1 /0 ib` | `ROL r/m64, imm8` | Rotate 64 bits r/m64 left imm8 times. Uses a 6 bit count. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table and note 2 on the `r/m8` rows. The section
note 1 points to says the 8086 doesn't mask the rotation count.

The most-significant bit comes back in as the least-significant bit, and CF receives a copy of
it. `std.math.rotl` rotates the same way:

```zig
@import("std").math.rotl(u8, 0b1000_0001, 1) == 0b0000_0011
```

For `rol al, 1` with the example's `al = 0x81`:

```
bit             CF       7   6   5   4   3   2   1   0
al = 0x81                1   0   0   0   0   0   0   1
          --------------------------------------------
rol al, 1        1       0   0   0   0   0   0   1   1
```

Bit 7 comes back in as bit 0, and CF receives a copy of it: `al` is 0x03.

## Related

- [`ror`](ror.md) -- rotates right.
- [`rcl`](rcl.md) -- rotates left through CF.
- [`rorx`](rorx.md) -- rotates right, leaving the flags unchanged.
- [`shl`](shl.md) -- shifts left, dropping the bits that leave.
