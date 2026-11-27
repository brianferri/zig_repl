# FCOMI/FCOMIP/FUCOMI/FUCOMIP -- Compare Floating-Point Values and Set EFLAGS

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-327.

## Description

> Performs an unordered comparison of the contents of registers ST(0) and ST(i) and sets the status
> flags ZF, PF, and CF in the EFLAGS register according to the results (see the table below). The
> sign of zero is ignored for comparisons, so that -0.0 is equal to +0.0.

## FPU flags affected

> C1 -- Set to 0.

> C0, C2, C3 -- Not affected.
