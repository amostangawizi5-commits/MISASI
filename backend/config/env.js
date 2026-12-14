require("dotenv").config();
const { z } = require("zod");

const schema = z.object({
  NODE_ENV: z.enum(["development", "production", "test"]).default("development"),
  PORT: z.coerce.number().default(4000),

  DB_HOST: z.string().default("localhost"),
  DB_PORT: z.coerce.number().default(5432),
  DB_USER: z.string(),
  DB_PASSWORD: z.string(),
  DB_NAME: z.string(),

  JWT_ACCESS_SECRET: z.string().min(32),
  JWT_REFRESH_SECRET: z.string().min(32),
  JWT_ACCESS_EXPIRES: z.string().default("15m"),
  JWT_REFRESH_EXPIRES: z.string().default("30d"),

  UPLOAD_DIR: z.string().default("uploads"),
  MAX_FILE_SIZE_MB: z.coerce.number().default(5),
  SMS_PROVIDER_URL: z.string().default(""),
  SMS_API_KEY: z.string().default(""),
  SMS_SENDER: z.string().default("MG2021"),

  // PayIn credentials are intentionally server-only. Leave the base URL on
  // sandbox until production credentials and a public HTTPS callback exist.
  PAYIN_BASE_URL: z.string().default("https://api.sandbox.payin.co.tz/api/v1"),
  PAYIN_API_KEY: z.string().default(""),
  PAYIN_API_SECRET: z.string().default(""),
  PAYIN_CALLBACK_URL: z.string().default(""),
  PAYIN_WEBHOOK_SECRET: z.string().default(""),
  APPROVAL_BASE_URL: z.string().default("https://app.mg2021.co.tz"),

  EXPENSE_APPROVAL_THRESHOLD: z.coerce.number().default(500000),
  PENDING_REVIEW_MIN_REASON_CHARS: z.coerce.number().default(20),
  OTP_EXPIRES_MINUTES: z.coerce.number().default(10),
  LOGIN_MAX_FAILED_ATTEMPTS: z.coerce.number().default(5),
  LOGIN_LOCK_MINUTES: z.coerce.number().default(15),
});

const parsed = schema.safeParse(process.env);
if (!parsed.success) {
  console.error("❌ Invalid environment variables:");
  console.error(parsed.error.flatten().fieldErrors);
  process.exit(1);
}

module.exports = parsed.data;
