const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/constitution.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const { uploadVersionSchema } = require("../dto/constitution.dto");

router.use(authenticate);

router.get("/current", ctrl.getCurrent);
router.get("/versions", ctrl.listVersions);
router.post("/versions", requirePermission("constitution", "M"), validate(uploadVersionSchema), ctrl.uploadVersion);

module.exports = router;
