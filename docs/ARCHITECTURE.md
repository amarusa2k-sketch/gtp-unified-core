# GTP Foundation v1.0 — Architecture decisions

## Confirmed project choices
- AWS development region: us-east-2 (Ohio)
- Source control: private GitHub repository owned by GTP
- One customer portal and one separate private admin portal
- One modular core engine supporting fiat and crypto asset accounting
- Initial fiat assets: USD, GBP, EUR, CAD, AED, INR
- Initial crypto assets: BTC, ETH, USDT, USDC; token networks must be explicitly configured
- Customer types: PERSONAL, BUSINESS, CORPORATE
- Staff roles: SUPER_ADMIN, FINANCE, COMPLIANCE, OPERATIONS, CUSTOMER_SUPPORT, AUDITOR
- Fiat funds held/processed by approved regulated banking partners
- Initial crypto custody through institutional custody provider
- Self-service customer transactions with risk controls and step-up review

## Architecture principles
1. A single authoritative, append-only double-entry journal is the accounting source of truth.
2. Balancing is enforced per asset and journal entry, not by converting unlike assets to a common number.
3. External money movement is represented as a state machine with partner evidence and reconciliation.
4. Customer and admin identity realms are separate; staff MFA is mandatory.
5. All financial operations are idempotent, traceable and auditable.
6. No direct database writes from web or mobile clients.
7. Production rollout is gated by regulatory permission mapping, partner contracts, independent security review and operational readiness.

## Ledger posting invariant
For each posted journal entry and asset code: total debits must equal total credits. Use NUMERIC precision appropriate to each asset. Do not use floating-point arithmetic for money. Posted entries are not edited; corrections use reversal and replacement entries.

## Account model
A customer has one identity/profile and multiple asset-specific accounts. Fiat and crypto accounts share the platform but retain asset-specific precision, networks, custody and settlement rules. USD, EUR and stablecoins are distinct assets in the ledger.

## Transaction lifecycle
CREATED -> PENDING_REVIEW (if applicable) -> SUBMITTED -> PROCESSING -> SETTLED, with FAILED, CANCELLED and ON_HOLD branches. A submitted instruction is not a settled transaction.
