const crypto = require("crypto");
const db = require("../config/db");

function hashToken(token) {
  return crypto.createHash("sha256").update(token).digest("hex");
}

async function walletAvailable(client = db) {
  const r = await client.query(
    `SELECT
       (SELECT COALESCE(SUM(amount), 0) FROM contribution_wallet_ledger WHERE entry_type = 'CREDIT')
       - (SELECT COALESCE(SUM(amount), 0) FROM wallet_transfer_ledger WHERE entry_type = 'DEBIT')
       - (SELECT COALESCE(SUM(reserved_amount), 0) FROM wallet_transfer_requests
          WHERE status IN ('PENDING_APPROVAL', 'APPROVED', 'PROCESSING')) AS available`,
  );
  return Number(r.rows[0]?.available || 0);
}

async function create({ requesterId, phone, amount, reason, leaders }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    if ((await walletAvailable(client)) < Number(amount)) {
      const error = new Error("Wallet does not have enough available funds for this transfer.");
      error.status = 409; throw error;
    }
    const request = (await client.query(
      `INSERT INTO wallet_transfer_requests
       (requester_id, recipient_phone, amount, reason, reserved_amount)
       VALUES ($1, $2, $3, $4, $3) RETURNING *`,
      [requesterId, phone, amount, reason],
    )).rows[0];
    const approvals = [];
    for (const leader of leaders) {
      const rawToken = crypto.randomBytes(32).toString("hex");
      await client.query(
        `INSERT INTO wallet_transfer_approval_tokens
         (request_id, approver_id, token_hash, expires_at)
         VALUES ($1, $2, $3, NOW() + INTERVAL '48 hours')`,
        [request.id, leader.user_id, hashToken(rawToken)],
      );
      approvals.push({ ...leader, token: rawToken });
    }
    await client.query("COMMIT");
    return { request, approvals };
  } catch (error) {
    await client.query("ROLLBACK"); throw error;
  } finally { client.release(); }
}

async function findAuthorizedLeaders({ excludeUserId }) {
  const r = await db.query(
    `SELECT DISTINCT u.id AS user_id, u.phone, m.full_name,
            ARRAY_AGG(DISTINCT r.code) AS role_codes
     FROM users u
     JOIN members m ON m.user_id = u.id
     JOIN member_roles mr ON mr.user_id = u.id AND mr.is_active = TRUE
     JOIN roles r ON r.id = mr.role_id AND r.is_leadership = TRUE
     WHERE u.status = 'ACTIVE' AND u.id <> $1
     GROUP BY u.id, u.phone, m.full_name`, [excludeUserId],
  );
  return r.rows;
}

async function findById(id) {
  const r = await db.query(
    `SELECT w.*, u.phone AS requester_phone, m.full_name AS requester_name
     FROM wallet_transfer_requests w
     JOIN users u ON u.id = w.requester_id
     JOIN members m ON m.user_id = u.id WHERE w.id = $1`, [id],
  );
  return r.rows[0] || null;
}

async function findApprovals(requestId) {
  const r = await db.query(
    `SELECT a.*, u.phone, m.full_name, ARRAY_AGG(DISTINCT r.code) AS role_codes
     FROM wallet_transfer_approvals a
     JOIN users u ON u.id = a.approver_id
     JOIN members m ON m.user_id = u.id
     LEFT JOIN member_roles mr ON mr.user_id = u.id AND mr.is_active = TRUE
     LEFT JOIN roles r ON r.id = mr.role_id
     WHERE a.request_id = $1 GROUP BY a.id, u.phone, m.full_name ORDER BY a.decided_at`,
    [requestId],
  );
  return r.rows;
}

