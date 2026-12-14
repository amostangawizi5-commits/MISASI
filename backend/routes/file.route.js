const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/file.controller");
const { authenticate } = require("../middleware/auth.middleware");
const { upload } = require("../middleware/upload.middleware");

router.use(authenticate);

router.post("/", upload.single("file"), ctrl.upload);
router.get("/:id/download", ctrl.download);

module.exports = router;
