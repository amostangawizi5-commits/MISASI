const authService = require("../services/auth.service");

async function register(req, res, next) {
  try {
    const result = await authService.register(req.body);
    res.status(201).json(result);
  } catch (e) { next(e); }
}

async function verifyOtp(req, res, next) {
  try {
    const result = await authService.verifyOtp(req.body);
    res.json(result);
  } catch (e) { next(e); }
}

async function login(req, res, next) {
  try {
    const result = await authService.login(req.body);
    res.json(result);
  } catch (e) { next(e); }
}

async function listLeadershipRoles(req, res, next) {
  try {
    res.json({ roles: await authService.listLeadershipRoles() });
  } catch (e) { next(e); }
}

async function refresh(req, res, next) {
  try {
    const { refreshToken } = req.body;
    const result = await authService.refresh({ refreshToken });
    res.json(result);
  } catch (e) { next(e); }
}

async function logout(req, res, next) {
  try {
    const { refreshToken } = req.body;
    const result = await authService.logout({ refreshToken });
    res.json(result);
  } catch (e) { next(e); }
}

module.exports = { register, verifyOtp, login, listLeadershipRoles, refresh, logout };
