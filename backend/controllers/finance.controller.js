const service = require("../services/finance.service");

async function createExpense(req, res, next) {
  try {
    const e = await service.createExpense({
      data: {
        title: req.body.title,
        amount: req.body.amount,
        description: req.body.description,
        supportingDoc: req.body.supportingDocFileId,
      },
      actorId: req.user.userId, ip: req.ip,
    });
    res.status(201).json(e);
  } catch (e) { next(e); }
}

async function listExpenses(req, res, next) {
  try { res.json(await service.listExpenses(req.query)); }
  catch (e) { next(e); }
}

async function approveExpense(req, res, next) {
  try {
    res.json(await service.approveExpense({
      id: req.params.id, actorId: req.user.userId, ip: req.ip,
    }));
  } catch (e) { next(e); }
}

async function rejectExpense(req, res, next) {
  try {
    res.json(await service.rejectExpense({
      id: req.params.id, actorId: req.user.userId, ip: req.ip,
    }));
  } catch (e) { next(e); }
}

async function incomeReport(req, res, next) {
  try {
    res.json(await service.incomeReport({
      periodStart: req.query.periodStart,
      periodEnd: req.query.periodEnd,
      actorId: req.user.userId,
    }));
  } catch (e) { next(e); }
}

async function expensesReport(req, res, next) {
  try {
    res.json(await service.expensesReport({
      periodStart: req.query.periodStart,
      periodEnd: req.query.periodEnd,
      actorId: req.user.userId,
    }));
  } catch (e) { next(e); }
}

async function balancesReport(req, res, next) {
  try {
    res.json(await service.balancesReport({ actorId: req.user.userId }));
  } catch (e) { next(e); }
}

module.exports = {
  createExpense, listExpenses, approveExpense, rejectExpense,
  incomeReport, expensesReport, balancesReport,
};
