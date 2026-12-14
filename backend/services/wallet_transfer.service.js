const env = require("../config/env");
const crypto = require("crypto");
const model = require("../models/wallet_transfer.model");
const userModel = require("../models/user.model");
const notificationService = require("./notification.service");
const sms = require("./sms.service");
const payin = require("./payin.service");

async function assertLeader(userId) {
  const roles = await userModel.getUserRoles(userId);
  if (!roles.some((role) => role !== "MEMBER")) {
    const error = new Error("Only an authorized leader can create a wallet transfer request");
    error.status = 403; throw error;
  }
  return roles;
}

function money(value) { return Number(value).toLocaleString("en-TZ"); }

async function notifyApprovalRequest({ request, approvals }) {
  for (const leader of approvals) {
    const link = `${env.APPROVAL_BASE_URL.replace(/\/$/, "")}/api/v1/wallet-transfers/approval/${leader.token}`;
    const body = `${request.requester_name} requests TZS ${money(request.amount)} to ${request.recipient_phone}. Reason: ${request.reason}. Request ID: ${request.id}. Approve/reject: ${link}`;
    await notificationService.notifyUser({
      userId: leader.user_id,
      title: "Wallet transfer approval required",
      body,
      type: "WALLET_TRANSFER_APPROVAL",
      data: { requestId: request.id, approvalLink: link },
      isSensitive: true,
    });
    try { await sms.send({ to: leader.phone, message: body }); } catch (error) {
      console.error("Transfer approval SMS failed", { phone: leader.phone, error: error.message });
    }
  }
}

async function notifyLeaders({ title, body, requestId }) {
  await notificationService.notifyAuthorizedLeaders({
    title, body, type: "WALLET_TRANSFER_UPDATE", data: { requestId },
  });
}

async function create({ data, userId }) {
  await assertLeader(userId);
  const phone = payin.normalizePhone(data.phone);
  payin.detectNetwork(phone);
  const leaders = await model.findAuthorizedLeaders({ excludeUserId: userId });
  if (!leaders.length) {
    const error = new Error("No other authorized leader is available to approve this transfer");
    error.status = 409; throw error;
  }
  const created = await model.create({
    requesterId: userId, phone, amount: data.amount, reason: data.reason, leaders,
  });
  const request = await model.findById(created.request.id);
  await notifyApprovalRequest({ request, approvals: created.approvals });
  return {
    ...request,
    status: "PENDING_APPROVAL",
    requiredApprovals: leaders.length,
    message: "Transfer request created. Funds are reserved until leaders decide.",
  };
}

async function decide({ requestId, approverId, decision, note, token }) {
  const result = await model.recordDecision({ requestId, approverId, decision, note, token });
  if (decision === "REJECTED") {
    await notifyLeaders({
      title: "Wallet transfer rejected",
      body: `Transfer ${requestId} was rejected. Reserved funds have been released.`, requestId,
    });
    return result;
  }
  if (result.needsTransfer) return startTransfer(requestId);
  return result;
}

async function startTransfer(requestId) {
  const claimed = await model.claimForTransfer(requestId);
  if (!claimed) return { request: await model.findById(requestId), status: "PROCESSING" };
  try {
    const response = await payin.initiateTransfer({
      phone: claimed.recipient_phone,
      amount: claimed.amount,
      reference: `MG-TRANSFER-${crypto.randomUUID()}`,
      description: claimed.reason,
    });
    const request = await model.markPspRequest({
      id: claimed.id, requestRef: response.request_ref, operator: response.operator || response.network?.name,
    });
    return {
      request,
      status: "processing",
      message: "All approvals are complete. Transfer sent to the PSP and awaits verified confirmation.",
    };
  } catch (error) {
    const failed = await model.markPspFailed({ requestRef: claimed.psp_request_ref, reason: error.message });
    // There is no PSP ref if the provider rejected before accepting the request.
    if (!failed) {
      await require("../config/db").query(
        `UPDATE wallet_transfer_requests SET status = 'FAILED', reserved_amount = 0,
         failure_reason = $1, updated_at = NOW() WHERE id = $2 AND status = 'PROCESSING'`,
        [error.message, claimed.id],
      );
    }
    await notifyLeaders({
      title: "Wallet transfer failed",
      body: `Transfer ${requestId} failed. Reserved funds have been released.`, requestId,
    });
    throw error;
  }
}

async function decideByToken({ token, decision, note }) {
  const tokenData = await model.findToken(token);
  if (!tokenData) { const error = new Error("Approval link is invalid or expired"); error.status = 401; throw error; }
  return decide({ requestId: tokenData.request_id, approverId: tokenData.approver_id, decision, note, token });
}

async function list({ userId, status, page, limit }) {
  await assertLeader(userId);
  return model.list({ status, page, limit });
}

async function get({ userId, id }) {
  await assertLeader(userId);
  const request = await model.findById(id);
  return request ? { request, approvals: await model.findApprovals(id) } : null;
}

async function payinWebhook({ payload, rawBody, timestamp, signature }) {
  if (!payin.verifyWebhook({ rawBody, timestamp, signature })) {
    const error = new Error("Invalid payment webhook signature"); error.status = 401; throw error;
  }
  if (!payload.request_ref) { const error = new Error("Missing transfer request reference"); error.status = 400; throw error; }
  if (payload.status === "completed" || payload.event === "payout.completed") {
    const request = await model.markPspCompleted({
      requestRef: payload.request_ref,
      receipt: payload.receipt_number || payload.operator_ref,
      operator: payload.operator,
    });
    if (request?.__newlyCompleted !== false) await notifyCompletion(request);
    return request;
  }
  if (["failed", "rejected", "expired"].includes(payload.status)) {
    const request = await model.markPspFailed({
      requestRef: payload.request_ref, reason: payload.reason || payload.error || "Transfer failed",
    });
    if (request) await notifyFailure(request);
    return request;
  }
  return null;
}

async function notifyCompletion(request) {
  const body = `Transfer ${request.id} of TZS ${money(request.amount)} to ${request.recipient_phone} is successful. Receipt: ${request.psp_receipt || "confirmed"}.`;
  await notificationService.notifyUser({ userId: request.requester_id, title: "Wallet transfer successful", body, type: "WALLET_TRANSFER_SUCCESS", data: { requestId: request.id, receipt: request.psp_receipt } });
  await notifyLeaders({ title: "Wallet transfer successful", body, requestId: request.id });
  try { await sms.send({ to: request.recipient_phone, message: `MG2021 has sent you TZS ${money(request.amount)}. Receipt: ${request.psp_receipt || "confirmed"}.` }); } catch (error) { console.error("Recipient SMS failed", error.message); }
  const requester = await require("../models/user.model").findById(request.requester_id);
  if (requester?.phone) {
    try { await sms.send({ to: requester.phone, message: body }); } catch (error) { console.error("Requester SMS failed", error.message); }
  }
}

async function notifyFailure(request) {
  const body = `Transfer ${request.id} of TZS ${money(request.amount)} failed. Reserved funds have been released.`;
  await notificationService.notifyUser({ userId: request.requester_id, title: "Wallet transfer failed", body, type: "WALLET_TRANSFER_FAILED", data: { requestId: request.id } });
  await notifyLeaders({ title: "Wallet transfer failed", body, requestId: request.id });
}

module.exports = {
  create, decide, decideByToken, payinWebhook, list, get, walletSummary: model.walletSummary,
  previewToken: model.findToken,
};
