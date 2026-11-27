# `popcount` -- **Pop**ulation **Count**

> Count number of 1 bits in an integer according to its representation in twos complement. Result
> type will always be an unsigned integer big enough to fit the answer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L398).
The langref calls [`@popCount`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5376)
"population count", and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1302)
analyzes the ZIR instruction `pop_count` it produces into this one.

The result type is the smallest unsigned integer that holds the operand's bit count, so a `u8`
gives a `u4`. For `0b1011_0110` as a `u8`, counting the 1 bits from bit 0 up:

```
bit                7   6   5   4   3   2   1   0
a = 0b1011_0110    1   0   1   1   0   1   1   0
count              5       4   3       2   1
```

The fifth 1 bit is bit 7, so `@popCount` returns 5.

```zig
@popCount(@as(u8, 0b1011_0110))
```

## Related

- [`clz`](clz.md), [`ctz`](ctz.md) -- `@clz` and `@ctz`, the leading and trailing zeroes.
