# `rcr` -- **R**otate Through **C**arry **R**ight

[RCL/RCR/ROL/ROR -- Rotate](sdm/rcl.md)

## Opcodes

| Opcode             | Instruction       | Description                                                      |
| ------------------ | ----------------- | ---------------------------------------------------------------- |
| `D0 /3`            | `RCR r/m8, 1`     | Rotate 9 bits (CF, r/m8) right once.                             |
| `D2 /3`            | `RCR r/m8, CL`    | Rotate 9 bits (CF, r/m8) right CL times.                         |
| `C0 /3 ib`         | `RCR r/m8, imm8`  | Rotate 9 bits (CF, r/m8) right imm8 times.                       |
| `D1 /3`            | `RCR r/m16, 1`    | Rotate 17 bits (CF, r/m16) right once.                           |
| `D3 /3`            | `RCR r/m16, CL`   | Rotate 17 bits (CF, r/m16) right CL times.                       |
| `C1 /3 ib`         | `RCR r/m16, imm8` | Rotate 17 bits (CF, r/m16) right imm8 times.                     |
| `D1 /3`            | `RCR r/m32, 1`    | Rotate 33 bits (CF, r/m32) right once. Uses a 6 bit count.       |
| `REX.W + D1 /3`    | `RCR r/m64, 1`    | Rotate 65 bits (CF, r/m64) right once. Uses a 6 bit count.       |
| `D3 /3`            | `RCR r/m32, CL`   | Rotate 33 bits (CF, r/m32) right CL times.                       |
| `REX.W + D3 /3`    | `RCR r/m64, CL`   | Rotate 65 bits (CF, r/m64) right CL times. Uses a 6 bit count.   |
| `C1 /3 ib`         | `RCR r/m32, imm8` | Rotate 33 bits (CF, r/m32) right imm8 times.                     |
| `REX.W + C1 /3 ib` | `RCR r/m64, imm8` | Rotate 65 bits (CF, r/m64) right imm8 times. Uses a 6 bit count. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table and note 2 on the `r/m8` rows. The section
note 1 points to says the 8086 doesn't mask the rotation count. The `D1 /3` row's "Uses a 6 bit
count." is the SDM's own text.

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls RCR
"rotate through carry right". CF takes part in the rotation as one more bit: CF goes into the
most-significant bit and the least-significant bit goes into CF, which is why an 8-bit operand
rotates 9 bits.

For `rcr al, 1` with `al = 0x81` and CF=0, the nine bits rotating together:

```
bit              7   6   5   4   3   2   1   0      CF
al = 0x81        1   0   0   0   0   0   0   1       0
          --------------------------------------------
rcr al, 1        0   1   0   0   0   0   0   0       1
```

The old CF, 0, enters bit 7 and bit 0 leaves into CF: `al` is 0x40 and CF=1.

## Related

- [`rcl`](rcl.md) -- rotates through carry to the left.
- [`ror`](ror.md) -- rotates right, leaving CF out of the rotation.
- [`shr`](shr.md) -- shifts right.
