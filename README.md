# GTP Unified Core — Foundation v1.0

Proposed proprietary foundation for GTP's unified fiat and crypto financial platform.

> Development scaffold only. This package is not production banking software and does not move, custody, or safeguard real customer funds. All sample operations must use synthetic data until the system has passed accounting, security, legal, regulatory, and partner reviews.

## Repository layout

- `apps/customer-web/` — customer-facing Next.js application scaffold
- `apps/admin-portal/` — private GTP staff portal scaffold
- `apps/mobile-app/` — React Native implementation plan
- `backend/` — Java 21 / Spring Boot modular backend scaffold
- `backend/src/main/resources/db/migration/` — PostgreSQL migrations
- `infra/terraform/` — AWS infrastructure implementation plan and starter variables
- `docs/` — architecture, API and delivery plan
- `security/` — security baseline and production gates

## Initial technology choices

- Java 21, Spring Boot 3, Spring Security, Flyway
- PostgreSQL 16+
- Next.js / React / TypeScript for both web portals
- React Native for mobile (later milestone)
- AWS region `us-east-2`
- GitHub private repository

Versions must be pinned and reviewed at implementation time. This scaffold intentionally avoids embedding cloud credentials, payment keys, custody credentials, or customer data.

## Local development prerequisites

- Java 21
- Maven 3.9+
- PostgreSQL 16+
- Node.js LTS and npm
- Docker (optional for local services)

## Backend quick start

1. Create a local PostgreSQL database named `gtp_dev`.
2. Set `GTP_DB_URL`, `GTP_DB_USERNAME`, and `GTP_DB_PASSWORD` in your local environment.
3. Run `cd backend && mvn spring-boot:run`.
4. Check `GET /actuator/health`.

Never commit `.env` files, credentials, private keys, tokens, or real customer information.

## Important accounting design rules

- Posted journal entries are append-only; corrections use reversing entries.
- Each journal entry must balance per asset/currency before posting.
- Do not aggregate unlike assets as if they were the same currency.
- Available balance is derived from posted entries and active holds; it is not a freely editable field.
- External payment and custody events require authenticated, replay-safe ingestion and reconciliation.
- A transaction is not `COMPLETED` merely because an instruction was submitted; completion depends on the relevant execution and settlement evidence.

## Not included

No live bank connection, card issuing, blockchain signing, custody, KYC provider, AML screening, money movement, production AWS deployment, or regulatory approval is included. Those require separately contracted and approved providers and implementation reviews.
