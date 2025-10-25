# EcoDAO

A decentralized conservation funding protocol built on the Stacks blockchain that enables transparent funding of environmental projects with verifiable impact tracking.

## Overview

EcoDAO is a smart contract platform that connects conservation project creators with funders while ensuring transparency and accountability through blockchain-based environmental impact metrics. The protocol facilitates funding for conservation initiatives and tracks measurable outcomes such as trees planted, carbon offset, wildlife protection, and land restoration.

## Features

- **Project Creation**: Create conservation projects with funding goals and detailed descriptions
- **Decentralized Funding**: Direct peer-to-peer funding without intermediaries
- **Impact Tracking**: Track environmental metrics including trees planted, carbon offset (kg), wildlife protected, and land restored (hectares)
- **Milestone Management**: Set and track project milestones with target funding amounts
- **Verified Metrics**: Authorized verifiers can validate environmental impact claims
- **Contribution Tracking**: Complete transparency of all contributions per user and project
- **Fund Withdrawal**: Secure fund distribution to project creators upon reaching goals
- **Platform Fee System**: Sustainable 2% platform fee (configurable up to 10%)
- **Multi-Status Projects**: Track projects through active, funded, completed, and cancelled states

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Contract Architecture

The EcoDAO contract implements a comprehensive data structure:

- **Projects**: Store project metadata, funding information, and status
- **Impact Metrics**: Track environmental impact with verification support
- **Contributions**: Record individual user contributions per project
- **Milestones**: Define and track project milestones
- **Verifiers**: Manage authorized third-party verifiers

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-setup)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EcoDAO
```

2. Navigate to the contract directory:
```bash
cd EcoDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Initialize Clarinet (if needed):
```bash
clarinet integrate
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Conservation Project

```clarity
(contract-call? .EcoDAO create-project
  "Amazon Rainforest Restoration"
  u"Restore 100 hectares of degraded Amazon rainforest with native species"
  u1000000000) ;; 1000 STX funding goal
```

### Funding a Project

```clarity
(contract-call? .EcoDAO fund-project
  u1           ;; project-id
  u50000000)   ;; 50 STX contribution
```

### Updating Impact Metrics

```clarity
(contract-call? .EcoDAO update-impact-metrics
  u1        ;; project-id
  u5000     ;; trees-planted
  u250000   ;; carbon-offset-kg
  u150      ;; wildlife-protected
  u100)     ;; land-restored-hectares
```

### Adding Project Milestones

```clarity
(contract-call? .EcoDAO add-milestone
  u1                                                    ;; project-id
  u"Phase 1: Land preparation and initial planting"
  u250000000)                                          ;; 250 STX target
