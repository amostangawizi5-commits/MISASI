const express = require("express");
const router = express.Router();
const ctrl = require("../controllers/auth.controller");
const { validate } = require("../middleware/validate.middleware");
const { registerSchema, loginSchema, verifyOtpSchema } = require("../dto/auth.dto");
const { authLimiter } = require("../middleware/rateLimit.middleware");

router.post("/register", authLimiter, validate(registerSchema), ctrl.register);
router.get("/leadership-roles", ctrl.listLeadershipRoles);
router.post("/verify-otp", authLimiter, validate(verifyOtpSchema), ctrl.verifyOtp);
router.post("/login", authLimiter, validate(loginSchema), ctrl.login);
router.post("/refresh", ctrl.refresh);
router.post("/logout", ctrl.logout);

module.exports = router;
