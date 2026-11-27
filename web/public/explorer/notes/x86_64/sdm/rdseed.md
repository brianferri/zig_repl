# RDSEED -- Read Random SEED

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-556.

## Description

> Loads a hardware generated random value and store it in the destination register. The random
> value is generated from an Enhanced NRBG (Non Deterministic Random Bit Generator) that is
> compliant to NIST SP800-90B and NIST SP800-90C in the XOR construction mode. The size of the
> random value is determined by the destination register size and operating mode. The Carry Flag
> indicates whether a random value is available at the time the instruction is executed. CF=1
> indicates that the data in the destination is valid. Otherwise CF=0 and the data in the
> destination operand will be returned as zeros for the specified width. All other flags are
> forced to 0 in either situation. Software must check the state of CF=1 for determining if a
> valid random seed value has been returned, otherwise it is expected to loop and retry execution
> of RDSEED (see Section 1.2).

## Flags affected

> The CF flag is set according to the result (see the "Operation" section above). The OF, SF, ZF,
> AF, and PF flags are set to 0.
