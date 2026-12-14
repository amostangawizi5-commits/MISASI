const db = require("../config/db");

async function listPublished({ page = 1, limit = 30 } = {}) {
  const offset = (page - 1) * limit;
  const result = await db.query(
    `SELECT cr.id, cr.title, cr.body, cr.media_url, cr.media_file_id,
            cr.thumbnail_url,
            cr.created_at, m.full_name AS author_name
     FROM community_reels cr
     JOIN users u ON u.id = cr.author_id
     JOIN members m ON m.user_id = cr.author_id
     WHERE cr.status = 'PUBLISHED' AND u.status = 'ACTIVE'
     ORDER BY cr.created_at DESC
     LIMIT $1 OFFSET $2`,
    [limit, offset],
  );
  return result.rows;
}

async function create({ authorId, title, body, mediaUrl, imageFileId, thumbnailUrl }) {
  const result = await db.query(
    `INSERT INTO community_reels
       (author_id, title, body, media_url, media_file_id, thumbnail_url)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING *`,
    [authorId, title, body || null, mediaUrl || null, imageFileId || null, thumbnailUrl || null],
  );
  return result.rows[0];
}

module.exports = { listPublished, create };
