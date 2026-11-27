# `xadd` -- E**x**change and **Add**

[XADD -- Exchange and Add](sdm/xadd.md)

## Opcodes

| Opcode             | Instruction       | Description                                  |
| ------------------ | ----------------- | -------------------------------------------- |
| `0F C0 /r`         | `XADD r/m8, r8`   | Exchange r8 and r/m8; load sum into r/m8.    |
| `0F C1 /r`         | `XADD r/m16, r16` | Exchange r16 and r/m16; load sum into r/m16. |
| `0F C1 /r`         | `XADD r/m32, r32` | Exchange r32 and r/m32; load sum into r/m32. |
| `REX.W + 0F C1 /r` | `XADD r/m64, r64` | Exchange r64 and r/m64; load sum into r/m64. |

> * In 64-bit mode, r/m8 can not be encoded to access the following byte registers if a REX
> prefix is used: AH, BH, CH, DH.

> 1. With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access
> SPL, DIL, BPL, or SIL, respectively.

The SDM prints both notes under the table; note 1 marks the `XADD r/m8, r8` row.

The x86_64 backend lowers `@atomicRmw` with `.Add` or `.Sub` on an integer of up to 8 bytes
whose result is used to `lock xadd`, negating the operand first for `.Sub`
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L179688)).

For `lock xadd [rdi], eax` with 10 at `rdi` and `eax = 5`:

```
                          eax    [rdi]
before                      5       10
lock xadd [rdi], eax       10       15
```

Memory receives the sum, 15, and `eax` receives the old value in memory, 10.

## Related

- [`add`](add.md) -- adds, leaving the source unchanged.
- [`xchg`](xchg.md) -- only exchanges.
- [`cmpxchg`](cmpxchg.md) -- compares with the accumulator and stores the source when they are
  equal.
