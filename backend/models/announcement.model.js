const db = require("../config/db");

async function create({ title, body, imageFileId, targetAudience, authorId }) {
  const r = await db.query(
    `INSERT INTO announcements (title, body, image_file_id, target_audience, author_id)
     VALUES ($1, $2, $3, $4, $5) RETURNING *`,
    [title, body, imageFileId || null, targetAudience, authorId]
  );
  return r.rows[0];
}

async function findById(id) {
  const r = await db.query(
    `SELECT a.*, u.phone AS author_phone FROM announcements a
     JOIN users u ON u.id = a.author_id WHERE a.id = $1`,
    [id]
  );
  return r.rows[0] || null;
}

async function list({ status, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (status) { params.push(status); where.push(`status = $${params.length}`); }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const r = await db.query(
    `SELECT * FROM announcements ${whereSql}
     ORDER BY created_at DESC LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );
  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM announcements ${whereSql}`,
    params.slice(0, params.length - 2)
  );
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function update(id, fields) {
  const allowed = ["title", "body", "image_file_id", "target_audience"];
  const keys = Object.keys(fields).filter((k) => allowed.includes(k));
  if (!keys.length) return findById(id);
  const set = keys.map((k, i) => `${k} = $${i + 1}`).join(", ");
  const vals = keys.map((k) => fields[k]);
  vals.push(id);
  const r = await db.query(
    `UPDATE announcements SET ${set}, updated_at = NOW()
     WHERE id = $${vals.length} RETURNING *`,
    vals
  );
  return r.rows[0];
}

async function setStatus(id, status) {
  const r = await db.query(
    `UPDATE announcements SET status = $1, updated_at = NOW()
     WHERE id = $2 RETURNING *`,
    [status, id]
  );
  return r.rows[0];
}

async function publish(id, approverId) {
  const r = await db.query(
    `UPDATE announcements SET status = 'PUBLISHED',
        published_at = NOW(),
        approved_by = $1, approved_at = NOW(), updated_at = NOW()
     WHERE id = $2 RETURNING *`,
    [approverId, id]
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

module.exports = { create, findById, list, update, setStatus, publish, logAudit };
