# SLDT -- Store Local Descriptor Table Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-657.

## Description

> Stores the segment selector from the local descriptor table register (LDTR) in the destination
> operand. The destination operand can be a general-purpose register or a memory location. The
> segment selector stored with this instruction points to the segment descriptor (located in the
> GDT) for the current LDT. This instruction can only be executed in protected mode.

## Flags affected

> None.
