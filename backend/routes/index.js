const express = require("express");
const router = express.Router();

router.use("/auth", require("./auth.route"));
router.use("/public", require("./public.route"));
router.use("/community/reels", require("./community_reel.route"));
router.use("/announcements", require("./announcement.route"));
router.use("/files", require("./file.route"));
router.use("/contributions", require("./contribution.route"));
router.use("/payments", require("./payment.route"));
router.use("/wallet-transfers", require("./wallet_transfer.route"));

module.exports = router;
