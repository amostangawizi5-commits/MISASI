const service = require("../services/event.service");

async function submitReport(req, res, next) {
  try {
    const r = await service.submitReport({ data: req.body, userId: req.user.userId, ip: req.ip });
    res.status(201).json(r);
  } catch (e) { next(e); }
}

async function listReports(req, res, next) {
  try { res.json(await service.listReports(req.query)); }
  catch (e) { next(e); }
}

async function getReport(req, res, next) {
  try { res.json(await service.getReport(req.params.id)); }
  catch (e) { next(e); }
}

async function review(req, res, next) {
  try { res.json(await service.review({ id: req.params.id, actorId: req.user.userId, note: req.body.note, ip: req.ip })); }
  catch (e) { next(e); }
}

async function approve(req, res, next) {
  try { res.json(await service.approve({ id: req.params.id, actorId: req.user.userId, note: req.body.note, ip: req.ip })); }
  catch (e) { next(e); }
}

async function reject(req, res, next) {
  try { res.json(await service.reject({ id: req.params.id, actorId: req.user.userId, reason: req.body.reason, ip: req.ip })); }
  catch (e) { next(e); }
}

async function publish(req, res, next) {
  try { res.json(await service.publish({ id: req.params.id, actorId: req.user.userId, ip: req.ip })); }
  catch (e) { next(e); }
}

async function listEvents(req, res, next) {
  try { res.json(await service.listEvents(req.query)); }
  catch (e) { next(e); }
}

module.exports = {
  submitReport, listReports, getReport, review, approve, reject, publish, listEvents,
};
