const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/event.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  submitReportSchema, reviewSchema, approveSchema, rejectSchema,
  publishSchema, listReportsSchema,
} = require("../dto/event.dto");

router.use(authenticate);

router.post("/event-reports", validate(submitReportSchema), ctrl.submitReport);
router.get("/event-reports", validate(listReportsSchema), ctrl.listReports);
router.get("/event-reports/:id", ctrl.getReport);

router.post("/event-reports/:id/review", requirePermission("eventReports", "M"), validate(reviewSchema), ctrl.review);
router.post("/event-reports/:id/approve", requirePermission("eventReports", "A"), validate(approveSchema), ctrl.approve);
router.post("/event-reports/:id/reject", requirePermission("eventReports", "A"), validate(rejectSchema), ctrl.reject);
router.post("/event-reports/:id/publish", requirePermission("events", "M"), validate(publishSchema), ctrl.publish);

router.get("/events", ctrl.listEvents);

module.exports = router;
