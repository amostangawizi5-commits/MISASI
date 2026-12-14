const db = require("../config/db");

async function list({ search, status, page = 1, limit = 20 }) {
  const where = [];
  const params = [];

  if (search) {
    params.push(`%${search}%`);
    where.push(`m.full_name ILIKE $${params.length}`);
  }
  if (status) {
    params.push(status);
    where.push(`u.status = $${params.length}`);
  }

  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const sql = `
    SELECT m.id, m.user_id, m.full_name, m.photo_url, m.gender,
           m.date_of_birth, m.joined_at, m.is_leader,
           u.phone, u.status, u.phone_verified
    FROM members m
    JOIN users u ON u.id = m.user_id
    ${whereSql}
    ORDER BY m.full_name ASC
    LIMIT $${params.length - 1} OFFSET $${params.length}
  `;
  const r = await db.query(sql, params);

  const countSql = `
    SELECT COUNT(*)::int AS total
    FROM members m JOIN users u ON u.id = m.user_id
    ${whereSql}
  `;
  const countParams = params.slice(0, params.length - 2);
  const c = await db.query(countSql, countParams);

  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function listPublicDirectory() {
  const r = await db.query(`
    SELECT m.id, m.full_name, u.username, m.photo_url, m.bio, m.location,
           m.occupation, m.is_online, m.current_activity, m.story,
           m.interests, m.gallery_urls, m.friends_count, m.followers_count,
           m.gender, m.joined_at, m.is_leader,
           COALESCE(
             json_agg(
               json_build_object('code', r.code, 'name', r.name)
               ORDER BY r.name
             ) FILTER (WHERE r.id IS NOT NULL),
             '[]'::json
           ) AS roles
    FROM members m
    JOIN users u ON u.id = m.user_id
    LEFT JOIN member_roles mr
      ON mr.user_id = m.user_id AND mr.is_active = TRUE
    LEFT JOIN roles r ON r.id = mr.role_id
    WHERE u.status = 'ACTIVE'
    GROUP BY m.id, m.full_name, u.username, m.photo_url, m.bio, m.location,
             m.occupation, m.is_online, m.current_activity, m.story,
             m.interests, m.gallery_urls, m.friends_count, m.followers_count,
             m.gender, m.joined_at, m.is_leader
    ORDER BY m.is_leader DESC, m.full_name ASC
  `);
  return r.rows;
}

async function findById(id) {
  const r = await db.query(
    `SELECT m.*, u.phone, u.status, u.phone_verified, u.username
     FROM members m JOIN users u ON u.id = m.user_id
     WHERE m.id = $1 OR m.user_id = $1
     LIMIT 1`,
    [id]
  );
  return r.rows[0] || null;
}

async function findByUserId(userId) {
  const r = await db.query(
    `SELECT m.*, u.phone, u.status, u.phone_verified, u.username
     FROM members m JOIN users u ON u.id = m.user_id
     WHERE m.user_id = $1`,
    [userId]
  );
  return r.rows[0] || null;
}

async function update(memberId, fields) {
  const allowed = [
    "full_name", "photo_url", "bio", "location", "occupation",
    "current_activity", "story", "interests", "gallery_urls",
    "date_of_birth", "gender",
  ];
  const keys = Object.keys(fields).filter((k) => allowed.includes(k));
  if (!keys.length) return findById(memberId);

  const set = keys.map((k, i) => `${k} = $${i + 1}`).join(", ");
  const values = keys.map((k) => fields[k]);
  values.push(memberId);

  const r = await db.query(
    `UPDATE members SET ${set}, updated_at = NOW()
     WHERE id = $${values.length}
     RETURNING *`,
    values
  );
  return r.rows[0];
}

async function setStatus(userId, newStatus) {
  const r = await db.query(
    `UPDATE users SET status = $1, updated_at = NOW()
     WHERE id = $2 RETURNING id, status`,
    [newStatus, userId]
  );
  return r.rows[0];
}

async function logStatusChange({ userId, fromStatus, toStatus, reason, actorId }) {
  await db.query(
    `INSERT INTO account_status_history
       (user_id, from_status, to_status, reason, actor_id)
     VALUES ($1, $2, $3, $4, $5)`,
    [userId, fromStatus, toStatus, reason, actorId]
  );
}

async function logAudit({ actorId, action, entity, entityId, oldValue, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs
       (actor_id, action, entity, entity_id, old_value, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6, $7)`,
    [
      actorId, action, entity, entityId,
      oldValue ? JSON.stringify(oldValue) : null,
      newValue ? JSON.stringify(newValue) : null,
      ip,
    ]
  );
}

async function getMemberRoles(userId) {
  const r = await db.query(
    `SELECT r.code, r.name, mr.assigned_at, mr.is_active
     FROM member_roles mr JOIN roles r ON r.id = mr.role_id
     WHERE mr.user_id = $1 AND mr.is_active = TRUE`,
    [userId]
  );
  return r.rows;
}

async function assignRole({ userId, roleCode, assignedBy }) {
  const roleRes = await db.query(
    "SELECT id FROM roles WHERE code = $1",
    [roleCode]
  );
  if (!roleRes.rows[0]) {
    const err = new Error(`Role ${roleCode} not found`);
    err.status = 400;
    throw err;
  }
  const roleId = roleRes.rows[0].id;

  await db.query(
    `INSERT INTO member_roles (user_id, role_id, assigned_by, is_active)
     VALUES ($1, $2, $3, TRUE)
     ON CONFLICT (user_id, role_id) WHERE is_active = TRUE DO NOTHING`,
    [userId, roleId, assignedBy]
  );

  if (roleCode !== "MEMBER") {
    await db.query("UPDATE members SET is_leader = TRUE WHERE user_id = $1", [userId]);
  }

  return getMemberRoles(userId);
}

async function revokeRole({ userId, roleCode, revokedBy }) {
  const roleRes = await db.query("SELECT id FROM roles WHERE code = $1", [roleCode]);
  if (!roleRes.rows[0]) {
    const err = new Error("Role not found");
    err.status = 400;
    throw err;
  }
  const roleId = roleRes.rows[0].id;

  await db.query(
    `UPDATE member_roles SET is_active = FALSE, revoked_at = NOW()
     WHERE user_id = $1 AND role_id = $2 AND is_active = TRUE`,
    [userId, roleId]
  );

  const remaining = await db.query(
    `SELECT COUNT(*)::int AS c FROM member_roles mr
     JOIN roles r ON r.id = mr.role_id
     WHERE mr.user_id = $1 AND mr.is_active = TRUE AND r.code <> 'MEMBER'`,
    [userId]
  );
  if (remaining.rows[0].c === 0) {
    await db.query("UPDATE members SET is_leader = FALSE WHERE user_id = $1", [userId]);
  }

  return getMemberRoles(userId);
}

module.exports = {
  list,
  listPublicDirectory,
  findById,
  findByUserId,
  update,
  setStatus,
  logStatusChange,
  logAudit,
  getMemberRoles,
  assignRole,
  revokeRole,
};
