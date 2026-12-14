CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  type VARCHAR(30) NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  event_date TIMESTAMPTZ NOT NULL,
  location VARCHAR(200),
  confidentiality visibility_level NOT NULL DEFAULT 'PUBLIC',
  published_by UUID NOT NULL REFERENCES users(id),
  published_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  is_official BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE event_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  submitted_by UUID NOT NULL REFERENCES members(id),
  event_type VARCHAR(30) NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  event_date TIMESTAMPTZ NOT NULL,
  location VARCHAR(200),
  affected_members UUID[],
  confidentiality visibility_level NOT NULL DEFAULT 'PUBLIC',
  status event_report_status NOT NULL DEFAULT 'SUBMITTED',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_event_reports_status ON event_reports(status);

CREATE TABLE event_attachments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID REFERENCES events(id) ON DELETE CASCADE,
  event_report_id UUID REFERENCES event_reports(id) ON DELETE CASCADE,
  file_id UUID NOT NULL REFERENCES files(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE event_approvals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID REFERENCES events(id),
  event_report_id UUID REFERENCES event_reports(id),
  actor_id UUID NOT NULL REFERENCES users(id),
  action VARCHAR(30) NOT NULL,
  from_status VARCHAR(30),
  to_status VARCHAR(30),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE contributions
  ADD CONSTRAINT fk_contributions_event
  FOREIGN KEY (event_id) REFERENCES events(id);

CREATE TABLE event_contributions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID NOT NULL REFERENCES events(id),
  title VARCHAR(200) NOT NULL,
  goal_amount NUMERIC(12,2) NOT NULL,
  per_member_amount NUMERIC(12,2) NOT NULL,
  deadline TIMESTAMPTZ,
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
