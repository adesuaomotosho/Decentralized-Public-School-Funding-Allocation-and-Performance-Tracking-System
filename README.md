# Decentralized Public School Funding Allocation and Performance Tracking System

A blockchain-based system for transparent and efficient management of public school resources, built on the Stacks blockchain using Clarity smart contracts.

## System Overview

This system consists of five independent smart contracts that work together to create a comprehensive school management platform:

### 1. Student Funding Distribution Contract (`student-funding.clar`)
- Allocates funding based on student demographics and special needs
- Tracks per-pupil funding amounts
- Manages funding distribution to schools
- Supports weighted funding for students with additional needs

### 2. Teacher Performance Evaluation Contract (`teacher-performance.clar`)
- Records teacher performance metrics and evaluations
- Tracks professional development completion
- Manages performance-based incentives
- Maintains transparent evaluation history

### 3. School Resource Utilization Contract (`resource-utilization.clar`)
- Monitors school budget allocation and spending
- Tracks resource usage across different categories
- Provides transparency in financial management
- Generates utilization reports

### 4. Student Achievement Outcomes Contract (`student-achievement.clar`)
- Records standardized test scores and academic progress
- Tracks graduation rates and college readiness metrics
- Monitors achievement gaps across demographics
- Provides performance analytics

### 5. Parent Involvement Tracking Contract (`parent-involvement.clar`)
- Tracks parent participation in school activities
- Records volunteer hours and engagement metrics
- Manages parent-teacher conference attendance
- Incentivizes family engagement

## Key Features

- **Transparency**: All transactions and data are recorded on the blockchain
- **Accountability**: Immutable records ensure data integrity
- **Efficiency**: Automated processes reduce administrative overhead
- **Fairness**: Objective metrics and transparent allocation formulas
- **Privacy**: Student data is anonymized while maintaining utility

## Technical Architecture

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Testing Framework**: Vitest
- **Development Tools**: Clarinet

## Getting Started

### Prerequisites
- Node.js (v16 or higher)
- Clarinet CLI
- Stacks wallet for testing

### Installation

\`\`\`bash
npm install
clarinet check
\`\`\`

### Testing

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

Each contract operates independently but can be used together to create a comprehensive school management system. The contracts use standardized data formats to ensure compatibility.

## Security Considerations

- All contracts include proper access controls
- Input validation prevents malicious data entry
- Emergency pause functionality for critical issues
- Regular security audits recommended

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

MIT License - see LICENSE file for details
