const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/announcement.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { requirePermission } = require("../middleware/rbac.middleware");
const { validate } = require("../middleware/validate.middleware");
const {
  createAnnouncementSchema, updateAnnouncementSchema, idParamSchema, listSchema,
} = require("../dto/announcement.dto");

router.use(authenticate);

router.get("/", validate(listSchema), ctrl.list);
router.get("/:id", validate(idParamSchema), ctrl.getById);

router.post("/", requirePermission("announcements", "M"), validate(createAnnouncementSchema), ctrl.create);
router.patch("/:id", requirePermission("announcements", "M"), validate(updateAnnouncementSchema), ctrl.update);
router.post("/:id/publish", requirePermission("announcements", "M"), validate(idParamSchema), ctrl.publish);
router.post("/:id/archive", requirePermission("announcements", "M"), validate(idParamSchema), ctrl.archive);

module.exports = router;
