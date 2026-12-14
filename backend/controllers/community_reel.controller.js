const model = require("../models/community_reel.model");

async function listPublished(req, res, next) {
  try {
    const page = Number(req.query.page || 1);
    const limit = Number(req.query.limit || 30);
    res.json({ reels: await model.listPublished({ page, limit }) });
  } catch (e) { next(e); }
}

async function create(req, res, next) {
  try {
    const reel = await model.create({
      authorId: req.user.userId,
      title: req.body.title,
      body: req.body.body,
      mediaUrl: req.body.mediaUrl,
      imageFileId: req.body.imageFileId,
      thumbnailUrl: req.body.thumbnailUrl,
    });
    res.status(201).json(reel);
  } catch (e) { next(e); }
}

module.exports = { listPublished, create };
