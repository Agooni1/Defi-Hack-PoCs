# DeFi Hack Proof-of-Concepts

This repository contains a collection of proof-of-concept (PoC) projects for several DeFi protocol exploits. The main purpose is for myself to learn and develop skills in solidity and smart contract security.

*Note: Currently, only Balancer has a formal PoC and a detailed README. The others just have informal comments throughout for now.*

## Included PoCs

- **Balancer**
- **Beanstalk**
- **Euler**
- **Nomad**
- **Platypus**
    - Includes the original exploit as well as the 'reverse' exploit that recovered some of the stolen USDC.
    - Refer to `test/Platypus/PlatypusHack` and `test/Platypus/PlatypusReverseHack`.
 
Each folder contains the relevant contracts and test files to reproduce or analyze the exploit.

## Usage

Run `forge test --mp test/<protocol-name>/<ExploitFile>.t.sol`