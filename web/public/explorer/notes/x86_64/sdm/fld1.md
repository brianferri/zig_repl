# FLD1/FLDL2T/FLDL2E/FLDPI/FLDLG2/FLDLN2/FLDZ -- Load Constant

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-354.

## Description

> Push one of seven commonly used constants (in double extended-precision floating-point format)
> onto the FPU register stack. The constants that can be loaded with these instructions include
> +1.0, +0.0, log2 10, log2 e, pi, log10 2, and loge 2. For each constant, an internal 66-bit
> constant is rounded (as specified by the RC field in the FPU control word) to double
> extended-precision floating-point format. The inexact-result exception (#P) is not generated as a
> result of the rounding, nor is the C1 flag set in the x87 FPU status word if the value is rounded
> up.

## FPU flags affected

> C1 -- Set to 1 if stack overflow occurred; otherwise, set to 0.

> C0, C2, C3 -- Undefined.
