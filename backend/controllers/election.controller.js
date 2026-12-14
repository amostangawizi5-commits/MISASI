const service = require("../services/election.service");

const create = async (req, res, next) => {
  try { res.status(201).json(await service.create({ data: req.body, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const getById = async (req, res, next) => {
  try { res.json(await service.getById(req.params.id)); } catch (e) { next(e); }
};
const open = async (req, res, next) => {
  try { res.json(await service.open({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const close = async (req, res, next) => {
  try { res.json(await service.close({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const registerCandidate = async (req, res, next) => {
  try { res.status(201).json(await service.registerCandidate({
    electionId: req.params.id, ...req.body, actorId: req.user.userId, ip: req.ip,
  })); } catch (e) { next(e); }
};
const vote = async (req, res, next) => {
  try { res.status(201).json(await service.vote({
    electionId: req.params.id, userId: req.user.userId,
    positionId: req.body.positionId, candidateId: req.body.candidateId, ip: req.ip,
  })); } catch (e) { next(e); }
};
const results = async (req, res, next) => {
  try { res.json(await service.results({ id: req.params.id })); }
  catch (e) { next(e); }
};

module.exports = { create, getById, open, close, registerCandidate, vote, results };
