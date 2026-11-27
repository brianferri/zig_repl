# LLDT -- Load Local Descriptor Table Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-558.

## Description

> Loads the source operand into the segment selector field of the local descriptor table register
> (LDTR). The source operand (a general-purpose register or a memory location) contains a segment
> selector that references an LDT descriptor in the global descriptor table (GDT) that in turn
> references a local descriptor table (LDT). The instruction loads LDTR with the segment limit and
> base address for the LDT from the LDT descriptor. The segment registers DS, ES, SS, FS, GS, and
> CS are not affected by this instruction, nor is the LDTR field in the task state segment (TSS)
> for the current task.

## Flags affected

> None.
