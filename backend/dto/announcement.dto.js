const { z } = require("zod");

const createAnnouncementSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    body: z.string().min(5),
    imageFileId: z.string().uuid().optional(),
    targetAudience: z.enum(["ALL", "LEADERS", "MEMBERS"]).default("ALL"),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const updateAnnouncementSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200).optional(),
    body: z.string().min(5).optional(),
    imageFileId: z.string().uuid().optional(),
    targetAudience: z.enum(["ALL", "LEADERS", "MEMBERS"]).optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const idParamSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    status: z.enum(["DRAFT","PENDING_APPROVAL","PUBLISHED","ARCHIVED"]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = {
  createAnnouncementSchema, updateAnnouncementSchema,
  idParamSchema, listSchema,
};
