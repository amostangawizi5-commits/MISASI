const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/member.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  createMemberSchema, updateMemberSchema, updateMyProfileSchema,
  assignRoleSchema, pendingReviewSchema, restoreSchema, listQuerySchema,
} = require("../dto/member.dto");

router.use(authenticate);

// Self endpoints
router.get("/me", ctrl.getMe);
router.patch("/me", validate(updateMyProfileSchema), ctrl.updateMe);

// List + read
router.get("/", validate(listQuerySchema), requirePermission("members", "V"), ctrl.list);
router.get("/:id", requirePermission("members", "V"), ctrl.getById);

// Create (Chair approves, Secretary manages)
router.post(
  "/",
  requirePermission("members", "A"),
  validate(createMemberSchema),
  ctrl.create
);

// Update (Secretary)
router.patch(
  "/:id",
  requirePermission("members", "M"),
  validate(updateMemberSchema),
  ctrl.update
);

// Role assignment (Chair)
router.post(
  "/:id/roles",
  requirePermission("roles", "A"),
  validate(assignRoleSchema),
  ctrl.assignRole
);
router.delete(
  "/:id/roles",
  requirePermission("roles", "A"),
  validate(assignRoleSchema),
  ctrl.revokeRole
);

// Pending Review (Discipline Head)
router.post(
  "/:id/pending-review",
  requirePermission("pendingReview", "M"),
  validate(pendingReviewSchema),
  ctrl.pendingReview
);

// Restore (Chair)
router.post(
  "/:id/restore",
  requirePermission("suspension", "A"),
  validate(restoreSchema),
  ctrl.restore
);

module.exports = router;
