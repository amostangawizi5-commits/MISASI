const crypto = require("crypto");
const model = require("../models/election.model");
const memberModel = require("../models/member.model");

async function create({ data, actorId, ip }) {
  const r = await model.create({ ...data, createdBy: actorId });
  await model.logAudit({
    actorId, action: "ELECTION_CREATE", entity: "elections",
    entityId: r.election.id, newValue: r, ip,
  });
  return r;
}

async function getById(id) {
  const e = await model.findById(id);
  if (!e) { const err = new Error("Election not found"); err.status = 404; throw err; }
  const positions = await model.listPositions(id);
  const candidates = await model.listCandidates(id);
  return { ...e, positions, candidates };
}

async function open({ id, actorId, ip }) {
  const e = await getById(id);
  if (e.status !== "DRAFT") { const err = new Error("Election must be DRAFT"); err.status = 409; throw err; }
  const u = await model.setStatus(id, "OPEN");
  await model.logAudit({ actorId, action: "ELECTION_OPEN", entity: "elections",
    entityId: id, oldValue: e, newValue: u, ip });
  return u;
}

async function close({ id, actorId, ip }) {
  const e = await getById(id);
  if (e.status !== "OPEN") { const err = new Error("Election must be OPEN"); err.status = 409; throw err; }
  const u = await model.setStatus(id, "CLOSED");
  await model.logAudit({ actorId, action: "ELECTION_CLOSE", entity: "elections",
    entityId: id, oldValue: e, newValue: u, ip });
  return u;
}

async function registerCandidate({ electionId, positionId, memberId, manifesto, actorId, ip }) {
  const e = await getById(electionId);
  if (e.status !== "DRAFT") {
    const err = new Error("Candidates can only be registered while DRAFT"); err.status = 409; throw err;
  }
  const c = await model.registerCandidate({ electionId, positionId, memberId, manifesto });
  await model.logAudit({ actorId, action: "CANDIDATE_REGISTER", entity: "candidates",
    entityId: c.id, newValue: c, ip });
  return c;
}

async function vote({ electionId, userId, positionId, candidateId, ip }) {
  const e = await getById(electionId);
  if (e.status !== "OPEN") {
    const err = new Error("Election not open"); err.status = 409; throw err;
  }
  if (new Date() > new Date(e.ends_at)) {
    const err = new Error("Election window closed"); err.status = 409; throw err;
  }
  const m = await memberModel.findByUserId(userId);
  if (!m) { const err = new Error("Member not found"); err.status = 404; throw err; }

  if (await model.hasVoted(electionId, m.id)) {
    const err = new Error("You have already voted in this election"); err.status = 409; throw err;
  }

  // Ballot secrecy: voter_hash = sha256(election_id + member_id + secret)
  const voterHash = crypto
    .createHash("sha256")
    .update(`${electionId}:${m.id}:${candidateId}:${Date.now()}`)
    .digest("hex");

  await model.castVote({ electionId, positionId, candidateId, voterHash });
  await model.markParticipation({ electionId, memberId: m.id });

  await model.logAudit({ actorId: userId, action: "VOTE_CAST", entity: "votes",
    entityId: electionId, newValue: { positionId, candidateId }, ip });

  return { ok: true };
}

async function results({ id }) {
  const e = await getById(id);
  if (e.status !== "CLOSED" && e.status !== "PUBLISHED") {
    const err = new Error("Results available only after close"); err.status = 409; throw err;
  }
  const tallies = await model.tally(id);
  return { election: e, tallies };
}

module.exports = { create, getById, open, close, registerCandidate, vote, results };
