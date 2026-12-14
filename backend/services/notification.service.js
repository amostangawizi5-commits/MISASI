const model = require("../models/notification.model");
const sms = require("./sms.service");

async function listForUser(userId, query) {
  return model.listForUser(userId, query);
}

async function markRead(notificationId, userId) {
  await model.markRead(notificationId, userId);
  return { read: true };
}

async function registerDevice({ userId, token, platform }) {
  return model.registerDevice({ userId, token, platform });
}

async function removeDevice({ userId, token }) {
  await model.removeDevice({ userId, token });
  return { removed: true };
}

async function notifyUser({ userId, title, body, type, data, isSensitive }) {
  const notification = await model.create({ userId, title, body, type, data, isSensitive });
  return notification;
}

async function notifyAllMembers({ title, body, type, data }) {
  const recipients = await model.listActiveRecipients();
  await Promise.all(recipients.map(async ({ user_id: userId, phone }) => {
    await model.create({ userId, title, body, type, data });
    try { await sms.send({ to: phone, message: `${title}: ${body}` }); } catch (error) {
      console.error("SMS delivery failed", { phone, error: error.message });
    }
  }));
  return { notified: recipients.length };
}

async function notifyAuthorizedLeaders({ title, body, type, data }) {
  const recipients = await model.listAuthorizedLeaders();
  await Promise.all(recipients.map(async ({ user_id: userId, phone }) => {
    await model.create({ userId, title, body, type, data, isSensitive: true });
    try { await sms.send({ to: phone, message: `${title}: ${body}` }); } catch (error) {
      console.error("SMS delivery failed", { phone, error: error.message });
    }
  }));
  return { notified: recipients.length };
}

module.exports = {
  listForUser, markRead, registerDevice, removeDevice, notifyUser,
  notifyAllMembers, notifyAuthorizedLeaders,
};
