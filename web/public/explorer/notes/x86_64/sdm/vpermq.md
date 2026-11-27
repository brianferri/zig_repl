# VPERMQ -- Qwords Element Permutation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-529.

## Description

> The imm8 version: Copies quadwords from the source operand (the second operand) to the
> destination operand (the first operand) according to the indices specified by the immediate
> operand (the third operand). Each two-bit value in the immediate byte selects a qword element in
> the source operand.
