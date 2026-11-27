# CALL -- Call Procedure

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-121.

## Description

> Saves procedure linking information on the stack and branches to the called procedure specified
> using the target operand. The target operand specifies the address of the first instruction in
> the called procedure. The operand can be an immediate value, a general-purpose register, or a
> memory location.

## Flags affected

> All flags are affected if a task switch occurs; no flags are affected if a task switch does not
> occur.
