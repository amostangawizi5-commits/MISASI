const db = require("../config/db");

async function getCurrent() {
  const r = await db.query(
    `SELECT cv.*, u.phone AS published_by_phone
     FROM constitution_versions cv
     JOIN users u ON u.id = cv.published_by
     WHERE cv.is_current = TRUE LIMIT 1`
  );
  return r.rows[0] || null;
}

async function listVersions() {
  const r = await db.query(
    `SELECT id, version_no, title, published_at, is_current
     FROM constitution_versions ORDER BY version_no DESC`
  );
  return r.rows;
}

async function createVersion({ title, fileId, publishedBy }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const last = await client.query(
      "SELECT COALESCE(MAX(version_no), 0) AS v FROM constitution_versions"
    );
    const versionNo = last.rows[0].v + 1;
    await client.query("UPDATE constitution_versions SET is_current = FALSE");
    const r = await client.query(
      `INSERT INTO constitution_versions
         (version_no, title, file_id, published_by, is_current)
       VALUES ($1, $2, $3, $4, TRUE) RETURNING *`,
      [versionNo, title, fileId, publishedBy]
    );
    await client.query("COMMIT");
    return r.rows[0];
  } catch (e) {
    await client.query("ROLLBACK");
    throw e;
  } finally {
    client.release();
  }
}

module.exports = { getCurrent, listVersions, createVersion };
