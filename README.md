# Port Operations Coordination System

A comprehensive Clarity smart contract system for managing port operations, including ship scheduling, cargo handling, container tracking, customs processing, and equipment management.

## System Overview

This system consists of five interconnected smart contracts that handle different aspects of port operations:

1. **Ship Scheduling Contract** - Manages ship arrivals and berth allocations
2. **Cargo Operations Contract** - Coordinates loading/unloading operations
3. **Container Management Contract** - Tracks container storage and movements
4. **Customs Processing Contract** - Handles clearance and documentation
5. **Equipment Management Contract** - Manages shared equipment and maintenance

## Key Features

### Ship Scheduling & Berth Allocation
- Register ship arrivals with estimated time and cargo details
- Allocate berths based on availability and ship requirements
- Track berth occupancy and scheduling conflicts
- Update arrival/departure times

### Cargo Operations
- Coordinate loading and unloading operations
- Track cargo status throughout the process
- Manage operation priorities and scheduling
- Record operation completion and delays

### Container Management
- Track container locations within the port
- Manage storage area assignments
- Monitor container movements and transfers
- Handle container status updates

### Customs Processing
- Process customs clearance requests
- Track documentation status
- Manage inspection schedules
- Record clearance approvals and rejections

### Equipment Management
- Track shared equipment availability
- Schedule equipment maintenance
- Manage equipment assignments to operations
- Monitor equipment condition and usage

## Data Structures

### Ship Information
- Ship ID, name, and type
- Arrival/departure times
- Cargo manifest
- Berth assignment
- Current status

### Cargo Records
- Cargo ID and description
- Origin and destination
- Weight and volume
- Handling requirements
- Current location

### Container Data
- Container ID and type
- Current storage location
- Movement history
- Status and condition
- Associated cargo

### Customs Records
- Clearance request ID
- Required documentation
- Inspection status
- Approval/rejection details
- Processing timeline

### Equipment Information
- Equipment ID and type
- Current location and status
- Maintenance schedule
- Assignment details
- Condition reports

## Contract Interactions

The contracts work together to provide a complete port operations solution:

1. Ships register arrival → Berth allocation → Cargo operations begin
2. Cargo operations → Container assignments → Storage management
3. Customs processing runs parallel to cargo operations
4. Equipment is allocated based on operational needs
5. All activities are tracked and coordinated across contracts

## Security Features

- Role-based access control for different port personnel
- Input validation for all operations
- State consistency checks
- Error handling and recovery mechanisms
- Audit trails for all major operations

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Initialize the system with port configuration
3. Set up user roles and permissions
4. Begin registering ships and operations

## Testing

The system includes comprehensive tests using Vitest to verify:
- Contract deployment and initialization
- All major operations and edge cases
- Error handling and security measures
- Integration between contracts
- Performance under load

## Configuration

The system is configured through `Clarinet.toml` and includes all necessary dependencies and settings for development and deployment.
