# `aesimc` -- Perform the **AES** **I**nv**M**ix**C**olumn Transformation

[AESIMC -- Perform the AES InvMixColumn Transformation](sdm/aesimc.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                                                                                 |
| ---------------- | ------------------------ | ----- | ----------------------------------------------------------------------------------------------------------- |
| `66 0F 38 DB /r` | `AESIMC xmm1, xmm2/m128` | AES   | Perform the InvMixColumn transformation on a 128-bit round key from xmm2/m128 and store the result in xmm1. |

The entry notes that it "should be applied to the expanded AES round keys (except for the first
and last round key) in order to prepare them for decryption using the "Equivalent Inverse Cipher"
(defined in FIPS 197)".

## Related

- [`vaesimc`](vaesimc.md) -- the VEX form.
- [`aesdec`](aesdec.md), [`aesdeclast`](aesdeclast.md) -- decrypt with the transformed keys.
- [`aeskeygenassist`](aeskeygenassist.md) -- assists in round key generation.
