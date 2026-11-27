# `err_return_trace` -- **Err**or **Return** **Trace**

> Returns pointer to current error return trace.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L944).
The name is the langref's [error return trace](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3326),
with `err` the compiler's abbreviation for error. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19642)
emits it for a runtime [`@errorReturnTrace()`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4968)
in a function that has an error trace, when the module has error tracing on.

The result points to the `std.lang.StackTrace` the trace is recorded in. Sema also emits it to
pop entries off the trace once an error is handled: it
[stores](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L6091)
a saved index back into the trace's `index` field. In comptime code `@errorReturnTrace()` is
`null`:

```zig
@errorReturnTrace()
```

## Related

- [`set_err_return_trace`](set_err_return_trace.md) -- installs the trace this one returns.
- [`save_err_return_trace_index`](save_err_return_trace_index.md) -- reads the index to restore
  later.
