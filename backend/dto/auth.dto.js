const { z } = require("zod");

const registerSchema = z.object({
  body: z.object({
    fullName: z.string().min(3),
    phone: z.string().regex(/^\+?[0-9]{9,15}$/, "Invalid phone"),
    password: z.string().min(8),
    roleCode: z.string().trim().min(2).max(50).optional().default("MEMBER"),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const loginSchema = z.object({
  body: z.object({
    phoneOrUsername: z.string().min(3),
    password: z.string().min(8),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

const verifyOtpSchema = z.object({
  body: z.object({
    phone: z.string().min(9),
    code: z.string().length(6),
    purpose: z.enum(["REGISTER", "RESET", "LOGIN"]).default("REGISTER"),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

module.exports = { registerSchema, loginSchema, verifyOtpSchema };
