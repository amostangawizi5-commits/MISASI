const service = require("../services/payment.service");

async function submit(req, res, next) {
  try {
    const p = await service.submit({ data: req.body, userId: req.user.userId });
    res.status(201).json(p);
  } catch (e) { next(e); }
}

async function push(req, res, next) {
  try {
    res.status(202).json(await service.push({
      data: req.body, userId: req.user.userId,
    }));
  } catch (e) { next(e); }
}

async function payinWebhook(req, res, next) {
  try {
    await service.payinWebhook({
      payload: req.body,
      rawBody: req.rawBody,
      timestamp: req.headers["x-payin-timestamp"],
      signature: req.headers["x-payin-signature"],
    });
    res.sendStatus(200);
  } catch (e) { next(e); }
}

async function list(req, res, next) {
  try {
    const r = await service.list(req.query);
    res.json(r);
  } catch (e) { next(e); }
}

async function listMine(req, res, next) {
  try {
    res.json(await service.listMine({
      userId: req.user.userId,
      page: Number(req.query.page || 1),
      limit: Number(req.query.limit || 50),
    }));
  } catch (e) { next(e); }
}

async function getById(req, res, next) {
  try {
    const p = await service.getById(req.params.id);
    res.json(p);
  } catch (e) { next(e); }
}

async function verify(req, res, next) {
  try {
    const p = await service.verify({ id: req.params.id, verifierId: req.user.userId });
    res.json(p);
  } catch (e) { next(e); }
}

async function reject(req, res, next) {
  try {
    const p = await service.reject({
      id: req.params.id, rejectorId: req.user.userId, reason: req.body.reason,
    });
    res.json(p);
  } catch (e) { next(e); }
}

async function reverse(req, res, next) {
  try {
    const p = await service.reverse({
      id: req.params.id, reversedBy: req.user.userId, reason: req.body.reason,
    });
    res.json(p);
  } catch (e) { next(e); }
}

module.exports = { submit, push, payinWebhook, list, listMine, getById, verify, reject, reverse };
