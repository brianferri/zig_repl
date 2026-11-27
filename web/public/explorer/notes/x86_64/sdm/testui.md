# TESTUI -- Determine User Interrupt Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-723.

## Description

> TESTUI copies the current value of the user interrupt flag (UIF) into EFLAGS.CF. This
> instruction can be executed regardless of CPL.

## Flags affected

> The ZF, OF, AF, PF, SF flags are cleared and the CF flags to the value of the user interrupt
> flag.
