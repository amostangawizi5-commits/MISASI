const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/payment.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  submitPaymentSchema, pushPaymentSchema, rejectSchema, reverseSchema, listQuerySchema,
} = require("../dto/payment.dto");

// PayIn callbacks are authenticated with their HMAC signature, not a member JWT.
router.post("/webhooks/payin", ctrl.payinWebhook);
router.use(authenticate);

router.post("/push", validate(pushPaymentSchema), ctrl.push);
router.post("/", validate(submitPaymentSchema), ctrl.submit);
router.get("/mine", ctrl.listMine);
router.get("/", requirePermission("payments", "V"), validate(listQuerySchema), ctrl.list);
router.get("/:id", requirePermission("payments", "V"), ctrl.getById);

router.post("/:id/verify", requirePermission("payments", "A"), ctrl.verify);
router.post("/:id/reject", requirePermission("payments", "A"), validate(rejectSchema), ctrl.reject);
router.post("/:id/reverse", requirePermission("payments", "A"), validate(reverseSchema), ctrl.reverse);

module.exports = router;
