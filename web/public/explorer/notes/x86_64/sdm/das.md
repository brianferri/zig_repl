# DAS -- Decimal Adjust AL After Subtraction

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-260.

## Description

> Adjusts the result of the subtraction of two packed BCD values to create a packed BCD result. The
> AL register is the implied source and destination operand. The DAS instruction is only useful
> when it follows a SUB instruction that subtracts (binary subtraction) one 2-digit, packed BCD
> value from another and stores a byte result in the AL register. The DAS instruction then adjusts
> the contents of the AL register to contain the correct 2-digit, packed BCD result. If a decimal
> borrow is detected, the CF and AF flags are set accordingly.

## Flags affected

> The CF and AF flags are set if the adjustment of the value results in a decimal borrow in either
> digit of the result (see the "Operation" section above). The SF, ZF, and PF flags are set
> according to the result. The OF flag is undefined.
