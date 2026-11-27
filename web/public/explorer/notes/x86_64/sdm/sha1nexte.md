# SHA1NEXTE -- Calculate SHA1 State Variable E After Four Rounds

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-633.

## Description

> The SHA1NEXTE calculates the SHA1 state variable E after four rounds of operation from the
> current SHA1 state variable A in the destination operand. The calculated value of the SHA1 state
> variable E is added to the source operand, which contains the scheduled dwords.

## Flags affected

> None.
