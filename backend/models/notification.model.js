const db = require("../config/db");

async function listForUser(userId, { page = 1, limit = 20 } = {}) {
  const offset = (page - 1) * limit;
  const r = await db.query(
    `SELECT n.*, nr.read_at
     FROM notifications n
     LEFT JOIN notification_reads nr ON nr.notification_id = n.id AND nr.user_id = n.user_id
     WHERE n.user_id = $1
     ORDER BY n.created_at DESC
     LIMIT $2 OFFSET $3`,
    [userId, limit, offset]
  );
  const c = await db.query(
    "SELECT COUNT(*)::int AS total FROM notifications WHERE user_id = $1",
    [userId]
  );
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function markRead(notificationId, userId) {
  await db.query(
    `INSERT INTO notification_reads (notification_id, user_id)
     VALUES ($1, $2) ON CONFLICT (notification_id, user_id) DO NOTHING`,
    [notificationId, userId]
  );
}

async function create({ userId, title, body, type, data, isSensitive = false }) {
  const r = await db.query(
    `INSERT INTO notifications (user_id, title, body, type, data_json, is_sensitive, sent_at)
     VALUES ($1, $2, $3, $4, $5, $6, NOW()) RETURNING *`,
    [userId, title, body, type, data ? JSON.stringify(data) : null, isSensitive]
  );
  return r.rows[0];
}

async function listActiveRecipients() {
  const r = await db.query(
    `SELECT id AS user_id, phone FROM users WHERE status = 'ACTIVE'`,
  );
  return r.rows;
}

async function listAuthorizedLeaders() {
  const r = await db.query(
    `SELECT DISTINCT u.id AS user_id, u.phone, m.full_name
     FROM users u
     JOIN members m ON m.user_id = u.id
     JOIN member_roles mr ON mr.user_id = u.id AND mr.is_active = TRUE
     JOIN roles r ON r.id = mr.role_id AND r.is_leadership = TRUE
     WHERE u.status = 'ACTIVE'`,
  );
  return r.rows;
}

async function registerDevice({ userId, token, platform }) {
  const r = await db.query(
    `INSERT INTO device_tokens (user_id, token, platform)
     VALUES ($1, $2, $3)
     ON CONFLICT (token) DO UPDATE SET user_id = EXCLUDED.user_id
     RETURNING *`,
    [userId, token, platform]
  );
  return r.rows[0];
}

async function removeDevice({ userId, token }) {
  await db.query("DELETE FROM device_tokens WHERE user_id = $1 AND token = $2", [userId, token]);
}

module.exports = {
  listForUser, markRead, create, listActiveRecipients, listAuthorizedLeaders,
  registerDevice, removeDevice,
};
