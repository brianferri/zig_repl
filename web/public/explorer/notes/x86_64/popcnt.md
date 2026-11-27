# `popcnt` -- **Pop**ulation **C**ou**nt**

[POPCNT -- Return the Count of Number of Bits Set to 1](sdm/popcnt.md)

## Opcodes

| Opcode              | Instruction         | Description     |
| ------------------- | ------------------- | --------------- |
| `F3 0F B8 /r`       | `POPCNT r16, r/m16` | POPCNT on r/m16 |
| `F3 0F B8 /r`       | `POPCNT r32, r/m32` | POPCNT on r/m32 |
| `F3 REX.W 0F B8 /r` | `POPCNT r64, r/m64` | POPCNT on r/m64 |

The SDM titles it Return the Count of Number of Bits Set to 1 and doesn't spell out POP. The count
of set bits is also called the population count, or popcount (see
[Hamming weight](https://en.wikipedia.org/w/index.php?title=Hamming_weight&oldid=1340429552)).

`@popCount` returns the same count, and the
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L69914)
lowers it to this instruction when the target has POPCNT:

```zig
@popCount(@as(u64, 0xff00_ff00_ff00_ff00))
```

For `popcnt rax, rcx` with the example's `rcx = 0xff00ff00ff00ff00`, a byte at a time:

```
byte                 7     6     5     4     3     2     1     0
rcx               0xff  0x00  0xff  0x00  0xff  0x00  0xff  0x00
bits set             8     0     8     0     8     0     8     0
```

Four bytes hold 8 set bits each and the other four hold none, so `rax` is 32.

## Related

- [`lzcnt`](lzcnt.md), [`tzcnt`](tzcnt.md) -- count leading or trailing zero bits.
