const db = require("../config/db");

async function findByPhone(phone) {
  const r = await db.query("SELECT * FROM users WHERE phone = $1", [phone]);
  return r.rows[0] || null;
}

async function findByPhoneOrUsername(input) {
  const r = await db.query(
    "SELECT * FROM users WHERE phone = $1 OR username = $1 LIMIT 1",
    [input]
  );
  return r.rows[0] || null;
}

async function findById(id) {
  const r = await db.query("SELECT * FROM users WHERE id = $1", [id]);
  return r.rows[0] || null;
}

async function createUser({ phone, passwordHash }) {
  const r = await db.query(
    `INSERT INTO users (phone, password_hash) VALUES ($1, $2)
     RETURNING id, phone, status, created_at`,
    [phone, passwordHash]
  );
  return r.rows[0];
}

async function createMember({ userId, fullName }) {
  const r = await db.query(
    `INSERT INTO members (user_id, full_name) VALUES ($1, $2)
     RETURNING id, user_id, full_name, joined_at`,
    [userId, fullName]
  );
  return r.rows[0];
}

async function assignRole(userId, roleCode) {
  const roleRes = await db.query("SELECT id FROM roles WHERE code = $1", [roleCode]);
  if (!roleRes.rows[0]) throw new Error(`Role ${roleCode} not found`);
  const roleId = roleRes.rows[0].id;
  await db.query(
    `INSERT INTO member_roles (user_id, role_id, is_active)
     VALUES ($1, $2, TRUE)
     ON CONFLICT DO NOTHING`,
    [userId, roleId]
  );
  if (roleCode !== "MEMBER") {
    await db.query("UPDATE members SET is_leader = TRUE WHERE user_id = $1", [userId]);
  }
}

async function findRoleByCode(code) {
  const r = await db.query(
    "SELECT code, name, is_leadership FROM roles WHERE code = $1",
    [code]
  );
  return r.rows[0] || null;
}

async function getUserRoles(userId) {
  const r = await db.query(
    `SELECT r.code FROM member_roles mr
     JOIN roles r ON r.id = mr.role_id
     WHERE mr.user_id = $1 AND mr.is_active = TRUE`,
    [userId]
  );
  return r.rows.map((x) => x.code);
}

async function listLeadershipRoles() {
  const r = await db.query(
    `SELECT code, name
     FROM roles
     WHERE is_leadership = TRUE
     ORDER BY name ASC`
  );
  return r.rows;
}

async function findMemberSummary(userId) {
  const r = await db.query(
    "SELECT full_name FROM members WHERE user_id = $1",
    [userId]
  );
  return r.rows[0] || null;
}

async function updateLastLogin(userId) {
  await db.query(
    "UPDATE users SET last_login_at = NOW(), failed_attempts = 0 WHERE id = $1",
    [userId]
  );
}

async function incrementFailedAttempts(userId) {
  await db.query(
    "UPDATE users SET failed_attempts = failed_attempts + 1 WHERE id = $1",
    [userId]
  );
}

async function lockUser(userId, until) {
  await db.query("UPDATE users SET locked_until = $2 WHERE id = $1", [userId, until]);
}

async function saveRefreshToken({ userId, tokenHash, expiresAt }) {
  await db.query(
    `INSERT INTO refresh_tokens (user_id, token_hash, expires_at)
     VALUES ($1, $2, $3)`,
    [userId, tokenHash, expiresAt]
  );
}

async function revokeRefreshToken(tokenHash) {
  await db.query(
    "UPDATE refresh_tokens SET revoked_at = NOW() WHERE token_hash = $1",
    [tokenHash]
  );
}

async function findRefreshToken(tokenHash) {
  const r = await db.query(
    "SELECT * FROM refresh_tokens WHERE token_hash = $1 AND revoked_at IS NULL",
    [tokenHash]
  );
  return r.rows[0] || null;
}

module.exports = {
  findByPhone,
  findByPhoneOrUsername,
  findById,
  createUser,
  createMember,
  assignRole,
  findRoleByCode,
  getUserRoles,
  listLeadershipRoles,
  findMemberSummary,
  updateLastLogin,
  incrementFailedAttempts,
  lockUser,
  saveRefreshToken,
  revokeRefreshToken,
  findRefreshToken,
};
