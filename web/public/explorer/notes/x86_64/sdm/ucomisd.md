# UCOMISD -- Unordered Compare Scalar Double Precision Floating-Point Values and Set EFLAGS

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-733.

## Description

> Performs an unordered compare of the double precision floating-point values in the low quadwords
> of operand 1 (first operand) and operand 2 (second operand), and sets the ZF, PF, and CF flags in
> the EFLAGS register according to the result (unordered, greater than, less than, or equal). The
> OF, SF, and AF flags in the EFLAGS register are set to 0. The unordered result is returned if
> either source operand is a NaN (QNaN or SNaN).
