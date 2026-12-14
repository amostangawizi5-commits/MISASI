const db = require("../config/db");

async function create({ storageKey, originalName, mimeType, sizeBytes, uploadedBy }) {
  const r = await db.query(
    `INSERT INTO files (storage_key, original_name, mime_type, size_bytes, uploaded_by)
     VALUES ($1, $2, $3, $4, $5) RETURNING *`,
    [storageKey, originalName, mimeType, sizeBytes, uploadedBy]
  );
  return r.rows[0];
}

async function findById(id) {
  const r = await db.query("SELECT * FROM files WHERE id = $1", [id]);
  return r.rows[0] || null;
}

module.exports = { create, findById };
