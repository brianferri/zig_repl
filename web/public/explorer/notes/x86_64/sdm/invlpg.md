# INVLPG -- Invalidate TLB Entries

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-485.

## Description

> Invalidates any translation lookaside buffer (TLB) entries specified with the source operand. The
> source operand is a memory address. The processor determines the page that contains that address
> and flushes all TLB entries for that page.

## Flags affected

> None.
