# `rcl` -- **R**otate Through **C**arry **L**eft

[RCL/RCR/ROL/ROR -- Rotate](sdm/rcl.md)

## Opcodes

| Opcode             | Instruction       | Description                                                     |
| ------------------ | ----------------- | --------------------------------------------------------------- |
| `D0 /2`            | `RCL r/m8, 1`     | Rotate 9 bits (CF, r/m8) left once.                             |
| `D2 /2`            | `RCL r/m8, CL`    | Rotate 9 bits (CF, r/m8) left CL times.                         |
| `C0 /2 ib`         | `RCL r/m8, imm8`  | Rotate 9 bits (CF, r/m8) left imm8 times.                       |
| `D1 /2`            | `RCL r/m16, 1`    | Rotate 17 bits (CF, r/m16) left once.                           |
| `D3 /2`            | `RCL r/m16, CL`   | Rotate 17 bits (CF, r/m16) left CL times.                       |
| `C1 /2 ib`         | `RCL r/m16, imm8` | Rotate 17 bits (CF, r/m16) left imm8 times.                     |
| `D1 /2`            | `RCL r/m32, 1`    | Rotate 33 bits (CF, r/m32) left once.                           |
| `REX.W + D1 /2`    | `RCL r/m64, 1`    | Rotate 65 bits (CF, r/m64) left once. Uses a 6 bit count.       |
| `D3 /2`            | `RCL r/m32, CL`   | Rotate 33 bits (CF, r/m32) left CL times.                       |
| `REX.W + D3 /2`    | `RCL r/m64, CL`   | Rotate 65 bits (CF, r/m64) left CL times. Uses a 6 bit count.   |
| `C1 /2 ib`         | `RCL r/m32, imm8` | Rotate 33 bits (CF, r/m32) left imm8 times.                     |
| `REX.W + C1 /2 ib` | `RCL r/m64, imm8` | Rotate 65 bits (CF, r/m64) left imm8 times. Uses a 6 bit count. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table and note 2 on the `r/m8` rows. The section
note 1 points to says the 8086 doesn't mask the rotation count.

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry calls RCL
"rotate through carry left". CF takes part in the rotation as one more bit: CF goes into the
least-significant bit and the most-significant bit goes into CF, which is why an 8-bit operand
rotates 9 bits.

For `rcl al, 1` with `al = 0x81` and CF=0, the nine bits rotating together:

```
bit             CF       7   6   5   4   3   2   1   0
al = 0x81        0       1   0   0   0   0   0   0   1
          --------------------------------------------
rcl al, 1        1       0   0   0   0   0   0   1   0
```

The old CF, 0, enters bit 0 and bit 7 leaves into CF: `al` is 0x02 and CF=1.

## Related

- [`rcr`](rcr.md) -- rotates through carry to the right.
- [`rol`](rol.md) -- rotates left, leaving CF out of the rotation.
- [`shl`](shl.md) -- shifts left.
