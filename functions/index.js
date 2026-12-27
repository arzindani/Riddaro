const admin = require("firebase-admin");
const { onRequest, onCall, HttpsError } = require("firebase-functions/v2/https");

admin.initializeApp({
  projectId: process.env.GCLOUD_PROJECT || "riddaro"
});

const db = admin.firestore();

const games = [
  {
    id: "gridset",
    title: "Gridset",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: true,
    rollout: 100,
    premium: false
  },
  {
    id: "snake",
    title: "Snake",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: true,
    rollout: 100,
    premium: false
  },
  {
    id: "skybound",
    title: "Skybound",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: true,
    rollout: 100,
    premium: false
  },
  {
    id: "skystrike",
    title: "Skystrike",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: true,
    rollout: 100,
    premium: false
  }
];

exports.catalog = onRequest({ cors: true }, (_request, response) => {
  response.json({ games, updatedAt: "2026-12-25" });
});

const scoreLimits = {
  snake: 100000,
  gridset: 1000000,
  skybound: 100000,
  skystrike: 100000,
  novaSquadron: 100000
};

exports.submitScore = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before submitting a score.");
  }

  const data = request.data || {};
  const game = typeof data.game === "string" ? data.game : "";
  const difficulty = typeof data.difficulty === "string" ? data.difficulty : "medium";
  const score = Number.isInteger(data.score) ? data.score : NaN;
  const elapsedSeconds = Number.isInteger(data.elapsedSeconds) ? data.elapsedSeconds : null;
  const hintsUsed = Number.isInteger(data.hintsUsed) ? data.hintsUsed : null;
  const dailyKey = typeof data.dailyKey === "string" ? data.dailyKey : null;

  if (!(game in scoreLimits)) {
    throw new HttpsError("invalid-argument", "Unknown game.");
  }
  if (difficulty.length < 1 || difficulty.length > 32) {
    throw new HttpsError("invalid-argument", "Invalid difficulty.");
  }
  if (!Number.isSafeInteger(score) || score <= 0 || score > scoreLimits[game]) {
    throw new HttpsError("invalid-argument", "Score is outside the supported range.");
  }
  if (elapsedSeconds !== null && (elapsedSeconds < 0 || elapsedSeconds > 86400)) {
    throw new HttpsError("invalid-argument", "Elapsed time is invalid.");
  }
  if (hintsUsed !== null && (hintsUsed < 0 || hintsUsed > 100)) {
    throw new HttpsError("invalid-argument", "Hint count is invalid.");
  }
  if (dailyKey !== null && !/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/.test(dailyKey)) {
    throw new HttpsError("invalid-argument", "Daily key is invalid.");
  }

  const uid = request.auth.uid;
  const reference = db
    .collection("leaderboards")
    .doc(game)
    .collection(difficulty)
    .doc("scores")
    .collection("entries")
    .doc(uid);

  await db.runTransaction(async (transaction) => {
    const existing = await transaction.get(reference);
    const existingScore =
      existing.exists && Number.isInteger(existing.data().score)
        ? existing.data().score
        : 0;
    if (score <= existingScore) {
      return;
    }
    transaction.set(reference, {
      uid,
      displayName: request.auth.token.name || null,
      score,
      difficulty,
      ...(dailyKey ? { dailyKey } : {}),
      ...(elapsedSeconds !== null ? { elapsedSeconds } : {}),
      ...(hintsUsed !== null ? { hintsUsed } : {}),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    }, { merge: true });
  });

  return { accepted: true, game, difficulty };
});
