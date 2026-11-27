# ENDBR32 -- Terminate an Indirect Branch in 32-bit and Compatibility Mode

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-287.

## Description

> Terminate an indirect branch in 32 bit and compatibility mode. This opcode is a NOP when CET
> indirect branch tracking is not enabled, on processors that do not support CET, and in 64-bit
> mode.

## Flags affected

> None.
