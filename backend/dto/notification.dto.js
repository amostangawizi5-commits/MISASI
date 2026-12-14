const { z } = require("zod");

const registerDeviceSchema = z.object({
  body: z.object({
    token: z.string().min(10),
    platform: z.enum(["android", "ios", "web"]).default("android"),
  }),
  params: z.object({}).optional(),
  query: z.object({}).optional(),
});

module.exports = { registerDeviceSchema };
