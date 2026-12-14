const db = require("../config/db");

async function createComplaint({ filedBy, againstId, subject, description }) {
  const r = await db.query(
    `INSERT INTO complaints (filed_by, against_id, subject, description)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [filedBy, againstId || null, subject, description]
  );
  return r.rows[0];
}

async function listComplaints({ page = 1, limit = 20 } = {}) {
  const offset = (page - 1) * limit;
  const r = await db.query(
    `SELECT * FROM complaints ORDER BY created_at DESC LIMIT $1 OFFSET $2`,
    [limit, offset]
  );
  return { rows: r.rows, page, limit };
}

async function createCase({ caseNumber, memberId, openedBy, title, description }) {
  const r = await db.query(
    `INSERT INTO discipline_cases (case_number, member_id, opened_by, title, description)
     VALUES ($1, $2, $3, $4, $5) RETURNING *`,
    [caseNumber, memberId, openedBy, title, description]
  );
  return r.rows[0];
}

async function findCase(id) {
  const r = await db.query(
    `SELECT dc.*, m.full_name AS member_name, u.phone AS member_phone
     FROM discipline_cases dc
     JOIN members m ON m.id = dc.member_id
     JOIN users u ON u.id = m.user_id
     WHERE dc.id = $1`,
    [id]
  );
  return r.rows[0] || null;
}

async function listCases({ status, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (status) { params.push(status); where.push(`dc.status = $${params.length}`); }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);
  const r = await db.query(
    `SELECT dc.*, m.full_name AS member_name
     FROM discipline_cases dc JOIN members m ON m.id = dc.member_id
     ${whereSql} ORDER BY dc.created_at DESC
     LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );
  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM discipline_cases dc ${whereSql}`,
    params.slice(0, params.length - 2)
  );
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function updateCaseStatus({ id, status, decision, decidedBy }) {
  const r = await db.query(
    `UPDATE discipline_cases
     SET status = $1,
         decision = COALESCE($2, decision),
         decided_by = COALESCE($3, decided_by),
         decided_at = CASE WHEN $2 IS NOT NULL THEN NOW() ELSE decided_at END
     WHERE id = $4 RETURNING *`,
    [status, decision || null, decidedBy || null, id]
  );
  return r.rows[0];
}

async function addEvidence({ caseId, fileId, statement, addedBy }) {
  const r = await db.query(
    `INSERT INTO discipline_evidence (case_id, file_id, statement, added_by)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [caseId, fileId || null, statement || null, addedBy]
  );
  return r.rows[0];
}

async function addAction({ caseId, actionType, notes, issuedBy }) {
  const r = await db.query(
    `INSERT INTO disciplinary_actions (case_id, action_type, notes, issued_by)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [caseId, actionType, notes || null, issuedBy]
  );
  return r.rows[0];
}

async function createAppeal({ caseId, memberId, reason }) {
  const r = await db.query(
    `INSERT INTO appeals (case_id, member_id, reason)
     VALUES ($1, $2, $3) RETURNING *`,
    [caseId, memberId, reason]
  );
  return r.rows[0];
}

async function decideAppeal({ id, status, decidedBy }) {
  const r = await db.query(
    `UPDATE appeals SET status = $1, decided_by = $2, decided_at = NOW()
     WHERE id = $3 RETURNING *`,
    [status, decidedBy, id]
  );
  return r.rows[0];
}

async function listAppealsForCase(caseId) {
  const r = await db.query(
    `SELECT * FROM appeals WHERE case_id = $1 ORDER BY created_at DESC`,
    [caseId]
  );
  return r.rows;
}

async function getStatusHistory(userId) {
  const r = await db.query(
    `SELECT ash.*, u.phone AS actor_phone
     FROM account_status_history ash
     JOIN users u ON u.id = ash.actor_id
     WHERE ash.user_id = $1 ORDER BY ash.created_at DESC`,
    [userId]
  );
  return r.rows;
}

async function logAudit({ actorId, action, entity, entityId, oldValue, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs (actor_id, action, entity, entity_id, old_value, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6, $7)`,
    [
      actorId, action, entity, entityId,
      oldValue ? JSON.stringify(oldValue) : null,
      newValue ? JSON.stringify(newValue) : null,
      ip,
    ]
  );
}

module.exports = {
  createComplaint, listComplaints,
  createCase, findCase, listCases, updateCaseStatus,
  addEvidence, addAction,
  createAppeal, decideAppeal, listAppealsForCase,
  getStatusHistory, logAudit,
};
