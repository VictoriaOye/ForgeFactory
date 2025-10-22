# Forge Factory

## Overview
Forge Factory is a decentralized token creation platform that allows users to create and manage custom fungible tokens with configurable parameters. This smart contract serves as a factory pattern for token deployment.

## Features

### Core Functionality
1. **Token Creation**: Users can create custom fungible tokens with:
   - Custom name and symbol
   - Configurable decimals (0-8)
   - Initial total supply
   - Rich metadata (description, image URI, website)

2. **Token Registry**: Maintains a complete registry of all created tokens with:
   - Creator information
   - Creation timestamp
   - Active/inactive status
   - Token parameters

3. **Token Management**:
   - Transfer tokens between accounts
   - Update token metadata (creator only)
   - Toggle token active status
   - Track creator's token portfolio

4. **Admin Controls**:
   - Configurable creation fee
   - Factory pause mechanism
   - Owner-only administrative functions

### Data Structures

**Tokens Map**: Stores core token information
- Creator address
- Name, symbol, decimals
- Total supply
- Creation block height
- Active status

**Token Balances**: Tracks token ownership
- Token ID + Owner principal mapping
- Balance amounts

**Token Metadata**: Extended token information
- UTF-8 description (up to 256 chars)
- Optional image URI
- Optional website link

**Creator Tokens**: Links creators to their tokens
- Supports up to 50 tokens per creator

## Use Cases

1. **Project Token Launches**: Projects can quickly deploy their own tokens
2. **Community Tokens**: DAOs and communities can create governance tokens
3. **Loyalty Programs**: Businesses can issue loyalty/reward tokens
4. **Gaming Assets**: Game developers can create in-game currency tokens
5. **Educational Purpose**: Learn token economics and distribution

## Key Functions

### Read-Only
- `get-token-info`: Retrieve token details
- `get-token-metadata`: Get extended metadata
- `get-balance`: Check token balance for an account
- `get-total-tokens`: Total number of tokens created
- `get-creator-tokens`: List tokens created by a user

### Public
- `create-token`: Deploy a new token
- `transfer`: Transfer tokens between accounts
- `update-token-metadata`: Update token information (creator only)
- `toggle-token-status`: Activate/deactivate a token

### Admin
- `set-creation-fee`: Update token creation fee
- `toggle-factory-pause`: Pause/resume factory operations

## Security Features
- Creator-only metadata updates
- Balance validation on transfers
- Factory pause mechanism for emergencies
- Owner-only admin functions
- Parameter validation on token creation

## Future Enhancements
- Minting/burning capabilities
- Token approval mechanisms
- Batch transfers
- Token swapping functionality
- Integration with DEX protocols