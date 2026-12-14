const { z } = require("zod");

const createEventContributionSchema = z.object({
  body: z.object({
    eventId: z.string().uuid(),
    title: z.string().min(3).max(200),
    goalAmount: z.coerce.number().positive(),
    perMemberAmount: z.coerce.number().positive(),
    deadline: z.string().datetime().optional(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

module.exports = { createEventContributionSchema };
