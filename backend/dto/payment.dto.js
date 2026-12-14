const { z } = require("zod");

const submitPaymentSchema = z.object({
  body: z.object({
    contributionId: z.string().uuid(),
    amount: z.coerce.number().positive(),
    reference: z.string().min(4).max(100),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const pushPaymentSchema = z.object({
  body: z.object({
    contributionId: z.string().uuid(),
    phone: z.string().min(9).max(20),
    amount: z.coerce.number().positive(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const rejectSchema = z.object({
  body: z.object({ reason: z.string().min(5) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const reverseSchema = z.object({
  body: z.object({ reason: z.string().min(5) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listQuerySchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    status: z.enum([
      "PENDING_VERIFICATION", "VERIFIED", "REJECTED", "REVERSED",
    ]).optional(),
    contributionId: z.string().uuid().optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = {
  submitPaymentSchema, pushPaymentSchema, rejectSchema, reverseSchema, listQuerySchema,
};
