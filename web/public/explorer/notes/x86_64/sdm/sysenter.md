# SYSENTER -- Fast System Call

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-702.

## Description

> SYSENTER invokes an OS system-call handler at privilege level 0. Its operation depends on whether
> FRED transitions are enabled.

## Flags affected

> VM, IF (see Operation above).
