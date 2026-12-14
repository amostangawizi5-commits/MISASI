const model = require("../models/event.model");
const memberModel = require("../models/member.model");

async function submitReport({ data, userId, ip }) {
  const m = await memberModel.findByUserId(userId);
  if (!m) {
    const err = new Error("Member profile not found"); err.status = 404; throw err;
  }
  const r = await model.createReport({ submittedBy: m.id, data });
  await model.logAudit({
    actorId: userId, action: "EVENT_REPORT_SUBMIT", entity: "event_reports",
    entityId: r.id, newValue: r, ip,
  });
  return r;
}

async function listReports(query) {
  return model.listReports(query);
}

async function getReport(id) {
  const r = await model.findReportById(id);
  if (!r) { const err = new Error("Report not found"); err.status = 404; throw err; }
  return r;
}

async function review({ id, actorId, note, ip }) {
  const r = await getReport(id);
  if (r.status !== "SUBMITTED") {
    const err = new Error("Report must be SUBMITTED"); err.status = 409; throw err;
  }
  const updated = await model.updateStatusWithApproval({
    reportId: id, actorId, action: "REVIEW",
    fromStatus: "SUBMITTED", toStatus: "UNDER_REVIEW", reason: note,
  });
  await model.logAudit({
    actorId, action: "EVENT_REPORT_REVIEW", entity: "event_reports",
    entityId: id, oldValue: r, newValue: updated, ip,
  });
  return updated;
}

async function approve({ id, actorId, note, ip }) {
  const r = await getReport(id);
  if (!["UNDER_REVIEW", "INFO_REQUESTED"].includes(r.status)) {
    const err = new Error("Report not in reviewable state"); err.status = 409; throw err;
  }
  const updated = await model.updateStatusWithApproval({
    reportId: id, actorId, action: "APPROVE",
    fromStatus: r.status, toStatus: "APPROVED", reason: note,
  });
  await model.logAudit({
    actorId, action: "EVENT_REPORT_APPROVE", entity: "event_reports",
    entityId: id, oldValue: r, newValue: updated, ip,
  });
  return updated;
}

async function reject({ id, actorId, reason, ip }) {
  const r = await getReport(id);
  if (!["UNDER_REVIEW", "INFO_REQUESTED"].includes(r.status)) {
    const err = new Error("Report not in reviewable state"); err.status = 409; throw err;
  }
  const updated = await model.updateStatusWithApproval({
    reportId: id, actorId, action: "REJECT",
    fromStatus: r.status, toStatus: "REJECTED", reason,
  });
  await model.logAudit({
    actorId, action: "EVENT_REPORT_REJECT", entity: "event_reports",
    entityId: id, oldValue: r, newValue: updated, ip,
  });
  return updated;
}

async function publish({ id, actorId, ip }) {
  const r = await getReport(id);
  if (r.status !== "APPROVED") {
    const err = new Error("Only APPROVED reports can be published"); err.status = 409; throw err;
  }
  const event = await model.createOfficialEventFromReport({ report: r, actorId });
  const updated = await model.updateStatusWithApproval({
    reportId: id, actorId, action: "PUBLISH",
    fromStatus: "APPROVED", toStatus: "PUBLISHED", reason: null,
  });
  await model.logAudit({
    actorId, action: "EVENT_PUBLISH", entity: "events",
    entityId: event.id, newValue: event, ip,
  });
  return { event, report: updated };
}

async function listEvents(query) {
  return model.listEvents(query);
}

module.exports = {
  submitReport, listReports, getReport, review, approve, reject, publish, listEvents,
};
