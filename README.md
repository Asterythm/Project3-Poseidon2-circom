# Poseidon2 哈希算法电路实现

本项目使用 Circom 2.1.5 实现 Poseidon2 哈希算法的零知识证明电路，适用于 Groth16 证明系统。

## 参数

根据 Poseidon2 论文（表 1）中的参数：
- **n = 256**（有限域大小）
- **t = 2**（输入数量）
- **d = 5**（S-box 度数）

## 项目结构

- `circuits/poseidon2.circom`：主电路实现文件
- `test/poseidon2.test.js`：电路测试用例
- `input.json`：用于生成证明的输入文件
- `generate_constants.py`：生成轮常数和 MDS 矩阵的脚本
- `constants.json`：轮常数和 MDS 矩阵数据
- `test_poseidon2.js`：用于生成和验证证明的测试脚本

## 环境设置

1. **安装依赖**：
   ```bash
   npm install
   ```
   确保已安装 `circom` 和 `snarkjs`：
   ```bash
   npm install -g circom snarkjs
   ```
   安装 SageMath 以运行 `generate_constants.py`（例如，使用 Docker 镜像或 `apt-get install sagemath`）。

2. **生成轮常数和 MDS 矩阵**：
   使用 SageMath 运行以下命令生成 `constants.json`：
   ```bash
   sage -python generate_constants.py
   ```
   更新 `poseidon2.circom` 中的轮常数和 MDS 矩阵值（手动复制或修改电路以引用 `constants.json`）。

3. **编译电路**：
   ```bash
   npm run compile
   ```
   示例 `package.json` 脚本：
   ```json
   "compile": "circom circuits/poseidon2.circom --r1cs --wasm"
   ```

4. **运行测试**：
   ```bash
   npm test
   ```
   示例 `package.json` 脚本：
   ```json
   "test": "node test/poseidon2.test.js"
   ```

## 生成 Groth16 证明

1. **下载 Powers of Tau 文件**：
   如果尚未下载，请执行：
   ```bash
   wget https://hermez.s3-eu-west-1.amazonaws.com/powersOfTau28_hez_final_12.ptau -O pot12_final.ptau
   ```

2. **生成证明密钥**：
   ```bash
   npm run setup
   ```
   示例 `package.json` 脚本：
   ```json
   "setup": "snarkjs groth16 setup circuits/poseidon2.r1cs pot12_final.ptau poseidon2_0000.zkey"
   ```

3. **参与仪式**：
   ```bash
   npm run contribute
   ```
   示例 `package.json` 脚本：
   ```json
   "contribute": "snarkjs zkey contribute poseidon2_0000.zkey poseidon2_0001.zkey --name='First contribution' -v"
   ```

4. **导出验证密钥**：
   ```bash
   npm run export-vkey
   ```
   示例 `package.json` 脚本：
   ```json
   "export-vkey": "snarkjs zkey export verificationkey poseidon2_0001.zkey verification_key.json"
   ```

5. **生成证明**：
   使用 `input.json` 生成见证和证明：
   ```bash
   node poseidon2_js/witness_calculator.js --wasm poseidon2_js/poseidon2.wasm --input input.json --wtns witness.wtns
   snarkjs groth16 prove poseidon2_0001.zkey witness.wtns proof.json public.json
   ```

6. **验证证明**：
   使用测试脚本验证：
   ```bash
   node test_poseidon2.js
   ```

## 注意事项

- **轮常数和 MDS 矩阵**：`constants.json` 中的值是示例值。实际使用时，应根据 Poseidon2 论文（https://eprint.iacr.org/2023/323.pdf）提供的 SageMath 脚本生成针对 BN254 有限域的优化值。
- **输入哈希**：`input.json` 中的 `hash` 值需通过 Poseidon2 参考实现（例如论文附带代码）计算，确保与 `preimage` 对应。
- **有限域**：本项目使用 BN254 有限域（p = 2^256 - 2^32 * 351 + 1）。如需使用其他曲线，请调整 `generate_constants.py`。
- **安全性**：生产环境中，需通过多方参与仪式生成安全的 `zkey` 文件，单方贡献仅用于测试。
- **参考资料**：
  - Poseidon2 论文：https://eprint.iacr.org/2023/323.pdf
  - Circom 文档：https://docs.circom.io/
  - SnarkJS 文档：https://github.com/iden3/snarkjs