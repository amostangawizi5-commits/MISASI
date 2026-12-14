const db = require("../config/db");

async function create({ userId, phone, codeHash, purpose, expiresAt }) {
  const r = await db.query(
    `INSERT INTO otp_codes (user_id, phone, code_hash, purpose, expires_at)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id, expires_at`,
    [userId, phone, codeHash, purpose, expiresAt]
  );
  return r.rows[0];
}

async function findValid(phone, purpose) {
  const r = await db.query(
    `SELECT * FROM otp_codes
     WHERE phone = $1 AND purpose = $2 AND used_at IS NULL
       AND expires_at > NOW()
     ORDER BY created_at DESC LIMIT 1`,
    [phone, purpose]
  );
  return r.rows[0] || null;
}

async function markUsed(id) {
  await db.query("UPDATE otp_codes SET used_at = NOW() WHERE id = $1", [id]);
}

module.exports = { create, findValid, markUsed };
