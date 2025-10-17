
Overview

This project implements a simple on-chain tracker for farm produce. It models produce batches and their lifecycle, and provides a separate quality reporting module. There are no cross-contract calls or traits. All state and logic are contained within each contract.

Contracts

1) produce
- Registers produce batches with an owner, product name, origin, quantity, holder, and status.
- Supports transfer of custody, delivery acknowledgment, sale of units, and rejection.
- Provides read-only queries for batch data and a status name helper.

2) quality
- Records a quality report for a batch id with inspector, grade, notes, and timestamp.
- Allows the original inspector to update or clear a report.
- Provides read-only queries for report data.

Key Concepts

- Batch: Uniquely identified by an unsigned integer id, with product name, origin, quantity, current holder, and status.
- Statuses: created, in-transit, delivered, sold, rejected.
- Inspector: Principal that submits or updates a quality report in the quality contract.

Constraints

- No cross-contract calls and no trait usage.
- Clean, minimal implementation using proper Clarity data types.
- Two .clar contracts with valid syntax.

Getting Started

- Install Clarinet.
- Run clarinet check to verify contracts.
- Extend tests under tests/ to model desired scenarios.

Status Flow

- create-batch: created
- transfer-batch: in-transit
- receive-batch: delivered
- sell-batch: quantity decreases; status set to sold when quantity reaches 0
- reject-batch: rejected

Permissions

- Only the current holder can transfer, receive, sell, or reject a batch.
- The creator is set as the initial owner and holder on creation.
