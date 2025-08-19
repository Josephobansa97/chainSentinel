# ChainSentinel Smart Contract

## Overview
ChainSentinel is a decentralized oracle management system built on the Stacks blockchain that ensures reliable price feeds through a reputation-based validation mechanism.

## Features

### 🔒 Oracle Management
- **Reputation System**: Tracks oracle reliability with scores (0-100)
- **Collateral Requirements**: Oracles must deposit STX as security
- **Weighted Consensus**: Uses weighted median for price aggregation
- **Historical Data**: Maintains searchable price history by round

### 💡 Key Components

#### Oracle Participation
- Minimum oracle threshold enforced
- Collateral deposit requirement
- Reputation scoring based on accuracy
- STX-based rewards and penalties

#### Price Feed Mechanism
- Multi-chain and DEX support
- Price staleness checks
- Maximum deviation controls
- Confidence scoring

### 🛠 Technical Architecture

#### Constants
```clarity
REWARD_PER_SUBMISSION: 0.1 STX
SLASH_PENALTY: 0.2 STX
min-oracle-count: 3 (configurable)
```

#### Data Storage
- `oracle-deposits`: Tracks collateral deposits
- `authorized-oracles`: Stores reputation scores
- `historical-prices`: Archives price data by round

## 📋 Functions

### Administrative
- `set-parameters`: Owner-only configuration
- `advance-round`: Progress to next price round

### Oracle Operations
- `deposit-collateral`: Submit required stake
- `adjust-reputation`: Update oracle reliability score
- `calculate-weighted-median`: Aggregate price submissions

### Query Functions
- `get-historical-price`: Retrieve historical price data

## 🔐 Security Features

1. Owner-only administrative controls
2. Minimum collateral requirements
3. Reputation-based slashing mechanism
4. Price deviation limits
5. Staleness checks

## ⚙️ Configuration

Default parameters:
- Minimum Oracle Count: 3
- Accuracy Thresholds:
  - High Performance: >95% (reputation increase)
  - Acceptable: 80-95% (maintain reputation)
  - Poor Performance: <80% (reputation decrease)


---
For more information or support, please open an issue or contact the development team.
