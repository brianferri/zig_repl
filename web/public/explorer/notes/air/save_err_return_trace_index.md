# `save_err_return_trace_index` -- **Save** **Err**or **Return** **Trace** **Index**

> Saves the error return trace index, if any. Otherwise, returns 0. Uses the `ty_pl` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L955).
The doc comment gives the words; the trace is the langref's [error return trace](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3326),
with `err` the compiler's abbreviation for error. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L6055)
analyzes the ZIR instruction `save_err_ret_index` into it in runtime code of a module with error
tracing on.

The type is `std.lang.StackTrace` and the payload is the index of its `index` field. The saved
value marks how long the trace was; when an error turns out handled, Sema stores it back through
[`err_return_trace`](err_return_trace.md), dropping the entries recorded since.

## Related

- [`err_return_trace`](err_return_trace.md) -- the trace whose index it reads.
- [`set_err_return_trace`](set_err_return_trace.md) -- installs a trace.
