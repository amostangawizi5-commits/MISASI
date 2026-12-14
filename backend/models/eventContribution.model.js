const db = require("../config/db");

async function create({ eventId, title, goalAmount, perMemberAmount, deadline, createdBy }) {
  const r = await db.query(
    `INSERT INTO event_contributions
       (event_id, title, goal_amount, per_member_amount, deadline, created_by)
     VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
    [eventId, title, goalAmount, perMemberAmount, deadline || null, createdBy]
  );
  return r.rows[0];
}

async function listByEvent(eventId) {
  const r = await db.query(
    `SELECT ec.*,
       COALESCE((SELECT SUM(amount) FROM contribution_payments p
                 JOIN contributions c ON c.id = p.contribution_id
                 WHERE c.event_id = ec.event_id AND p.status='VERIFIED'), 0) AS collected
     FROM event_contributions ec WHERE event_id = $1`,
    [eventId]
  );
  return r.rows;
}

async function logAudit({ actorId, action, entity, entityId, newValue, ip }) {
  await db.query(
    `INSERT INTO audit_logs (actor_id, action, entity, entity_id, new_value, ip_address)
     VALUES ($1, $2, $3, $4, $5, $6)`,
    [actorId, action, entity, entityId, newValue ? JSON.stringify(newValue) : null, ip]
  );
}

module.exports = { create, listByEvent, logAudit };
