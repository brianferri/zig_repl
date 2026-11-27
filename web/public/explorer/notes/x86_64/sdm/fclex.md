# FCLEX/FNCLEX -- Clear Exceptions

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-320.

## Description

> Clears the floating-point exception flags (PE, UE, OE, ZE, DE, and IE), the exception summary
> status flag (ES), the stack fault flag (SF), and the busy flag (B) in the FPU status word. The
> FCLEX instruction checks for and handles any pending unmasked floating-point exceptions before
> clearing the exception flags; the FNCLEX instruction does not.

## FPU flags affected

> The PE, UE, OE, ZE, DE, IE, ES, SF, and B flags in the FPU status word are cleared. The C0, C1,
> C2, and C3 flags are undefined.
