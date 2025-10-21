# LifeExtend

A decentralized platform built on the Stacks blockchain to track and verify breakthroughs in longevity science, anti-aging research, life extension therapies, and biotech innovations.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

LifeExtend is a Clarity smart contract that provides a transparent, immutable record-keeping system for longevity science research. The platform enables researchers to register projects, submit breakthrough discoveries, track life extension therapies, and build reputation through verifiable contributions to the field.

The contract facilitates:
- Registration and tracking of research projects across multiple categories
- Submission and community verification of scientific breakthroughs
- Documentation of life extension therapies and clinical trials
- Funding support mechanisms for research initiatives
- Researcher reputation scoring based on contributions and achievements

## Features

### Research Project Management
- Register new research projects with detailed descriptions and funding goals
- Categorize research into five distinct areas: Anti-Aging, Life Extension, Biotech, Therapy, and Clinical Trials
- Track project status through four lifecycle stages: Proposed, Active, Completed, and Verified
- Monitor funding progress with transparent contribution tracking

### Breakthrough Discovery System
- Submit breakthrough discoveries linked to research projects
- Community-driven verification requiring multiple confirmations (minimum 3)
- Impact scoring system (1-100 scale) to assess significance
- Immutable timestamp and attribution for all discoveries

### Life Extension Therapy Registry
- Register therapies with comprehensive trial information
- Track clinical trial phases (Phase 1-4)
- Record participant counts and efficacy rates
- Contract owner approval mechanism for validated therapies

### Funding and Support
- Enable community members to support research financially
- Transparent tracking of all contributions
- Link supporters to specific research initiatives

### Reputation System
- Automatic reputation scoring for researchers
- Metrics based on total projects, completed projects, and breakthroughs
- Weighted scoring formula: (completed_projects * 10) + (breakthroughs * 5) + total_projects

## Technical Specifications

**Blockchain:** Stacks
**Smart Contract Language:** Clarity
**Clarity Version:** 2
**Epoch:** 2.5
**Contract Name:** LifeExtend
**Version:** 1.0.0

### Data Structures

#### Research Projects
- Researcher identity
- Title and description (up to 256 and 1024 characters)
- Category classification
- Status tracking
- Funding goals and amounts raised
- Verification status
- Block height timestamp

#### Breakthroughs
- Associated research project ID
- Submitter identity
- Title and description
- Impact score (1-100)
- Verification count
- Verification status (verified at 3+ confirmations)
- Block height timestamp

#### Therapies
- Researcher identity
- Name and description
- Trial phase (1-4)
- Participant count
- Efficacy rate (0-100%)
- Approval status
- Registration block height

#### Researcher Reputation
- Total projects count
- Completed projects count
- Total breakthroughs count
- Calculated reputation score

### Constants

**Research Categories:**
- CATEGORY-ANTI-AGING: u1
- CATEGORY-LIFE-EXTENSION: u2
- CATEGORY-BIOTECH: u3
- CATEGORY-THERAPY: u4
- CATEGORY-CLINICAL-TRIAL: u5

**Research Status:**
- STATUS-PROPOSED: u1
- STATUS-ACTIVE: u2
- STATUS-COMPLETED: u3
- STATUS-VERIFIED: u4

**Error Codes:**
- err-owner-only: u100 (Owner-only function)
- err-not-found: u101 (Resource not found)
- err-unauthorized: u102 (Unauthorized access)
- err-already-exists: u103 (Duplicate entry)
- err-invalid-input: u104 (Invalid parameter)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd LifeExtend
```

2. Navigate to the contract directory:
```bash
cd LifeExtend_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a Research Project

```clarity
(contract-call? .LifeExtend register-research
    "Senolytic Drug Therapy Study"
    "Investigating selective elimination of senescent cells to extend healthy lifespan"
    u1  ;; Anti-aging category
    u100000  ;; Funding goal
)
```

