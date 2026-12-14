const { z } = require("zod");

const createReelSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    body: z.string().max(5000).optional(),
    mediaUrl: z.string().url().optional(),
    imageFileId: z.string().uuid().optional(),
    thumbnailUrl: z.string().url().optional(),
  }).refine((value) => value.mediaUrl || value.imageFileId, {
    message: "A media URL or uploaded image is required",
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

module.exports = { createReelSchema };
