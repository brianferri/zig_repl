# TEST -- Logical Compare

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-721.

## Description

> Computes the bit-wise logical AND of first operand (source 1 operand) and the second operand
> (source 2 operand) and sets the SF, ZF, and PF status flags according to the result. The result
> is then discarded.

## Flags affected

> The OF and CF flags are set to 0. The SF, ZF, and PF flags are set according to the result (see
> the "Operation" section above). The state of the AF flag is undefined.
