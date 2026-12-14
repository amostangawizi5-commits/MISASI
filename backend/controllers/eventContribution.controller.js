const service = require("../services/eventContribution.service");

async function create(req, res, next) {
  try {
    const ec = await service.create({ data: req.body, actorId: req.user.userId, ip: req.ip });
    res.status(201).json(ec);
  } catch (e) { next(e); }
}

async function listByEvent(req, res, next) {
  try { res.json(await service.listByEvent(req.params.eventId)); }
  catch (e) { next(e); }
}

module.exports = { create, listByEvent };
