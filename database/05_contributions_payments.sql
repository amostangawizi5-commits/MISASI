CREATE TABLE contributions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(200) NOT NULL,
  type VARCHAR(30) NOT NULL,
  amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
  deadline TIMESTAMPTZ,
  target_members INT,
  created_by UUID NOT NULL REFERENCES users(id),
  event_id UUID,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE contribution_payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  contribution_id UUID NOT NULL REFERENCES contributions(id),
  member_id UUID NOT NULL REFERENCES members(id),
  amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  reference VARCHAR(100) NOT NULL,
  payer_phone VARCHAR(20),
  provider VARCHAR(30),
  psp_request_ref VARCHAR(100) UNIQUE,
  psp_operator VARCHAR(80),
  psp_receipt VARCHAR(100),
  psp_status VARCHAR(40),
  failure_reason TEXT,
  status payment_status NOT NULL DEFAULT 'PENDING_VERIFICATION',
  verified_by UUID REFERENCES users(id),
  verified_at TIMESTAMPTZ,
  rejected_by UUID REFERENCES users(id),
  rejected_at TIMESTAMPTZ,
  rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_payments_status ON contribution_payments(status);
CREATE INDEX idx_payments_contribution_member
  ON contribution_payments(contribution_id, member_id);

CREATE TABLE files (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  storage_key TEXT UNIQUE NOT NULL,
  original_name VARCHAR(255) NOT NULL,
  mime_type VARCHAR(100) NOT NULL,
  size_bytes INT NOT NULL,
  uploaded_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE payment_receipts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  payment_id UUID NOT NULL REFERENCES contribution_payments(id) ON DELETE CASCADE,
  file_id UUID NOT NULL REFERENCES files(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE payment_reversals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  payment_id UUID NOT NULL REFERENCES contribution_payments(id),
  reversed_by UUID NOT NULL REFERENCES users(id),
  reason TEXT NOT NULL,
  reversed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
