# Phase 1 implementation plan

## Sprint 0 — repository and engineering baseline
- Create GTP-owned private GitHub repository and protect default branch.
- Add CODEOWNERS, pull-request review, secret scanning, dependency scanning and CI.
- Pin toolchain versions and document local setup.

## Sprint 1 — local foundation
- Run PostgreSQL locally.
- Apply Flyway V1 migration.
- Add integration tests for schema, constraints and database connectivity.
- Add CI build/test workflow.

## Sprint 2 — identity and staff access
- Select identity provider and configure distinct customer/admin app clients.
- Implement OIDC/JWT validation, MFA, role mapping and session controls.
- Provision AM as Super Admin through controlled identity onboarding; never hardcode credentials.

## Sprint 3 — customers and accounts
- Implement customer create/read/update workflows with validation and audit events.
- Implement account opening state machine and asset/network eligibility.
- Add authorization tests for all six staff roles.

## Sprint 4 — ledger
- Implement journal draft, validation and atomic posting service.
- Enforce per-asset debit/credit equality in the posting transaction.
- Add idempotency, concurrency control, reversal entries and property-based tests.
- Add balance projection and reconciliation tests.

## Sprint 5 — simulated transactions
- Implement synthetic deposit/withdrawal/transfer state machines.
- No live partner connectivity or real money movement.
- Add duplicate webhook, replay, timeout and partial-failure tests.

## Sprint 6 — UI integration
- Connect customer and admin portals to documented APIs.
- Add explicit DEMO labels for synthetic data.
- Add audit views and operational error handling.

## Release gates
- Independent accounting review of ledger design and test evidence.
- Threat model and independent penetration test.
- Backup restoration and disaster recovery exercise.
- Regulatory counsel review and partner approvals.
- Reconciliation and operational runbooks approved.
