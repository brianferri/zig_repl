# `cmpxchg8b` -- **C**o**mp**are and E**xch**an**g**e **8** **B**ytes

[CMPXCHG8B/CMPXCHG16B -- Compare and Exchange Bytes](sdm/cmpxchg8b.md)

## Opcodes

| Opcode     | Instruction     | Description                                                                                                     |
| ---------- | --------------- | --------------------------------------------------------------------------------------------------------------- |
| `0F C7 /1` | `CMPXCHG8B m64` | Compare EDX:EAX with m64. If equal, set ZF and load ECX:EBX into m64. Else, clear ZF and load m64 into EDX:EAX. |

> See IA-32 Architecture Compatibility section below.

The row carries that note in the SDM; the section says the encoding isn't supported on Intel
processors earlier than the Pentium. The 8 is the size of its destination: the entry says "The
destination operand is an 8-byte memory location".

For `cmpxchg8b [rdi]` when the 8 bytes at `rdi` match `edx:eax`:

```
                        high          low
edx:eax           0x00000001   0x00000002
ecx:ebx           0x00000003   0x00000004
[rdi] before      0x00000001   0x00000002
            -----------------------------
[rdi] after       0x00000003   0x00000004    ZF = 1
```

Both halves match, so memory receives `ecx:ebx` and ZF=1. When they differ, `edx:eax` receives the
8 bytes in memory and ZF=0.

## Related

- [`cmpxchg16b`](cmpxchg16b.md) -- compares and exchanges 16 bytes.
- [`cmpxchg`](cmpxchg.md) -- compares and exchanges a register-sized value.
