# AAD -- ASCII Adjust AX Before Division

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-3.

## Description

> Adjusts two unpacked BCD digits (the least-significant digit in the AL register and the
> most-significant digit in the AH register) so that a division operation performed on the result
> will yield a correct unpacked BCD value. The AAD instruction is only useful when it precedes a
> DIV instruction that divides (binary division) the adjusted value in the AX register by an
> unpacked BCD value.

## Flags affected

> The SF, ZF, and PF flags are set according to the resulting binary value in the AL register; the
> OF, AF, and CF flags are undefined.
