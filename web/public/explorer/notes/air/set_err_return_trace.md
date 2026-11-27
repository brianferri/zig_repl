# `set_err_return_trace` -- **Set** **Err**or **Return** **Trace**

> Sets the operand as the current error return trace,

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L947).
The doc comment gives the words; the trace is the langref's [error return trace](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3326),
with `err` the compiler's abbreviation for error. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L2227)
emits it at the start of a function that uses an error trace but whose caller didn't pass one in,
because its calling convention isn't `.auto` ([PerThread](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Zcu/PerThread.zig#L3511)).

Before it, Sema allocates a `std.lang.StackTrace` on the stack with room for 32 addresses and an
`index` of 0; the operand is the pointer to it, and from then on
[`err_return_trace`](err_return_trace.md) returns that pointer.

## Related

- [`err_return_trace`](err_return_trace.md) -- returns the trace it sets.
- [`save_err_return_trace_index`](save_err_return_trace_index.md) -- reads the trace's index.
- [`alloc`](alloc.md) -- the stack memory the trace lives in.
