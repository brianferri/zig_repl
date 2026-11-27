# STUI -- Set User Interrupt Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-684.

## Description

> STUI sets the user interrupt flag (UIF). Its effect takes place immediately; a user interrupt may
> be delivered on the instruction boundary following STUI. (This is in contrast with STI, whose
> effect is delayed by one instruction).

## Flags affected

> None.
