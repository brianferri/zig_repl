# `assembly` -- Inline **Assembly**

> Inline assembly. Uses the `ty_pl` field. Payload is `Asm`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L248).
The doc comment names it: inline assembly, the `asm` expression of the
[langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4337).

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15541)
analyzes an `asm` expression inside a function into this one. Its
[`Asm`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1546)
payload stores the template's length, the input count, the clobbers as a comptime
`std.lang.assembly.Clobbers` value, the output count and whether it is `volatile`. After it come
the output and input operands, the template text, and each output's and input's constraint and
name. The result type is the type an output declares with `-> T`, and `void` otherwise.
