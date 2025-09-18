# Aptos Scavenger Hunt Smart Contract

A simple blockchain-based scavenger hunt game built on the Aptos network using Move programming language.

## Overview

This smart contract allows users to create cryptographic scavenger hunts where:

- Hunt creators can post clues with cryptocurrency rewards
- Participants solve puzzles to win APT tokens
- Solutions are verified using cryptographic hashes
- Winners receive automatic prize payouts

## Features

- **Decentralized Hunt Creation**: Anyone can create a scavenger hunt
- **Cryptographic Verification**: Solutions verified via hash comparison
- **Prize Escrow**: Secure prize handling with proper fund management
- **Winner Tracking**: Records successful solvers for each hunt
- **Active Status Management**: Prevents double-claiming of prizes

## Contract Functions

### 1. `create_hunt`

Creates a new scavenger hunt with a clue and prize.

**Parameters:**

- `creator: &signer` - The hunt creator's account
- `clue_hash: vector<u8>` - Cryptographic hash of the solution
- `prize_amount: u64` - Amount of APT tokens as reward

**Usage:**

```move
create_hunt(creator_account, hash_of_solution, 1000000); // 0.01 APT
```

### 2. `submit_solution`

Allows participants to submit their solution and claim the prize.

**Parameters:**

- `solver: &signer` - The solver's account
- `hunt_creator: &signer` - The hunt creator's account (required for payout)
- `hunt_id: u64` - Unique identifier of the hunt
- `solution: vector<u8>` - The proposed solution

**Usage:**

```move
submit_solution(solver_account, creator_account, 0, solution_bytes);
```

## Data Structures

### Hunt

```move
struct Hunt has store {
    creator: address,        // Hunt creator's address
    clue_hash: vector<u8>,  // Hash of the correct solution
    prize_amount: u64,      // Prize in micro-APT
    is_active: bool,        // Whether hunt is still solvable
    winner: address,        // Address of the winner (if solved)
}
```

### HuntStore

```move
struct HuntStore has key {
    hunts: SimpleMap<u64, Hunt>,  // Mapping of hunt ID to hunt data
    next_hunt_id: u64,            // Counter for unique hunt IDs
    prize_pool: u64,              // Total escrowed prize money
}
```

## Setup and Deployment

### Prerequisites

- Aptos CLI installed
- Aptos account with sufficient APT for gas fees
- Basic understanding of Move programming language

### Installation

1. **Clone and setup project:**

```bash
mkdir aptos_scavenger_hunt
cd aptos_scavenger_hunt
aptos move init --name ScavengerHunt
```

2. **Create the contract file:**

```bash
# Copy the contract code to sources/project.move
```

3. **Update Move.toml:**

```toml
[package]
name = "ScavengerHunt"
version = "1.0.0"
authors = []

[addresses]
scavenger_hunt = "_"

[dev-addresses]

[dependencies.AptosFramework]
git = "https://github.com/aptos-labs/aptos-framework.git"
rev = "mainnet"
subdir = "aptos-framework"

[dev-dependencies]
```

4. **Compile the contract:**

```bash
aptos move compile
```

5. **Deploy to testnet:**

```bash
aptos move publish --named-addresses scavenger_hunt=YOUR_ADDRESS
```

## Usage Examples

### Creating a Hunt

```bash
# Create a hunt with solution "blockchain" (you'll need to hash this first)
aptos move run \
    --function-id YOUR_ADDRESS::hunt::create_hunt \
    --args "hex:HASH_OF_SOLUTION" "u64:1000000"
```

### Solving a Hunt

```bash
# Submit solution "blockchain" to hunt ID 0
aptos move run \
    --function-id YOUR_ADDRESS::hunt::submit_solution \
    --args "address:CREATOR_ADDRESS" "u64:0" "hex:SOLUTION_BYTES"
```

## Security Considerations

- **Hash Preimage**: Keep your solution secret until ready to claim
- **Creator Presence**: Hunt creator must be online to authorize prize payouts
- **Gas Fees**: Both creation and solving require transaction fees
- **Prize Safety**: Prizes are held in the creator's account until claimed

## Error Codes

- `E_NOT_INITIALIZED (1)`: Hunt creator hasn't initialized their store
- `E_HUNT_NOT_FOUND (2)`: Specified hunt ID doesn't exist
- `E_HUNT_NOT_ACTIVE (3)`: Hunt has already been solved
- `E_WRONG_SOLUTION (4)`: Submitted solution is incorrect
- `E_INSUFFICIENT_FUNDS (5)`: Not enough funds for the operation

## Limitations

- Creator must be present to authorize prize payouts
- Solutions are stored as raw bytes (consider using proper hashing)
- No partial solutions or hints system
- Single winner per hunt (first correct solution wins)

## Future Enhancements

- Multi-stage hunts with progressive clues
- Team-based hunt solving
- Time-limited hunts with expiration
- Partial hint systems
- NFT rewards instead of just tokens

Transaction Hash: 0x221fe98c2ce159daf6083deb6452b498c433efa71f9704804e97cfcc3d291123

![transaction](./txn.png)
