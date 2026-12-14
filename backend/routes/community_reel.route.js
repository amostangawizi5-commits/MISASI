const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/community_reel.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { validate } = require("../middleware/validate.middleware");
const { createReelSchema } = require("../dto/community_reel.dto");

router.use(authenticate);
router.post("/", validate(createReelSchema), ctrl.create);

module.exports = router;
