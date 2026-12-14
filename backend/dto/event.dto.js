const { z } = require("zod");

const submitReportSchema = z.object({
  body: z.object({
    eventType: z.enum([
      "WEDDING","FUNERAL","ILLNESS","ACCIDENT","EMERGENCY",
      "MEETING","DEVELOPMENT","OTHER",
    ]),
    title: z.string().min(3).max(200),
    description: z.string().min(10),
    eventDate: z.string().datetime(),
    location: z.string().optional(),
    affectedMemberIds: z.array(z.string().uuid()).optional(),
    confidentiality: z.enum(["PUBLIC","LEADERS","RESTRICTED"]).default("PUBLIC"),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const reviewSchema = z.object({
  body: z.object({ note: z.string().optional() }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const approveSchema = z.object({
  body: z.object({ note: z.string().optional() }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const rejectSchema = z.object({
  body: z.object({ reason: z.string().min(5) }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const publishSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listReportsSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    status: z.enum([
      "SUBMITTED","UNDER_REVIEW","INFO_REQUESTED","APPROVED","REJECTED","PUBLISHED",
    ]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = {
  submitReportSchema, reviewSchema, approveSchema, rejectSchema,
  publishSchema, listReportsSchema,
};