async function list({ status, page = 1, limit = 50 }) {
  const params = []; const where = [];
  if (status) { params.push(status); where.push(`w.status = $${params.length}`); }
  const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const offset = (page - 1) * limit; params.push(limit, offset);
  const rows = await db.query(
    `SELECT w.*, m.full_name AS requester_name FROM wallet_transfer_requests w
     JOIN users u ON u.id = w.requester_id JOIN members m ON m.user_id = u.id
     ${whereSql} ORDER BY w.created_at DESC LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params,
  );
  const total = await db.query(`SELECT COUNT(*)::int AS total FROM wallet_transfer_requests w ${whereSql}`, params.slice(0, -2));
  const enrichedRows = await Promise.all(
    rows.rows.map(async (row) => ({ ...row, approvals: await findApprovals(row.id) })),
  );
  return { rows: enrichedRows, total: total.rows[0].total, page, limit };
}

async function claimForTransfer(id) {
  const r = await db.query(
    `UPDATE wallet_transfer_requests SET status = 'PROCESSING', updated_at = NOW()
     WHERE id = $1 AND status = 'APPROVED' RETURNING *`, [id],
  );
  return r.rows[0] || null;
}

async function recordDecision({ requestId, approverId, decision, note, token }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const request = (await client.query(
      `SELECT * FROM wallet_transfer_requests WHERE id = $1 FOR UPDATE`, [requestId],
    )).rows[0];
    if (!request) { const e = new Error("Transfer request not found"); e.status = 404; throw e; }
    if (request.status !== "PENDING_APPROVAL") { const e = new Error("This transfer request is no longer pending approval"); e.status = 409; throw e; }
    const roleResult = await client.query(
      `SELECT ARRAY_AGG(DISTINCT r.code) AS role_codes FROM member_roles mr
       JOIN roles r ON r.id = mr.role_id
       WHERE mr.user_id = $1 AND mr.is_active = TRUE AND r.is_leadership = TRUE`, [approverId],
    );
    const roleCodes = roleResult.rows[0]?.role_codes || [];
    if (!roleCodes.length || approverId === request.requester_id) {
      const e = new Error("Only an authorized leader other than the requester can decide this request"); e.status = 403; throw e;
    }
    if (token) {
      const tokenResult = await client.query(
        `SELECT id FROM wallet_transfer_approval_tokens
         WHERE request_id = $1 AND approver_id = $2 AND token_hash = $3
           AND used_at IS NULL AND expires_at > NOW() FOR UPDATE`,
        [requestId, approverId, hashToken(token)],
      );
      if (!tokenResult.rows[0]) { const e = new Error("Approval link is invalid or expired"); e.status = 401; throw e; }
      await client.query("UPDATE wallet_transfer_approval_tokens SET used_at = NOW() WHERE id = $1", [tokenResult.rows[0].id]);
    }
    if (decision === "REJECTED" && (!note || note.trim().length < 3)) {
      const e = new Error("A short reason is required when rejecting a transfer"); e.status = 400; throw e;
    }
    if (roleCodes.includes("ACCOUNTANT") && decision === "APPROVED" && (!note || note.trim().length < 3)) {
      const e = new Error("The accountant must enter a short approval note"); e.status = 400; throw e;
    }
    await client.query(
      `INSERT INTO wallet_transfer_approvals (request_id, approver_id, decision, note)
       VALUES ($1, $2, $3, $4)`, [requestId, approverId, decision, note || null],
    );
    if (decision === "REJECTED") {
      await client.query(
        `UPDATE wallet_transfer_requests SET status = 'REJECTED', reserved_amount = 0,
         failure_reason = $2, updated_at = NOW() WHERE id = $1`, [requestId, note || "Rejected by leader"],
      );
    } else {
      const counts = await client.query(
        `SELECT
          (SELECT COUNT(DISTINCT u.id) FROM users u
           JOIN member_roles mr ON mr.user_id = u.id AND mr.is_active = TRUE
           JOIN roles r ON r.id = mr.role_id AND r.is_leadership = TRUE
           WHERE u.status = 'ACTIVE' AND u.id <> $2) AS required,
          (SELECT COUNT(*) FROM wallet_transfer_approvals WHERE request_id = $1 AND decision = 'APPROVED') AS approved`,
        [requestId, request.requester_id],
      );
      const { required, approved } = counts.rows[0];
      if (Number(approved) === Number(required)) {
        if ((await walletAvailable(client)) < 0) {
          await client.query(
            `UPDATE wallet_transfer_requests SET status = 'FAILED', reserved_amount = 0,
             failure_reason = 'Wallet funds are no longer sufficient', updated_at = NOW() WHERE id = $1`, [requestId],
          );
        } else {
          await client.query("UPDATE wallet_transfer_requests SET status = 'APPROVED', updated_at = NOW() WHERE id = $1", [requestId]);
        }
      }
    }
    await client.query("COMMIT");
    const refreshed = await findById(requestId);
    return { request: refreshed, approvals: await findApprovals(requestId), needsTransfer: refreshed.status === "APPROVED" };
  } catch (error) { await client.query("ROLLBACK"); throw error; }
  finally { client.release(); }
}

async function findToken(token) {
  const r = await db.query(
    `SELECT t.request_id, t.approver_id, w.* FROM wallet_transfer_approval_tokens t
     JOIN wallet_transfer_requests w ON w.id = t.request_id
     WHERE t.token_hash = $1 AND t.used_at IS NULL AND t.expires_at > NOW()`, [hashToken(token)],
  );
  return r.rows[0] || null;
}

async function markPspRequest({ id, requestRef, operator }) {
  const r = await db.query(
    `UPDATE wallet_transfer_requests SET psp_request_ref = $1, psp_operator = $2, updated_at = NOW()
     WHERE id = $3 AND status = 'PROCESSING' RETURNING *`, [requestRef, operator || null, id],
  );
  return r.rows[0];
}

async function markPspFailed({ requestRef, reason }) {
  const r = await db.query(
    `UPDATE wallet_transfer_requests SET status = 'FAILED', reserved_amount = 0,
     failure_reason = $1, updated_at = NOW() WHERE psp_request_ref = $2
     AND status NOT IN ('SUCCESSFUL', 'REJECTED') RETURNING *`, [reason, requestRef],
  );
  return r.rows[0] || null;
}

async function markPspCompleted({ requestRef, receipt, operator }) {
  const client = await db.getClient();
  try {
    await client.query("BEGIN");
    const updated = await client.query(
      `UPDATE wallet_transfer_requests SET status = 'SUCCESSFUL', reserved_amount = 0,
       psp_receipt = COALESCE($1, psp_receipt), psp_operator = COALESCE($2, psp_operator),
       completed_at = COALESCE(completed_at, NOW()), updated_at = NOW()
       WHERE psp_request_ref = $3 AND status = 'PROCESSING' RETURNING *`,
      [receipt || null, operator || null, requestRef],
    );
    const request = updated.rows[0];
    if (!request) {
      const existing = await client.query("SELECT * FROM wallet_transfer_requests WHERE psp_request_ref = $1", [requestRef]);
      await client.query("COMMIT");
      return existing.rows[0] ? { ...existing.rows[0], __newlyCompleted: false } : null;
    }
    await client.query(
      `INSERT INTO wallet_transfer_ledger (request_id, amount, entry_type, provider, reference)
       VALUES ($1, $2, 'DEBIT', $3, $4) ON CONFLICT (request_id) DO NOTHING`,
      [request.id, request.amount, request.psp_operator, request.psp_receipt || request.id],
    );
    await client.query("COMMIT");
    return { ...request, __newlyCompleted: true };
  } catch (error) { await client.query("ROLLBACK"); throw error; }
  finally { client.release(); }
}

async function walletSummary({ userId }) {
  const available = await walletAvailable();
  const credits = await db.query(
    `SELECT l.created_at, l.amount, 'CREDIT' AS entry_type, l.reference, l.provider,
            c.title AS description FROM contribution_wallet_ledger l
     JOIN contributions c ON c.id = l.contribution_id ORDER BY l.created_at DESC LIMIT 100`,
  );
  const debits = await db.query(
    `SELECT created_at, amount, 'DEBIT' AS entry_type, reference, provider,
            'Mobile money transfer' AS description FROM wallet_transfer_ledger
     ORDER BY created_at DESC LIMIT 100`,
  );
  const requests = await db.query(
    `SELECT * FROM wallet_transfer_requests WHERE requester_id = $1 ORDER BY created_at DESC LIMIT 50`, [userId],
  );
  return { available, entries: [...credits.rows, ...debits.rows].sort((a, b) => new Date(b.created_at) - new Date(a.created_at)), requests: requests.rows };
}

module.exports = {
  create, findAuthorizedLeaders, findById, findApprovals, list, recordDecision,
  findToken, claimForTransfer, markPspRequest, markPspFailed, markPspCompleted,
  walletSummary,
};
