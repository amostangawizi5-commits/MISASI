const env = require("../config/env");
const model = require("../models/finance.model");

async function createExpense({ data, actorId, ip }) {
  const e = await model.createExpense({ ...data, recordedBy: actorId });
  await model.logAudit({
    actorId, action: "EXPENSE_CREATE", entity: "expenses",
    entityId: e.id, newValue: e, ip,
  });
  return e;
}

async function listExpenses(query) {
  return model.listExpenses(query);
}

async function approveExpense({ id, actorId, ip }) {
  const e = await model.findExpenseById(id);
  if (!e) {
    const err = new Error("Expense not found"); err.status = 404; throw err;
  }
  if (Number(e.amount) >= env.EXPENSE_APPROVAL_THRESHOLD && !e.approved_by) {
    // Chair approval required
  }
  const approved = await model.approveExpense({ id, approverId: actorId });
  await model.logAudit({
    actorId, action: "EXPENSE_APPROVE", entity: "expenses",
    entityId: id, newValue: approved, ip,
  });
  return approved;
}

async function rejectExpense({ id, actorId, ip }) {
  const rejected = await model.rejectExpense({ id, approverId: actorId });
  await model.logAudit({
    actorId, action: "EXPENSE_REJECT", entity: "expenses",
    entityId: id, newValue: rejected, ip,
  });
  return rejected;
}

async function incomeReport({ periodStart, periodEnd, actorId }) {
  const data = await model.incomeStatement({ periodStart, periodEnd });
  const report = await model.saveFinancialReport({
    type: "INCOME_STATEMENT", periodStart, periodEnd,
    generatedBy: actorId, payloadJson: data,
  });
  return { report, data };
}

async function expensesReport({ periodStart, periodEnd, actorId }) {
  const data = await model.expenseReport({ periodStart, periodEnd });
  const report = await model.saveFinancialReport({
    type: "EXPENSE", periodStart, periodEnd,
    generatedBy: actorId, payloadJson: { rows: data },
  });
  return { report, data };
}

async function balancesReport({ actorId }) {
  const data = await model.memberBalanceReport();
  return { data };
}

module.exports = {
  createExpense, listExpenses, approveExpense, rejectExpense,
  incomeReport, expensesReport, balancesReport,
};
