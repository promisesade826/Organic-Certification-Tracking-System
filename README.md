# Organic Certification Tracking System

A comprehensive blockchain-based system for tracking organic products from seed to shelf using Clarity smart contracts.

## Overview

This system provides end-to-end traceability for organic products, ensuring authenticity and compliance throughout the supply chain. It tracks five critical stages:

1. **Seed Sourcing & Planting** - Verification of organic seed origins and planting practices
2. **Cultivation Monitoring** - Tracking pesticide/fertilizer usage and compliance
3. **Harvest & Processing** - Certification of processing facilities and methods
4. **Distribution Chain** - Chain of custody tracking through supply chain
5. **Consumer Verification** - Final authenticity verification for consumers

## Architecture

The system consists of five interconnected Clarity smart contracts:

### Core Contracts

1. **`seed-tracker.clar`** - Manages organic seed sourcing and planting verification
2. **`cultivation-monitor.clar`** - Monitors pesticide/fertilizer usage and compliance
3. **`harvest-processor.clar`** - Handles harvest and processing facility certification
4. **`chain-custody.clar`** - Tracks product movement through distribution
5. **`consumer-verify.clar`** - Provides consumer verification and authenticity checks

## Key Features

- **Immutable Records** - All certification data stored permanently on blockchain
- **Multi-Stage Verification** - Each stage requires proper certification before proceeding
- **Role-Based Access** - Different permissions for farmers, processors, distributors, and consumers
- **Compliance Tracking** - Automated monitoring of organic standards compliance
- **Consumer Transparency** - Public verification of product authenticity

## Data Flow

\`\`\`
Seed Sourcing → Cultivation → Harvest/Processing → Distribution → Consumer Verification
\`\`\`

Each stage creates immutable records that feed into the next stage, ensuring complete traceability.

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js 18+ for testing
- Basic understanding of Clarity smart contracts

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd organic-certification-tracker

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage

1. **Register as Stakeholder** - Farmers, processors, and distributors must register
2. **Create Product Batch** - Start tracking with seed sourcing verification
3. **Update at Each Stage** - Add certifications as product moves through supply chain
4. **Consumer Verification** - End consumers can verify product authenticity

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test                    # Run all tests
npm run test:watch         # Run tests in watch mode
npm run test:coverage      # Generate coverage report
\`\`\`

## Contract Interactions

### For Farmers
- Register organic certification
- Record seed sourcing details
- Update cultivation practices
- Submit harvest data

### For Processors
- Register processing facility
- Record processing methods
- Update batch status
- Transfer custody

### For Distributors
- Record custody transfers
- Update location tracking
- Maintain cold chain data
- Transfer to retailers

### For Consumers
- Verify product authenticity
- View complete supply chain history
- Check organic certifications
- Report issues or concerns

## Compliance Standards

The system enforces compliance with major organic certification standards:

- USDA Organic
- EU Organic Regulation
- JAS Organic (Japan)
- Custom certification requirements

## Security Features

- **Access Control** - Role-based permissions for all operations
- **Data Integrity** - Cryptographic hashing of all records
- **Audit Trail** - Complete history of all changes and updates
- **Fraud Prevention** - Multi-party verification requirements

## API Reference

Each contract exposes public functions for interaction:

- `register-stakeholder` - Register new participants
- `create-batch` - Start new product tracking
- `update-status` - Update batch at each stage
- `verify-authenticity` - Check product authenticity
- `get-history` - Retrieve complete supply chain history

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
