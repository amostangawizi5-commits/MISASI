const { z } = require("zod");

const createTransferSchema = z.object({
  body: z.object({
    phone: z.string().min(9).max(20),
    amount: z.coerce.number().positive(),
    reason: z.string().trim().min(5).max(500),
  }),
  params: z.object({}).optional(), query: z.object({}).optional(),
});

const decisionSchema = z.object({
  body: z.object({
    decision: z.enum(["APPROVED", "REJECTED"]),
    note: z.string().trim().max(500).optional(),
  }),
  params: z.object({ id: z.string().uuid() }), query: z.object({}).optional(),
});

const tokenDecisionSchema = z.object({
  body: z.object({
    decision: z.enum(["APPROVED", "REJECTED"]),
    note: z.string().trim().max(500).optional(),
  }),
  params: z.object({ token: z.string().min(32).max(128) }), query: z.object({}).optional(),
});

module.exports = { createTransferSchema, decisionSchema, tokenDecisionSchema };
