const { z } = require("zod");

const createMemberSchema = z.object({
  body: z.object({
    fullName: z.string().min(3),
    phone: z.string().regex(/^\+?[0-9]{9,15}$/, "Invalid phone"),
    password: z.string().min(8),
    dateOfBirth: z.string().optional(),
    gender: z.enum(["MALE", "FEMALE", "OTHER"]).optional(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const updateMemberSchema = z.object({
  body: z.object({
    fullName: z.string().min(3).optional(),
    dateOfBirth: z.string().optional(),
    gender: z.enum(["MALE", "FEMALE", "OTHER"]).optional(),
    photoUrl: z.string().url().optional(),
    bio: z.string().max(500).optional(),
    location: z.string().max(160).optional(),
    occupation: z.string().max(160).optional(),
    currentActivity: z.string().max(240).optional(),
    story: z.string().max(1000).optional(),
    interests: z.array(z.string().max(60)).max(30).optional(),
    galleryUrls: z.array(z.string().url()).max(20).optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const updateMyProfileSchema = z.object({
  body: z.object({
    fullName: z.string().min(3).optional(),
    dateOfBirth: z.string().optional(),
    gender: z.enum(["MALE", "FEMALE", "OTHER"]).optional(),
    photoUrl: z.string().url().optional(),
    bio: z.string().max(500).optional(),
    location: z.string().max(160).optional(),
    occupation: z.string().max(160).optional(),
    currentActivity: z.string().max(240).optional(),
    story: z.string().max(1000).optional(),
    interests: z.array(z.string().max(60)).max(30).optional(),
    galleryUrls: z.array(z.string().url()).max(20).optional(),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const assignRoleSchema = z.object({
  body: z.object({
    roleCode: z.enum([
      "CHAIR", "VICE_CHAIR", "CONSTITUTION_MINISTER",
      "DEPUTY_CONSTITUTION_MINISTER", "SECRETARY", "DEPUTY_SECRETARY",
      "DISCIPLINE_HEAD", "DEPUTY_DISCIPLINE_HEAD",
      "ACCOUNTANT", "DEPUTY_ACCOUNTANT", "MEMBER",
    ]),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const pendingReviewSchema = z.object({
  body: z.object({
    reason: z.string().min(20, "Reason must be at least 20 characters"),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const restoreSchema = z.object({
  body: z.object({
    reason: z.string().min(5).optional(),
  }),
  params: z.object({ id: z.string().uuid() }),
  query: z.object({}).optional(),
});

const listQuerySchema = z.object({
  body: z.object({}).optional(),
  params: z.object({}).optional(),
  query: z.object({
    search: z.string().optional(),
    status: z.enum([
      "ACTIVE", "PENDING_REVIEW", "RESTRICTED", "SUSPENDED", "INACTIVE", "REMOVED",
    ]).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
  }),
});

module.exports = {
  createMemberSchema,
  updateMemberSchema,
  updateMyProfileSchema,
  assignRoleSchema,
  pendingReviewSchema,
  restoreSchema,
  listQuerySchema,
};
