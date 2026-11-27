# `cmpxchg16b` -- **C**o**mp**are and E**xch**an**g**e **16** **B**ytes

[CMPXCHG8B/CMPXCHG16B -- Compare and Exchange Bytes](sdm/cmpxchg8b.md)

## Opcodes

| Opcode             | Instruction       | Description                                                                                                        |
| ------------------ | ----------------- | ------------------------------------------------------------------------------------------------------------------ |
| `REX.W + 0F C7 /1` | `CMPXCHG16B m128` | Compare RDX:RAX with m128. If equal, set ZF and load RCX:RBX into m128. Else, clear ZF and load m128 into RDX:RAX. |

The 16 is the size of its destination: the entry says it is a "16-byte memory location if operand
size is 128 bits", and that CMPXCHG16B "requires that the destination (memory) operand be 16-byte
aligned".

For `cmpxchg16b [rdi]` when the 16 bytes at `rdi` differ from `rdx:rax`:

```
                                high                 low
rdx:rax           0x0000000000000001  0x0000000000000002
rcx:rbx           0x0000000000000003  0x0000000000000004
[rdi]             0x0000000000000001  0x0000000000000005
            --------------------------------------------
rdx:rax after     0x0000000000000001  0x0000000000000005    ZF = 0
```

The low halves differ, so `rdx:rax` receives the 16 bytes in memory, memory is written back with
the value it held, and ZF=0. When they match, memory receives `rcx:rbx` and ZF=1.

## Related

- [`cmpxchg8b`](cmpxchg8b.md) -- compares and exchanges 8 bytes.
- [`cmpxchg`](cmpxchg.md) -- compares and exchanges a register-sized value.
