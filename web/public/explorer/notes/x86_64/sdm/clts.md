# CLTS -- Clear Task-Switched Flag in CR0

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-152.

## Description

> Clears the task-switched (TS) flag in the CR0 register. This instruction is intended for use in
> operating-system procedures. It is a privileged instruction that can only be executed at a CPL of
> 0. It is allowed to be executed in real-address mode to allow initialization for protected mode.

## Flags affected

> The TS flag in CR0 register is cleared.
