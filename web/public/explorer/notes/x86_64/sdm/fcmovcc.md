# FCMOVcc -- Floating-Point Conditional Move

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-322.

## Description

> Tests the status flags in the EFLAGS register and moves the source operand (second operand) to
> the destination operand (first operand) if the given test condition is true. The condition for
> each mnemonic os given in the Description column above and in Chapter 8 in the Intel(R) 64 and
> IA-32 Architectures Software Developer's Manual, Volume 1. The source operand is always in the
> ST(i) register and the destination operand is always ST(0).

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred.

> C0, C2, C3 -- Undefined.

## Integer flags affected

> None.
