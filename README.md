# Right to Vote DApp

A straightforward on-chain voting application built with Solidity (Hardhat) and a React + Vite frontend.

## Author
**Vansh Bhardwaj**

## Features
- Grant voting rights to addresses (chairperson only)
- View proposals and live vote counts
- Cast votes or delegate to another address
- See the current leader at any time

## Tech Stack
- Solidity (Hardhat)
- TypeScript
- React + Vite
- Ethers.js

## Getting Started

### 1) Install
```bash
pnpm install
cd frontend && pnpm install
```

### 2) Run a local node & deploy
```bash
pnpm hardhat node
pnpm hardhat run scripts/deploy.ts --network localhost
```

### 3) Frontend
```bash
cd frontend
pnpm dev
```

## Contract
`contracts/RightToVote.sol` exposes:
- `giveRightToVote(address)`
- `delegate(address)`
- `vote(uint256)`
- `getAllProposals()`
- `winningProposal()` and `winnerName()`

