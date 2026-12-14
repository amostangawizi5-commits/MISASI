// Level: F=Full, A=Approve, M=Manage, L=Limited, V=View, O=Own, -=None
const RBAC = {
  CHAIR: {
    members: "A", roles: "A", contributions: "V", payments: "-",
    expenses: "A", finance: "V", events: "A", eventReports: "A",
    announcements: "A", discipline: "A", pendingReview: "A",
    suspension: "A", constitution: "A", elections: "A", audit: "V",
  },
  VICE_CHAIR: {
    members: "L", roles: "L", contributions: "V", payments: "-",
    expenses: "-", finance: "V", events: "M", eventReports: "A",
    announcements: "V", discipline: "L", pendingReview: "L",
    suspension: "L", constitution: "V", elections: "M", audit: "-",
  },
  CONSTITUTION_MINISTER: {
    members: "V", roles: "-", contributions: "-", payments: "-",
    expenses: "-", finance: "-", events: "V", eventReports: "V",
    announcements: "V", discipline: "L", pendingReview: "-",
    suspension: "-", constitution: "F", elections: "V", audit: "-",
  },
  DEPUTY_CONSTITUTION_MINISTER: {
    members: "V", roles: "-", contributions: "-", payments: "-",
    expenses: "-", finance: "-", events: "V", eventReports: "V",
    announcements: "V", discipline: "L", pendingReview: "-",
    suspension: "-", constitution: "M", elections: "V", audit: "-",
  },
  SECRETARY: {
    members: "M", roles: "-", contributions: "V", payments: "-",
    expenses: "-", finance: "V", events: "F", eventReports: "F",
    announcements: "F", discipline: "-", pendingReview: "-",
    suspension: "-", constitution: "V", elections: "M", audit: "-",
  },
  DEPUTY_SECRETARY: {
    members: "L", roles: "-", contributions: "V", payments: "-",
    expenses: "-", finance: "L", events: "M", eventReports: "M",
    announcements: "M", discipline: "-", pendingReview: "-",
    suspension: "-", constitution: "V", elections: "L", audit: "-",
  },
  DISCIPLINE_HEAD: {
    members: "L", roles: "-", contributions: "-", payments: "-",
    expenses: "-", finance: "-", events: "L", eventReports: "L",
    announcements: "L", discipline: "F", pendingReview: "M",
    suspension: "L", constitution: "V", elections: "-", audit: "-",
  },
  DEPUTY_DISCIPLINE_HEAD: {
    members: "L", roles: "-", contributions: "-", payments: "-",
    expenses: "-", finance: "-", events: "L", eventReports: "L",
    announcements: "L", discipline: "L", pendingReview: "L",
    suspension: "L", constitution: "V", elections: "-", audit: "-",
  },
  ACCOUNTANT: {
    members: "V", roles: "-", contributions: "F", payments: "A",
    expenses: "F", finance: "F", events: "V", eventReports: "L",
    announcements: "-", discipline: "-", pendingReview: "-",
    suspension: "-", constitution: "-", elections: "-", audit: "-",
  },
  DEPUTY_ACCOUNTANT: {
    members: "V", roles: "-", contributions: "M", payments: "-",
    expenses: "L", finance: "V", events: "V", eventReports: "L",
    announcements: "-", discipline: "-", pendingReview: "-",
    suspension: "-", constitution: "-", elections: "-", audit: "-",
  },
  MEMBER: {
    members: "-", roles: "-", contributions: "O", payments: "O",
    expenses: "-", finance: "V", events: "O", eventReports: "O",
    announcements: "V", discipline: "O", pendingReview: "O",
    suspension: "-", constitution: "V", elections: "V", audit: "-",
  },
};

const LEVEL_ORDER = ["-", "O", "V", "L", "M", "A", "F"];

function hasAccess(roles, area, minLevel = "V") {
  const minIdx = LEVEL_ORDER.indexOf(minLevel);
  return roles.some((role) => {
    const level = RBAC[role]?.[area];
    if (!level) return false;
    return LEVEL_ORDER.indexOf(level) >= minIdx;
  });
}

module.exports = { RBAC, LEVEL_ORDER, hasAccess };
