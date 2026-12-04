# `adc` -- **Ad**d With **C**arry

[ADC -- Add With Carry](sdm/adc.md)

## Opcodes

| Opcode             | Instruction        | Description                                           |
| ------------------ | ------------------ | ----------------------------------------------------- |
| `14 ib`            | `ADC AL, imm8`     | Add with carry imm8 to AL.                            |
| `15 iw`            | `ADC AX, imm16`    | Add with carry imm16 to AX.                           |
| `15 id`            | `ADC EAX, imm32`   | Add with carry imm32 to EAX.                          |
| `REX.W + 15 id`    | `ADC RAX, imm32`   | Add with carry imm32 sign extended to 64-bits to RAX. |
| `80 /2 ib`         | `ADC r/m8, imm8`   | Add with carry imm8 to r/m8.                          |
| `81 /2 iw`         | `ADC r/m16, imm16` | Add with carry imm16 to r/m16.                        |
| `81 /2 id`         | `ADC r/m32, imm32` | Add with CF imm32 to r/m32.                           |
| `REX.W + 81 /2 id` | `ADC r/m64, imm32` | Add with CF imm32 sign extended to 64-bits to r/m64.  |
| `83 /2 ib`         | `ADC r/m16, imm8`  | Add with CF sign-extended imm8 to r/m16.              |
| `83 /2 ib`         | `ADC r/m32, imm8`  | Add with CF sign-extended imm8 into r/m32.            |
| `REX.W + 83 /2 ib` | `ADC r/m64, imm8`  | Add with CF sign-extended imm8 into r/m64.            |
| `10 /r`            | `ADC r/m8, r8`     | Add with carry byte register to r/m8.                 |
| `11 /r`            | `ADC r/m16, r16`   | Add with carry r16 to r/m16.                          |
| `11 /r`            | `ADC r/m32, r32`   | Add with CF r32 to r/m32.                             |
| `REX.W + 11 /r`    | `ADC r/m64, r64`   | Add with CF r64 to r/m64.                             |
| `12 /r`            | `ADC r8, r/m8`     | Add with carry r/m8 to byte register.                 |
| `13 /r`            | `ADC r16, r/m16`   | Add with carry r/m16 to r16.                          |
| `13 /r`            | `ADC r32, r/m32`   | Add with CF r/m32 to r32.                             |
| `REX.W + 13 /r`    | `ADC r64, r/m64`   | Add with CF r/m64 to r64.                             |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM.

The entry describes the usual pairing: an ADD on the low parts followed by an ADC on the high
parts, so the carry out of the low half lands in the high half.

For `0x12f0 + 0x0320` with the operands in `ax` and `cx`, `add al, cl` adds the low bytes and
`adc ah, ch` adds the high bytes and the carry:

```
                     ah     al
ax = 0x12f0        0x12   0xf0
cx = 0x0320        0x03   0x20
            ------------------
add al, cl                0x10    CF = 1
adc ah, ch         0x16           0x12 + 0x03 + CF
```

The low bytes add up to 0x110, which leaves 0x10 in `al` and 1 in CF; ADC adds that carry into the
high bytes, so `ax` contains the whole sum, 0x1610.

## Related

- [`add`](add.md) -- adds the two operands alone.
- [`adcx`](adcx.md), [`adox`](adox.md) -- add with carry, touching only CF or only OF.
- [`sbb`](sbb.md) -- subtracts with borrow.
- [`clc`](clc.md), [`stc`](stc.md), [`cmc`](cmc.md) -- clear, set and complement CF.
