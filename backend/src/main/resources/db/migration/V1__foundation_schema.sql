-- GTP Foundation v1.0 — synthetic/development schema.
-- Financial amounts use NUMERIC, never floating point. Posted journal rows are append-only by application policy.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_type VARCHAR(20) NOT NULL CHECK (customer_type IN ('PERSONAL','BUSINESS','CORPORATE')),
  legal_name VARCHAR(200) NOT NULL,
  email VARCHAR(320),
  country_code CHAR(2),
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','ACTIVE','RESTRICTED','CLOSED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX ux_customers_email_lower ON customers (lower(email)) WHERE email IS NOT NULL;

CREATE TABLE assets (
  code VARCHAR(16) PRIMARY KEY,
  asset_type VARCHAR(10) NOT NULL CHECK (asset_type IN ('FIAT','CRYPTO')),
  display_name VARCHAR(80) NOT NULL,
  precision SMALLINT NOT NULL CHECK (precision BETWEEN 0 AND 18),
  network_code VARCHAR(40),
  enabled BOOLEAN NOT NULL DEFAULT FALSE,
  CHECK ((asset_type = 'FIAT' AND network_code IS NULL) OR asset_type = 'CRYPTO')
);
INSERT INTO assets(code,asset_type,display_name,precision,enabled) VALUES
 ('USD','FIAT','US Dollar',2,false),('GBP','FIAT','British Pound',2,false),
 ('EUR','FIAT','Euro',2,false),('CAD','FIAT','Canadian Dollar',2,false),
 ('AED','FIAT','UAE Dirham',2,false),('INR','FIAT','Indian Rupee',2,false),
 ('BTC','CRYPTO','Bitcoin',8,false),('ETH','CRYPTO','Ethereum',18,false),
 ('USDT','CRYPTO','Tether',6,false),('USDC','CRYPTO','USD Coin',6,false);

CREATE TABLE customer_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES customers(id),
  asset_code VARCHAR(16) NOT NULL REFERENCES assets(code),
  account_kind VARCHAR(20) NOT NULL CHECK (account_kind IN ('FIAT_BALANCE','CRYPTO_BALANCE')),
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','ACTIVE','FROZEN','CLOSED')),
  external_reference VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(customer_id, asset_code, account_kind)
);

CREATE TABLE ledger_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account_code VARCHAR(60) NOT NULL UNIQUE,
  account_name VARCHAR(160) NOT NULL,
  asset_code VARCHAR(16) NOT NULL REFERENCES assets(code),
  account_class VARCHAR(20) NOT NULL CHECK (account_class IN ('ASSET','LIABILITY','EQUITY','INCOME','EXPENSE')),
  customer_account_id UUID REFERENCES customer_accounts(id),
  is_control_account BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE journal_entries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reference VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(300) NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT','POSTED','REVERSED')),
  idempotency_key VARCHAR(120) UNIQUE,
  effective_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  posted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE ledger_postings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  journal_entry_id UUID NOT NULL REFERENCES journal_entries(id),
  ledger_account_id UUID NOT NULL REFERENCES ledger_accounts(id),
  asset_code VARCHAR(16) NOT NULL REFERENCES assets(code),
  direction VARCHAR(6) NOT NULL CHECK (direction IN ('DEBIT','CREDIT')),
  amount NUMERIC(38,18) NOT NULL CHECK (amount > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_postings_entry ON ledger_postings(journal_entry_id);
CREATE INDEX ix_postings_account_asset ON ledger_postings(ledger_account_id, asset_code);

CREATE TABLE transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reference VARCHAR(80) NOT NULL UNIQUE,
  customer_id UUID NOT NULL REFERENCES customers(id),
  transaction_type VARCHAR(24) NOT NULL CHECK (transaction_type IN ('DEPOSIT','WITHDRAWAL','TRANSFER','EXCHANGE','CRYPTO_TRANSFER')),
  status VARCHAR(24) NOT NULL DEFAULT 'CREATED' CHECK (status IN ('CREATED','PENDING_REVIEW','SUBMITTED','PROCESSING','SETTLED','FAILED','CANCELLED','ON_HOLD')),
  asset_code VARCHAR(16) NOT NULL REFERENCES assets(code),
  amount NUMERIC(38,18) NOT NULL CHECK (amount > 0),
  fee_amount NUMERIC(38,18) NOT NULL DEFAULT 0 CHECK (fee_amount >= 0),
  partner_reference VARCHAR(160),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_transactions_customer_created ON transactions(customer_id, created_at DESC);
CREATE INDEX ix_transactions_status_created ON transactions(status, created_at DESC);

CREATE TABLE transaction_holds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_account_id UUID NOT NULL REFERENCES customer_accounts(id),
  asset_code VARCHAR(16) NOT NULL REFERENCES assets(code),
  amount NUMERIC(38,18) NOT NULL CHECK (amount > 0),
  reason VARCHAR(200) NOT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','RELEASED','CONSUMED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  released_at TIMESTAMPTZ
);

CREATE TABLE admin_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  display_name VARCHAR(80) NOT NULL,
  login_subject VARCHAR(200) NOT NULL UNIQUE,
  role VARCHAR(24) NOT NULL CHECK (role IN ('SUPER_ADMIN','FINANCE','COMPLIANCE','OPERATIONS','CUSTOMER_SUPPORT','AUDITOR')),
  status VARCHAR(16) NOT NULL DEFAULT 'INVITED' CHECK (status IN ('INVITED','ACTIVE','DISABLED')),
  mfa_required BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE audit_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_type VARCHAR(16) NOT NULL CHECK (actor_type IN ('CUSTOMER','ADMIN','SYSTEM','PARTNER')),
  actor_reference VARCHAR(200) NOT NULL,
  action VARCHAR(120) NOT NULL,
  resource_type VARCHAR(80) NOT NULL,
  resource_reference VARCHAR(160),
  outcome VARCHAR(16) NOT NULL CHECK (outcome IN ('SUCCESS','DENIED','FAILED')),
  correlation_id UUID NOT NULL DEFAULT gen_random_uuid(),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_occurred ON audit_events(occurred_at DESC);

-- Important: balancing per journal entry and asset must be enforced in a transactional
-- posting service (and reinforced with database-side controls) before status becomes POSTED.
