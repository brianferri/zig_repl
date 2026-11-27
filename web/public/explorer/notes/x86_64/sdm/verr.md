# VERR/VERW -- Verify a Segment for Reading or Writing

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-162.

## Description

> Verifies whether the code or data segment specified with the source operand is readable (VERR)
> or writable (VERW) from the current privilege level (CPL). The source operand is a 16-bit register
> or a memory location that contains the segment selector for the segment to be verified. If the
> segment is accessible and readable (VERR) or writable (VERW), the ZF flag is set; otherwise, the
> ZF flag is cleared. Code segments are never verified as writable. This check cannot be performed
> on system segments.

## Flags affected

> The ZF flag is set to 1 if the segment is accessible and readable (VERR) or writable (VERW);
> otherwise, it is set to 0.
