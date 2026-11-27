# ENDBR64 -- Terminate an Indirect Branch in 64-bit Mode

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-288.

## Description

> Terminate an indirect branch in 64 bit mode. This opcode is a NOP when CET indirect branch
> tracking is not enabled, on processors that do not support CET, and outside 64-bit mode.

## Flags affected

> None.
