# `legalize_compiler_rt_call` -- **Legalize**: **compiler**_**rt** **Call**

> A call to a compiler_rt routine. `Legalize` may emit this instruction if any soft-float
> legalizations are enabled. Uses the `legalize_compiler_rt_call` union field. The name of the
> function symbol is given by `func.name(target)`. The calling convention is given by
> `func.@"callconv"(target)`. The return type (and hence the result type of this instruction) is
> `func.returnType()`. The parameter types are the types of the arguments given in `Air.Call`. See
> `unwrapCompilerRtCall` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1034).
The name is the pass that emits it, `Legalize`, then a call to a compiler_rt routine, in the doc
comment's words; the sources leave the `rt` of compiler_rt unspelled. Sema never emits it.

Legalize
[emits it](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L3693)
under the
[soft-float features](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L232),
which "Replace all arithmetic operations on 16-bit floating-point types with calls to soft-float
routines in compiler_rt" (and likewise for the wider float types): an `f16` [`add`](add.md)
becomes a call to `__addhf3`, a [`mul_add`](mul_add.md) a call to `__fmah`, and so on through the
`Air.CompilerRtFunc` list. When the routine returns an "alias" type, such as `c_int` for `i32`,
Legalize adds a [`bit_cast`](bit_cast.md) of the result.

## Related

- [`call`](call.md) -- an ordinary call.
- [`fptrunc`](fptrunc.md), [`fpext`](fpext.md), [`float_from_int`](float_from_int.md),
  [`int_from_float`](int_from_float.md) -- conversions the soft-float features also replace.
