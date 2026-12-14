const service = require("../services/notification.service");

const list = async (req, res, next) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    res.json(await service.listForUser(req.user.userId, { page: Number(page), limit: Number(limit) }));
  } catch (e) { next(e); }
};

const markRead = async (req, res, next) => {
  try { res.json(await service.markRead(req.params.id, req.user.userId)); }
  catch (e) { next(e); }
};

const registerDevice = async (req, res, next) => {
  try {
    res.status(201).json(await service.registerDevice({
      userId: req.user.userId, token: req.body.token, platform: req.body.platform,
    }));
  } catch (e) { next(e); }
};

const removeDevice = async (req, res, next) => {
  try { res.json(await service.removeDevice({ userId: req.user.userId, token: req.params.token })); }
  catch (e) { next(e); }
};

module.exports = { list, markRead, registerDevice, removeDevice };
