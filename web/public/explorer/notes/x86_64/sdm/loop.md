# LOOP/LOOPcc -- Loop According to ECX Counter

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-570.

## Description

> Performs a loop operation using the RCX, ECX or CX register as a counter (depending on whether
> address size is 64 bits, 32 bits, or 16 bits). Note that the LOOP instruction ignores REX.W; but
> 64-bit address size can be over-ridden using a 67H prefix.

## Flags affected

> None.
