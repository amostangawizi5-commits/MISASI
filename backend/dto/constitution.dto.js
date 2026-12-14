const { z } = require("zod");

const uploadVersionSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    fileId: z.string().uuid(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

module.exports = { uploadVersionSchema };
