# ChainProof - On-Chain Credential System

## Overview

ChainProof is a Solidity smart contract that allows a community admin to issue non-transferable on-chain credentials to members.

Each credential contains:
- Title
- Level (1 = Basic, 2 = Intermediate, 3 = Advanced)
- Timestamp

Members accumulate credentials over time, and a trust score is calculated based on the quantity and quality of credentials earned.

## Features

- Admin-only credential issuance
- Multiple credentials per wallet
- Public credential lookup
- Trust score calculation
- Access gating based on trust score
- Non-transferable credentials
- Duplicate credential protection

## Trust Score Formula

Level 1 = 10 points

Level 2 = 25 points

Level 3 = 50 points

This rewards both the number of credentials and the difficulty/importance of the contribution.

## Duplicate Credential Handling

Duplicate credential titles for the same address are rejected to prevent artificial inflation of trust scores.

## Non-Transferability

Credentials are permanently tied to the wallet address they were issued to. No transfer mechanism exists, preserving the integrity of reputation.

## Screenshots

See the screenshots folder for:
- Successful accessGranted() call
- Failed accessGranted() call