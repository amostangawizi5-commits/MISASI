const env = require("../config/env");

async function send({ to, message }) {
  if (!env.SMS_PROVIDER_URL || !env.SMS_API_KEY) {
    if (env.NODE_ENV !== "production") {
      console.log(`📱 SMS (not configured) to ${to}: ${message}`);
    }
    return { sent: false, configured: false };
  }

  const response = await fetch(env.SMS_PROVIDER_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${env.SMS_API_KEY}`,
    },
    body: JSON.stringify({ to, message, sender: env.SMS_SENDER }),
  });
  if (!response.ok) throw new Error(`SMS provider returned ${response.status}`);
  return { sent: true, configured: true };
}

module.exports = { send };
