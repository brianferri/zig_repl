# CLI -- Clear Interrupt Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-148.

## Description

> In most cases, CLI clears the IF flag in the EFLAGS register and no other flags are affected.
> Clearing the IF flag causes the processor to ignore maskable external interrupts. The IF flag and
> the CLI and STI instruction have no effect on the generation of exceptions and NMI interrupts.

## Flags affected

> Either the IF flag or the VIF flag is cleared to 0. Other flags are unaffected.
