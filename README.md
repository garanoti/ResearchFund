# ResearchFund

A decentralized voting system smart contract for research funding allocation decisions on the Stacks blockchain. This contract enables researchers to submit funding proposals and allows stakeholders to vote on funding allocation in a transparent and democratic manner.

## Features

- **Decentralized Proposal System**: Researchers can submit funding proposals with detailed descriptions
- **Weighted Voting System**: Stakeholders vote with assigned voting power for fair representation
- **Transparent Fund Management**: Public tracking of total fund balance and allocation
- **Time-bound Voting**: Each proposal has a defined voting period (7 days)
- **Automatic Execution**: Approved proposals automatically transfer funds to researchers
- **Anti-double Voting**: Prevents users from voting multiple times on the same proposal
- **Proposal Status Tracking**: Real-time status updates (active, approved, rejected, executed)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Voting Duration**: 1008 blocks (~7 days, assuming 10-minute blocks)
- **Contract Version**: 1.0.0

## Project Structure

```
ResearchFund/
├── README.md
├── ResearchFund_contract/
│   ├── Clarinet.toml          # Project configuration
│   ├── package.json           # Test dependencies
│   ├── contracts/
│   │   └── ResearchFund.clar  # Main smart contract
│   ├── tests/
│   │   └── ResearchFund.test.ts # Unit tests
│   └── settings/
│       ├── Devnet.toml        # Development network settings
│       ├── Testnet.toml       # Testnet settings
│       └── Mainnet.toml       # Mainnet settings
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16+) - For running tests

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ResearchFund
```

2. Install dependencies:
```bash
cd ResearchFund_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Start development environment:
```bash
clarinet console
```

## Usage Examples

### 1. Initialize Voting Power (Contract Owner Only)

```clarity
(contract-call? .ResearchFund set-voter-power 'SP1ABCDEF... u100)
```

### 2. Add Funds to Research Pool

```clarity
(contract-call? .ResearchFund add-funds u1000000) ;; Add 1 STX (in microSTX)
```

### 3. Submit Research Proposal

```clarity
(contract-call? .ResearchFund submit-proposal 
  "AI Safety Research" 
  "Investigating alignment mechanisms for advanced AI systems to ensure safe deployment"
  u500000) ;; Request 0.5 STX
```

### 4. Vote on Proposal

```clarity
;; Vote YES on proposal #1
(contract-call? .ResearchFund vote-on-proposal u1 true)

;; Vote NO on proposal #1  
(contract-call? .ResearchFund vote-on-proposal u1 false)
```

### 5. Finalize Proposal

```clarity
(contract-call? .ResearchFund finalize-proposal u1)
```

### 6. Query Functions

```clarity
;; Get proposal details
(contract-call? .ResearchFund get-proposal u1)

;; Check voter power
(contract-call? .ResearchFund get-voter-power 'SP1ABCDEF...)

;; Check if voting is active
(contract-call? .ResearchFund is-voting-active u1)

;; Get fund balance
(contract-call? .ResearchFund get-fund-balance)
```

## Contract Functions Documentation

### Public Functions

| Function | Parameters | Description | Returns |
|----------|------------|-------------|---------|
| `set-voter-power` | `voter: principal, power: uint` | Set voting power for a voter (owner only) | `(response bool uint)` |
| `add-funds` | `amount: uint` | Add STX to the research fund | `(response uint uint)` |
| `submit-proposal` | `title, description, funding-requested` | Submit new research proposal | `(response uint uint)` |
| `vote-on-proposal` | `proposal-id: uint, vote-yes: bool` | Vote on active proposal | `(response bool uint)` |
| `finalize-proposal` | `proposal-id: uint` | Execute proposal after voting ends | `(response string-ascii uint)` |

### Read-Only Functions

| Function | Parameters | Description | Returns |
|----------|------------|-------------|---------|
| `get-proposal` | `proposal-id: uint` | Get proposal details | `(optional proposal-data)` |
| `get-voter-power` | `voter: principal` | Get voting power of user | `uint` |
| `get-user-vote` | `proposal-id, voter` | Get user's vote on proposal | `(optional vote-data)` |
| `get-proposal-counter` | - | Get total number of proposals | `uint` |
| `get-fund-balance` | - | Get current fund balance | `uint` |
| `is-voting-active` | `proposal-id: uint` | Check if voting is active | `bool` |

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR-NOT-AUTHORIZED` | User not authorized for action |
| u101 | `ERR-PROPOSAL-NOT-FOUND` | Proposal ID doesn't exist |
| u102 | `ERR-VOTING-ENDED` | Voting period has ended |
| u103 | `ERR-ALREADY-VOTED` | User already voted on proposal |
| u104 | `ERR-INVALID-AMOUNT` | Invalid amount specified |
| u105 | `ERR-INSUFFICIENT-BALANCE` | Insufficient fund balance |
| u106 | `ERR-PROPOSAL-ALREADY-EXISTS` | Proposal already exists |
| u107 | `ERR-VOTING-NOT-ENDED` | Voting period hasn't ended |

## Deployment Guide

### Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .ResearchFund get-fund-balance) ;; Test deployment
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

⚠️ **WARNING**: Ensure thorough testing before mainnet deployment

1. Configure mainnet settings in `settings/Mainnet.toml`  
2. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

## Security Considerations

### Implemented Security Measures

- ✅ **Owner Authorization**: Only contract owner can set voting power
- ✅ **Double-voting Prevention**: Users cannot vote twice on same proposal
- ✅ **Time-bound Voting**: Proposals have fixed voting windows
- ✅ **Balance Validation**: Prevents over-allocation of funds
- ✅ **Input Validation**: Validates amounts and proposal existence

### Security Best Practices

- **Voter Authorization**: Only authorized voters with assigned power can vote
- **Proposal Validation**: All proposals must request valid funding amounts
- **Fund Management**: Funds are held securely in contract until allocation
- **Transparent Execution**: All voting and fund transfers are public
- **Immutable History**: All proposals and votes are permanently recorded

### Potential Considerations

- **Centralization Risk**: Contract owner controls voter authorization
- **Governance**: No mechanism for changing contract owner or governance rules
- **Front-running**: Voting outcomes visible before finalization
- **Economic Attacks**: Large voters could potentially manipulate outcomes

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Run tests: `npm test`
4. Commit changes: `git commit -am 'Add new feature'`
5. Push branch: `git push origin feature/new-feature`
6. Submit pull request

## License

This project is open source. Please check the repository for specific license terms.

## Support

For questions, issues, or contributions, please open an issue on the project repository or contact the development team.