```

### Verifying Impact Metrics

```clarity
;; Must be called by an authorized verifier
(contract-call? .EcoDAO verify-impact-metrics u1)
```

### Withdrawing Funds

```clarity
;; Project creator withdraws funds after reaching goal
(contract-call? .EcoDAO withdraw-funds u1)
```

## Contract Functions Documentation

### Public Functions

#### create-project
Creates a new conservation project.

**Parameters:**
- `title` (string-ascii 100): Project title
- `description` (string-utf8 500): Detailed project description
- `funding-goal` (uint): Target funding amount in microSTX

**Returns:** `(response uint uint)` - Project ID on success

**Error Codes:**
- `u103`: Invalid amount (funding goal must be greater than 0)

---

#### fund-project
Contribute funds to an active project.

**Parameters:**
- `project-id` (uint): ID of the project to fund
- `amount` (uint): Amount to contribute in microSTX

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Project not found
- `u103`: Invalid amount
- `u104`: Project not active

---

#### update-impact-metrics
Update environmental impact metrics for a project (creator only).

**Parameters:**
- `project-id` (uint): Project ID
- `trees-planted` (uint): Number of trees planted
- `carbon-offset-kg` (uint): Carbon offset in kilograms
- `wildlife-protected` (uint): Number of wildlife protected
- `land-restored-hectares` (uint): Land restored in hectares

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Project not found
- `u102`: Unauthorized (not project creator)
- `u107`: Already verified (cannot update verified metrics)

---

#### verify-impact-metrics
Verify environmental impact metrics (authorized verifiers only).

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Project not found
- `u102`: Unauthorized (not an authorized verifier)
- `u107`: Already verified

---

#### add-milestone
Add a milestone to a project (creator only).

**Parameters:**
- `project-id` (uint): Project ID
- `description` (string-utf8 200): Milestone description
- `target-amount` (uint): Target funding amount for milestone

**Returns:** `(response uint uint)` - Milestone ID on success

**Error Codes:**
- `u101`: Project not found
- `u102`: Unauthorized
- `u103`: Invalid amount

---

#### complete-milestone
Mark a milestone as completed (creator only).

**Parameters:**
- `project-id` (uint): Project ID
- `milestone-id` (uint): Milestone ID

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Project or milestone not found
- `u102`: Unauthorized
- `u106`: Insufficient funds (milestone target not reached)

---

#### complete-project
Mark a project as completed (creator only).

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Project not found
- `u102`: Unauthorized
- `u108`: Invalid status (project must be funded)

---

#### withdraw-funds
Withdraw project funds after reaching funding goal (creator only).

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** `(response uint uint)` - Amount withdrawn (minus platform fee)

**Error Codes:**
- `u101`: Project not found
- `u102`: Unauthorized
- `u106`: Insufficient funds
- `u108`: Invalid status (project must be funded)

---

#### add-verifier
Add an authorized verifier (contract owner only).

**Parameters:**
- `verifier` (principal): Address of verifier to authorize

**Returns:** `(response bool uint)`

**Error Codes:**
- `u100`: Owner only

---

#### remove-verifier
Remove an authorized verifier (contract owner only).

**Parameters:**
- `verifier` (principal): Address of verifier to remove

**Returns:** `(response bool uint)`

**Error Codes:**
- `u100`: Owner only

---

#### update-platform-fee
Update the platform fee percentage (contract owner only).

**Parameters:**
- `new-fee` (uint): New fee percentage (max 10%)

**Returns:** `(response bool uint)`

**Error Codes:**
- `u100`: Owner only
- `u103`: Invalid amount (fee cannot exceed 10%)

---

### Read-Only Functions

#### get-project
Retrieve project details.

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** Project data or none

---

#### get-impact-metrics
Retrieve environmental impact metrics for a project.

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** Impact metrics data or none

---

#### get-contribution
Get contribution details for a specific user and project.

**Parameters:**
- `project-id` (uint): Project ID
- `contributor` (principal): Contributor address

**Returns:** Contribution data or none

---

#### get-user-total-contributions
Get total contributions made by a user across all projects.

**Parameters:**
- `user` (principal): User address

**Returns:** `uint` - Total contribution amount

---

#### get-milestone
Retrieve milestone details.

**Parameters:**
- `project-id` (uint): Project ID
- `milestone-id` (uint): Milestone ID

**Returns:** Milestone data or none

---

#### get-milestone-count
Get the total number of milestones for a project.

**Parameters:**
- `project-id` (uint): Project ID

**Returns:** `uint` - Milestone count

---

#### is-authorized-verifier
Check if an address is an authorized verifier.

**Parameters:**
- `verifier` (principal): Address to check

**Returns:** `bool`

---

#### get-project-counter
Get the current project counter (total projects created).

**Returns:** `uint`

---

#### get-platform-fee
Get the current platform fee percentage.

**Returns:** `uint`

---

#### get-contract-owner
Get the contract owner address.

**Returns:** `principal`

---

## Project Status Values

- `u1` - Active: Project is accepting funding
- `u2` - Funded: Project has reached its funding goal
- `u3` - Completed: Project work has been completed
- `u4` - Cancelled: Project has been cancelled

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .EcoDAO get-contract-owner)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production configuration

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Initialize contract:
   - Add authorized verifiers
   - Configure platform fee if needed
   - Test all critical functions

## Security Notes

### Access Control

- **Contract Owner**: Only the contract owner can add/remove verifiers and update platform fees
- **Project Creators**: Only project creators can update metrics, add milestones, complete projects, and withdraw funds
- **Authorized Verifiers**: Only authorized verifiers can verify impact metrics
- **Contributors**: Any user can fund active projects

### Key Security Features

1. **Input Validation**: All functions validate inputs before execution
2. **Authorization Checks**: Role-based access control for sensitive operations
3. **State Verification**: Project status and verification state are checked before state changes
4. **Fund Safety**: STX transfers use try! to ensure atomic operations
5. **Fee Limits**: Platform fee capped at 10% maximum
6. **Immutable Verification**: Impact metrics cannot be modified after verification

### Best Practices

- Always verify project details before funding
- Check impact metrics verification status
- Monitor milestone completion for transparency
- Only authorize trusted verifiers
- Regularly audit platform fee settings
- Test all operations on devnet/testnet before mainnet deployment

### Known Limitations

- Projects cannot be deleted, only marked as cancelled
- Verified metrics are immutable
- No refund mechanism for contributors
- Platform fee is deducted during withdrawal, not during contribution

## Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Project, milestone, or resource not found |
| u102 | err-unauthorized | Caller not authorized for this operation |
| u103 | err-invalid-amount | Amount is invalid or out of range |
| u104 | err-project-not-active | Project is not in active status |
| u105 | err-project-already-exists | Project already exists |
| u106 | err-insufficient-funds | Insufficient funds for operation |
| u107 | err-already-verified | Metrics already verified |
| u108 | err-invalid-status | Project status invalid for operation |

## Contributing

Contributions are welcome! Please ensure all tests pass before submitting pull requests.

## License

This project is licensed under the terms specified in the LICENSE file.

## Contact

For questions, issues, or partnership inquiries, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain to leverage Bitcoin's security for environmental conservation initiatives.
