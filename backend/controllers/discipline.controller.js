const service = require("../services/discipline.service");

const submitComplaint = async (req, res, next) => {
  try { res.status(201).json(await service.submitComplaint({ userId: req.user.userId, data: req.body, ip: req.ip })); }
  catch (e) { next(e); }
};
const listComplaints = async (req, res, next) => {
  try { res.json(await service.listComplaints(req.query)); } catch (e) { next(e); }
};
const openCase = async (req, res, next) => {
  try { res.status(201).json(await service.openCase({ data: req.body, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const getCase = async (req, res, next) => {
  try { res.json(await service.getCase(req.params.id)); } catch (e) { next(e); }
};
const listCases = async (req, res, next) => {
  try { res.json(await service.listCases(req.query)); } catch (e) { next(e); }
};
const reviewCase = async (req, res, next) => {
  try { res.json(await service.reviewCase({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const dismissCase = async (req, res, next) => {
  try { res.json(await service.dismissCase({ id: req.params.id, actorId: req.user.userId, reason: req.body.reason, ip: req.ip })); }
  catch (e) { next(e); }
};
const addEvidence = async (req, res, next) => {
  try { res.status(201).json(await service.addEvidence({ id: req.params.id, fileId: req.body.fileId, statement: req.body.statement, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const decideCase = async (req, res, next) => {
  try { res.json(await service.decideCase({ id: req.params.id, ...req.body, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const appeal = async (req, res, next) => {
  try { res.status(201).json(await service.appeal({ caseId: req.params.id, userId: req.user.userId, reason: req.body.reason, ip: req.ip })); }
  catch (e) { next(e); }
};
const decideAppeal = async (req, res, next) => {
  try { res.json(await service.decideAppeal({ appealId: req.params.id, status: req.body.status, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
};
const statusHistory = async (req, res, next) => {
  try { res.json(await service.getMemberStatusHistory(req.params.id)); }
  catch (e) { next(e); }
};

module.exports = {
  submitComplaint, listComplaints,
  openCase, getCase, listCases, reviewCase, dismissCase,
  addEvidence, decideCase,
  appeal, decideAppeal, statusHistory,
};
