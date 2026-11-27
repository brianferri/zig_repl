# PCLMULQDQ -- Carry-Less Multiplication Quadword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-242.

## Description

> Performs packed carry-less multiplication of quadword pairs. XMM versions perform a single
> multiply of a pair of quadwords. YMM versions perform two packed multiplies of pairs of
> quadwords. ZMM versions perform four packed multiplies of pairs of quadwords. Bits 4 and 0 are
> used to select which 64-bit half of each operand to use according to Table 4-14, other bits of
> the immediate byte are ignored.
