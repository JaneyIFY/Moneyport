# Moneyport

**Cross-chain payment hub on Stacks blockchain**

Moneyport is a decentralized gateway that enables seamless cryptocurrency transfers and payment routing using Bitcoin-backed smart contracts. Create transfer requests, complete transactions, and manage cross-chain flows—all with the security and transparency of the Stacks blockchain.

## 🚀 Features

- **Create Transfers**: Generate transfer requests with volumes, references, and deadlines
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security foundation
- **Instant Completion**: Fast transaction processing with smart contract automation
- **Source Assignment**: Optional source specification for directed transfers
- **Transfer Tracking**: Monitor pending, complete, and aborted transfers in real-time
- **Deadline Management**: Automatic enforcement with revision capabilities
- **Abort Support**: Destinations can abort outstanding transfers as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain operations

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/JaneyIFY/moneyport.git
cd moneyport

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `create-transfer`
Create a new transfer request with specified parameters.

```clarity
(contract-call? .moneyport create-transfer 
  u15000000  ;; volume in microSTX (15 STX = 15,000,000 microSTX)
  "Bridge transfer - BTC to STX"  ;; reference
  u6000  ;; deadline (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional source
```

#### `complete-transfer`
Complete a pending transfer by transferring STX to the destination.

```clarity
(contract-call? .moneyport complete-transfer u1)  ;; transfer-id
```

#### `abort-transfer`
Abort a pending transfer (destination only).

```clarity
(contract-call? .moneyport abort-transfer u1)  ;; transfer-id
```

#### `revise-deadline`
Revise the deadline of a pending transfer (destination only).

```clarity
(contract-call? .moneyport revise-deadline u1 u6500)  ;; transfer-id, new-deadline
```

### Read-Only Functions

#### `fetch-transfer`
Retrieve complete transfer information by ID.

```clarity
(contract-call? .moneyport fetch-transfer u1)
```

#### `is-complete`
Check completion status of a transfer.

```clarity
(contract-call? .moneyport is-complete u1)
```

#### `is-stale`
Verify if a transfer has passed its deadline.

```clarity
(contract-call? .moneyport is-stale u1)
```

## 🏗️ Architecture

Moneyport is structured around three core layers:

1. **Smart Contract Core** (`moneyport.clar`) - On-chain transfer logic and state management
2. **Web Interface** (Coming Soon) - User-friendly dashboard for transfer management
3. **Backend Services** (Coming Soon) - Notification system and analytics platform

### Data Model

Each transfer request contains:
- Destination address (principal)
- Optional source address (principal)
- Volume in microSTX (uint)
- Transfer reference (string)
- Status (pending/complete/aborted)
- Creation timestamp
- Deadline
- Completion details (timestamp, completer)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Cross-Chain Bridges**: Facilitate asset transfers between blockchains
- **Payment Gateways**: Process merchant payment routing
- **Liquidity Pools**: Manage liquidity transfer operations
- **Exchange Settlements**: Handle exchange withdrawal requests
- **Remittance Services**: Enable international money transfers
- **Interchain Swaps**: Coordinate atomic swap operations
- **DeFi Protocols**: Support decentralized finance transfers
- **Wallet Integrations**: Power wallet-to-wallet transfers

## 🔐 Security

- Smart contract automation eliminates transfer intermediaries
- Atomic STX transfers ensure secure fund movement
- Authorization controls restrict transfer modifications
- Deadline enforcement prevents processing of stale transfers
- Immutable blockchain audit trail for all transactions
- Non-custodial architecture—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] Modern web dashboard for transfer management
- [ ] Real-time notifications for transfer events
- [ ] Multi-token support beyond STX
- [ ] Multi-currency display and conversion
- [ ] sBTC integration for native Bitcoin transfers
- [ ] Mobile applications (iOS and Android)
- [ ] API for exchange and wallet integrations
- [ ] Automated routing algorithms
- [ ] Advanced analytics and reporting dashboard
- [ ] Batch transfer processing
- [ ] Cross-chain bridge connectors
- [ ] Multi-signature transfer approval
- [ ] Conditional transfer execution
