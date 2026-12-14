const { z } = require("zod");

const createContributionSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    type: z.enum([
      "REGULAR", "WEDDING", "FUNERAL", "MEDICAL", "DEVELOPMENT", "SPECIAL",
    ]),
    amount: z.coerce.number().positive(),
    deadline: z.string().datetime().optional(),
    targetMembers: z.coerce.number().int().positive().optional(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const listQuerySchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    type: z.string().optional(),
    isActive: z.enum(["true", "false"]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = { createContributionSchema, listQuerySchema };
