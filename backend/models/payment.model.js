const db = require("../config/db");

async function create({ contributionId, memberId, amount, reference, payerPhone, provider, pspStatus }) {
  const r = await db.query(
    `INSERT INTO contribution_payments
       (contribution_id, member_id, amount, reference, payer_phone, provider, psp_status)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING *`,
    [contributionId, memberId, amount, reference, payerPhone || null, provider || null, pspStatus || null]
  );
  return r.rows[0];
}

async function findById(id) {
  const r = await db.query(
    `SELECT p.*, m.full_name, m.user_id, u.phone, c.title AS contribution_title
     FROM contribution_payments p
     JOIN members m ON m.id = p.member_id
     JOIN users u ON u.id = m.user_id
     JOIN contributions c ON c.id = p.contribution_id
     WHERE p.id = $1`,
    [id]
  );
  return r.rows[0] || null;
}

async function list({ status, contributionId, page = 1, limit = 20 }) {
  const where = [];
  const params = [];
  if (status) { params.push(status); where.push(`p.status = $${params.length}`); }
  if (contributionId) {
    params.push(contributionId);
    where.push(`p.contribution_id = $${params.length}`);
  }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit;
  params.push(limit, offset);

  const r = await db.query(
    `SELECT p.*, m.full_name, c.title AS contribution_title
     FROM contribution_payments p
     JOIN members m ON m.id = p.member_id
     JOIN contributions c ON c.id = p.contribution_id
     ${whereSql}
     ORDER BY p.created_at DESC
     LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );

  const c = await db.query(
    `SELECT COUNT(*)::int AS total FROM contribution_payments p ${whereSql}`,
    params.slice(0, params.length - 2)
  );

  return { rows: r.rows, total: c.rows[0].total, page, limit };
}

async function listMine({ userId, page = 1, limit = 50 }) {
  const offset = (page - 1) * limit;
  const r = await db.query(
    `SELECT p.*, c.title AS contribution_title
     FROM contribution_payments p
     JOIN members m ON m.id = p.member_id
     JOIN contributions c ON c.id = p.contribution_id
     WHERE m.user_id = $1
     ORDER BY p.created_at DESC LIMIT $2 OFFSET $3`,
    [userId, limit, offset],
  );
  return { rows: r.rows, page, limit };
}

async function updatePsp({ id, requestRef, operator, status }) {
  const r = await db.query(
    `UPDATE contribution_payments
     SET psp_request_ref = $1, psp_operator = $2, psp_status = $3, updated_at = NOW()
     WHERE id = $4 RETURNING *`,
    [requestRef, operator || null, status || "processing", id],
  );
  return r.rows[0];
}

async function markRejected({ id, reason }) {
  const r = await db.query(
    `UPDATE contribution_payments
     SET status = 'REJECTED', psp_status = 'failed', failure_reason = $1, updated_at = NOW()
     WHERE id = $2 RETURNING *`, [reason, id],
  );
  return r.rows[0];
}

async function markRejectedByRequestRef({ requestRef, reason }) {
  const r = await db.query(
    `UPDATE contribution_payments
     SET status = 'REJECTED', psp_status = 'failed', failure_reason = $1, updated_at = NOW()
     WHERE psp_request_ref = $2 AND status <> 'VERIFIED' RETURNING *`, [reason, requestRef],
  );
  return r.rows[0] || null;
}

async function markPspCompleted({ requestRef, receipt, operator }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const updated = await client.query(
      `UPDATE contribution_payments
       SET status = 'VERIFIED', verified_at = COALESCE(verified_at, NOW()),
           psp_status = 'completed', psp_receipt = COALESCE($1, psp_receipt),
           psp_operator = COALESCE($2, psp_operator), updated_at = NOW()
       WHERE psp_request_ref = $3 AND status <> 'VERIFIED'
       RETURNING *`, [receipt || null, operator || null, requestRef],
    );
    const payment = updated.rows[0];
    if (payment) {
      await client.query(
        `INSERT INTO contribution_wallet_ledger
           (payment_id, contribution_id, amount, entry_type, provider, reference)
         VALUES ($1, $2, $3, 'CREDIT', $4, $5)
         ON CONFLICT (payment_id) DO NOTHING`,
        [payment.id, payment.contribution_id, payment.amount, payment.psp_operator, payment.psp_receipt || payment.reference],
      );
    } else {
      const existing = await client.query(
        `SELECT p.*, m.user_id, u.phone FROM contribution_payments p
         JOIN members m ON m.id = p.member_id JOIN users u ON u.id = m.user_id
         WHERE p.psp_request_ref = $1`, [requestRef],
      );
      await client.query("COMMIT");
      return existing.rows[0] ? { ...existing.rows[0], __newlyCompleted: false } : null;
    }
    const enriched = await client.query(
      `SELECT p.*, m.user_id, u.phone FROM contribution_payments p
       JOIN members m ON m.id = p.member_id JOIN users u ON u.id = m.user_id
       WHERE p.id = $1`, [payment.id],
    );
    await client.query("COMMIT");
    return enriched.rows[0]
      ? { ...enriched.rows[0], __newlyCompleted: true }
      : { ...payment, __newlyCompleted: true };
  } catch (error) {
    await client.query("ROLLBACK"); throw error;
  } finally { client.release(); }
}

async function verify({ id, verifierId }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const u = await client.query(
      `UPDATE contribution_payments
       SET status = 'VERIFIED', verified_by = $1, verified_at = NOW(), updated_at = NOW()
       WHERE id = $2 AND status = 'PENDING_VERIFICATION'
       RETURNING *`,
      [verifierId, id]
    );
    if (!u.rows[0]) {
      const err = new Error("Payment not in PENDING_VERIFICATION state");
      err.status = 409;
      throw err;
    }
    await client.query(
      `INSERT INTO audit_logs (actor_id, action, entity, entity_id, new_value)
       VALUES ($1, 'PAYMENT_VERIFY', 'contribution_payments', $2, $3)`,
      [verifierId, id, JSON.stringify(u.rows[0])]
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

async function reject({ id, rejectorId, reason }) {
  const r = await db.query(
    `UPDATE contribution_payments
     SET status = 'REJECTED', rejected_by = $1, rejected_at = NOW(),
         rejection_reason = $2, updated_at = NOW()
     WHERE id = $3 AND status = 'PENDING_VERIFICATION'
     RETURNING *`,
    [rejectorId, reason, id]
  );
  if (!r.rows[0]) {
    const err = new Error("Payment not in PENDING_VERIFICATION state");
    err.status = 409;
    throw err;
  }
  return r.rows[0];
}

async function reverse({ id, reversedBy, reason }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const u = await client.query(
      `UPDATE contribution_payments
       SET status = 'REVERSED', updated_at = NOW()
       WHERE id = $1 AND status = 'VERIFIED'
       RETURNING *`,
      [id]
    );
    if (!u.rows[0]) {
      const err = new Error("Payment must be VERIFIED to reverse");
      err.status = 409;
      throw err;
    }
    await client.query(
      `INSERT INTO payment_reversals (payment_id, reversed_by, reason)
       VALUES ($1, $2, $3)`,
      [id, reversedBy, reason]
    );
    await client.query(
      `INSERT INTO audit_logs (actor_id, action, entity, entity_id, new_value)
       VALUES ($1, 'PAYMENT_REVERSE', 'contribution_payments', $2, $3)`,
      [reversedBy, id, JSON.stringify(u.rows[0])]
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

async function attachReceipt({ paymentId, fileId }) {
  await db.query(
    `INSERT INTO payment_receipts (payment_id, file_id) VALUES ($1, $2)`,
    [paymentId, fileId]
  );
}

module.exports = {
  create, findById, list, listMine, updatePsp, markRejected, markRejectedByRequestRef,
  markPspCompleted, verify, reject, reverse, attachReceipt,
};
