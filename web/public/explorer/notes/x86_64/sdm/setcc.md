# SETcc -- Set Byte on Condition

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-623.

## Description

> Sets the destination operand to 0 or 1 depending on the settings of the status flags (CF, SF, OF,
> ZF, and PF) in the EFLAGS register. The destination operand points to a byte register or a byte
> in memory. The condition code suffix (cc) indicates the condition being tested for.

## Flags affected

> None.
