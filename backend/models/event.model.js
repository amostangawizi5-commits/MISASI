const db = require("../config/db");

async function createReport({ submittedBy, data }) {
  const r = await db.query(
    `INSERT INTO event_reports
       (submitted_by, event_type, title, description, event_date, location,
        affected_members, confidentiality)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
     RETURNING *`,
    [
      submittedBy, data.eventType, data.title, data.description,
      data.eventDate, data.location || null,
      data.affectedMemberIds || [], data.confidentiality,
    ]
  );
  return r.rows[0];
}

async function findReportById(id) {
  const r = await db.query(
    `SELECT er.*, m.full_name AS submitted_by_name, u.phone AS submitted_by_phone
     FROM event_reports er
     JOIN members m ON m.id = er.submitted_by
     JOIN users u ON u.id = m.user_id
     WHERE er.id = $1`,
    [id]
  );
  return r.rows[0] || null;
}

async function listReports({ status, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (status) { params.push(status); where.push(`er.status = $${params.length}`); }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const r = await db.query(
    `SELECT er.*, m.full_name AS submitted_by_name
     FROM event_reports er JOIN members m ON m.id = er.submitted_by
     ${whereSql}
     ORDER BY er.created_at DESC
     LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );
  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM event_reports er ${whereSql}`,
    params.slice(0, params.length - 2)
  );
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function updateStatusWithApproval({ reportId, actorId, action, fromStatus, toStatus, reason }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const u = await client.query(
      `UPDATE event_reports SET status = $1, updated_at = NOW()
       WHERE id = $2 AND status = $3 RETURNING *`,
      [toStatus, reportId, fromStatus]
    );
    if (!u.rows[0]) {
      const err = new Error(`Invalid transition ${fromStatus} -> ${toStatus}`);
      err.status = 409;
      throw err;
    }
    await client.query(
      `INSERT INTO event_approvals
         (event_report_id, actor_id, action, from_status, to_status, reason)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [reportId, actorId, action, fromStatus, toStatus, reason || null]
    );
    await client.query("COMMIT");
    return u.rows[0];
  } catch (e) {
    await client.query("ROLLBACK");
    throw e;
  } finally {
    client.release();
  }
}

async function createOfficialEventFromReport({ report, actorId }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const e = await client.query(
      `INSERT INTO events
         (type, title, description, event_date, location, confidentiality,
          published_by, is_official)
       VALUES ($1, $2, $3, $4, $5, $6, $7, TRUE) RETURNING *`,
      [report.event_type, report.title, report.description,
       report.event_date, report.location, report.confidentiality, actorId]
    );
    await client.query("COMMIT");
    return e.rows[0];
  } catch (err) {
    await client.query("ROLLBACK");
    throw err;
  } finally {
    client.release();
  }
}

async function listEvents({ page = 1, limit = 20 }) {
  const offset = (page - 1) * limit;
  const r = await db.query(
    `SELECT * FROM events ORDER BY event_date DESC LIMIT $1 OFFSET $2`,
    [limit, offset]
  );
  const c = await db.query(`SELECT COUNT(*)::int AS total FROM events`);
  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function logAudit({ actorId, action, entity, entityId, oldValue, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs (actor_id, action, entity, entity_id, old_value, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6, $7)`,
    [
      actorId, action, entity, entityId,
      oldValue ? JSON.stringify(oldValue) : null,
      newValue ? JSON.stringify(newValue) : null,
      ip,
    ]
  );
}

module.exports = {
  createReport, findReportById, listReports, updateStatusWithApproval,
  createOfficialEventFromReport, listEvents, logAudit,
};
