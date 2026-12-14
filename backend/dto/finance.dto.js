const { z } = require("zod");

const createExpenseSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    amount: z.coerce.number().positive(),
    description: z.string().optional(),
    supportingDocFileId: z.string().uuid().optional(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const approveExpenseSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const rejectExpenseSchema = z.object({
  body: z.object({ reason: z.string().min(5) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listExpensesSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    status: z.enum(["PENDING", "APPROVED", "REJECTED"]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

const reportQuerySchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    periodStart: z.string(),
    periodEnd: z.string(),
  }),
});

module.exports = {
  createExpenseSchema, approveExpenseSchema, rejectExpenseSchema,
  listExpensesSchema, reportQuerySchema,
};
