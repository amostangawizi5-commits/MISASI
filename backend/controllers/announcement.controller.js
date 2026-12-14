const service = require("../services/announcement.service");

const create = async (req, res, next) => {
  try { res.status(201).json(await service.create({ data: req.body, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const list = async (req, res, next) => {
  try { res.json(await service.list(req.query)); } catch (e) { next(e); }
};
const getById = async (req, res, next) => {
  try { res.json(await service.getById(req.params.id)); } catch (e) { next(e); }
};
const update = async (req, res, next) => {
  try { res.json(await service.update({ id: req.params.id, fields: req.body, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const publish = async (req, res, next) => {
  try { res.json(await service.publish({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const archive = async (req, res, next) => {
  try { res.json(await service.archive({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};

module.exports = { create, list, getById, update, publish, archive };
