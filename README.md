# GamerDAO

A decentralized autonomous organization (DAO) smart contract built on the Stacks blockchain for gaming community governance. GamerDAO enables community-driven server rule voting, tournament organization with automated prize distribution, and member stake management through secure escrow mechanisms.

## Overview

GamerDAO provides gaming communities with a transparent, decentralized governance system where members can propose and vote on server rules, organize tournaments, and manage community resources. The contract features permission-based voting, stake-weighted governance, and automated reward distribution.

## Features

### Member Management
- **Stake-Based Membership**: Join the DAO by staking STX tokens (minimum 1 STX)
- **Voting Power Calculation**: Voting power is proportional to member stake
- **Dynamic Staking**: Members can increase their stake to gain more voting power
- **Admin Roles**: Contract owner can assign admin privileges to trusted members

### Governance System
- **Proposal Creation**: Members can create proposals for server rules and community decisions
- **Weighted Voting**: Vote weight is based on member stake amount
- **Proposal Types**: Support for different proposal categories
- **Vote Tracking**: Transparent record of all votes cast by members
- **Time-Bound Voting**: Proposals have configurable voting periods

### Tournament Management
- **Tournament Creation**: Admins can organize tournaments with custom parameters
- **Entry Fee System**: Configurable entry fees for tournament participation
- **Prize Pool Escrow**: Entry fees automatically accumulate in a secure prize pool
- **Participant Management**: Track tournament registrations and enforce participant limits
- **Winner Declaration**: Organizers can declare winners and trigger automatic prize distribution
- **Automated Payouts**: Prize pools are automatically transferred to winners

### Escrow & Security
- **Stake Escrow**: Member stakes are held securely in the contract
- **Tournament Escrow**: Entry fees are held in escrow until tournament completion
- **Permission Checks**: Function-level access control for sensitive operations
- **Double-Vote Prevention**: Members cannot vote twice on the same proposal
- **Registration Protection**: Prevents duplicate tournament registrations

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token**: STX (micro-STX for precision)
- **Contract Standard**: Clarity Smart Contract

### Key Parameters
- **Minimum Stake**: 1,000,000 micro-STX (1 STX)
- **Voting Power Formula**: stake / 100,000
- **Default Epoch**: Latest

### Data Structures

#### Members Map
```clarity
{
  stake: uint,
  voting-power: uint,
  is-admin: bool,
  joined-at: uint
}
```

#### Proposals Map
```clarity
{
  proposer: principal,
  title: string-ascii 100,
  description: string-ascii 500,
  votes-for: uint,
  votes-against: uint,
  end-block: uint,
  executed: bool,
  proposal-type: string-ascii 20
}
```

#### Tournaments Map
```clarity
{
  organizer: principal,
  name: string-ascii 100,
  entry-fee: uint,
  prize-pool: uint,
  max-participants: uint,
  participant-count: uint,
  start-block: uint,
  end-block: uint,
  status: string-ascii 20,
  winner: optional principal
}
```

### Error Codes
- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Unauthorized access
- `u103`: Already voted on proposal
- `u104`: Voting period closed
- `u105`: Insufficient stake amount
- `u106`: Tournament at capacity
- `u107`: Tournament has ended
- `u108`: Already registered
- `u109`: Invalid amount
- `u110`: Transfer failed

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/blockchain/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GamerDAO
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Other platforms - see https://github.com/hirosystems/clarinet
```

3. Navigate to the contract directory:
```bash
cd GamerDAO_contract
```

4. Install dependencies:
```bash
npm install
```

5. Run tests:
```bash
clarinet test
```

6. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Joining the DAO

```clarity
;; Join DAO with 5 STX stake
(contract-call? .GamerDAO join-dao u5000000)
```

### Adding More Stake

```clarity
;; Add 2 STX to existing stake
(contract-call? .GamerDAO add-stake u2000000)
```

### Creating a Proposal

```clarity
;; Create a proposal with 1440 block voting period (~10 days)
(contract-call? .GamerDAO create-proposal
  "New PvP Rule"
  "Implement no-spawn-camping rule in PvP zones"
  u1440
  "rule-change")
```

### Voting on a Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .GamerDAO vote-on-proposal u1 true)

;; Vote against proposal #1
(contract-call? .GamerDAO vote-on-proposal u1 false)
```

### Creating a Tournament

```clarity
;; Admin creates tournament with 0.5 STX entry fee, max 16 participants, 2880 blocks duration
(contract-call? .GamerDAO create-tournament
  "Weekly Battle Royale"
  u500000
  u16
  u2880)
```

### Registering for a Tournament

