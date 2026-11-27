# HLT -- Halt

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-439.

## Description

> Stops instruction execution and places the processor in a HALT state. An enabled interrupt
> (including NMI and SMI), a debug exception, the BINIT# signal, the INIT# signal, or the RESET#
> signal will resume execution. If an interrupt (including NMI) is used to resume execution after
> a HLT instruction, the saved instruction pointer (CS:EIP) points to the instruction following the
> HLT instruction.

## Flags affected

> None.
