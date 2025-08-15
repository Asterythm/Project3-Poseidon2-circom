# SageMath script to generate Poseidon2 round constants and MDS matrix
# Requires SageMath (e.g., sage -python generate_constants.py)
from sage.all import GF, matrix

# Parameters for Poseidon2 (n=256, t=3, d=5)
p = 2^256 - 2^32 * 351 + 1  # Example prime for BN254 field; adjust as needed
t = 3
R_f = 4
R_p = 4
total_rounds = R_f + R_p

# Define finite field
F = GF(p)

# Generate round constants (simplified; use Poseidon2 paper's methodology)
round_constants = []
for r in range(total_rounds):
    round_row = []
    for i in range(t):
        # Placeholder: use paper's grain-LFSR or similar for actual constants
        round_row.append(F(r * t + i + 1))
    round_constants.append(round_row)

# Generate MDS matrix (Cauchy matrix example; optimize per paper)
mds = matrix(F, t, t)
for i in range(t):
    for j in range(t):
        mds[i, j] = F(1) / F(i + j + 1)

# Output to JSON
import json
output = {
    "roundConstants": [[str(F(x)) for x in row] for row in round_constants],
    "mdsMatrix": [[str(F(x)) for x in row] for row in mds]
}
with open("constants.json", "w") as f:
    json.dump(output, f, indent=4)

print("Constants generated in constants.json")