```clarity
;; Register for tournament #1
(contract-call? .GamerDAO register-for-tournament u1)
```

### Declaring a Tournament Winner

```clarity
;; Organizer declares winner (must be tournament organizer)
(contract-call? .GamerDAO declare-winner u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Setting Admin Privileges

```clarity
;; Contract owner grants admin status to a member
(contract-call? .GamerDAO set-admin 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 true)
```

## Contract Functions Documentation

### Public Functions

#### Member Management

**`join-dao`**
```clarity
(define-public (join-dao (stake-amount uint)))
```
Join the DAO by staking STX. Requires minimum stake amount.
- **Parameters**: `stake-amount` - Amount of micro-STX to stake
- **Returns**: `(ok true)` on success
- **Errors**: `err-insufficient-stake`, `err-already-registered`

**`add-stake`**
```clarity
(define-public (add-stake (amount uint)))
```
Add additional stake to increase voting power.
- **Parameters**: `amount` - Amount of micro-STX to add
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-invalid-amount`

#### Governance Functions

**`create-proposal`**
```clarity
(define-public (create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration uint)
  (proposal-type (string-ascii 20))))
```
Create a governance proposal. Only members can create proposals.
- **Parameters**:
  - `title` - Proposal title (max 100 characters)
  - `description` - Proposal description (max 500 characters)
  - `duration` - Voting period in blocks
  - `proposal-type` - Category of proposal
- **Returns**: `(ok proposal-id)` on success
- **Errors**: `err-unauthorized`

**`vote-on-proposal`**
```clarity
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool)))
```
Cast a vote on an active proposal.
- **Parameters**:
  - `proposal-id` - ID of the proposal
  - `vote-for` - true for yes, false for no
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-unauthorized`, `err-already-voted`, `err-voting-closed`

#### Tournament Functions

**`create-tournament`**
```clarity
(define-public (create-tournament
  (name (string-ascii 100))
  (entry-fee uint)
  (max-participants uint)
  (duration uint)))
```
Create a tournament. Only admins can create tournaments.
- **Parameters**:
  - `name` - Tournament name (max 100 characters)
  - `entry-fee` - Entry fee in micro-STX
  - `max-participants` - Maximum number of participants
  - `duration` - Tournament duration in blocks
- **Returns**: `(ok tournament-id)` on success
- **Errors**: `err-unauthorized`

**`register-for-tournament`**
```clarity
(define-public (register-for-tournament (tournament-id uint)))
```
Register for an open tournament by paying entry fee.
- **Parameters**: `tournament-id` - ID of the tournament
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-tournament-ended`, `err-already-registered`, `err-tournament-active`

**`declare-winner`**
```clarity
(define-public (declare-winner (tournament-id uint) (winner principal)))
```
Declare tournament winner and distribute prize pool. Only tournament organizer.
- **Parameters**:
  - `tournament-id` - ID of the tournament
  - `winner` - Principal address of the winner
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-unauthorized`, `err-tournament-ended`

#### Admin Functions

**`set-admin`**
```clarity
(define-public (set-admin (member principal) (is-admin bool)))
```
Grant or revoke admin privileges. Only contract owner.
- **Parameters**:
  - `member` - Principal address of the member
  - `is-admin` - true to grant, false to revoke
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-not-found`

**`update-minimum-stake`**
```clarity
(define-public (update-minimum-stake (new-minimum uint)))
```
Update the minimum stake requirement. Only contract owner.
- **Parameters**: `new-minimum` - New minimum stake in micro-STX
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

### Read-Only Functions

**`get-member`**
```clarity
(define-read-only (get-member (member principal)))
```
Retrieve member information.
- **Returns**: Member data or none

**`get-proposal`**
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Retrieve proposal information.
- **Returns**: Proposal data or none

**`get-vote`**
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Check how a specific member voted on a proposal.
- **Returns**: Vote data or none

**`get-tournament`**
```clarity
(define-read-only (get-tournament (tournament-id uint)))
```
Retrieve tournament information.
- **Returns**: Tournament data or none

**`get-tournament-participant`**
```clarity
(define-read-only (get-tournament-participant (tournament-id uint) (participant principal)))
```
Check if a principal is registered for a tournament.
- **Returns**: Participant data or none

**`get-proposal-count`**
```clarity
(define-read-only (get-proposal-count))
```
Get total number of proposals created.
- **Returns**: uint

**`get-tournament-count`**
```clarity
(define-read-only (get-tournament-count))
```
Get total number of tournaments created.
- **Returns**: uint

**`get-minimum-stake`**
```clarity
(define-read-only (get-minimum-stake))
```
Get current minimum stake requirement.
- **Returns**: uint (micro-STX)

