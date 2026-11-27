# ANDN -- Logical AND NOT

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-62.

## Description

> Performs a bitwise logical AND of inverted second operand (the first source operand) with the
> third operand (the second source operand). The result is stored in the first operand (destination
> operand).

## Flags affected

> SF and ZF are updated based on result. OF and CF flags are cleared. AF and PF flags are
> undefined.
