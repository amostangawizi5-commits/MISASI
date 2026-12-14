const bcrypt = require("bcrypt");
const crypto = require("crypto");
const env = require("../config/env");
const userModel = require("../models/user.model");
const otpModel = require("../models/otp.model");
const { signAccess, signRefresh, verifyRefresh } = require("../config/jwt");

async function register({ fullName, phone, password, roleCode = "MEMBER" }) {
  const existing = await userModel.findByPhone(phone);
  if (existing) {
    const err = new Error("Phone already registered");
    err.status = 409;
    throw err;
  }
  const role = await userModel.findRoleByCode(roleCode);
  if (!role) {
    const err = new Error("Selected leadership role was not found");
    err.status = 400;
    throw err;
  }
  if (roleCode !== "MEMBER" && !role.is_leadership) {
    const err = new Error("Selected role is not a leadership role");
    err.status = 400;
    throw err;
  }
  const passwordHash = await bcrypt.hash(password, 10);
  const user = await userModel.createUser({ phone, passwordHash });
  await userModel.createMember({ userId: user.id, fullName });
  await userModel.assignRole(user.id, roleCode);

  // OTP ya kuthibitisha simu
  const code = String(Math.floor(100000 + Math.random() * 900000));
  const codeHash = await bcrypt.hash(code, 10);
  const expiresAt = new Date(Date.now() + env.OTP_EXPIRES_MINUTES * 60000);
  await otpModel.create({
    userId: user.id,
    phone,
    codeHash,
    purpose: "REGISTER",
    expiresAt,
  });

  // TODO: integrate SMS. Kwa sasa tunarudisha code kwa dev tu
  console.log(`📱 OTP for ${phone}: ${code}`);

  return { userId: user.id, phone, roleCode, otpSent: true, devOtp: code };
}

async function verifyOtp({ phone, code, purpose }) {
  const otp = await otpModel.findValid(phone, purpose);
  if (!otp) {
    const err = new Error("OTP expired or not found");
    err.status = 400;
    throw err;
  }
  const ok = await bcrypt.compare(code, otp.code_hash);
  if (!ok) {
    const err = new Error("Invalid OTP");
    err.status = 400;
    throw err;
  }
  await otpModel.markUsed(otp.id);

  if (purpose === "REGISTER" && otp.user_id) {
    await require("../config/db").query(
      "UPDATE users SET phone_verified = TRUE WHERE id = $1",
      [otp.user_id]
    );
  }

  return { verified: true };
}

async function login({ phoneOrUsername, password }) {
  const user = await userModel.findByPhoneOrUsername(phoneOrUsername);
  if (!user) {
    const err = new Error("Invalid credentials");
    err.status = 401;
    throw err;
  }
  if (user.locked_until && new Date(user.locked_until) > new Date()) {
    const err = new Error("Account locked. Try again later.");
    err.status = 423;
    throw err;
  }
  const ok = await bcrypt.compare(password, user.password_hash);
  if (!ok) {
    await userModel.incrementFailedAttempts(user.id);
    if (user.failed_attempts + 1 >= env.LOGIN_MAX_FAILED_ATTEMPTS) {
      const until = new Date(Date.now() + env.LOGIN_LOCK_MINUTES * 60000);
      await userModel.lockUser(user.id, until);
    }
    const err = new Error("Invalid credentials");
    err.status = 401;
    throw err;
  }
  await userModel.updateLastLogin(user.id);

  const roles = await userModel.getUserRoles(user.id);
  const member = await userModel.findMemberSummary(user.id);
  const accessToken = signAccess({ userId: user.id, roles });
  const refreshToken = signRefresh({ userId: user.id });
  const refreshHash = crypto.createHash("sha256").update(refreshToken).digest("hex");
  const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
  await userModel.saveRefreshToken({
    userId: user.id,
    tokenHash: refreshHash,
    expiresAt,
  });

  return {
    accessToken,
    refreshToken,
    roles,
    user: { id: user.id, name: member?.full_name || user.phone, phone: user.phone },
  };
}

async function listLeadershipRoles() {
  return userModel.listLeadershipRoles();
}

async function refresh({ refreshToken }) {
  let payload;
  try {
    payload = verifyRefresh(refreshToken);
  } catch {
    const err = new Error("Invalid refresh token");
    err.status = 401;
    throw err;
  }
  const refreshHash = crypto.createHash("sha256").update(refreshToken).digest("hex");
  const stored = await userModel.findRefreshToken(refreshHash);
  if (!stored) {
    const err = new Error("Refresh token revoked or unknown");
    err.status = 401;
    throw err;
  }
  const roles = await userModel.getUserRoles(payload.userId);
  const accessToken = signAccess({ userId: payload.userId, roles });
  return { accessToken };
}

async function logout({ refreshToken }) {
  if (!refreshToken) return { ok: true };
  const refreshHash = crypto.createHash("sha256").update(refreshToken).digest("hex");
  await userModel.revokeRefreshToken(refreshHash);
  return { ok: true };
}

module.exports = { register, verifyOtp, login, refresh, logout, listLeadershipRoles };
