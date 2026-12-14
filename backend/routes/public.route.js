const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/public.controller");
const reelModel = require("../models/community_reel.model");
const { authenticate } = require("../middleware/auth.middleware");

// Application data is available only to authenticated members.
router.use(authenticate);

router.get("/members", ctrl.members);
router.get("/reels", async (req, res, next) => {
  try {
    const page = Number(req.query.page || 1);
    const limit = Number(req.query.limit || 30);
    res.json({ reels: await reelModel.listPublished({ page, limit }) });
  } catch (e) { next(e); }
});

module.exports = router;
