# `mul` -- Unsigned **Mul**tiply

[MUL -- Unsigned Multiply](sdm/mul.md)

## Opcodes

| Opcode          | Instruction | Description                                 |
| --------------- | ----------- | ------------------------------------------- |
| `F6 /4`         | `MUL r/m8`  | Unsigned multiply (AX := AL * r/m8).        |
| `F7 /4`         | `MUL r/m16` | Unsigned multiply (DX:AX := AX * r/m16).    |
| `F7 /4`         | `MUL r/m32` | Unsigned multiply (EDX:EAX := EAX * r/m32). |
| `REX.W + F7 /4` | `MUL r/m64` | Unsigned multiply (RDX:RAX := RAX * r/m64). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `r/m8` row carries that note in the SDM.

The product is twice as wide as the operands, so it never wraps: the high half lands in AH, DX,
EDX or RDX. Two 32-bit operands give a 64-bit product, with `0xffff_fffe` in EDX and `1` in EAX:

```zig
@as(u64, 0xffff_ffff) * 0xffff_ffff == 0xffff_fffe_0000_0001
```

For `mul ecx` with the example's `eax = 0xffffffff` and `ecx = 0xffffffff`, the product spans both
registers:

```
                         edx          eax
eax                            0xffffffff
ecx                            0xffffffff
            -----------------------------
mul ecx           0xfffffffe   0x00000001
```

`edx:eax` contains 0xfffffffe_00000001. The upper half isn't 0, so CF and OF are set.

## Related

- [`imul`](imul.md) -- the signed counterpart.
- [`mulx`](mulx.md) -- multiplies unsigned, leaving the flags unchanged.
- [`div`](div.md) -- divides unsigned, taking a dividend in the same register pairs.
