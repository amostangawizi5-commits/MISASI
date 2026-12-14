const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/discipline.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  submitComplaintSchema, openCaseSchema, dismissCaseSchema,
  decisionSchema, addEvidenceSchema, appealSchema, decideAppealSchema,
  listCasesSchema,
} = require("../dto/discipline.dto");

router.use(authenticate);

router.post("/complaints", validate(submitComplaintSchema), ctrl.submitComplaint);
router.get("/complaints", requirePermission("discipline", "V"), ctrl.listComplaints);

router.post("/cases", requirePermission("discipline", "M"), validate(openCaseSchema), ctrl.openCase);
router.get("/cases", requirePermission("discipline", "V"), validate(listCasesSchema), ctrl.listCases);
router.get("/cases/:id", requirePermission("discipline", "V"), ctrl.getCase);
router.post("/cases/:id/review", requirePermission("discipline", "M"), ctrl.reviewCase);
router.post("/cases/:id/dismiss", requirePermission("discipline", "M"), validate(dismissCaseSchema), ctrl.dismissCase);
router.post("/cases/:id/evidence", requirePermission("discipline", "M"), validate(addEvidenceSchema), ctrl.addEvidence);
router.post("/cases/:id/decide", requirePermission("discipline", "A"), validate(decisionSchema), ctrl.decideCase);

router.post("/cases/:id/appeal", validate(appealSchema), ctrl.appeal);
router.post("/appeals/:id/decide", requirePermission("discipline", "A"), validate(decideAppealSchema), ctrl.decideAppeal);

router.get("/status-history/:id", requirePermission("discipline", "V"), ctrl.statusHistory);

module.exports = router;
