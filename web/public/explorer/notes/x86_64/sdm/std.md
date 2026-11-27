# STD -- Set Direction Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-673.

## Description

> Sets the DF flag in the EFLAGS register. When the DF flag is set to 1, string operations
> decrement the index registers (ESI and/or EDI). Operation is the same in all modes.

## Flags affected

> The DF flag is set. The CF, OF, ZF, SF, AF, and PF flags are unaffected.
