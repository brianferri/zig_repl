# `add` -- **Add**

[ADD -- Add](sdm/add.md)

## Opcodes

| Opcode             | Instruction        | Description                                  |
| ------------------ | ------------------ | -------------------------------------------- |
| `04 ib`            | `ADD AL, imm8`     | Add imm8 to AL.                              |
| `05 iw`            | `ADD AX, imm16`    | Add imm16 to AX.                             |
| `05 id`            | `ADD EAX, imm32`   | Add imm32 to EAX.                            |
| `REX.W + 05 id`    | `ADD RAX, imm32`   | Add imm32 sign-extended to 64-bits to RAX.   |
| `80 /0 ib`         | `ADD r/m8, imm8`   | Add imm8 to r/m8.                            |
| `81 /0 iw`         | `ADD r/m16, imm16` | Add imm16 to r/m16.                          |
| `81 /0 id`         | `ADD r/m32, imm32` | Add imm32 to r/m32.                          |
| `REX.W + 81 /0 id` | `ADD r/m64, imm32` | Add imm32 sign-extended to 64-bits to r/m64. |
| `83 /0 ib`         | `ADD r/m16, imm8`  | Add sign-extended imm8 to r/m16.             |
| `83 /0 ib`         | `ADD r/m32, imm8`  | Add sign-extended imm8 to r/m32.             |
| `REX.W + 83 /0 ib` | `ADD r/m64, imm8`  | Add sign-extended imm8 to r/m64.             |
| `00 /r`            | `ADD r/m8, r8`     | Add r8 to r/m8.                              |
| `01 /r`            | `ADD r/m16, r16`   | Add r16 to r/m16.                            |
| `01 /r`            | `ADD r/m32, r32`   | Add r32 to r/m32.                            |
| `REX.W + 01 /r`    | `ADD r/m64, r64`   | Add r64 to r/m64.                            |
| `02 /r`            | `ADD r8, r/m8`     | Add r/m8 to r8.                              |
| `03 /r`            | `ADD r16, r/m16`   | Add r/m16 to r16.                            |
| `03 /r`            | `ADD r32, r/m32`   | Add r/m32 to r32.                            |
| `REX.W + 03 /r`    | `ADD r64, r/m64`   | Add r/m64 to r64.                            |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

The destination holds only the low bits, so the sum wraps around the way `+%` does, and CF is set
when it carries out of them:

```zig
@as(u32, 0xffff_ffff) +% 1
```

For `add eax, ecx` with the example's `eax = 0xffffffff` and `ecx = 1`, added a hex digit at a time
from digit 0:

```
hex digit            8   7   6   5   4   3   2   1   0
carry                1   1   1   1   1   1   1   1
eax = 0xffffffff         f   f   f   f   f   f   f   f
ecx = 1                  0   0   0   0   0   0   0   1
              ----------------------------------------
eax + ecx            1   0   0   0   0   0   0   0   0
                       [     the 32 bits eax holds     ]
eax                      0   0   0   0   0   0   0   0
```

The carry out of digit 7, bit 31, doesn't fit in `eax`: it lands in CF, and `eax` is 0, so ZF=1.

## Related

- [`adc`](adc.md) -- adds the carry flag as well.
- [`adcx`](adcx.md), [`adox`](adox.md) -- add with carry, touching only CF or only OF.
- [`sub`](sub.md) -- subtracts.
- [`inc`](inc.md) -- adds 1, leaving CF unchanged.
- [`lea`](lea.md) -- adds and leaves the flags as they were.
