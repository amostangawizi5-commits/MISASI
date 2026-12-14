const db = require("../config/db");

async function create({ title, type, amount, deadline, targetMembers, createdBy }) {
  const r = await db.query(
    `INSERT INTO contributions
       (title, type, amount, deadline, target_members, created_by)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING *`,
    [title, type, amount, deadline || null, targetMembers || null, createdBy]
  );
  return r.rows[0];
}

async function list({ type, isActive, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (type) { params.push(type); where.push(`c.type = $${params.length}`); }
  if (isActive !== undefined) {
    params.push(isActive === "true");
    where.push(`c.is_active = $${params.length}`);
  }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const sql = `
    SELECT c.*,
      COALESCE(SUM(CASE WHEN p.status = 'VERIFIED' THEN p.amount ELSE 0 END), 0) AS collected,
      COUNT(CASE WHEN p.status = 'PENDING_VERIFICATION' THEN 1 END)::int AS pending_count
    FROM contributions c
    LEFT JOIN contribution_payments p ON p.contribution_id = c.id
    ${whereSql}
    GROUP BY c.id
    ORDER BY c.created_at DESC
    LIMIT $${params.length - 1} OFFSET $${params.length}
  `;
  const r = await db.query(sql, params);

  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM contributions c ${whereSql}`,
    params.slice(0, params.length - 2)
  );

  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function findById(id) {
  const r = await db.query(
    `SELECT c.*,
       COALESCE(SUM(CASE WHEN p.status = 'VERIFIED' THEN p.amount ELSE 0 END), 0) AS collected
     FROM contributions c
     LEFT JOIN contribution_payments p ON p.contribution_id = c.id
     WHERE c.id = $1
     GROUP BY c.id`,
    [id]
  );
  return r.rows[0] || null;
}

async function listPaymentsByContribution(contributionId) {
  const r = await db.query(
    `SELECT p.id, p.member_id, m.full_name, p.amount, p.reference,
            p.status, p.verified_at, p.rejected_at, p.rejection_reason,
            p.created_at
     FROM contribution_payments p
     JOIN members m ON m.id = p.member_id
     WHERE p.contribution_id = $1
     ORDER BY p.created_at DESC`,
    [contributionId]
  );
  return r.rows;
}

async function memberBalance(contributionId, memberId) {
  const r = await db.query(
    `SELECT
       c.amount AS required_amount,
       COALESCE(SUM(CASE WHEN p.status = 'VERIFIED' THEN p.amount ELSE 0 END), 0) AS paid
     FROM contributions c
     LEFT JOIN contribution_payments p
       ON p.contribution_id = c.id AND p.member_id = $2
     WHERE c.id = $1
     GROUP BY c.id, c.amount`,
    [contributionId, memberId]
  );
  return r.rows[0] || null;
}

async function logAudit({ actorId, action, entity, entityId, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs (actor_id, action, entity, entity_id, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6)`,
    [actorId, action, entity, entityId, newValue ? JSON.stringify(newValue) : null, ip]
  );
}

module.exports = {
  create,
  list,
  findById,
  listPaymentsByContribution,
  memberBalance,
  logAudit,
};
