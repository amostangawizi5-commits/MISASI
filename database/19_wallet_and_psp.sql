ALTER TABLE contribution_payments
  ADD COLUMN IF NOT EXISTS payer_phone VARCHAR(20),
  ADD COLUMN IF NOT EXISTS provider VARCHAR(30),
  ADD COLUMN IF NOT EXISTS psp_request_ref VARCHAR(100),
  ADD COLUMN IF NOT EXISTS psp_operator VARCHAR(80),
  ADD COLUMN IF NOT EXISTS psp_receipt VARCHAR(100),
  ADD COLUMN IF NOT EXISTS psp_status VARCHAR(40),
  ADD COLUMN IF NOT EXISTS failure_reason TEXT;

CREATE UNIQUE INDEX IF NOT EXISTS idx_contribution_payments_psp_request_ref
  ON contribution_payments(psp_request_ref) WHERE psp_request_ref IS NOT NULL;

CREATE TABLE IF NOT EXISTS contribution_wallet_ledger (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  payment_id UUID UNIQUE NOT NULL REFERENCES contribution_payments(id),
  contribution_id UUID NOT NULL REFERENCES contributions(id),
  amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  entry_type VARCHAR(10) NOT NULL CHECK (entry_type IN ('CREDIT', 'DEBIT')),
  provider VARCHAR(80),
  reference VARCHAR(100),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS wallet_transfer_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  requester_id UUID NOT NULL REFERENCES users(id),
  recipient_phone VARCHAR(20) NOT NULL,
  amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  reason TEXT NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'PENDING_APPROVAL',
  reserved_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
  psp_request_ref VARCHAR(100) UNIQUE,
  psp_operator VARCHAR(80),
  psp_receipt VARCHAR(100),
  failure_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS wallet_transfer_approvals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID NOT NULL REFERENCES wallet_transfer_requests(id) ON DELETE CASCADE,
  approver_id UUID NOT NULL REFERENCES users(id),
  decision VARCHAR(10) NOT NULL CHECK (decision IN ('APPROVED', 'REJECTED')),
  note TEXT,
  decided_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (request_id, approver_id)
);

CREATE TABLE IF NOT EXISTS wallet_transfer_approval_tokens (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID NOT NULL REFERENCES wallet_transfer_requests(id) ON DELETE CASCADE,
  approver_id UUID NOT NULL REFERENCES users(id),
  token_hash VARCHAR(128) UNIQUE NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  used_at TIMESTAMPTZ,
  UNIQUE (request_id, approver_id)
);

CREATE TABLE IF NOT EXISTS wallet_transfer_ledger (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID UNIQUE NOT NULL REFERENCES wallet_transfer_requests(id),
  amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  entry_type VARCHAR(10) NOT NULL CHECK (entry_type = 'DEBIT'),
  provider VARCHAR(80),
  reference VARCHAR(100),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
