const { z } = require("zod");

const submitComplaintSchema = z.object({
  body: z.object({
    againstMemberId: z.string().uuid().optional(),
    subject: z.string().min(3).max(200),
    description: z.string().min(10),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const openCaseSchema = z.object({
  body: z.object({
    memberId: z.string().uuid(),
    title: z.string().min(3).max(200),
    description: z.string().min(10),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const dismissCaseSchema = z.object({
  body: z.object({ reason: z.string().min(5) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const decisionSchema = z.object({
  body: z.object({
    decision: z.string().min(5),
    actionType: z.enum([
      "VERBAL_WARNING","WRITTEN_WARNING","OFFICIAL_NOTICE",
      "TEMPORARY_RESTRICTION","SUSPENSION","OTHER",
    ]),
    notes: z.string().optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const addEvidenceSchema = z.object({
  body: z.object({
    statement: z.string().optional(),
    fileId: z.string().uuid().optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const appealSchema = z.object({
  body: z.object({ reason: z.string().min(10) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const decideAppealSchema = z.object({
  body: z.object({
    status: z.enum(["ACCEPTED","REJECTED"]),
    note: z.string().optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listCasesSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    status: z.enum([
      "OPEN","UNDER_REVIEW","HEARING","DECIDED","APPEALED","CLOSED","DISMISSED",
    ]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = {
  submitComplaintSchema, openCaseSchema, dismissCaseSchema,
  decisionSchema, addEvidenceSchema, appealSchema, decideAppealSchema,
  listCasesSchema,
};
