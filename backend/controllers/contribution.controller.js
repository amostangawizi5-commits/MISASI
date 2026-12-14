const service = require("../services/contribution.service");

async function create(req, res, next) {
  try {
    const c = await service.create({
      data: req.body, actorId: req.user.userId, ip: req.ip,
    });
    res.status(201).json(c);
  } catch (e) { next(e); }
}

async function list(req, res, next) {
  try {
    const r = await service.list(req.query);
    res.json(r);
  } catch (e) { next(e); }
}

async function getById(req, res, next) {
  try {
    const c = await service.getById(req.params.id);
    res.json(c);
  } catch (e) { next(e); }
}

async function getPayments(req, res, next) {
  try {
    const p = await service.getPayments(req.params.id);
    res.json(p);
  } catch (e) { next(e); }
}

async function getMyBalance(req, res, next) {
  try {
    const b = await service.getMyBalance(req.user.userId, req.params.id);
    res.json(b);
  } catch (e) { next(e); }
}

module.exports = { create, list, getById, getPayments, getMyBalance };