**Returns:** `(ok u1)` where u1 is the research project ID

### Submit a Breakthrough Discovery

```clarity
(contract-call? .LifeExtend submit-breakthrough
    u1  ;; Research ID
    "Novel Senolytic Compound Identified"
    "Discovered compound X shows 95% selective elimination of senescent cells in vitro"
    u85  ;; Impact score
)
```

**Returns:** `(ok u1)` where u1 is the breakthrough ID

### Register a Life Extension Therapy

```clarity
(contract-call? .LifeExtend register-therapy
    "NAD+ Precursor Supplementation"
    "Phase 2 clinical trial for NAD+ restoration therapy"
    u2  ;; Trial phase
    u150  ;; Participants
    u78  ;; Efficacy rate (78%)
)
```

**Returns:** `(ok u1)` where u1 is the therapy ID

### Support Research with Funding

```clarity
(contract-call? .LifeExtend support-research
    u1  ;; Research ID
    u5000  ;; Support amount
)
```

**Returns:** `(ok true)`

### Verify a Breakthrough

```clarity
(contract-call? .LifeExtend verify-breakthrough
    u1  ;; Breakthrough ID
)
```

**Returns:** `(ok true)`

Note: Breakthroughs require 3 independent verifications to be marked as verified.

### Update Research Status

```clarity
(contract-call? .LifeExtend update-research-status
    u1  ;; Research ID
    u2  ;; New status (Active)
)
```

**Returns:** `(ok true)`

### Query Research Project

```clarity
(contract-call? .LifeExtend get-research u1)
```

**Returns:** Research project details including researcher, title, description, category, status, funding information, and verification status.

### Check Researcher Reputation

```clarity
(contract-call? .LifeExtend get-researcher-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:** Reputation statistics including total projects, completed projects, breakthroughs, and reputation score.

## Contract Functions

### Public Functions

#### register-research
```clarity
(register-research (title (string-ascii 256))
                   (description (string-ascii 1024))
                   (category uint)
                   (funding-goal uint))
```
Registers a new research project. Category must be 1-5. Automatically creates a researcher reputation entry and increments their project count.

#### submit-breakthrough
```clarity
(submit-breakthrough (research-id uint)
                     (title (string-ascii 256))
                     (description (string-ascii 1024))
                     (impact-score uint))
```
Submits a breakthrough discovery linked to an existing research project. Impact score must be 1-100. Updates researcher's breakthrough count.

#### register-therapy
```clarity
(register-therapy (name (string-ascii 256))
                  (description (string-ascii 1024))
                  (trial-phase uint)
                  (participants uint)
                  (efficacy-rate uint))
