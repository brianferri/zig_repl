# AAM -- ASCII Adjust AX After Multiply

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-5.

## Description

> Adjusts the result of the multiplication of two unpacked BCD values to create a pair of unpacked
> (base 10) BCD values. The AX register is the implied source and destination operand for this
> instruction. The AAM instruction is only useful when it follows an MUL instruction that
> multiplies (binary multiplication) two unpacked BCD values and stores a word result in the AX
> register. The AAM instruction then adjusts the contents of the AX register to contain the correct
> 2-digit unpacked (base 10) BCD result.

## Flags affected

> The SF, ZF, and PF flags are set according to the resulting binary value in the AL register. The
> OF, AF, and CF flags are undefined.
