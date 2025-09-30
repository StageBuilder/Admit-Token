# 🎫 StageChain - Decentralized Event Ticketing Platform

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.20-blue)](https://docs.soliditylang.org/)
[![OpenZeppelin](https://img.shields.io/badge/OpenZeppelin-v5.x-blue)](https://openzeppelin.com/)
[![ADMIT Token](https://img.shields.io/badge/Token-ADMIT-purple)](https://sepolia.etherscan.io/)

## ADMIT Token

The ADMIT token (ERC-20) serves as the native utility and payment token within the StageChain platform.

### Token Economics

| Metric | Value |
|--------|-------|
| **Token Name** | Admit |
| **Symbol** | ADMIT |
| **Initial Supply** | 200,000,000 ADMIT |
| **Maximum Supply** | 322,021,983 ADMIT |
| **Decimals** | 18 |
| **Token Standard** | ERC-20 (Upgradeable) |

### Supply Schedule

The ADMIT token features a controlled 10-year inflation schedule with decreasing emission rates:

| Year | Annual Inflation | New Tokens | Cumulative Supply |
|------|-----------------|------------|-------------------|
| 1 | 10.00% | 20,000,000 | 220,000,000 |
| 2 | 8.27% | 18,194,000 | 238,194,000 |
| 3 | 6.85% | 16,300,470 | 254,494,470 |
| 4 | 5.66% | 14,401,210 | 268,895,680 |
| 5 | 4.68% | 12,585,268 | 281,480,948 |
| 6 | 3.86% | 10,866,383 | 292,347,331 |
| 7 | 3.19% | 9,325,274 | 301,672,605 |
| 8 | 2.63% | 7,934,990 | 309,607,595 |
| 9 | 2.17% | 6,720,483 | 316,328,078 |
| 10 | 1.80% | 5,693,905 | 322,021,983 |

### Token Features

-  **Deflationary Mechanism**: Permanent burn function for supply reduction
-  **Upgradeable**: UUPS proxy pattern for future enhancements
-  **Pausable**: Emergency pause mechanism for security
-  **Time-Locked Minting**: Annual unlock schedule prevents inflation abuse
-  **Owner Controlled**: Secure multi-sig governance

### Smart Contract Components

- **ADMIT Token Contract**: Native platform currency (ERC-20)
- **NFT Ticket Contract**: Event tickets as NFTs (ERC-721)
- **Marketplace Contract**: Secondary market operations
- **Revenue Sharing Contract**: Automated payment distribution
- **Attendance Contract**: Check-in and validation system
- **Vesting Contract**: Token vesting schedules

## 🛠️ Technology Stack

- **Blockchain**: Ethereum 
- **Smart Contracts**: Solidity ^0.8.20
- **Framework**: OpenZeppelin Contracts v5.x
- **Development**: Hardhat, Ethers.js
- **Frontend**: React, Web3.js
- **Backend**: Node.js, Express

## 📦 Installation

### Prerequisites

- Node.js v18+ and npm
- MetaMask wallet
- Git

### Quick Start

```bash
# Clone the repository
git clone https://github.com/stagechain/admit-token-contracts.git
cd admit-token-contracts

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your configuration

# Compile contracts
npx hardhat compile

# Run tests
npx hardhat test

# Deploy to testnet
npx hardhat run scripts/deploy.js --network sepolia
```

## 🧪 Testing

```bash
# Run all tests
npm test

# Run with coverage
npm run coverage

# Run specific test file
npx hardhat test test/AdmitToken.test.js

# Run with gas reporting
REPORT_GAS=true npm test
```

## 🚀 Deployment

### Testnet Deployment (Sepolia)

1. Configure your `.env` file:
```env
PRIVATE_KEY=your_private_key_here
INFURA_API_KEY=your_infura_key_here
ETHERSCAN_API_KEY=your_etherscan_key_here
```

2. Deploy contracts:
```bash
npx hardhat run scripts/deploy.js --network sepolia
```

3. Verify on Etherscan:
```bash
npx hardhat verify --network sepolia DEPLOYED_CONTRACT_ADDRESS
```

### Mainnet Deployment

⚠️ **Warning**: Mainnet deployment requires real ETH. Ensure contracts are audited.

```bash
npx hardhat run scripts/deploy.js --network mainnet
```
