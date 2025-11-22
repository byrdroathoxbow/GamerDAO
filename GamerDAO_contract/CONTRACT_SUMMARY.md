# GamerDAO Smart Contract

## Overview
A comprehensive gaming community governance contract for the Stacks blockchain that enables server rule voting, tournament organization, stakes escrow, permission-based voting, and automated reward distribution.

## Key Features

### 1. **Member Management**
- **join-dao**: Join the DAO by staking minimum required STX
- **add-stake**: Increase your stake to gain more voting power
- Voting power is calculated based on stake amount
- Member tracking with registration timestamps

### 2. **Governance System**
- **create-proposal**: Create proposals for server rules and community decisions
- **vote-on-proposal**: Vote on active proposals with stake-weighted voting power
- Proposals have configurable durations
- Prevents double-voting
- Tracks votes for and against proposals

### 3. **Tournament Management**
- **create-tournament**: Admins can create tournaments with entry fees
- **register-for-tournament**: Players register and pay entry fees (held in escrow)
- **declare-winner**: Organizers declare winners and automatically distribute prizes
- Prize pool automatically accumulates from entry fees
- Participant limits and tournament status tracking

### 4. **Permission System**
- **set-admin**: Contract owner can grant/revoke admin privileges
- Admins can create tournaments
- All members can create proposals and vote
- Minimum stake requirements for participation

### 5. **Escrow & Automated Rewards**
- STX tokens held securely in contract escrow
- Automatic prize distribution to tournament winners
- Stakes locked in contract for voting power

## Contract Functions

### Public Functions
- `join-dao(stake-amount)` - Join the DAO with initial stake
- `add-stake(amount)` - Increase your stake
- `create-proposal(title, description, duration, proposal-type)` - Create governance proposal
- `vote-on-proposal(proposal-id, vote-for)` - Vote on proposal
- `create-tournament(name, entry-fee, max-participants, duration)` - Create tournament (admin only)
- `register-for-tournament(tournament-id)` - Register for tournament
- `declare-winner(tournament-id, winner)` - Declare tournament winner (organizer only)
- `set-admin(member, is-admin)` - Set admin status (owner only)
- `update-minimum-stake(new-minimum)` - Update minimum stake (owner only)

### Read-Only Functions
- `get-member(principal)` - Get member details
- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Get specific vote
- `get-tournament(tournament-id)` - Get tournament details
- `get-tournament-participant(tournament-id, participant)` - Get participant info
- `get-proposal-count()` - Total proposals
- `get-tournament-count()` - Total tournaments
- `get-minimum-stake()` - Current minimum stake
- `is-member(address)` - Check if address is member
- `has-voted(proposal-id, voter)` - Check if voted

## Configuration
- **Minimum Stake**: 1 STX (1,000,000 micro-STX)
- **Clarity Version**: 3
- **Blockchain**: Stacks

## Error Codes
- `u100` - Owner only
- `u101` - Not found
- `u102` - Unauthorized
- `u103` - Already voted
- `u104` - Voting closed
- `u105` - Insufficient stake
- `u106` - Tournament active (max participants reached)
- `u107` - Tournament ended
- `u108` - Already registered
- `u109` - Invalid amount
- `u110` - Transfer failed

## Compilation Status
✅ Contract compiles successfully with Clarity v3
✅ All functions implemented
✅ Ready for deployment and testing
