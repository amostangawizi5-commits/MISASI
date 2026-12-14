const service = require("../services/constitution.service");

const getCurrent = async (req, res, next) => {
  try { res.json(await service.getCurrent()); } catch (e) { next(e); }
};
const listVersions = async (req, res, next) => {
  try { res.json(await service.listVersions()); } catch (e) { next(e); }
};
const uploadVersion = async (req, res, next) => {
  try {
    res.status(201).json(await service.uploadVersion({
      title: req.body.title, fileId: req.body.fileId, actorId: req.user.userId,
    }));
  } catch (e) { next(e); }
};

module.exports = { getCurrent, listVersions, uploadVersion };
