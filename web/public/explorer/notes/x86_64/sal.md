# `sal` -- **S**hift **A**rithmetic **L**eft

[SAL/SAR/SHL/SHR -- Shift](sdm/sal.md)

## Opcodes

| Opcode             | Instruction       | Description                      |
| ------------------ | ----------------- | -------------------------------- |
| `D0 /4`            | `SAL r/m8, 1`     | Multiply r/m8 by 2, once.        |
| `D2 /4`            | `SAL r/m8, CL`    | Multiply r/m8 by 2, CL times.    |
| `C0 /4 ib`         | `SAL r/m8, imm8`  | Multiply r/m8 by 2, imm8 times.  |
| `D1 /4`            | `SAL r/m16, 1`    | Multiply r/m16 by 2, once.       |
| `D3 /4`            | `SAL r/m16, CL`   | Multiply r/m16 by 2, CL times.   |
| `C1 /4 ib`         | `SAL r/m16, imm8` | Multiply r/m16 by 2, imm8 times. |
| `D1 /4`            | `SAL r/m32, 1`    | Multiply r/m32 by 2, once.       |
| `REX.W + D1 /4`    | `SAL r/m64, 1`    | Multiply r/m64 by 2, once.       |
| `D3 /4`            | `SAL r/m32, CL`   | Multiply r/m32 by 2, CL times.   |
| `REX.W + D3 /4`    | `SAL r/m64, CL`   | Multiply r/m64 by 2, CL times.   |
| `C1 /4 ib`         | `SAL r/m32, imm8` | Multiply r/m32 by 2, imm8 times. |
| `REX.W + C1 /4 ib` | `SAL r/m64, imm8` | Multiply r/m64 by 2, imm8 times. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM puts note 1 on the Opcode column of its table. That section says the 8086 leaves the shift
count unmasked, and every later IA-32 processor masks it to 5 bits. Note 2 marks the 8-bit register
forms.

The SDM's description gives the name: "The shift arithmetic left (SAL) and shift logical left (SHL)
instructions perform the same operation". Both use the opcodes above.

Bits shifted past the top are lost, the way they are with `<<`, and the last one lands in CF:

```zig
@as(u8, 0x81) << 1
```

For `sal al, 1` with the example's `al = 0x81`:

```
bit             CF       7   6   5   4   3   2   1   0
al = 0x81                1   0   0   0   0   0   0   1
          --------------------------------------------
sal al, 1        1       0   0   0   0   0   0   1   0
```

Bit 7 leaves into CF, every other bit moves up one place, and a 0 fills bit 0: `al` is 0x02.

## Related

- [`shl`](shl.md) -- the same opcodes and the same operation.
- [`sar`](sar.md) -- shifts right, copying the sign bit in.
- [`shld`](shld.md) -- shifts left, filling from a second register.
