# Cosmic Chef Showdown 

An interstellar culinary competition platform on the Stacks blockchain where chefs from across the galaxy compete for the title of Master Chef and claim the ultimate prize.

## Overview

Cosmic Chef Showdown brings the excitement of cooking competitions to Web3. Chefs stake their reputation (STX tokens) to enter episodes, compete against fellow cooks, and one Master Chef emerges victorious with the entire reward pot.

## Key Features

- **Episodic Competition**: Each cooking showdown is a unique episode
- **Reward Pot**: All entry deposits combine into the grand prize
- **Fair Selection**: Master Chef chosen through blockchain randomness
- **Judges' Cut**: 5% commission supports the competition infrastructure
- **Culinary Legends**: Permanent record of all Master Chefs

## Contract Details

### Constants

- **Kitchen Entry Deposit**: 1 STX (1,000,000 micro-STX)
- **Min Chefs**: 2 competitors required
- **Max Chefs**: 100 competitors per episode
- **Judges' Cut**: 5% of total reward pot

### Main Functions

#### `start-new-showdown`
Launches a new culinary episode (Head Judge only)

#### `enter-kitchen`
Join the current cooking competition by paying entry deposit

#### `crown-master-chef`
Completes the episode and awards the Master Chef title

#### `judge-declare-winner`
Allows Head Judge to manually conclude an episode

### Read-Only Functions

- `get-competition-info`: Returns current episode details
- `get-current-competitors`: Lists all participating chefs
- `is-chef-competing`: Check if address is in current episode
- `get-culinary-legend`: View historical competition winners

## How to Compete

1. Wait for a new showdown episode to begin
2. Call `enter-kitchen` with 1 STX entry deposit
3. Competition runs until minimum chefs or max capacity
4. Master Chef automatically crowned when ready
5. Winner takes home the entire pot minus judges' cut

## Selection Algorithm

The Master Chef is determined through a provably fair algorithm using:
- Previous block timestamp
- Current blockchain height  
- Total accumulated reward pot

Each element adds entropy to ensure unpredictable but verifiable results.

## Security Measures

- Restricted control functions for Head Judge
- No duplicate entries allowed
- Strict capacity enforcement
- Emergency shutdown capabilities
- Protected fund recovery system

## Competition States

- **Open**: Accepting new chef registrations
- **Closed**: Episode concluded, awaiting next showdown
- **Emergency**: Head Judge initiated pause

## Deployment Instructions

Use Clarinet or Stacks CLI to deploy:

```bash
clarinet check
clarinet test
clarinet deploy cosmic-chef-showdown
```

## Testing

Run the included test suite:

```bash
clarinet test
```

## Future Enhancements

- Multi-round competitions
- Specialty categories (desserts, entrees, etc.)
- Team-based cooking challenges
- NFT badges for Master Chefs

## Contact

Open an issue for support or feature requests.

---
