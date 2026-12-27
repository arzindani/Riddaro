const admin = require("firebase-admin");
const { onRequest, onCall, HttpsError } = require("firebase-functions/v2/https");

admin.initializeApp();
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

const gemOffers = Object.freeze({
  "gems-100": 100,
  "gems-500": 500,
  "gems-1200": 1200,
});

exports.verifyGemPurchase = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before verifying a purchase.");
  }
  const offerId = request.data?.offerId;
  const receiptId = request.data?.receiptId;
  const provider = request.data?.provider;
  if (!(offerId in gemOffers)) {
    throw new HttpsError("invalid-argument", "Unknown Gem offer.");
  }
  if (typeof receiptId !== "string" || receiptId.length < 8 || receiptId.length > 256) {
    throw new HttpsError("invalid-argument", "Invalid receipt identifier.");
  }
  if (provider !== "revenuecat" && provider !== "stripe") {
    throw new HttpsError("failed-precondition", "No purchase provider is configured.");
  }

  const uid = request.auth.uid;
  const receiptRef = db.collection("purchaseReceipts").doc(receiptId);
  const userRef = db.collection("users").doc(uid);

  await db.runTransaction(async (transaction) => {
    const receipt = await transaction.get(receiptRef);
    if (receipt.exists) {
      if (receipt.data()?.uid !== uid) {
        throw new HttpsError("permission-denied", "Receipt belongs to another account.");
      }
      throw new HttpsError("already-exists", "Receipt was already processed.");
    }

    const user = await transaction.get(userRef);
    const economy = user.data()?.economy || {};
    const gems = Number.isSafeInteger(economy.gems) ? economy.gems : 0;
    transaction.set(receiptRef, {
      uid,
      offerId,
      provider,
      gems: gemOffers[offerId],
      status: "verified",
      processedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    transaction.set(userRef, {
      economy: {
        gems: gems + gemOffers[offerId],
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });
  });

  return { success: true, gemsAdded: gemOffers[offerId] };
});

exports.purchaseStatus = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before checking purchases.");
  }
  return {
    enabled: false,
    provider: null,
    offers: Object.entries(gemOffers).map(([id, gems]) => ({ id, gems })),
  };
});
