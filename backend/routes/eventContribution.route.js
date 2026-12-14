const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/eventContribution.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const { createEventContributionSchema } = require("../dto/eventContribution.dto");

router.use(authenticate);

router.post(
  "/",
  requirePermission("contributions", "M"),
  validate(createEventContributionSchema),
  ctrl.create
);
router.get("/by-event/:eventId", ctrl.listByEvent);

module.exports = router;
