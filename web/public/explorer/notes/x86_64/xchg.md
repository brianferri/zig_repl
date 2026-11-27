# `xchg` -- E**xch**an**g**e Register/Memory With Register

[XCHG -- Exchange Register/Memory With Register](sdm/xchg.md)

## Opcodes

| Opcode          | Instruction       | Description                                      |
| --------------- | ----------------- | ------------------------------------------------ |
| `90+rw`         | `XCHG AX, r16`    | Exchange r16 with AX.                            |
| `90+rw`         | `XCHG r16, AX`    | Exchange AX with r16.                            |
| `90+rd`         | `XCHG EAX, r32`   | Exchange r32 with EAX.                           |
| `REX.W + 90+rd` | `XCHG RAX, r64`   | Exchange r64 with RAX.                           |
| `90+rd`         | `XCHG r32, EAX`   | Exchange EAX with r32.                           |
| `REX.W + 90+rd` | `XCHG r64, RAX`   | Exchange RAX with r64.                           |
| `86 /r`         | `XCHG r/m8, r8`   | Exchange r8 (byte register) with byte from r/m8. |
| `86 /r`         | `XCHG r8, r/m8`   | Exchange byte from r/m8 with r8 (byte register). |
| `87 /r`         | `XCHG r/m16, r16` | Exchange r16 with word from r/m16.               |
| `87 /r`         | `XCHG r16, r/m16` | Exchange word from r/m16 with r16.               |
| `87 /r`         | `XCHG r/m32, r32` | Exchange r32 with doubleword from r/m32.         |
| `REX.W + 87 /r` | `XCHG r/m64, r64` | Exchange r64 with quadword from r/m64.           |
| `87 /r`         | `XCHG r32, r/m32` | Exchange doubleword from r/m32 with r32.         |
| `REX.W + 87 /r` | `XCHG r64, r/m64` | Exchange quadword from r/m64 with r64.           |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit register forms carry that note in the SDM. The entry also notes:

> XCHG (E)AX, (E)AX (encoded instruction byte is 90H) is an alias for NOP regardless of data size
> prefixes, including REX.W.

For a value of up to 8 bytes, the x86_64 backend lowers `@atomicRmw` with `.Xchg` whose result is
used, and `@atomicStore` with `.seq_cst`, to `xchg`
([`CodeGen.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L179687)).

For `xchg [rdi], eax` with 7 at `rdi` and `eax = 3`:

```
                    eax    [rdi]
before                3        7
xchg [rdi], eax       7        3
```

The two values trade places: memory receives 3, and `eax` receives the old value in memory, 7.

## Related

- [`nop`](nop.md) -- shares opcode `90`.
- [`xadd`](xadd.md) -- exchanges and adds.
- [`cmpxchg`](cmpxchg.md) -- exchanges on a comparison.
- [`bswap`](bswap.md) -- swaps the bytes of one register, which the SDM says `xchg` can do for
  16-bit operands.
