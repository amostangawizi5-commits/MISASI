const { z } = require("zod");

const createElectionSchema = z.object({
  body: z.object({
    title: z.string().min(3).max(200),
    description: z.string().optional(),
    startsAt: z.string().datetime(),
    endsAt: z.string().datetime(),
    positions: z.array(z.object({
      title: z.string().min(2),
      seats: z.coerce.number().int().min(1).default(1),
    })).min(1),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const openElectionSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const closeElectionSchema = z.object({
  body: z.object({}).optional(),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const registerCandidateSchema = z.object({
  body: z.object({
    memberId: z.string().uuid(),
    positionId: z.string().uuid(),
    manifesto: z.string().optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const voteSchema = z.object({
  body: z.object({
    positionId: z.string().uuid(),
    candidateId: z.string().uuid(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

module.exports = {
  createElectionSchema, openElectionSchema, closeElectionSchema,
  registerCandidateSchema, voteSchema,
};
