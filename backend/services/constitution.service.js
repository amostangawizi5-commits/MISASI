const model = require("../models/constitution.model");

async function getCurrent() {
  const c = await model.getCurrent();
  if (!c) { const err = new Error("No constitution published yet"); err.status = 404; throw err; }
  return c;
}

async function listVersions() { return model.listVersions(); }

async function uploadVersion({ title, fileId, actorId }) {
  return model.createVersion({ title, fileId, publishedBy: actorId });
}

module.exports = { getCurrent, listVersions, uploadVersion };
