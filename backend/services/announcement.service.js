const model = require("../models/announcement.model");
const notificationService = require("./notification.service");

async function create({ data, actorId, ip }) {
  const a = await model.create({ ...data, authorId: actorId });
  await model.logAudit({ actorId, action: "ANNOUNCEMENT_CREATE",
    entity: "announcements", entityId: a.id, newValue: a, ip });
  return a;
}

async function list(query) { return model.list(query); }

async function getById(id) {
  const a = await model.findById(id);
  if (!a) { const err = new Error("Announcement not found"); err.status = 404; throw err; }
  return a;
}

async function update({ id, fields, actorId, ip }) {
  const before = await getById(id);
  const patch = {};
  if (fields.title) patch.title = fields.title;
  if (fields.body) patch.body = fields.body;
  if (fields.imageFileId) patch.image_file_id = fields.imageFileId;
  if (fields.targetAudience) patch.target_audience = fields.targetAudience;
  const a = await model.update(id, patch);
  await model.logAudit({ actorId, action: "ANNOUNCEMENT_UPDATE",
    entity: "announcements", entityId: id,
    newValue: { before, after: a }, ip });
  return a;
}

async function publish({ id, actorId, ip }) {
  const before = await getById(id);
  const a = await model.publish(id, actorId);
  await notificationService.notifyAllMembers({
    title: "New MG2021 announcement",
    body: a.title,
    type: "ANNOUNCEMENT_PUBLISHED",
    data: { announcementId: a.id },
  });
  await model.logAudit({ actorId, action: "ANNOUNCEMENT_PUBLISH",
    entity: "announcements", entityId: id,
    newValue: { before, after: a }, ip });
  return a;
}

async function archive({ id, actorId, ip }) {
  const before = await getById(id);
  const a = await model.setStatus(id, "ARCHIVED");
  await model.logAudit({ actorId, action: "ANNOUNCEMENT_ARCHIVE",
    entity: "announcements", entityId: id,
    newValue: { before, after: a }, ip });
  return a;
}

module.exports = { create, list, getById, update, publish, archive };
