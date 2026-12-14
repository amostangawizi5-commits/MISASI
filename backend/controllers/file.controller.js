const path = require("path");
const fileModel = require("../models/file.model");

const upload = async (req, res, next) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: "No file uploaded" });
    }
    const f = await fileModel.create({
      storageKey: req.file.filename,
      originalName: req.file.originalname,
      mimeType: req.file.mimetype,
      sizeBytes: req.file.size,
      uploadedBy: req.user.userId,
    });
    res.status(201).json(f);
  } catch (e) { next(e); }
};

const download = async (req, res, next) => {
  try {
    const f = await fileModel.findById(req.params.id);
    if (!f) return res.status(404).json({ message: "File not found" });
    const filePath = path.join(__dirname, "..", process.env.UPLOAD_DIR || "uploads", f.storage_key);
    res.download(filePath, f.original_name);
  } catch (e) { next(e); }
};

module.exports = { upload, download };
