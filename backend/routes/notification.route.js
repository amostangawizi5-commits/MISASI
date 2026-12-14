const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/notification.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { validate } = require("../middleware/validate.middleware");
const { registerDeviceSchema } = require("../dto/notification.dto");

router.use(authenticate);

router.get("/", ctrl.list);
router.post("/:id/read", ctrl.markRead);
router.post("/devices", validate(registerDeviceSchema), ctrl.registerDevice);
router.delete("/devices/:token", ctrl.removeDevice);

module.exports = router;
