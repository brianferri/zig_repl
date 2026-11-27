# `ctz` -- **C**ount **T**railing **Z**eroes

> Count trailing zeroes of an integer according to its representation in twos complement. Result
> type will always be an unsigned integer big enough to fit the answer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L394).
The langref calls [`@ctz`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4804)
"count trailing zeroes", and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1301)
analyzes the ZIR instruction `ctz` it produces into this one.

It counts the zero bits below the least significant 1 bit. The result type is the smallest
unsigned integer that holds the operand's bit count, so a `u8` gives a `u4`. A zero operand gives
the bit count. For `0b0001_0000` as a `u8`:

```
bit                7   6   5   4   3   2   1   0
a = 0b0001_0000    0   0   0   1   0   0   0   0
                                 [   4 zeroes   ]
```

The count starts at bit 0 and stops at the first 1, bit 4: `@ctz` returns 4.

```zig
@ctz(@as(u8, 0b0001_0000))
```

```zig
@ctz(@as(u8, 0))
```

## Related

- [`clz`](clz.md) -- `@clz`, the leading zeroes.
- [`popcount`](popcount.md) -- `@popCount`, the number of 1 bits.