```
Registers a life extension therapy. Trial phase must be 1-4, efficacy rate 0-100.

#### support-research
```clarity
(support-research (research-id uint) (amount uint))
```
Allows anyone to support a research project. Records the supporter and amount, updates total funding raised.

#### verify-breakthrough
```clarity
(verify-breakthrough (breakthrough-id uint))
```
Verifies a breakthrough discovery. Each user can verify once. Breakthroughs are marked verified after 3 confirmations.

#### update-research-status
```clarity
(update-research-status (research-id uint) (new-status uint))
```
Updates research project status. Only the original researcher can update. Status must be 1-4. Automatically updates completed project count when status is set to COMPLETED.

#### approve-therapy
```clarity
(approve-therapy (therapy-id uint))
```
Approves a therapy for official recognition. **Contract owner only.**

### Read-Only Functions

#### get-research
```clarity
(get-research (research-id uint))
```
Returns all details for a specific research project.

#### get-breakthrough
```clarity
(get-breakthrough (breakthrough-id uint))
```
Returns all details for a specific breakthrough.

#### get-therapy
```clarity
(get-therapy (therapy-id uint))
```
Returns all details for a specific therapy.

#### get-researcher-reputation
```clarity
(get-researcher-reputation (researcher principal))
```
Returns reputation statistics for a researcher.

#### get-support-amount
```clarity
(get-support-amount (research-id uint) (supporter principal))
```
Returns the support amount contributed by a specific supporter to a research project.

#### has-verified-breakthrough
```clarity
(has-verified-breakthrough (breakthrough-id uint) (verifier principal))
```
Checks if a user has verified a specific breakthrough.

#### get-research-count
```clarity
(get-research-count)
```
Returns the total number of registered research projects.

#### get-breakthrough-count
```clarity
(get-breakthrough-count)
```
Returns the total number of submitted breakthroughs.

#### get-therapy-count
```clarity
(get-therapy-count)
```
Returns the total number of registered therapies.

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet for testnet:
```bash
stx make_keychain -t > keychain.json
```

2. Fund your testnet address with STX from the [faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet).

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

Or using Stacks CLI:
```bash
stx deploy_contract LifeExtend contracts/LifeExtend.clar --testnet
```

### Mainnet Deployment

1. Ensure you have sufficient STX for deployment fees.

2. Configure mainnet deployment in `settings/Mainnet.toml`.

3. Deploy the contract:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

4. Verify the deployment on [Stacks Explorer](https://explorer.stacks.co/).

### Post-Deployment

After deployment, note:
- Contract address for frontend integration
- Contract owner address (tx-sender at deployment)
- Network configuration (testnet/mainnet)

## Security Notes

### Access Control

- **Contract Owner Privileges:** Only the contract owner (deployer) can approve therapies via `approve-therapy`. This prevents unauthorized validation of unverified therapies.
- **Researcher Authorization:** Only the original researcher can update their research project status via `update-research-status`.
- **Duplicate Prevention:** The contract prevents duplicate verifications - each user can only verify a breakthrough once.

### Input Validation

All public functions include input validation:
- Category values restricted to 1-5
- Status values restricted to 1-4
- Trial phases restricted to 1-4
- Impact scores validated between 1-100
- Efficacy rates validated between 0-100
- Funding amounts must be greater than 0

### Data Integrity

- All records are immutable once created (updates only modify specific fields like status or funding)
- Block heights are recorded for all major actions, providing temporal ordering
- Research projects must exist before breakthroughs can be submitted
- Reputation scores are automatically calculated and cannot be manually manipulated

### Known Limitations

1. **No Fund Transfer Logic:** The `support-research` function records funding intentions but does not transfer actual STX tokens. Implement token transfer logic for production use.

2. **No Withdrawal Mechanism:** There is no mechanism for researchers to withdraw raised funds. Consider adding controlled withdrawal functions.

3. **Centralized Approval:** Therapy approval is centralized to the contract owner. Consider implementing a decentralized voting or multi-signature approval system.

4. **Fixed Verification Threshold:** Breakthroughs require exactly 3 verifications. Consider making this configurable or dynamic based on research category.

5. **No Data Deletion:** Once registered, data cannot be removed. Ensure all submissions are intentional.

6. **String Length Limits:** Titles and descriptions have fixed maximum lengths (256 and 1024 characters respectively).

### Best Practices for Users

- Verify research projects exist before submitting breakthroughs
- Maintain accurate records of research project IDs
- Only verify breakthroughs after thorough review
- Use appropriate categories and status codes
- Monitor reputation scores for research quality assessment
- Keep track of funding commitments separately if implementing actual token transfers

### Audit Recommendations

Before mainnet deployment with real value, consider:
- Third-party security audit of the contract code
- Comprehensive test coverage for all edge cases
- Integration testing with actual STX token transfers
- Penetration testing for potential exploits
- Gas optimization review
- Emergency pause/upgrade mechanism implementation

## License

This project is provided as-is for educational and research purposes. Please ensure compliance with applicable laws and regulations when deploying to mainnet.

---

**Version:** 1.0.0
**Blockchain:** Stacks
**Language:** Clarity 2
