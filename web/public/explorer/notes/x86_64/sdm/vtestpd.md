# VTESTPD/VTESTPS -- Packed Bit Test

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-771.

## Description

> VTESTPS performs a bitwise comparison of all the sign bits of the packed single precision
> elements in the first source operation and corresponding sign bits in the second source operand.
> If the AND of the source sign bits with the dest sign bits produces all zeros, the ZF is set else
> the ZF is clear. If the AND of the source sign bits with the inverted dest sign bits produces all
> zeros the CF is set else the CF is clear. An attempt to execute VTESTPS with VEX.W=1 will cause
> #UD.

## Flags affected

> The OF, AF, PF, SF flags are cleared and the ZF, CF flags are set according to the operation.
