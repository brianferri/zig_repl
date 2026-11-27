# FISTTP -- Store Integer With Truncation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-350.

## Description

> FISTTP converts the value in ST into a signed integer using truncation (chop) as rounding mode,
> transfers the result to the destination, and pop ST. FISTTP accepts word, short integer, and
> long integer destinations.

## Flags affected

> C1 is cleared; C0, C2, C3 undefined.
