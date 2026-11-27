# FPREM1 -- Partial Remainder

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-368.

## Description

> Computes the IEEE remainder obtained from dividing the value in the ST(0) register (the dividend)
> by the value in the ST(1) register (the divisor or modulus), and stores the result in ST(0). The
> remainder represents the following value:
>
> Remainder := ST(0) - (Q * ST(1))

## FPU flags affected

> C0 -- Set to bit 2 (Q2) of the quotient.

> C1 -- Set to 0 if stack underflow occurred; otherwise, set to least significant bit of quotient
> (Q0).

> C2 -- Set to 0 if reduction complete; set to 1 if incomplete.

> C3 -- Set to bit 1 (Q1) of the quotient.
