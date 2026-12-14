const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/election.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  createElectionSchema, openElectionSchema, closeElectionSchema,
  registerCandidateSchema, voteSchema,
} = require("../dto/election.dto");

router.use(authenticate);

router.post("/", requirePermission("elections", "M"), validate(createElectionSchema), ctrl.create);
router.get("/:id", ctrl.getById);
router.post("/:id/open", requirePermission("elections", "M"), validate(openElectionSchema), ctrl.open);
router.post("/:id/close", requirePermission("elections", "M"), validate(closeElectionSchema), ctrl.close);
router.post("/:id/candidates", requirePermission("elections", "M"), validate(registerCandidateSchema), ctrl.registerCandidate);
router.post("/:id/vote", validate(voteSchema), ctrl.vote);
router.get("/:id/results", ctrl.results);

module.exports = router;
