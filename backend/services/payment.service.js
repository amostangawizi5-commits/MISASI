const model = require("../models/payment.model");
const memberModel = require("../models/member.model");
const contributionModel = require("../models/contribution.model");
const notificationService = require("./notification.service");
const sms = require("./sms.service");
const payin = require("./payin.service");
const walletTransferService = require("./wallet_transfer.service");

async function submit({ data, userId }) {
  const m = await memberModel.findByUserId(userId);
  if (!m) {
    const err = new Error("Member profile not found");
    err.status = 404;
    throw err;
  }
  const c = await contributionModel.findById(data.contributionId);
  if (!c) {
    const err = new Error("Contribution not found");
    err.status = 404;
    throw err;
  }
  const p = await model.create({
    contributionId: data.contributionId,
    memberId: m.id,
    amount: data.amount,
    reference: data.reference,
  });
  return p;
}

async function push({ data, userId }) {
  const member = await memberModel.findByUserId(userId);
  if (!member) {
    const err = new Error("Member profile not found"); err.status = 404; throw err;
  }
  const contribution = await contributionModel.findById(data.contributionId);
  if (!contribution || !contribution.is_active) {
    const err = new Error("Contribution not found or inactive"); err.status = 404; throw err;
  }
  const reference = `MG-${require("crypto").randomUUID()}`;
  const phone = payin.normalizePhone(data.phone);
  const network = payin.detectNetwork(phone);
  const payment = await model.create({
    contributionId: data.contributionId,
    memberId: member.id,
    amount: data.amount,
    reference,
    payerPhone: phone,
    provider: network.name,
    pspStatus: "created",
  });
  try {
    const response = await payin.initiate({
      phone, amount: data.amount, reference,
      description: `MG2021 contribution: ${contribution.title}`,
    });
    const updated = await model.updatePsp({
      id: payment.id,
      requestRef: response.request_ref,
      operator: response.operator || network.name,
      status: response.status || "processing",
    });
    return {
      paymentId: updated.id,
      status: "processing",
      requestRef: response.request_ref,
      provider: network.name,
      message: "Payment prompt sent. Check your phone and enter your PIN there. Do not enter your PIN in this app.",
    };
  } catch (error) {
    await model.markRejected({ id: payment.id, reason: error.message });
    throw error;
  }
}

async function payinWebhook({ payload, rawBody, timestamp, signature }) {
  if (String(payload.event || "").startsWith("payout.")) {
    return walletTransferService.payinWebhook({ payload, rawBody, timestamp, signature });
  }
  if (!payin.verifyWebhook({ rawBody, timestamp, signature })) {
    const err = new Error("Invalid payment webhook signature"); err.status = 401; throw err;
  }
  const requestRef = payload.request_ref;
  if (!requestRef) {
    const err = new Error("Missing payment request reference"); err.status = 400; throw err;
  }
  if (payload.status === "completed" || payload.event === "payin.completed") {
    const payment = await model.markPspCompleted({
      requestRef,
      receipt: payload.receipt_number || payload.operator_ref,
      operator: payload.operator,
    });
    if (payment?.__newlyCompleted !== false) await notifyPaymentVerified(payment);
    return payment;
  }
  if (["failed", "rejected", "expired"].includes(payload.status)) {
    return model.markRejectedByRequestRef({
      requestRef, reason: payload.reason || payload.error || "Payment failed",
    });
  }
  return null;
}

async function notifyPaymentVerified(payment) {
  if (!payment?.user_id) return;
  const message = `Your contribution payment of TZS ${payment.amount} is confirmed. Receipt: ${payment.psp_receipt || payment.reference}.`;
  await notificationService.notifyUser({
    userId: payment.user_id,
    title: "Contribution payment confirmed",
    body: message,
    type: "PAYMENT_VERIFIED",
    data: { paymentId: payment.id, receipt: payment.psp_receipt || null },
  });
  if (payment.phone) {
    try { await sms.send({ to: payment.phone, message }); } catch (error) {
      console.error("SMS delivery failed", { phone: payment.phone, error: error.message });
    }
  }
}

async function list(query) {
  return model.list(query);
}

async function listMine({ userId, page, limit }) {
  return model.listMine({ userId, page, limit });
}

async function getById(id) {
  const p = await model.findById(id);
  if (!p) {
    const err = new Error("Payment not found");
    err.status = 404;
    throw err;
  }
  return p;
}

async function verify({ id, verifierId }) {
  const verified = await model.verify({ id, verifierId });
  const payment = await model.findById(id);
  if (payment?.user_id) {
    const message = `Your contribution payment of TZS ${payment.amount} has been verified.`;
    await notificationService.notifyUser({
      userId: payment.user_id,
      title: "Contribution payment verified",
      body: message,
      type: "PAYMENT_VERIFIED",
      data: { paymentId: id },
    });
    if (payment.phone) {
      try { await sms.send({ to: payment.phone, message }); } catch (error) {
        console.error("SMS delivery failed", { phone: payment.phone, error: error.message });
      }
    }
  }
  return verified;
}

async function reject({ id, rejectorId, reason }) {
  return model.reject({ id, rejectorId, reason });
}

async function reverse({ id, reversedBy, reason }) {
  return model.reverse({ id, reversedBy, reason });
}

module.exports = { submit, push, payinWebhook, list, listMine, getById, verify, reject, reverse };
