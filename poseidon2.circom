pragma circom 2.1.5;

// Poseidon2 permutation for t=3, d=5, n=256 (field size)
template Poseidon2(t) {
    signal input in[t]; // Private input: preimage
    signal output out;  // Public output: hash value

    // Parameters from Poseidon2 paper, Table 1 for (n,t,d)=(256,3,5)
    var R_f = 4; // Full rounds (external)
    var R_p = 4; // Partial rounds (internal)
    var d = 5;   // S-box degree (x^5)
    var t = 3;   // Number of state elements

    // Round constants (generated externally, e.g., via SageMath)
    // These are placeholder values for BN254 field; replace with actual values
    var roundConstants[12][3] = [
        [1, 2, 3], [4, 5, 6], [7, 8, 9], [10, 11, 12], // First R_f/2
        [13, 14, 15], [16, 17, 18], [19, 20, 21], [22, 23, 24], // R_p
        [25, 26, 27], [28, 29, 30], [31, 32, 33], [34, 35, 36]  // Last R_f/2
    ];

    // MDS matrix for t=3 (optimized for Poseidon2; placeholder here)
    var mds[3][3] = [
        [2, 1, 1],
        [1, 2, 1],
        [1, 1, 2]
    ];

    // Initialize state
    signal state[t][R_f + R_p + 1];
    for (var i = 0; i < t; i++) {
        state[i][0] <== in[i];
    }

    // Poseidon2 permutation: R_f/2 full rounds, R_p partial rounds, R_f/2 full rounds
    var round = 0;

    // First R_f/2 full rounds
    for (var r = 0; r < R_f/2; r++) {
        // Add round constants
        for (var i = 0; i < t; i++) {
            state[i][round + 1] <== state[i][round] + roundConstants[round][i];
        }
        // S-box: x^5
        for (var i = 0; i < t; i++) {
            state[i][round + 1] <== state[i][round + 1] * state[i][round + 1] * state[i][round + 1] * state[i][round + 1] * state[i][round + 1];
        }
        // Mix: MDS matrix multiplication
        signal temp[t];
        for (var i = 0; i < t; i++) {
            temp[i] <== 0;
            for (var j = 0; j < t; j++) {
                temp[i] <== temp[i] + mds[i][j] * state[j][round + 1];
            }
            state[i][round + 2] <== temp[i];
        }
        round += 2;
    }

    // R_p partial rounds (apply S-box only to first state element)
    for (var r = 0; r < R_p; r++) {
        // Add round constants
        for (var i = 0; i < t; i++) {
            state[i][round + 1] <== state[i][round] + roundConstants[round][i];
        }
        // S-box: x^5 only on state[0]
        state[0][round + 1] <== state[0][round + 1] * state[0][round + 1] * state[0][round + 1] * state[0][round + 1] * state[0][round + 1];
        for (var i = 1; i < t; i++) {
            state[i][round + 1] <== state[i][round + 1];
        }
        // Mix: MDS matrix multiplication
        for (var i = 0; i < t; i++) {
            temp[i] <== 0;
            for (var j = 0; j < t; j++) {
                temp[i] <== temp[i] + mds[i][j] * state[j][round + 1];
            }
            state[i][round + 2] <== temp[i];
        }
        round += 2;
    }

    // Last R_f/2 full rounds
    for (var r = 0; r < R_f/2; r++) {
        // Add round constants
        for (var i = 0; i < t; i++) {
            state[i][round + 1] <== state[i][round] + roundConstants[round][i];
        }
        // S-box: x^5
        for (var i = 0; i < t; i++) {
            state[i][round + 1] <== state[i][round + 1] * state[i][round + 1] * state[i][round + 1] * state[i][round + 1] * state[i][round + 1];
        }
        // Mix: MDS matrix multiplication
        for (var i = 0; i < t; i++) {
            temp[i] <== 0;
            for (var j = 0; j < t; j++) {
                temp[i] <== temp[i] + mds[i][j] * state[j][round + 1];
            }
            state[i][round + 2] <== temp[i];
        }
        round += 2;
    }

    // Output the first state element as the hash
    out <== state[0][round];
}

// Main circuit for Groth16 proof
template Main() {
    signal input preimage[3]; // Private input: preimage (t=3)
    signal input hash;        // Public input: Poseidon2 hash
    signal output out;

    component poseidon2 = Poseidon2(3);
    for (var i = 0; i < 3; i++) {
        poseidon2.in[i] <== preimage[i];
    }
    poseidon2.out ==> out;
    out === hash; // Enforce that computed hash matches public input
}

component main {public [hash]} = Main();