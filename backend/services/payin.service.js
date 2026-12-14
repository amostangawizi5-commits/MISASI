const crypto = require("crypto");
const env = require("../config/env");

const NETWORKS = [
  { name: "M-Pesa", code: "mpesa", prefixes: ["74", "75", "76"] },
  { name: "Airtel Money", code: "airtel", prefixes: ["68", "69", "78", "79"] },
  { name: "Tigo Pesa", code: "tigopesa", prefixes: ["65", "67", "71"] },
  { name: "HaloPesa", code: "halopesa", prefixes: ["62"] },
];

function normalizePhone(input) {
  const raw = String(input || "").trim().replace(/[\s()-]/g, "");
  let phone = raw.startsWith("+") ? raw.slice(1) : raw;
  if (phone.startsWith("0")) phone = `255${phone.slice(1)}`;
  if (!/^255\d{9}$/.test(phone)) {
    const error = new Error("Enter a valid Tanzania mobile number, for example 0714123456.");
    error.status = 400;
    throw error;
  }
  return phone;
}

function detectNetwork(phone) {
  const prefix = phone.slice(3, 5);
  const network = NETWORKS.find((item) => item.prefixes.includes(prefix));
  if (!network) {
    const error = new Error("Unable to identify the mobile network for this number. Use a supported M-Pesa, Airtel Money, Tigo Pesa or HaloPesa number.");
    error.status = 400;
    throw error;
  }
  return network;
}

function ensureConfigured() {
  if (!env.PAYIN_API_KEY || !env.PAYIN_API_SECRET || !env.PAYIN_CALLBACK_URL) {
    const error = new Error("Mobile money payments are not configured. Please contact the administrator.");
    error.status = 503;
    throw error;
  }
}

async function initiate({ phone, amount, reference, description }) {
  ensureConfigured();
  const normalizedPhone = normalizePhone(phone);
  const network = detectNetwork(normalizedPhone);
  const response = await fetch(`${env.PAYIN_BASE_URL.replace(/\/$/, "")}/collection`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-API-Key": env.PAYIN_API_KEY,
      "X-API-Secret": env.PAYIN_API_SECRET,
      "X-Idempotency-Key": reference,
    },
    body: JSON.stringify({
      phone: normalizedPhone,
      amount,
      currency: "TZS",
      reference,
      description,
      callback_url: env.PAYIN_CALLBACK_URL,
      // Operator is deliberately omitted: PayIn detects it from the phone.
    }),
  });
  let body = {};
  try { body = await response.json(); } catch (_) { /* handled below */ }
  if (!response.ok) {
    const error = new Error(body.message || "The mobile money payment request was not accepted.");
    error.status = response.status >= 400 && response.status < 500 ? response.status : 502;
    error.providerResponse = body;
    throw error;
  }
  return { ...body, normalizedPhone, network };
}

async function initiateTransfer({ phone, amount, reference, description }) {
  ensureConfigured();
  const normalizedPhone = normalizePhone(phone);
  const network = detectNetwork(normalizedPhone);
  const response = await fetch(`${env.PAYIN_BASE_URL.replace(/\/$/, "")}/disbursement`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-API-Key": env.PAYIN_API_KEY,
      "X-API-Secret": env.PAYIN_API_SECRET,
      "X-Idempotency-Key": reference,
    },
    body: JSON.stringify({
      phone: normalizedPhone,
      amount,
      currency: "TZS",
      reference,
      description,
      callback_url: env.PAYIN_CALLBACK_URL,
    }),
  });
  let body = {};
  try { body = await response.json(); } catch (_) { /* handled below */ }
  if (!response.ok) {
    const error = new Error(body.message || "The mobile money transfer was not accepted.");
    error.status = response.status >= 400 && response.status < 500 ? response.status : 502;
    error.providerResponse = body;
    throw error;
  }
  return { ...body, normalizedPhone, network };
}

function verifyWebhook({ rawBody, timestamp, signature }) {
  if (!env.PAYIN_WEBHOOK_SECRET || !rawBody || !timestamp || !signature) return false;
  const age = Math.abs(Math.floor(Date.now() / 1000) - Number(timestamp));
  if (!Number.isFinite(age) || age > 300) return false;
  const expected = crypto.createHmac("sha256", env.PAYIN_WEBHOOK_SECRET)
    .update(`${timestamp}.${rawBody.toString("utf8")}`)
    .digest("hex");
  const actual = Buffer.from(String(signature), "utf8");
  const expectedBuffer = Buffer.from(expected, "utf8");
  return actual.length === expectedBuffer.length && crypto.timingSafeEqual(actual, expectedBuffer);
}

module.exports = { normalizePhone, detectNetwork, initiate, initiateTransfer, verifyWebhook };