**`is-member`**
```clarity
(define-read-only (is-member (address principal)))
```
Check if an address is a DAO member.
- **Returns**: bool

**`has-voted`**
```clarity
(define-read-only (has-voted (proposal-id uint) (voter principal)))
```
Check if a member has voted on a proposal.
- **Returns**: bool

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract
```

3. Test contract functions in the console:
```clarity
(contract-call? .GamerDAO join-dao u1000000)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Get testnet STX from [faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

3. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure deployer wallet has sufficient STX for deployment

3. Review contract thoroughly and complete security audit

4. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

5. Verify contract on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. **Initialize Contract Owner**: The deployer becomes the contract owner

2. **Set Initial Admins**: Use `set-admin` to grant admin privileges:
```clarity
(contract-call? .GamerDAO set-admin 'SP... true)
```

3. **Verify Minimum Stake**: Check minimum stake is appropriate:
```clarity
(contract-call? .GamerDAO get-minimum-stake)
```

4. **Test Core Functions**: Verify all functions work as expected

5. **Document Contract Address**: Record deployed contract address for frontend integration

## Security Considerations

### Access Control
- **Contract Owner**: Only the deployer can assign admin roles and update minimum stake
- **Admin Privileges**: Only admins can create tournaments
- **Member-Only Operations**: Creating proposals and voting require DAO membership
- **Organizer Authority**: Only tournament organizers can declare winners

### Financial Security
- **Stake Escrow**: All member stakes are held in the contract until withdrawn
- **Tournament Escrow**: Entry fees are locked in contract until winner is declared
- **Automated Transfers**: Prize distribution happens automatically upon winner declaration
- **No Direct Withdrawals**: Stakes cannot be withdrawn (by design - consider adding withdrawal function)

### Vote Integrity
- **Double-Vote Prevention**: Members cannot vote twice on the same proposal
- **Time-Based Voting**: Proposals have defined voting periods
- **Vote Weight Tracking**: All vote weights are recorded transparently
- **Immutable Votes**: Votes cannot be changed once cast

### Input Validation
- **Minimum Stake Enforcement**: New members must meet minimum stake requirement
- **Amount Validation**: Prevents zero or negative amounts
- **Status Checks**: Tournament status verified before operations
- **Participant Limits**: Enforces maximum participant restrictions
- **Winner Validation**: Ensures winner is a registered participant

### Known Limitations
1. **No Stake Withdrawal**: Current implementation does not allow members to withdraw stakes
2. **No Proposal Execution**: Proposals track votes but do not automatically execute actions
3. **No Refund Mechanism**: Tournament entry fees are not refunded if tournament is cancelled
4. **Fixed Voting Power Formula**: Voting power calculation is hardcoded
5. **No Vote Delegation**: Members cannot delegate voting power to others

### Recommended Enhancements
- Implement stake withdrawal mechanism with timelock
- Add proposal execution logic for automated rule changes
- Include tournament cancellation and refund functionality
- Make voting power formula configurable
- Add vote delegation capabilities
- Implement multi-signature controls for critical operations
- Add emergency pause functionality

### Audit Recommendations
Before mainnet deployment, conduct a thorough security audit focusing on:
- STX transfer logic and escrow mechanisms
- Access control permissions
- Arithmetic operations and overflow protection
- Map iteration and data consistency
- Edge cases in tournament and voting logic

## Development

### Project Structure
```
GamerDAO/
├── GamerDAO_contract/
│   ├── contracts/
│   │   └── GamerDAO.clar          # Main contract
│   ├── settings/
│   │   ├── Devnet.toml            # Local development config
│   │   ├── Testnet.toml           # Testnet config
│   │   └── Mainnet.toml           # Mainnet config
│   ├── Clarinet.toml              # Project configuration
│   ├── package.json               # Node.js dependencies
│   └── tsconfig.json              # TypeScript configuration
└── README.md                      # This file
```

### Running Tests

Create test files in `tests/` directory:
```bash
clarinet test
```

### Code Analysis

Run static analysis:
```bash
clarinet check
```

### Console Development

Interactive development console:
```bash
clarinet console
```

## Contributing

Contributions are welcome! Please consider the following:

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests for new features
4. Ensure all tests pass
5. Update documentation
6. Submit a pull request

## License

This project is provided as-is for educational and development purposes. Please review and modify according to your needs before production use.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Version History

- **v1.0.0**: Initial release with core DAO governance and tournament features
  - Member stake management
  - Proposal creation and voting
  - Tournament organization and prize distribution
  - Admin role management
  - Escrow functionality
