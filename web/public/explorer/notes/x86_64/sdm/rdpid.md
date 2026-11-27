# RDPID -- Read Processor ID

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-548.

## Description

> Reads the value of the IA32_TSC_AUX MSR (address C0000103H) into the destination register. The
> value of CS.D and operand-size prefixes (66H and REX.W) do not affect the behavior of the RDPID
> instruction.

## Flags affected

> None.
