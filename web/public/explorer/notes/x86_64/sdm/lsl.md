# LSL -- Load Segment Limit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-573.

## Description

> Loads the segment limit from the segment descriptor (see below) specified with the second operand
> (source operand) into the first operand (destination operand) and sets the ZF flag in the EFLAGS
> register. The source operand (which can be a register or a memory location) contains the segment
> selector for the segment descriptor being accessed. If the source operand is a memory address,
> only 16 bits of data are accessed. The destination operand is a general-purpose register.

## Flags affected

> The ZF flag is set to 1 if the segment limit is loaded successfully; otherwise, it is set to 0.
> The CF, OF, SF, AF, and PF flags are not modified.
