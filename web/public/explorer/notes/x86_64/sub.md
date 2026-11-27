# `sub` -- **Sub**tract

[SUB -- Subtract](sdm/sub.md)

## Opcodes

| Opcode             | Instruction        | Description                                         |
| ------------------ | ------------------ | --------------------------------------------------- |
| `2C ib`            | `SUB AL, imm8`     | Subtract imm8 from AL.                              |
| `2D iw`            | `SUB AX, imm16`    | Subtract imm16 from AX.                             |
| `2D id`            | `SUB EAX, imm32`   | Subtract imm32 from EAX.                            |
| `REX.W + 2D id`    | `SUB RAX, imm32`   | Subtract imm32 sign-extended to 64-bits from RAX.   |
| `80 /5 ib`         | `SUB r/m8, imm8`   | Subtract imm8 from r/m8.                            |
| `81 /5 iw`         | `SUB r/m16, imm16` | Subtract imm16 from r/m16.                          |
| `81 /5 id`         | `SUB r/m32, imm32` | Subtract imm32 from r/m32.                          |
| `REX.W + 81 /5 id` | `SUB r/m64, imm32` | Subtract imm32 sign-extended to 64-bits from r/m64. |
| `83 /5 ib`         | `SUB r/m16, imm8`  | Subtract sign-extended imm8 from r/m16.             |
| `83 /5 ib`         | `SUB r/m32, imm8`  | Subtract sign-extended imm8 from r/m32.             |
| `REX.W + 83 /5 ib` | `SUB r/m64, imm8`  | Subtract sign-extended imm8 from r/m64.             |
| `28 /r`            | `SUB r/m8, r8`     | Subtract r8 from r/m8.                              |
| `29 /r`            | `SUB r/m16, r16`   | Subtract r16 from r/m16.                            |
| `29 /r`            | `SUB r/m32, r32`   | Subtract r32 from r/m32.                            |
| `REX.W + 29 /r`    | `SUB r/m64, r64`   | Subtract r64 from r/m64.                            |
| `2A /r`            | `SUB r8, r/m8`     | Subtract r/m8 from r8.                              |
| `2B /r`            | `SUB r16, r/m16`   | Subtract r/m16 from r16.                            |
| `2B /r`            | `SUB r32, r/m32`   | Subtract r/m32 from r32.                            |
| `REX.W + 2B /r`    | `SUB r64, r/m64`   | Subtract r/m64 from r64.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

The destination holds only the low bits, so the difference wraps around the way `-%` does, and CF
is set to mark the overflow in the unsigned result:

```zig
@as(u32, 0) -% 1
```

For `sub eax, ecx` with the example's `eax = 0` and `ecx = 1`, subtracted a hex digit at a time
from digit 0:

```
hex digit            8   7   6   5   4   3   2   1   0
borrow               1   1   1   1   1   1   1   1
eax = 0                  0   0   0   0   0   0   0   0
ecx = 1                  0   0   0   0   0   0   0   1
              ----------------------------------------
eax - ecx                f   f   f   f   f   f   f   f
```

Every digit borrows from the one above it, and the borrow out of digit 7, past bit 31, sets CF:
`eax` holds 0xffffffff.

## Related

- [`sbb`](sbb.md) -- subtracts the carry flag as well.
- [`add`](add.md) -- adds.
- [`cmp`](cmp.md) -- compares by subtracting, setting the status flags in the same manner.
- [`dec`](dec.md) -- subtracts 1, leaving CF unchanged.
