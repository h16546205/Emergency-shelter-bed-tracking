# Emergency Shelter Bed Tracking System

## Overview

The Emergency Shelter Bed Tracking System is a blockchain-based platform designed to manage homeless services by tracking shelter capacity, coordinating intake processes, monitoring bed availability, and connecting individuals to supportive services. This decentralized approach ensures transparency, real-time updates, and efficient resource allocation across multiple shelters.

## Problem Statement

Homeless services organizations face significant challenges in:
- **Real-time bed availability tracking** across multiple shelter facilities
- **Coordinating intake processes** efficiently during high-demand periods
- **Managing occupancy levels** to prevent overcrowding or underutilization
- **Connecting clients to supportive services** beyond basic shelter
- **Maintaining accurate capacity data** for emergency response planning

Traditional centralized systems often suffer from data silos, delayed updates, and lack of coordination between different service providers.

## Solution

This smart contract system provides a decentralized platform that enables:

### Core Features

1. **Shelter Registration & Management**
   - Register shelter facilities with capacity information
   - Update shelter details and operational status
   - Track shelter administrators and authorized personnel

2. **Bed Availability Tracking**
   - Real-time bed occupancy monitoring
   - Automatic capacity calculations
   - Emergency bed reservation system
   - Bed type categorization (standard, accessible, family units)

3. **Intake Coordination**
   - Streamlined client intake process
   - Priority-based bed assignment
   - Waitlist management for full shelters
   - Intake status tracking

4. **Occupancy Management**
   - Check-in/check-out functionality
   - Length of stay tracking
   - Occupancy history and analytics
   - Overflow prevention mechanisms

5. **Support Services Integration**
   - Link clients to case management services
   - Track service referrals and follow-ups
   - Connect to medical, mental health, and employment resources
   - Service utilization reporting

6. **Capacity Monitoring**
   - System-wide capacity dashboards
   - Utilization rate calculations
   - Trend analysis for planning purposes
   - Emergency capacity alerts

## Technical Architecture

### Smart Contract: `shelter-bed-coordinator`

The core contract manages all aspects of the shelter bed tracking system through a series of public and read-only functions.

#### Data Structures

- **Shelters Map**: Stores shelter information including capacity, location, and current occupancy
- **Beds Map**: Tracks individual bed status, type, and assignment
- **Clients Map**: Maintains client intake information and service connections
- **Waitlist Map**: Manages priority-based waiting lists for bed assignments
- **Services Map**: Tracks supportive service referrals and outcomes

#### Key Functions

**Administrative Functions:**
- `register-shelter`: Add new shelter facilities to the system
- `update-shelter-capacity`: Modify shelter capacity as needed
- `deactivate-shelter`: Temporarily or permanently disable a shelter

**Bed Management Functions:**
- `update-bed-availability`: Real-time bed status updates
- `reserve-bed`: Emergency bed reservation system
- `assign-bed`: Assign available beds to clients

**Client Services Functions:**
- `process-intake`: Handle new client intake
- `check-in-client`: Register client check-in
- `check-out-client`: Process client departure
- `add-to-waitlist`: Manage waitlist for full shelters

**Support Coordination Functions:**
- `link-support-service`: Connect clients to services
- `update-service-status`: Track service delivery progress

**Reporting Functions:**
- `get-shelter-status`: Retrieve current shelter information
- `get-system-capacity`: Calculate total system capacity
- `get-occupancy-rate`: Generate utilization statistics

## Use Cases

### For Shelter Operators
- Efficiently manage bed inventory and availability
- Streamline intake processes during high-demand periods
- Coordinate with other shelters to place clients
- Track service delivery and outcomes

### For Case Managers
- Quickly locate available beds for clients
- Access client service history across shelters
- Coordinate comprehensive support service delivery
- Monitor client progress and transitions

### For City/County Administrators
- Monitor system-wide capacity in real-time
- Analyze utilization trends for funding decisions
- Plan for seasonal demand fluctuations
- Coordinate emergency response during crises

### For Clients
- Transparent waitlist management
- Consistent service across multiple providers
- Coordinated support service delivery
- Privacy-protected service history

## Benefits

### Transparency
Blockchain-based tracking ensures all stakeholders have access to accurate, real-time data without centralized control.

### Efficiency
Automated coordination reduces administrative burden and speeds up intake processes.

### Accountability
Immutable records of bed assignments, services, and outcomes enable better program evaluation.

### Coordination
Breaking down data silos enables better collaboration between service providers.

### Scalability
The system can easily accommodate new shelters and service providers as the network grows.

## Getting Started

### Prerequisites
- Clarinet CLI tool installed
- Basic understanding of Clarity smart contracts
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/h16546205/Emergency-shelter-bed-tracking.git

# Navigate to project directory
cd Emergency-shelter-bed-tracking

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run test suite
npm test

# Check contract syntax
clarinet check

# Run in console for interactive testing
clarinet console
```

## Development Roadmap

### Phase 1 (Current)
- ✅ Core shelter registration and bed tracking
- ✅ Basic intake coordination
- ✅ Support service linking

### Phase 2 (Planned)
- Multi-language support for diverse populations
- Mobile application for field workers
- Integration with existing HMIS systems
- Advanced analytics and predictive modeling

### Phase 3 (Future)
- Cross-jurisdiction coordination
- AI-powered bed placement optimization
- Integrated payment processing for services
- Comprehensive outcome tracking

## Security Considerations

- Role-based access control for sensitive operations
- Data privacy protections for client information
- Audit trails for all critical actions
- Emergency override capabilities for crisis situations

## Contributing

We welcome contributions from the community. Please review our contributing guidelines and submit pull requests for review.

## License

This project is released under the MIT License. See LICENSE file for details.

## Support

For questions, issues, or support requests, please open an issue on GitHub or contact the development team.

## Acknowledgments

This system was developed to support homeless services organizations in their mission to provide dignified shelter and pathways to stable housing for vulnerable populations.
