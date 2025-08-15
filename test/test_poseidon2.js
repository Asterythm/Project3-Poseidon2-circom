const snarkjs = require("snarkjs");
const fs = require("fs").promises;

async function run() {
    try {
        // Load input
        const input = JSON.parse(await fs.readFile("input.json"));

        // Compute witness
        console.log("Computing witness...");
        const { proof, publicSignals } = await snarkjs.groth16.fullProve(
            input,
            "poseidon2_js/poseidon2.wasm",
            "poseidon2_0001.zkey"
        );

        // Save proof and public inputs
        await fs.writeFile("proof.json", JSON.stringify(proof, null, 2));
        await fs.writeFile("public.json", JSON.stringify(publicSignals, null, 2));
        console.log("Proof and public inputs saved.");

        // Verify proof
        const vKey = JSON.parse(await fs.readFile("verification_key.json"));
        const verified = await snarkjs.groth16.verify(vKey, publicSignals, proof);
        console.log("Verification result:", verified);
    } catch (error) {
        console.error("Error:", error);
    }
}

run();