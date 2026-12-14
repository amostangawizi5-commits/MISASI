const memberModel = require("../models/member.model");

async function members(req, res, next) {
  try {
    res.json({ members: await memberModel.listPublicDirectory() });
  } catch (e) { next(e); }
}

module.exports = { members };
