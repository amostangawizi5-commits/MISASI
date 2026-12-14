const bcrypt = require("bcrypt");
const db = require("../config/db");
const memberModel = require("../models/member.model");
const userModel = require("../models/user.model");

async function list({ search, status, page, limit }) {
  return memberModel.list({ search, status, page, limit });
}

async function getById(id) {
  const m = await memberModel.findById(id);
  if (!m) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const roles = await memberModel.getMemberRoles(m.user_id);
  return { ...m, roles };
}

async function getMe(userId) {
  const m = await memberModel.findByUserId(userId);
  if (!m) {
    const err = new Error("Member profile not found");
    err.status = 404;
    throw err;
  }
  const roles = await memberModel.getMemberRoles(userId);
  return { ...m, roles };
}

async function updateMyProfile(userId, fields) {
  const m = await memberModel.findByUserId(userId);
  if (!m) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const patch = {};
  if (fields.fullName) patch.full_name = fields.fullName;
  if (fields.photoUrl) patch.photo_url = fields.photoUrl;
  if (fields.gender) patch.gender = fields.gender;
  if (fields.dateOfBirth) patch.date_of_birth = fields.dateOfBirth;
  if (fields.bio !== undefined) patch.bio = fields.bio;
  if (fields.location !== undefined) patch.location = fields.location;
  if (fields.occupation !== undefined) patch.occupation = fields.occupation;
  if (fields.currentActivity !== undefined) patch.current_activity = fields.currentActivity;
  if (fields.story !== undefined) patch.story = fields.story;
  if (fields.interests !== undefined) patch.interests = fields.interests;
  if (fields.galleryUrls !== undefined) patch.gallery_urls = fields.galleryUrls;
  return memberModel.update(m.id, patch);
}

async function updateMember({ memberId, fields, actorId, ip }) {
  const target = await memberModel.findById(memberId);
  if (!target) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const patch = {};
  if (fields.fullName) patch.full_name = fields.fullName;
  if (fields.photoUrl) patch.photo_url = fields.photoUrl;
  if (fields.gender) patch.gender = fields.gender;
  if (fields.dateOfBirth) patch.date_of_birth = fields.dateOfBirth;
  if (fields.bio !== undefined) patch.bio = fields.bio;
  if (fields.location !== undefined) patch.location = fields.location;
  if (fields.occupation !== undefined) patch.occupation = fields.occupation;
  if (fields.currentActivity !== undefined) patch.current_activity = fields.currentActivity;
  if (fields.story !== undefined) patch.story = fields.story;
  if (fields.interests !== undefined) patch.interests = fields.interests;
  if (fields.galleryUrls !== undefined) patch.gallery_urls = fields.galleryUrls;

  const updated = await memberModel.update(target.id, patch);

  await memberModel.logAudit({
    actorId, action: "MEMBER_UPDATE", entity: "members",
    entityId: target.id, oldValue: target, newValue: updated, ip,
  });
  return updated;
}

async function createMember({ fullName, phone, password, dateOfBirth, gender, actorId, ip }) {
  const existing = await userModel.findByPhone(phone);
  if (existing) {
    const err = new Error("Phone already registered");
    err.status = 409;
    throw err;
  }
  const passwordHash = await bcrypt.hash(password, 10);
  const user = await userModel.createUser({ phone, passwordHash });
  const member = await userModel.createMember({ userId: user.id, fullName });
  await userModel.assignRole(user.id, "MEMBER");

  if (dateOfBirth || gender) {
    await memberModel.update(member.id, {
      date_of_birth: dateOfBirth,
      gender,
    });
  }

  await memberModel.logAudit({
    actorId, action: "MEMBER_CREATE", entity: "members",
    entityId: member.id, newValue: member, ip,
  });

  return { user, member };
}

async function assignRole({ userId, roleCode, actorId, ip }) {
  const target = await memberModel.findById(userId);
  if (!target) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const before = await memberModel.getMemberRoles(target.user_id);
  const after = await memberModel.assignRole({
    userId: target.user_id, roleCode, assignedBy: actorId,
  });

  await memberModel.logAudit({
    actorId, action: "ROLE_ASSIGN", entity: "member_roles",
    entityId: target.user_id, oldValue: before, newValue: after, ip,
  });

  return after;
}

async function revokeRole({ userId, roleCode, actorId, ip }) {
  const target = await memberModel.findById(userId);
  if (!target) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const before = await memberModel.getMemberRoles(target.user_id);
  const after = await memberModel.revokeRole({
    userId: target.user_id, roleCode, revokedBy: actorId,
  });

  await memberModel.logAudit({
    actorId, action: "ROLE_REVOKE", entity: "member_roles",
    entityId: target.user_id, oldValue: before, newValue: after, ip,
  });

  return after;
}

async function placePendingReview({ userId, reason, actorId, ip }) {
  const target = await memberModel.findById(userId);
  if (!target) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const fromStatus = target.status;

  await db.query("BEGIN");
  try {
    await memberModel.setStatus(target.user_id, "PENDING_REVIEW");
    await memberModel.logStatusChange({
      userId: target.user_id,
      fromStatus,
      toStatus: "PENDING_REVIEW",
      reason,
      actorId,
    });
    await db.query("COMMIT");
  } catch (e) {
    await db.query("ROLLBACK");
    throw e;
  }

  await memberModel.logAudit({
    actorId, action: "ACCOUNT_PENDING_REVIEW", entity: "users",
    entityId: target.user_id,
    oldValue: { status: fromStatus },
    newValue: { status: "PENDING_REVIEW", reason }, ip,
  });

  return { status: "PENDING_REVIEW", reason };
}

async function restoreAccount({ userId, reason, actorId, ip }) {
  const target = await memberModel.findById(userId);
  if (!target) {
    const err = new Error("Member not found");
    err.status = 404;
    throw err;
  }
  const fromStatus = target.status;

  await db.query("BEGIN");
  try {
    await memberModel.setStatus(target.user_id, "ACTIVE");
    await memberModel.logStatusChange({
      userId: target.user_id,
      fromStatus,
      toStatus: "ACTIVE",
      reason: reason || "Restored by authority",
      actorId,
    });
    await db.query("COMMIT");
  } catch (e) {
    await db.query("ROLLBACK");
    throw e;
  }

  await memberModel.logAudit({
    actorId, action: "ACCOUNT_RESTORE", entity: "users",
    entityId: target.user_id,
    oldValue: { status: fromStatus },
    newValue: { status: "ACTIVE", reason }, ip,
  });

  return { status: "ACTIVE" };
}

module.exports = {
  list,
  getById,
  getMe,
  updateMyProfile,
  updateMember,
  createMember,
  assignRole,
  revokeRole,
  placePendingReview,
  restoreAccount,
};
