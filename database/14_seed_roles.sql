INSERT INTO roles (code, name, is_leadership) VALUES
('CHAIR', 'Mwenyekiti', TRUE),
('VICE_CHAIR', 'Makamu Mwenyekiti', TRUE),
('CONSTITUTION_MINISTER', 'Waziri wa Katiba na Sheria', TRUE),
('DEPUTY_CONSTITUTION_MINISTER', 'Naibu Waziri', TRUE),
('SECRETARY', 'Katibu Mkuu', TRUE),
('DEPUTY_SECRETARY', 'Naibu Katibu Mkuu', TRUE),
('DISCIPLINE_HEAD', 'Mkuu wa Nidhamu', TRUE),
('DEPUTY_DISCIPLINE_HEAD', 'Naibu Mkuu wa Nidhamu', TRUE),
('ACCOUNTANT', 'Mhasibu', TRUE),
('DEPUTY_ACCOUNTANT', 'Naibu Mhasibu', TRUE),
('MEMBER', 'Mwanachama wa Kawaida', FALSE);

INSERT INTO contribution_types (code, name) VALUES
('REGULAR', 'Michango ya Kawaida'),
('WEDDING', 'Harusi'),
('FUNERAL', 'Msiba'),
('MEDICAL', 'Matibabu'),
('DEVELOPMENT', 'Maendeleo'),
('SPECIAL', 'Maalum');

INSERT INTO event_types (code, name) VALUES
('WEDDING', 'Harusi'),
('FUNERAL', 'Msiba'),
('ILLNESS', 'Ugonjwa'),
('ACCIDENT', 'Ajali'),
('EMERGENCY', 'Dharura'),
('MEETING', 'Mkutano'),
('DEVELOPMENT', 'Maendeleo'),
('OTHER', 'Nyingine');

INSERT INTO settings (key, value) VALUES
('expense_approval_threshold', '500000'),
('constitution_current_version', '0');
