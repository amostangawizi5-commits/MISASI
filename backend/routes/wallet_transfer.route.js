const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/wallet_transfer.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const { createTransferSchema, decisionSchema, tokenDecisionSchema } = require("../dto/wallet_transfer.dto");

router.post("/webhooks/payin", ctrl.webhook);
router.get("/approval/:token", ctrl.approvalPage);
router.post("/approval/:token", validate(tokenDecisionSchema), ctrl.decideByToken);
router.use(authenticate);

router.get("/wallet", ctrl.wallet);
router.get("/", ctrl.list);
router.post("/", validate(createTransferSchema), ctrl.create);
router.get("/:id", ctrl.get);
router.post("/:id/decision", validate(decisionSchema), ctrl.decide);

module.exports = router;
