# `ffree` -- **F**loating-Point Register, **Free**

[FFREE -- Free Floating-Point Register](sdm/ffree.md)

## Opcodes

| Opcode    | Instruction   | Description                  |
| --------- | ------------- | ---------------------------- |
| `DD C0+i` | `FFREE ST(i)` | Sets tag for ST(i) to empty. |

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `ffree st(0)` marks
R6 empty:

```
register  before ffree          after ffree
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)          empty  ST(0)
TOP              6                     6
```

TOP stays at 6, so ST(0) now names an empty register.

## Related

- [`fincstp`](fincstp.md), [`fdecstp`](fdecstp.md) -- move the stack-top pointer, which this one
  leaves alone.
- [`fstp`](fstp.md) -- stores ST(0) and pops it, marking it empty.
