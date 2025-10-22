# RegShift

A Stacks blockchain smart contract for tracking regulatory impact through synthetic monitoring of policy shifts, legislative changes, and compliance framework evolution.

## Overview

RegShift provides a decentralized system for recording, tracking, and analyzing regulatory changes across jurisdictions. The contract enables authorized reporters to document policy shifts, legislative changes, and compliance framework updates, each with quantifiable impact scores that aggregate into jurisdiction-level synthetic metrics.

## Features

- **Policy Shift Tracking**: Record regulatory policy changes with detailed metadata including jurisdiction, impact scores, and effective dates
- **Legislative Change Management**: Document new laws and amendments with law references and enactment dates
- **Compliance Framework Versioning**: Track compliance framework updates with versioning and implementation dates
- **Synthetic Impact Scoring**: Aggregate impact metrics at the jurisdiction level with scores ranging from 0-100
- **Authorization System**: Role-based access control for reporters with owner-managed authorization
- **Status Management**: Update and track the status of regulatory entries
- **Jurisdiction Analytics**: Query cumulative impact data by jurisdiction including total counts and impact scores

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Impact Score Range**: 0-100 (inclusive)
- **Maximum Authorized Reporters**: 100

### Data Structures

#### Policy Shifts
- Title (max 256 ASCII characters)
- Description (max 1024 UTF-8 characters)
- Jurisdiction (max 128 ASCII characters)
- Impact score (0-100)
- Effective date
- Reporter principal
- Timestamp (block height)
- Status (max 20 ASCII characters)

#### Legislative Changes
- Title (max 256 ASCII characters)
- Description (max 1024 UTF-8 characters)
- Jurisdiction (max 128 ASCII characters)
- Law reference (max 128 ASCII characters)
- Impact score (0-100)
- Enactment date
- Reporter principal
- Timestamp (block height)
- Status (max 20 ASCII characters)

#### Compliance Frameworks
- Title (max 256 ASCII characters)
- Description (max 1024 UTF-8 characters)
- Framework type (max 64 ASCII characters)
- Version (max 32 ASCII characters)
- Impact score (0-100)
- Implementation date
- Reporter principal
- Timestamp (block height)
- Status (max 20 ASCII characters)

#### Jurisdiction Impact (Synthetic Aggregates)
- Total impact score (cumulative)
- Policy count
- Legislative count
- Compliance count
- Last updated (block height)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing dependencies)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd RegShift
```

2. Navigate to the contract directory:
```bash
cd RegShift_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Authorizing a Reporter

Only the contract owner can authorize reporters:

```clarity
(contract-call? .RegShift authorize-reporter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Adding a Policy Shift

Authorized reporters can add policy shifts:

```clarity
(contract-call? .RegShift add-policy-shift
    "GDPR Amendment 2024"
    u"Enhanced data protection requirements for AI systems"
    "EU"
    u75
    u1735689600
    "active")
```

### Adding a Legislative Change

Track new legislation or amendments:

```clarity
(contract-call? .RegShift add-legislative-change
    "Digital Markets Act Update"
    u"New compliance requirements for digital gatekeepers"
    "EU"
    "DMA-2024-001"
    u85
    u1735689600
    "enacted")
```

### Adding a Compliance Framework

Document compliance framework updates:

```clarity
(contract-call? .RegShift add-compliance-framework
    "ISO 27001:2024"
    u"Updated information security management standards"
    "ISO"
    "2024.1"
    u65
    u1735689600
    "published")
