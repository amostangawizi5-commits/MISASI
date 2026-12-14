const model = require("../models/eventContribution.model");

async function create({ data, actorId, ip }) {
  const ec = await model.create({ ...data, createdBy: actorId });
  await model.logAudit({
    actorId, action: "EVENT_CONTRIBUTION_CREATE", entity: "event_contributions",
    entityId: ec.id, newValue: ec, ip,
  });
  return ec;
}

async function listByEvent(eventId) {
  return model.listByEvent(eventId);
}

module.exports = { create, listByEvent };
