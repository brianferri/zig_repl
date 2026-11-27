# STI -- Set Interrupt Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-674.

## Description

> In most cases, STI sets the interrupt flag (IF) in the EFLAGS register. This allows the processor
> to respond to maskable hardware interrupts.

## Flags affected

> Either the IF flag or the VIF flag is set to 1. Other flags are unaffected.
