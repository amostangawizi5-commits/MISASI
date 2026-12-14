const db = require("../config/db");

async function createExpense({ title, amount, description, supportingDoc, recordedBy }) {
  const r = await db.query(
    `INSERT INTO expenses (title, amount, description, supporting_doc, recorded_by)
     VALUES ($1, $2, $3, $4, $5) RETURNING *`,
    [title, amount, description || null, supportingDoc || null, recordedBy]
  );
  return r.rows[0];
}

async function findExpenseById(id) {
  const r = await db.query(`SELECT * FROM expenses WHERE id = $1`, [id]);
  return r.rows[0] || null;
}

async function listExpenses({ status, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (status) { params.push(status); where.push(`status = $${params.length}`); }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const r = await db.query(
    `SELECT e.*, u.phone AS recorded_by_phone
     FROM expenses e JOIN users u ON u.id = e.recorded_by
     ${whereSql}
     ORDER BY e.created_at DESC
     LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );
  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM expenses ${whereSql}`,
    params.slice(0, params.length - 2)
  );
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function approveExpense({ id, approverId }) {
  const r = await db.query(
    `UPDATE expenses SET status = 'APPROVED', approved_by = $1, approved_at = NOW()
     WHERE id = $2 AND status = 'PENDING' RETURNING *`,
    [approverId, id]
  );
  if (!r.rows[0]) {
    const err = new Error("Expense not PENDING");
    err.status = 409;
    throw err;
  }
  return r.rows[0];
}

async function rejectExpense({ id, approverId }) {
  const r = await db.query(
    `UPDATE expenses SET status = 'REJECTED', approved_by = $1, approved_at = NOW()
     WHERE id = $2 AND status = 'PENDING' RETURNING *`,
    [approverId, id]
  );
  if (!r.rows[0]) {
    const err = new Error("Expense not PENDING");
    err.status = 409;
    throw err;
  }
  return r.rows[0];
}

async function incomeStatement({ periodStart, periodEnd }) {
  const r = await db.query(
    `SELECT
       COALESCE((SELECT SUM(amount) FROM contribution_payments
                 WHERE status='VERIFIED' AND verified_at BETWEEN $1 AND $2), 0) AS contributions_in,
       COALESCE((SELECT SUM(amount) FROM expenses
                 WHERE status='APPROVED' AND approved_at BETWEEN $1 AND $2), 0) AS expenses_out`,
    [periodStart, periodEnd]
  );
  return r.rows[0];
}

async function expenseReport({ periodStart, periodEnd }) {
  const r = await db.query(
    `SELECT id, title, amount, status, created_at, approved_at
     FROM expenses
     WHERE created_at BETWEEN $1 AND $2
     ORDER BY created_at DESC`,
    [periodStart, periodEnd]
  );
  return r.rows;
}

async function memberBalanceReport() {
  const r = await db.query(
    `SELECT m.id, m.full_name, u.phone, c.id AS contribution_id, c.title AS contribution_title,
       c.amount AS required,
       COALESCE(SUM(CASE WHEN p.status='VERIFIED' THEN p.amount ELSE 0 END), 0) AS paid
     FROM members m
     JOIN users u ON u.id = m.user_id
     CROSS JOIN contributions c
     LEFT JOIN contribution_payments p ON p.contribution_id = c.id AND p.member_id = m.id
     GROUP BY m.id, u.phone, c.id
     ORDER BY m.full_name, c.title`
  );
  return r.rows;
}

async function saveFinancialReport({ type, periodStart, periodEnd, generatedBy, payloadJson }) {
  const r = await db.query(
    `INSERT INTO financial_reports (type, period_start, period_end, generated_by, payload_json)
     VALUES ($1, $2, $3, $4, $5) RETURNING *`,
    [type, periodStart, periodEnd, generatedBy, JSON.stringify(payloadJson)]
  );
  return r.rows[0];
}

async function logAudit({ actorId, action, entity, entityId, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs (actor_id, action, entity, entity_id, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6)`,
    [actorId, action, entity, entityId, newValue ? JSON.stringify(newValue) : null, ip]
  );
}

module.exports = {
  createExpense, findExpenseById, listExpenses,
  approveExpense, rejectExpense,
  incomeStatement, expenseReport, memberBalanceReport, saveFinancialReport,
  logAudit,
};
