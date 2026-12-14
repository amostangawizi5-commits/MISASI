const db = require("../config/db");

async function create({ title, description, startsAt, endsAt, createdBy, positions }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const e = await client.query(
      `INSERT INTO elections (title, description, starts_at, ends_at, created_by)
       VALUES ($1, $2, $3, $4, $5) RETURNING *`,
      [title, description || null, startsAt, endsAt, createdBy]
    );
    const electionId = e.rows[0].id;
    const created = [];
    for (const p of positions) {
      const pos = await client.query(
        `INSERT INTO election_positions (election_id, title, seats)
         VALUES ($1, $2, $3) RETURNING *`,
        [electionId, p.title, p.seats]
      );
      created.push(pos.rows[0]);
    }
    await client.query("COMMIT");
    return { election: e.rows[0], positions: created };
  } catch (err) {
    await client.query("ROLLBACK");
    throw err;
  } finally {
    client.release();
  }
}

async function findById(id) {
  const r = await db.query("SELECT * FROM elections WHERE id = $1", [id]);
  return r.rows[0] || null;
}

async function listPositions(electionId) {
  const r = await db.query(
    "SELECT * FROM election_positions WHERE election_id = $1 ORDER BY title",
    [electionId]
  );
  return r.rows;
}

async function listCandidates(electionId) {
  const r = await db.query(
    `SELECT c.*, m.full_name AS member_name, p.title AS position_title
     FROM candidates c
     JOIN members m ON m.id = c.member_id
     JOIN election_positions p ON p.id = c.position_id
     WHERE c.election_id = $1 ORDER BY p.title, m.full_name`,
    [electionId]
  );
  return r.rows;
}

async function registerCandidate({ electionId, positionId, memberId, manifesto }) {
  const r = await db.query(
    `INSERT INTO candidates (election_id, position_id, member_id, manifesto)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [electionId, positionId, memberId, manifesto || null]
  );
  return r.rows[0];
}

async function setStatus(id, status) {
  const extra = status === "PUBLISHED" ? ", published_at = NOW()" : "";
  const r = await db.query(
    `UPDATE elections SET status = $1${extra} WHERE id = $2 RETURNING *`,
    [status, id]
  );
  return r.rows[0];
}

async function hasVoted(electionId, memberId) {
  const r = await db.query(
    "SELECT 1 FROM voter_participation WHERE election_id = $1 AND member_id = $2",
    [electionId, memberId]
  );
  return r.rowCount > 0;
}

async function castVote({ electionId, positionId, candidateId, voterHash }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    await client.query(
      `INSERT INTO votes (election_id, position_id, candidate_id, voter_hash)
       VALUES ($1, $2, $3, $4)`,
      [electionId, positionId, candidateId, voterHash]
    );
    await client.query("COMMIT");
    return { ok: true };
  } catch (err) {
    await client.query("ROLLBACK");
    throw err;
  } finally {
    client.release();
  }
}

async function markParticipation({ electionId, memberId }) {
  await db.query(
    `INSERT INTO voter_participation (election_id, member_id) VALUES ($1, $2)`,
    [electionId, memberId]
  );
}

async function tally(electionId) {
  const r = await db.query(
    `SELECT p.id AS position_id, p.title AS position_title,
            c.id AS candidate_id, m.full_name AS candidate_name,
            COUNT(v.id)::int AS votes
     FROM election_positions p
     LEFT JOIN candidates c ON c.position_id = p.id
     LEFT JOIN members m ON m.id = c.member_id
     LEFT JOIN votes v ON v.candidate_id = c.id AND v.election_id = p.election_id
     WHERE p.election_id = $1
     GROUP BY p.id, c.id, m.full_name
     ORDER BY p.title, votes DESC`,
    [electionId]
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

module.exports = {
  create, findById, listPositions, listCandidates, registerCandidate,
  setStatus, hasVoted, castVote, markParticipation, tally, logAudit,
};
