# `try` -- **Try**

> Given an operand which is an error union, splits control flow. In case of error, control flow
> goes into the block that is part of this instruction, which is guaranteed to end with a return
> instruction and never breaks out of the block. In the case of non-error, control flow proceeds to
> the next instruction after the `try`, with the result of this instruction being the unwrapped
> payload value, as if `unwrap_errunion_payload` was executed on the operand. The error branch is
> considered to have a branch hint of `.unlikely`. Uses the `pl_op` field. Payload is `Try`. See
> `unwrapTry` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L527).
The name is the keyword: the [`try`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3156)
expression becomes one, through the ZIR instruction `try` that [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17849)
analyzes. The tag is declared `@"try"` because `try` is a keyword.

The error body contains what runs before the function returns the error, such as the `errdefer`s in
scope. When that body is cold, for example because an `errdefer` calls `@panic`, Sema emits
[`try_cold`](try_cold.md).

For `fn f(y: u8) !u8 { return (try parse(y)) + 1; }`, `parse` returning `!u8`, as the explorer
lowers it, with the debug-info instructions left out and long types shortened to `...`:

```
%2 = call(..., [%0!])
%8 = try(%2, ...)
  %3 = unwrap_errunion_err(..., %2!)      <- %2 is an error
  %5 = error_cast(..., %3!)
  %6 = wrap_errunion_err(..., %5!)
  %7!= ret(%6!)                           -> f returns the error
%10 = add(%8!, @.one_u8)                  <- otherwise %8 is the payload
%12 = wrap_errunion_payload(..., %10!)
%13!= ret(%12!)
```

The error body converts the error to `f`'s error set and returns it; the `+ 1` runs only on the
payload. The result is the payload; the error leaves the function:

```zig
struct { fn f(x: anyerror!u8) !u8 { return (try x) + 1; } }.f(error.Oops)
```

## Related

- [`try_cold`](try_cold.md) -- the same with a cold error branch.
- [`try_ptr`](try_ptr.md) -- the same through a pointer to the error union.
- [`unwrap_errunion_payload`](unwrap_errunion_payload.md) -- what the non-error path is
  equivalent to.
- [`is_non_err`](is_non_err.md), [`cond_br`](cond_br.md) -- how `catch` and `if` branch on an
  error union.
