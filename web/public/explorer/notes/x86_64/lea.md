# `lea` -- **L**oad **E**ffective **A**ddress

[LEA -- Load Effective Address](sdm/lea.md)

## Opcodes

| Opcode          | Instruction | Description                                    |
| --------------- | ----------- | ---------------------------------------------- |
| `8D /r`         | `LEA r16,m` | Store effective address for m in register r16. |
| `8D /r`         | `LEA r32,m` | Store effective address for m in register r32. |
| `REX.W + 8D /r` | `LEA r64,m` | Store effective address for m in register r64. |

It stores the address the memory operand names, and its Flags Affected section says "None." The
addressing arithmetic, a base plus a scaled index plus a displacement, works on whatever the
registers contain, so it also adds and scales plain integers.

For `lea rax, [rbx + rcx*4 + 8]` with `rbx = 0x1000` and `rcx = 3`:

```
base, rbx             0x1000
index, rcx * 4           0xc
displacement             0x8
            ----------------
rax                   0x1014
```

LEA stores the address, 0x1014, in `rax`, and the flags stay as they were.

## Related

- [`mov`](mov.md) -- reads or writes the memory at an address.
- [`add`](add.md) -- adds and sets the flags.
- [`shl`](shl.md) -- multiplies by a power of two.
