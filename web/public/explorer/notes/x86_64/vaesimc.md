# `vaesimc` -- **V**EX-Encoded Perform the **AES** **I**nv**M**ix**C**olumn Transformation

[AESIMC -- Perform the AES InvMixColumn Transformation](sdm/aesimc.md)

## Opcodes

| Opcode                      | Instruction               | CPUID                  | Description                                                                                                 |
| --------------------------- | ------------------------- | ---------------------- | ----------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG DB /r` | `VAESIMC xmm1, xmm2/m128` | Both AES and AVX flags | Perform the InvMixColumn transformation on a 128-bit round key from xmm2/m128 and store the result in xmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`aesimc`](aesimc.md) -- the legacy form.
- [`vaesdec`](vaesdec.md) -- decrypts with the round keys this transforms.
- [`vaeskeygenassist`](vaeskeygenassist.md) -- assists in round key generation.
