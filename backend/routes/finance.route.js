const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/finance.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  createExpenseSchema, approveExpenseSchema, rejectExpenseSchema,
  listExpensesSchema, reportQuerySchema,
} = require("../dto/finance.dto");

router.use(authenticate);

router.post("/expenses", requirePermission("expenses", "M"), validate(createExpenseSchema), ctrl.createExpense);
router.get("/expenses", requirePermission("expenses", "V"), validate(listExpensesSchema), ctrl.listExpenses);
router.post("/expenses/:id/approve", requirePermission("expenses", "A"), validate(approveExpenseSchema), ctrl.approveExpense);
router.post("/expenses/:id/reject", requirePermission("expenses", "A"), validate(rejectExpenseSchema), ctrl.rejectExpense);

router.get("/reports/income", requirePermission("finance", "V"), validate(reportQuerySchema), ctrl.incomeReport);
router.get("/reports/expenses", requirePermission("finance", "V"), validate(reportQuerySchema), ctrl.expensesReport);
router.get("/reports/balances", requirePermission("finance", "V"), ctrl.balancesReport);

module.exports = router;
