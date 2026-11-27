# `fcos` -- **Cos**ine

[FCOS -- Cosine](sdm/fcos.md)

## Opcodes

| Opcode  | Instruction | Description                                |
| ------- | ----------- | ------------------------------------------ |
| `D9 FF` | `FCOS`      | Replace ST(0) with its approximate cosine. |

The SDM doesn't spell out the leading F. The entry warns about the range of the operand:

> If the source operand is outside the acceptable range, the C2 flag in the FPU status word is
> set, and the value in register ST(0) remains unchanged. The instruction does not raise an
> exception when the source operand is out of range. It is up to the program to check the C2 flag
> for out-of-range conditions.

## Related

- [`fsin`](fsin.md) -- computes the sine.
- [`fsincos`](fsincos.md) -- computes both.
- [`fptan`](fptan.md) -- computes the tangent.
