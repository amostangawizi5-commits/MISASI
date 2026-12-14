const model = require("../models/discipline.model");
const memberModel = require("../models/member.model");

function makeCaseNumber() {
  const year = new Date().getFullYear();
  const rand = Math.floor(1000 + Math.random() * 9000);
  return `DC-${year}-${rand}`;
}

async function submitComplaint({ userId, data, ip }) {
  const m = await memberModel.findByUserId(userId);
  if (!m) { const err = new Error("Member profile not found"); err.status = 404; throw err; }
  const c = await model.createComplaint({
    filedBy: m.id,
    againstId: data.againstMemberId,
    subject: data.subject,
    description: data.description,
  });
  await model.logAudit({
    actorId: userId, action: "COMPLAINT_SUBMIT", entity: "complaints",
    entityId: c.id, newValue: c, ip,
  });
  return c;
}

async function listComplaints(query) { return model.listComplaints(query); }

async function openCase({ data, actorId, ip }) {
  const caseNumber = makeCaseNumber();
  const c = await model.createCase({
    caseNumber,
    memberId: data.memberId,
    openedBy: actorId,
    title: data.title,
    description: data.description,
  });
  await model.logAudit({
    actorId, action: "CASE_OPEN", entity: "discipline_cases",
    entityId: c.id, newValue: c, ip,
  });
  return c;
}

async function getCase(id) {
  const c = await model.findCase(id);
  if (!c) { const err = new Error("Case not found"); err.status = 404; throw err; }
  const appeals = await model.listAppealsForCase(id);
  return { ...c, appeals };
}

async function listCases(query) { return model.listCases(query); }

async function reviewCase({ id, actorId, ip }) {
  const c = await getCase(id);
  if (c.status !== "OPEN") { const err = new Error("Case must be OPEN"); err.status = 409; throw err; }
  const updated = await model.updateCaseStatus({ id, status: "UNDER_REVIEW" });
  await model.logAudit({ actorId, action: "CASE_REVIEW", entity: "discipline_cases",
    entityId: id, oldValue: c, newValue: updated, ip });
  return updated;
}

async function dismissCase({ id, actorId, reason, ip }) {
  const c = await getCase(id);
  const updated = await model.updateCaseStatus({ id, status: "DISMISSED", decision: reason, decidedBy: actorId });
  await model.logAudit({ actorId, action: "CASE_DISMISS", entity: "discipline_cases",
    entityId: id, oldValue: c, newValue: updated, ip });
  return updated;
}

async function addEvidence({ id, fileId, statement, actorId, ip }) {
  await getCase(id);
  const e = await model.addEvidence({ caseId: id, fileId, statement, addedBy: actorId });
  await model.logAudit({ actorId, action: "CASE_EVIDENCE", entity: "discipline_evidence",
    entityId: e.id, newValue: e, ip });
  return e;
}

async function decideCase({ id, decision, actionType, notes, actorId, ip }) {
  const c = await getCase(id);
  if (!["UNDER_REVIEW", "HEARING"].includes(c.status)) {
    const err = new Error("Case must be UNDER_REVIEW or HEARING"); err.status = 409; throw err;
  }
  const updated = await model.updateCaseStatus({
    id, status: "DECIDED", decision, decidedBy: actorId,
  });
  const action = await model.addAction({
    caseId: id, actionType, notes, issuedBy: actorId,
  });
  await model.logAudit({ actorId, action: "CASE_DECIDE", entity: "discipline_cases",
    entityId: id, oldValue: c, newValue: { case: updated, action }, ip });
  return { case: updated, action };
}

async function appeal({ caseId, userId, reason, ip }) {
  const m = await memberModel.findByUserId(userId);
  if (!m) { const err = new Error("Member not found"); err.status = 404; throw err; }
  const c = await getCase(caseId);
  if (c.member_id !== m.id) {
    const err = new Error("You can only appeal your own case"); err.status = 403; throw err;
  }
  if (c.status !== "DECIDED") {
    const err = new Error("Only DECIDED cases can be appealed"); err.status = 409; throw err;
  }
  const a = await model.createAppeal({ caseId, memberId: m.id, reason });
  await model.updateCaseStatus({ id: caseId, status: "APPEALED" });
  await model.logAudit({ actorId: userId, action: "CASE_APPEAL", entity: "appeals",
    entityId: a.id, newValue: a, ip });
  return a;
}

async function decideAppeal({ appealId, status, actorId, ip }) {
  const a = await model.decideAppeal({ id: appealId, status, decidedBy: actorId });
  await model.logAudit({ actorId, action: "APPEAL_DECIDE", entity: "appeals",
    entityId: appealId, newValue: a, ip });
  return a;
}

async function getMemberStatusHistory(userId) {
  return model.getStatusHistory(userId);
}

module.exports = {
  submitComplaint, listComplaints,
  openCase, getCase, listCases, reviewCase, dismissCase,
  addEvidence, decideCase,
  appeal, decideAppeal, getMemberStatusHistory,
};
