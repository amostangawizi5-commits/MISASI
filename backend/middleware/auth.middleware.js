const { verifyAccess } = require("../config/jwt");

function authenticate(req, res, next) {
  const header = req.headers.authorization;
  if (!header?.startsWith("Bearer ")) {
    return res.status(401).json({ message: "Missing token" });
  }
  try {
    const payload = verifyAccess(header.slice(7));
    req.user = { userId: payload.userId, roles: payload.roles || [] };
    next();
  } catch {
    return res.status(401).json({ message: "Invalid or expired token" });
  }
}

module.exports = { authenticate };
