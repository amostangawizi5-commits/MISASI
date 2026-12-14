const memberService = require("../services/member.service");

async function list(req, res, next) {
  try {
    const { search, status, page, limit } = req.query;
    const result = await memberService.list({ search, status, page, limit });
    res.json(result);
  } catch (e) { next(e); }
}

async function getById(req, res, next) {
  try {
    const m = await memberService.getById(req.params.id);
    res.json(m);
  } catch (e) { next(e); }
}

async function getMe(req, res, next) {
  try {
    const m = await memberService.getMe(req.user.userId);
    res.json(m);
  } catch (e) { next(e); }
}

async function updateMe(req, res, next) {
  try {
    const m = await memberService.updateMyProfile(req.user.userId, req.body);
    res.json(m);
  } catch (e) { next(e); }
}

async function update(req, res, next) {
  try {
    const m = await memberService.updateMember({
      memberId: req.params.id,
      fields: req.body,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.json(m);
  } catch (e) { next(e); }
}

async function create(req, res, next) {
  try {
    const r = await memberService.createMember({
      ...req.body,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.status(201).json(r);
  } catch (e) { next(e); }
}

async function assignRole(req, res, next) {
  try {
    const roles = await memberService.assignRole({
      userId: req.params.id,
      roleCode: req.body.roleCode,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.json({ roles });
  } catch (e) { next(e); }
}

async function revokeRole(req, res, next) {
  try {
    const roles = await memberService.revokeRole({
      userId: req.params.id,
      roleCode: req.body.roleCode,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.json({ roles });
  } catch (e) { next(e); }
}

async function pendingReview(req, res, next) {
  try {
    const r = await memberService.placePendingReview({
      userId: req.params.id,
      reason: req.body.reason,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.json(r);
  } catch (e) { next(e); }
}

async function restore(req, res, next) {
  try {
    const r = await memberService.restoreAccount({
      userId: req.params.id,
      reason: req.body.reason,
      actorId: req.user.userId,
      ip: req.ip,
    });
    res.json(r);
  } catch (e) { next(e); }
}

module.exports = {
  list, getById, getMe, updateMe, update,
  create, assignRole, revokeRole, pendingReview, restore,
};
