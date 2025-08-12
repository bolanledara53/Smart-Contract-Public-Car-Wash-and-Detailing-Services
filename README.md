# Smart Contract Public Car Wash and Detailing Services

A comprehensive blockchain-based system for managing public car wash and detailing facilities, ensuring regulatory compliance, environmental protection, and operational transparency.

## System Overview

This smart contract system consists of five interconnected contracts that manage different aspects of car wash operations:

### 1. Facility Licensing Contract (`facility-licensing.clar`)
- Issues and manages permits for automated and self-service car washing facilities
- Tracks license status, expiration dates, and renewal requirements
- Manages facility registration and compliance status

### 2. Water Recycling Compliance Contract (`water-recycling.clar`)
- Ensures car washes implement proper water recycling systems
- Monitors water usage efficiency and recycling rates
- Tracks compliance with environmental water conservation standards

### 3. Chemical Usage Monitoring Contract (`chemical-monitoring.clar`)
- Tracks usage of soaps, waxes, and cleaning chemicals
- Ensures compliance with safety regulations and environmental standards
- Monitors chemical inventory and disposal procedures

### 4. Wastewater Treatment Oversight Contract (`wastewater-treatment.clar`)
- Monitors treatment of wash water before discharge
- Ensures compliance with storm drain protection regulations
- Tracks water quality metrics and treatment effectiveness

### 5. Equipment Maintenance Tracking Contract (`equipment-maintenance.clar`)
- Manages maintenance schedules for washing equipment
- Tracks safety system inspections and certifications
- Ensures operational safety and equipment reliability

## Key Features

- **Regulatory Compliance**: Automated tracking of all regulatory requirements
- **Environmental Protection**: Comprehensive monitoring of water usage and chemical disposal
- **Operational Transparency**: Public visibility into facility compliance status
- **Automated Alerts**: Smart contract triggers for maintenance and compliance deadlines
- **Multi-stakeholder Access**: Different permission levels for operators, regulators, and inspectors

## Contract Architecture

Each contract operates independently while sharing common data structures and validation logic. The system uses:

- **Principal-based Access Control**: Different roles for facility owners, inspectors, and regulators
- **Time-based Compliance Tracking**: Automated expiration and renewal management
- **Event Logging**: Comprehensive audit trail for all operations
- **Data Validation**: Strict input validation and error handling

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
git clone <repository-url>
cd car-wash-smart-contracts
npm install
clarinet check
\`\`\`

### Running Tests
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Registering a New Facility
\`\`\`clarity
(contract-call? .facility-licensing register-facility
"Downtown Car Wash"
"123 Main St"
u10)  ;; 10 wash bays
\`\`\`

### Recording Water Usage
\`\`\`clarity
(contract-call? .water-recycling log-water-usage
u1000  ;; gallons used
u800   ;; gallons recycled
block-height)
\`\`\`

### Scheduling Equipment Maintenance
\`\`\`clarity
(contract-call? .equipment-maintenance schedule-maintenance
"Wash Bay 1 - Pressure System"
(+ block-height u1440))  ;; maintenance in ~10 days
\`\`\`

## Compliance Requirements

### Environmental Standards
- Minimum 80% water recycling rate
- Approved chemical usage only
- Regular wastewater quality testing
- Storm drain protection compliance

### Safety Standards
- Monthly equipment inspections
- Chemical storage compliance
- Emergency shutdown systems
- Worker safety protocols

### Licensing Requirements
- Annual license renewal
- Facility inspections
- Insurance verification
- Operational compliance audits

## Error Codes

| Code | Description |
|------|-------------|
| u100 | Unauthorized access |
| u101 | Invalid facility ID |
| u102 | License expired |
| u103 | Compliance violation |
| u104 | Invalid parameters |
| u105 | Equipment not found |
| u106 | Maintenance overdue |
| u107 | Chemical limit exceeded |
| u108 | Water quality violation |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For technical support or questions about implementation, please open an issue in the repository or contact the development team.
