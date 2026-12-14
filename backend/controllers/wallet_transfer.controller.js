const service = require("../services/wallet_transfer.service");

async function create(req, res, next) {
  try { res.status(201).json(await service.create({ data: req.body, userId: req.user.userId })); }
  catch (e) { next(e); }
}

async function list(req, res, next) {
  try { res.json(await service.list({ userId: req.user.userId, status: req.query.status, page: Number(req.query.page || 1), limit: Number(req.query.limit || 50) })); }
  catch (e) { next(e); }
}

async function get(req, res, next) {
  try { const result = await service.get({ userId: req.user.userId, id: req.params.id }); if (!result) return res.status(404).json({ message: "Transfer request not found" }); res.json(result); }
  catch (e) { next(e); }
}

async function decide(req, res, next) {
  try { res.json(await service.decide({ requestId: req.params.id, approverId: req.user.userId, decision: req.body.decision, note: req.body.note })); }
  catch (e) { next(e); }
}

async function decideByToken(req, res, next) {
  try { res.json(await service.decideByToken({ token: req.params.token, decision: req.body.decision, note: req.body.note })); }
  catch (e) { next(e); }
}

async function approvalPage(req, res, next) {
  try {
    const request = await service.previewToken(req.params.token);
    if (!request) return res.status(401).send("This approval link is invalid or expired.");
    const safe = (value) => String(value || "").replace(/[&<>\"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char]));
    res.type("html").send(`<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1"><title>MG2021 Transfer Approval</title><body style="font-family:Arial;max-width:520px;margin:40px auto;padding:20px;color:#641e35"><h2>MG2021 Wallet Transfer</h2><p><b>Requester:</b> ${safe(request.requester_name)}</p><p><b>Recipient:</b> ${safe(request.recipient_phone)}</p><p><b>Amount:</b> TZS ${safe(request.amount)}</p><p><b>Reason:</b> ${safe(request.reason)}</p><form method="post" action="/api/v1/wallet-transfers/approval/${encodeURIComponent(req.params.token)}"><textarea name="note" placeholder="Short note (required for rejection and accountant approval)" style="width:100%;min-height:70px"></textarea><br><br><button name="decision" value="APPROVED" style="padding:12px;background:#d4af37;border:0">APPROVE</button> <button name="decision" value="REJECTED" style="padding:12px;background:#7b263f;color:white;border:0">REJECT</button></form></body>`);
  } catch (e) { next(e); }
}

async function webhook(req, res, next) {
  try { await service.payinWebhook({ payload: req.body, rawBody: req.rawBody, timestamp: req.headers["x-payin-timestamp"], signature: req.headers["x-payin-signature"] }); res.sendStatus(200); }
  catch (e) { next(e); }
}

async function wallet(req, res, next) {
  try { res.json(await service.walletSummary({ userId: req.user.userId })); }
  catch (e) { next(e); }
}

module.exports = { create, list, get, decide, decideByToken, approvalPage, webhook, wallet };
