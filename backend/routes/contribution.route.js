const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/contribution.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const { createContributionSchema, listQuerySchema } = require("../dto/contribution.dto");

router.use(authenticate);

router.get("/", validate(listQuerySchema), ctrl.list);
router.get("/:id", ctrl.getById);
router.get("/:id/payments", requirePermission("payments", "V"), ctrl.getPayments);
router.get("/:id/my-balance", ctrl.getMyBalance);

router.post(
  "/",
  requirePermission("contributions", "M"),
  validate(createContributionSchema),
  ctrl.create
);

module.exports = router;
