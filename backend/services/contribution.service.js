const model = require("../models/contribution.model");
const memberModel = require("../models/member.model");

async function create({ data, actorId, ip }) {
  const c = await model.create({ ...data, createdBy: actorId });
  await model.logAudit({
    actorId, action: "CONTRIBUTION_CREATE", entity: "contributions",
    entityId: c.id, newValue: c, ip,
  });
  return c;
}

async function list(query) {
  return model.list(query);
}

async function getById(id) {
  const c = await model.findById(id);
  if (!c) {
    const err = new Error("Contribution not found");
    err.status = 404;
    throw err;
  }
  return c;
}

async function getPayments(contributionId) {
  await getById(contributionId);
  return model.listPaymentsByContribution(contributionId);
}

async function getMyBalance(userId, contributionId) {
  const m = await memberModel.findByUserId(userId);
  if (!m) {
    const err = new Error("Member profile not found");
    err.status = 404;
    throw err;
  }
  const b = await model.memberBalance(contributionId, m.id);
  if (!b) {
    const err = new Error("Contribution not found");
    err.status = 404;
    throw err;
  }
  const required = Number(b.required_amount);
  const paid = Number(b.paid);
  return {
    required_amount: required,
    paid,
    outstanding: Math.max(0, required - paid),
  };
}

module.exports = { create, list, getById, getPayments, getMyBalance };
