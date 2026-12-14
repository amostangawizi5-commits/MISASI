const { hasAccess } = require("../config/rbac");

function requirePermission(area, minLevel = "V") {
  return (req, res, next) => {
    if (!req.user) return res.status(401).json({ message: "Unauthenticated" });
    if (!hasAccess(req.user.roles, area, minLevel)) {
      return res.status(403).json({ message: "Forbidden" });
    }
    next();
  };
}

module.exports = { requirePermission };