```

### Querying Data

Get policy shift details:
```clarity
(contract-call? .RegShift get-policy-shift u1)
```

Get jurisdiction impact summary:
```clarity
(contract-call? .RegShift get-jurisdiction-impact "EU")
```

Check if a reporter is authorized:
```clarity
(contract-call? .RegShift is-authorized-reporter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get total counts:
```clarity
(contract-call? .RegShift get-policy-shift-count)
(contract-call? .RegShift get-legislative-change-count)
(contract-call? .RegShift get-compliance-framework-count)
```

### Updating Status

The contract owner or original reporter can update entry status:

```clarity
(contract-call? .RegShift update-policy-status u1 "superseded")
(contract-call? .RegShift update-legislative-status u1 "repealed")
(contract-call? .RegShift update-framework-status u1 "deprecated")
```

## Contract Functions Documentation

### Public Functions

#### add-policy-shift
Adds a new policy shift entry.

**Parameters:**
- `title`: (string-ascii 256) - Title of the policy shift
- `description`: (string-utf8 1024) - Detailed description
- `jurisdiction`: (string-ascii 128) - Jurisdiction code or name
- `impact-score`: uint - Impact score (0-100)
- `effective-date`: uint - Effective date timestamp
- `status`: (string-ascii 20) - Current status

**Returns:** `(ok uint)` with the new policy ID or error

**Authorization:** Requires authorized reporter

#### add-legislative-change
Adds a new legislative change entry.

**Parameters:**
- `title`: (string-ascii 256) - Title of the legislative change
- `description`: (string-utf8 1024) - Detailed description
- `jurisdiction`: (string-ascii 128) - Jurisdiction code or name
- `law-reference`: (string-ascii 128) - Law reference number or code
- `impact-score`: uint - Impact score (0-100)
- `enactment-date`: uint - Enactment date timestamp
- `status`: (string-ascii 20) - Current status

**Returns:** `(ok uint)` with the new legislative ID or error

**Authorization:** Requires authorized reporter

#### add-compliance-framework
Adds a new compliance framework entry.

**Parameters:**
- `title`: (string-ascii 256) - Title of the compliance framework
- `description`: (string-utf8 1024) - Detailed description
- `framework-type`: (string-ascii 64) - Type or category of framework
- `version`: (string-ascii 32) - Version identifier
- `impact-score`: uint - Impact score (0-100)
- `implementation-date`: uint - Implementation date timestamp
- `status`: (string-ascii 20) - Current status

**Returns:** `(ok uint)` with the new framework ID or error

**Authorization:** Requires authorized reporter

**Note:** Compliance frameworks are tracked under "GLOBAL" jurisdiction

#### update-policy-status
Updates the status of an existing policy shift.

**Parameters:**
- `policy-id`: uint - ID of the policy shift
- `new-status`: (string-ascii 20) - New status value

**Returns:** `(ok true)` or error

**Authorization:** Contract owner or original reporter

#### update-legislative-status
Updates the status of an existing legislative change.

**Parameters:**
- `legislative-id`: uint - ID of the legislative change
- `new-status`: (string-ascii 20) - New status value

**Returns:** `(ok true)` or error

**Authorization:** Contract owner or original reporter

#### update-framework-status
Updates the status of an existing compliance framework.

**Parameters:**
- `framework-id`: uint - ID of the compliance framework
- `new-status`: (string-ascii 20) - New status value

**Returns:** `(ok true)` or error

**Authorization:** Contract owner or original reporter

#### authorize-reporter
Authorizes a principal to add regulatory entries.

**Parameters:**
- `reporter`: principal - Address to authorize

**Returns:** `(ok true)` or error

**Authorization:** Contract owner only

#### revoke-reporter
Revokes reporter authorization from a principal.

**Parameters:**
- `reporter`: principal - Address to revoke

**Returns:** `(ok true)` or error

**Authorization:** Contract owner only

### Read-Only Functions

#### get-policy-shift
Retrieves details of a policy shift.

**Parameters:**
- `policy-id`: uint - ID of the policy shift

**Returns:** Optional policy shift data

#### get-legislative-change
Retrieves details of a legislative change.

**Parameters:**
- `legislative-id`: uint - ID of the legislative change

**Returns:** Optional legislative change data

#### get-compliance-framework
Retrieves details of a compliance framework.

**Parameters:**
- `framework-id`: uint - ID of the compliance framework

**Returns:** Optional compliance framework data

#### get-jurisdiction-impact
Retrieves synthetic impact aggregates for a jurisdiction.

**Parameters:**
- `jurisdiction`: (string-ascii 128) - Jurisdiction code or name

**Returns:** Optional jurisdiction impact data including total impact score and counts

#### get-policy-shift-count
Returns the total number of policy shifts recorded.

**Returns:** `(ok uint)` with the count

#### get-legislative-change-count
Returns the total number of legislative changes recorded.

**Returns:** `(ok uint)` with the count

#### get-compliance-framework-count
Returns the total number of compliance frameworks recorded.

**Returns:** `(ok uint)` with the count

#### is-authorized-reporter
Checks if a principal is an authorized reporter.

**Parameters:**
- `reporter`: principal - Address to check

**Returns:** `bool` - true if authorized, false otherwise

#### get-contract-owner
Returns the contract owner's principal.

**Returns:** `(ok principal)` with the owner address

### Error Codes

- `u100`: `err-owner-only` - Action requires contract owner
- `u101`: `err-not-found` - Entry not found
- `u102`: `err-already-exists` - Entry already exists
- `u103`: `err-invalid-impact-score` - Impact score outside valid range (0-100)
- `u104`: `err-unauthorized` - Caller not authorized
- `u105`: `err-invalid-status` - Invalid status value

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet account in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Configure your Stacks mainnet account in `settings/Mainnet.toml`

2. Review and test thoroughly on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Immediately authorize initial reporters:
```clarity
(contract-call? .RegShift authorize-reporter '<reporter-principal>)
```

### Post-Deployment Checklist

- [ ] Verify contract deployment on Stacks explorer
- [ ] Authorize initial reporters
- [ ] Test all public functions with small transactions
- [ ] Document contract address and transaction IDs
- [ ] Set up monitoring for contract interactions
- [ ] Create backup of deployment configuration

## Security Notes

### Access Control

- **Contract Owner**: The deployer address becomes the immutable contract owner with exclusive rights to authorize/revoke reporters
- **Authorized Reporters**: Only authorized principals can add regulatory entries
- **Status Updates**: Only the contract owner or the original reporter can update entry status
- **No Token Transfer**: Contract does not handle STX or token transfers

### Best Practices

1. **Authorization Management**: Carefully vet all reporters before authorization. Once authorized, reporters can add entries that affect jurisdiction aggregates.

2. **Impact Score Validation**: The contract enforces impact scores between 0-100. Consider establishing off-chain guidelines for consistent scoring methodology.

3. **Data Immutability**: Policy shifts, legislative changes, and compliance frameworks cannot be deleted once added. Only status can be updated. Ensure data accuracy before submission.

4. **Jurisdiction Naming**: Use consistent jurisdiction codes (e.g., ISO country codes) to prevent duplicate aggregates due to naming variations.

5. **Status Values**: Establish standard status values off-chain (e.g., "active", "superseded", "repealed", "deprecated") for consistent tracking.

6. **Rate Limiting**: Consider implementing external rate limiting for reporter actions to prevent spam or accidental duplicate entries.

7. **Data Verification**: Implement off-chain verification processes before authorizing entries, as on-chain data is permanent.

### Audit Recommendations

- Review all reporter authorizations regularly
- Monitor jurisdiction impact aggregates for anomalies
- Implement off-chain monitoring for unusual activity patterns
- Maintain detailed records of authorization decisions
- Consider multi-signature schemes for critical operations

### Known Limitations

- Maximum 100 reporters can be stored in the authorized reporters list
- String length limitations may truncate very long descriptions
- Compliance frameworks are tracked under "GLOBAL" jurisdiction only
- No built-in mechanism for entry deletion or full data modification
- Impact scores aggregate indefinitely without decay or time weighting

## Contributing

Contributions are welcome. Please ensure:

1. All tests pass before submitting pull requests
2. New features include corresponding test coverage
3. Documentation is updated for any interface changes
4. Code follows Clarity best practices and style guidelines

## License

This project's license information should be added based on your requirements.

## Support

For issues, questions, or contributions, please refer to the project's issue tracker or contact the maintainers.

---

**Version:** 1.0.0
**Last Updated:** 2024
**Blockchain:** Stacks
**Language:** Clarity 3
