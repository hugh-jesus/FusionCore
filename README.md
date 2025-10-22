# FusionCore

Revolutionary energy token tracking fusion reactor progress, breakthrough energy research, and next-gen power technology.

## Overview

FusionCore is a comprehensive Clarity smart contract built on the Stacks blockchain that combines fusion reactor tracking, energy production monitoring, and research milestone recording with a native SIP-010 compatible fungible token. The contract enables transparent tracking of fusion energy progress while rewarding operators and researchers with FUSION tokens.

## Features

- **SIP-010 Fungible Token**: Full implementation of the SIP-010 token standard with FUSION energy tokens
- **Reactor Management**: Register and track multiple fusion reactors with real-time status updates
- **Energy Production Tracking**: Record and verify energy production with automatic token rewards
- **Research Milestones**: Document breakthroughs and achievements with tokenized incentives
- **Operator Authorization**: Role-based access control for reactor operators
- **Transparent Metrics**: Global statistics for total reactors, energy generated, and milestones achieved
- **Token Rewards**: Automated minting of FUSION tokens for energy production and research breakthroughs

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token

### Token Details
- **Name**: FusionCore Energy Token
- **Symbol**: FUSION
- **Decimals**: 6
- **URI**: https://fusioncore.energy/token-metadata.json

### Reward Structure
- **Energy Production**: 1 FUSION token per 1,000 units of energy produced
- **Research Milestone**: 1 FUSION token (1,000,000 micro-units) per milestone

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0+)
- [Node.js](https://nodejs.org/) (v18+)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FusionCore
```

2. Navigate to the contract directory:
```bash
cd FusionCore_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Check contract with Clarinet:
```bash
clarinet check
```

## Usage Examples

### Token Operations

#### Get Token Information
```clarity
;; Get token name
(contract-call? .FusionCore get-name)

;; Get token symbol
(contract-call? .FusionCore get-symbol)

;; Get balance of an account
(contract-call? .FusionCore get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total supply
(contract-call? .FusionCore get-total-supply)
```

#### Transfer Tokens
```clarity
;; Transfer 1000 FUSION tokens (1,000,000,000 micro-units)
(contract-call? .FusionCore transfer u1000000000 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG none)
```

### Reactor Management

#### Register a New Reactor
```clarity
;; Register reactor with ID 1 (contract owner only)
(contract-call? .FusionCore register-reactor u1 "Tokamak-Alpha" 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

#### Update Reactor Status
```clarity
;; Update reactor status with power output and efficiency
(contract-call? .FusionCore update-reactor-status u1 "operational" u50000000 u85)
```

#### Query Reactor Information
```clarity
;; Get reactor details
(contract-call? .FusionCore get-reactor u1)

;; Get total number of reactors
(contract-call? .FusionCore get-total-reactors)
```

### Energy Production

#### Record Energy Production
```clarity
;; Record 5,000,000 units of energy for reactor 1 in period 100
;; This will mint 5,000 FUSION tokens to the reactor operator
(contract-call? .FusionCore record-energy-production u1 u100 u5000000)
```

#### Query Energy Records
```clarity
;; Get energy production record for a specific reactor and period
(contract-call? .FusionCore get-energy-record u1 u100)

;; Get total energy generated across all reactors
(contract-call? .FusionCore get-total-energy-generated)
```

### Research Milestones

#### Record a Milestone
```clarity
;; Record a research breakthrough
(contract-call? .FusionCore record-milestone
    u1
    "First Sustained Plasma"
    "Successfully maintained stable plasma for 100 seconds with net energy gain"
    u1
    u75000000)
```

#### Query Milestones
```clarity
;; Get milestone details
(contract-call? .FusionCore get-milestone u1)

;; Get total milestones
(contract-call? .FusionCore get-total-milestones)
```

### Operator Management

#### Authorize an Operator
```clarity
;; Authorize a new operator (contract owner only)
(contract-call? .FusionCore authorize-operator 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Check if an operator is authorized
(contract-call? .FusionCore is-authorized-operator 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

#### Revoke Operator Authorization
```clarity
;; Revoke operator authorization (contract owner only)
(contract-call? .FusionCore revoke-operator 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### SIP-010 Token Functions

#### Read-Only Functions

**`get-name`**
- Returns: `(response (string-ascii 28) uint)`
- Description: Returns the token name "FusionCore Energy Token"

**`get-symbol`**
- Returns: `(response (string-ascii 6) uint)`
- Description: Returns the token symbol "FUSION"

**`get-decimals`**
- Returns: `(response uint uint)`
- Description: Returns the number of decimals (6)

**`get-balance (account principal)`**
- Parameters: `account` - The principal to query
- Returns: `(response uint uint)`
- Description: Returns the token balance of the specified account

**`get-total-supply`**
- Returns: `(response uint uint)`
- Description: Returns the total supply of FUSION tokens

**`get-token-uri`**
- Returns: `(response (optional uint) uint)`
- Description: Returns the URI for token metadata

#### Public Functions

**`transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))`**
- Parameters:
  - `amount` - Amount of tokens to transfer (in micro-units)
  - `sender` - The sender's principal
  - `recipient` - The recipient's principal
  - `memo` - Optional memo field
- Returns: `(response bool uint)`
- Description: Transfers tokens from sender to recipient
- Errors: `err-not-authorized`, `err-invalid-amount`

**`mint (amount uint) (recipient principal)`**
- Parameters:
  - `amount` - Amount of tokens to mint
  - `recipient` - The recipient's principal
- Returns: `(response bool uint)`
- Description: Mints new FUSION tokens to the recipient
- Authorization: Contract owner or authorized operators only
- Errors: `err-owner-only`, `err-invalid-amount`

### Reactor Management Functions

**`register-reactor (reactor-id uint) (name (string-ascii 50)) (operator principal)`**
- Parameters:
  - `reactor-id` - Unique identifier for the reactor
  - `name` - Name of the reactor
  - `operator` - Principal of the reactor operator
- Returns: `(response uint uint)`
- Description: Registers a new fusion reactor in the system
- Authorization: Contract owner only
- Errors: `err-owner-only`, `err-reactor-exists`

**`update-reactor-status (reactor-id uint) (new-status (string-ascii 20)) (power-output uint) (efficiency uint)`**
- Parameters:
  - `reactor-id` - ID of the reactor to update
  - `new-status` - New status string (initialized, operational, maintenance, shutdown, breakthrough)
  - `power-output` - Current power output in watts
  - `efficiency` - Efficiency percentage (0-100)
- Returns: `(response bool uint)`
- Description: Updates the status and metrics of an existing reactor
- Authorization: Contract owner or reactor operator
- Errors: `err-reactor-not-found`, `err-not-authorized`

**`get-reactor (reactor-id uint)`**
- Parameters: `reactor-id` - ID of the reactor
- Returns: `(response (optional reactor-data) uint)`
- Description: Retrieves detailed information about a reactor

**`get-total-reactors`**
- Returns: `(response uint uint)`
- Description: Returns the total number of registered reactors

### Energy Production Functions

**`record-energy-production (reactor-id uint) (period uint) (energy-produced uint)`**
- Parameters:
  - `reactor-id` - ID of the reactor
  - `period` - Time period identifier
  - `energy-produced` - Amount of energy produced in units
- Returns: `(response uint uint)`
- Description: Records energy production and mints reward tokens to the operator
- Authorization: Contract owner or reactor operator
- Reward: 1 FUSION token per 1,000 units of energy
- Errors: `err-reactor-not-found`, `err-not-authorized`

**`get-energy-record (reactor-id uint) (period uint)`**
- Parameters:
  - `reactor-id` - ID of the reactor
  - `period` - Time period identifier
- Returns: `(response (optional energy-record) uint)`
- Description: Retrieves energy production record for a specific reactor and period

**`get-total-energy-generated`**
- Returns: `(response uint uint)`
- Description: Returns the cumulative energy generated across all reactors

### Research Milestone Functions

**`record-milestone (milestone-id uint) (title (string-ascii 100)) (description (string-ascii 500)) (reactor-id uint) (energy-breakthrough uint)`**
- Parameters:
  - `milestone-id` - Unique identifier for the milestone
  - `title` - Title of the milestone (max 100 characters)
  - `description` - Detailed description (max 500 characters)
  - `reactor-id` - Associated reactor ID
  - `energy-breakthrough` - Breakthrough energy value
- Returns: `(response uint uint)`
- Description: Records a research milestone and mints reward tokens
- Authorization: Contract owner or reactor operator
- Reward: 1 FUSION token (1,000,000 micro-units)
- Errors: `err-reactor-not-found`, `err-not-authorized`

**`get-milestone (milestone-id uint)`**
- Parameters: `milestone-id` - ID of the milestone
- Returns: `(response (optional milestone-data) uint)`
- Description: Retrieves information about a specific milestone

**`get-total-milestones`**
- Returns: `(response uint uint)`
- Description: Returns the total number of recorded milestones

### Operator Management Functions

**`authorize-operator (operator principal)`**
- Parameters: `operator` - Principal to authorize
- Returns: `(response bool uint)`
- Description: Grants operator privileges to a principal
- Authorization: Contract owner only
- Errors: `err-owner-only`

**`revoke-operator (operator principal)`**
- Parameters: `operator` - Principal to revoke
- Returns: `(response bool uint)`
- Description: Revokes operator privileges from a principal
- Authorization: Contract owner only
- Errors: `err-owner-only`

**`is-authorized-operator (operator principal)`**
- Parameters: `operator` - Principal to check
- Returns: `bool`
- Description: Checks if a principal has operator authorization

**`get-contract-owner`**
- Returns: `(response principal uint)`
- Description: Returns the contract owner's principal

## Deployment Guide

### Local Development (Clarinet)

1. Create a deployment plan in `deployments/default.devnet-plan.yaml`:
```yaml
---
id: 0
name: FusionCore deployment
network: devnet
stacks-node: "http://localhost:20443"
bitcoin-node: "http://devnet:devnet@localhost:18443"
plan:
  batches:
    - id: 0
      transactions:
        - contract-publish:
            contract-name: FusionCore
            expected-sender: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
            cost: 100000
            path: contracts/FusionCore.clar
            clarity-version: 3
```

2. Start Clarinet console:
```bash
clarinet console
```

3. Deploy in console:
```clarity
(contract-call? .FusionCore get-name)
```

### Testnet Deployment

1. Configure your testnet account in `settings/Testnet.toml`

2. Generate deployment plan:
```bash
clarinet deployment generate --testnet
```

3. Apply deployment:
```bash
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Generate mainnet deployment plan:
```bash
clarinet deployment generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployment apply --mainnet
```

## Testing

The project uses Vitest with Clarinet SDK for testing.

### Run All Tests
```bash
cd FusionCore_contract
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode (Auto-run on changes)
```bash
npm run test:watch
```

### Test Structure
Tests should be placed in the `tests/` directory with `.test.ts` extension.

## Error Codes

The contract uses the following error codes:

- `u100` - `err-owner-only`: Function can only be called by contract owner
- `u101` - `err-not-authorized`: Caller is not authorized for this operation
- `u102` - `err-invalid-amount`: Amount provided is invalid (zero or negative)
- `u103` - `err-reactor-not-found`: Specified reactor ID does not exist
- `u104` - `err-reactor-exists`: Reactor ID already exists
- `u105` - `err-invalid-status`: Invalid reactor status provided
- `u106` - `err-insufficient-balance`: Insufficient token balance

## Security Notes

### Access Control
- Critical functions are protected by owner-only or operator authorization checks
- Reactor operators can only modify their assigned reactors
- Token minting requires owner or operator privileges

### Best Practices
- Always verify reactor existence before operations
- Validate amount parameters to prevent zero-value transactions
- Use authorized operators for distributed reactor management
- Review operator list regularly and revoke unused authorizations

### Audit Considerations
- Contract uses Clarity 3 features and follows SIP-010 standard
- No upgrade mechanism implemented - contract is immutable after deployment
- Energy production rewards are automatically calculated (1:1000 ratio)
- Milestone rewards are fixed at 1 FUSION token per milestone

### Known Limitations
- Reactor IDs must be managed externally to ensure uniqueness
- No built-in mechanism to remove or deactivate reactors
- Energy records are permanent and cannot be modified after verification
- Status validation is implemented but not enforced in update function

## Data Structures

### Reactor
```clarity
{
    name: (string-ascii 50),
    operator: principal,
    status: (string-ascii 20),
    power-output: uint,
    efficiency: uint,
    created-at: uint,
    last-updated: uint
}
```

### Milestone
```clarity
{
    title: (string-ascii 100),
    description: (string-ascii 500),
    reactor-id: uint,
    energy-breakthrough: uint,
    researcher: principal,
    timestamp: uint
}
```

### Energy Record
```clarity
{
    energy-produced: uint,
    timestamp: uint,
    verified: bool
}
```

## Valid Reactor Statuses
- `initialized` - Reactor registered but not yet operational
- `operational` - Reactor is actively producing energy
- `maintenance` - Reactor undergoing maintenance
- `shutdown` - Reactor is shut down
- `breakthrough` - Reactor achieved a significant milestone

## Contributing

Contributions are welcome! Please ensure:
- All tests pass before submitting
- Code follows Clarity best practices
- Functions are properly documented
- Security implications are considered

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Resources

- [Clarity Language Reference](https://docs.stacks.co/docs/clarity/)
- [SIP-010 Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks Blockchain](https://www.stacks.co/)
