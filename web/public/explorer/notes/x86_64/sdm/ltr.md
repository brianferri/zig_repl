# LTR -- Load Task Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-576.

## Description

> Loads the source operand into the segment selector field of the task register (TR). The source
> operand (a general-purpose register or a memory location) contains a segment selector that
> references a TSS descriptor in the global descriptor table (GDT) that in turn references a task
> state segment (TSS). The instruction loads the segment limit and base address for the TSS from
> the TSS descriptor. The TSS is marked busy, but a switch to the corresponding task does not
> occur.

## Flags affected

> None.
