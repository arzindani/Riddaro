const admin = require("firebase-admin");

admin.initializeApp({
  projectId: process.env.GCLOUD_PROJECT || "riddaro"
});

const db = admin.firestore();

const games = [
  {
    id: "gridset",
    title: "Gridset",
    description: "Shape the board. Find the pattern.",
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
    description: "Chase the spark. Grow your trail.",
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
    description: "One tap. Clear the way.",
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
    description: "Climb. Strike. Outfly.",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: true,
    rollout: 100,
    premium: false
  }
];

async function seedCatalog() {
  const batch = db.batch();
  const achievements = db.collection("config").doc("achievements");
  batch.set(achievements, {
    definitions: [
      { id: "first-run", target: 1 },
      { id: "snake-sprinter", target: 25 },
      { id: "puzzle-solver", target: 1 },
      { id: "explorer", target: 3 },
      { id: "high-score", target: 100 },
      { id: "arcade-ready", target: 10 }
    ],
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  }, { merge: true });
  const authProviders = db.collection("config").doc("authProviders");
  const authProvidersSnapshot = await authProviders.get();
  if (!authProvidersSnapshot.exists) {
    batch.set(authProviders, {
      enabled: ["password", "google", "anonymous"],
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
  }
  for (const game of games) {
    const { id, ...data } = game;
    batch.set(db.collection("catalog").doc(id), data, { merge: true });
  }
  await batch.commit();
  console.log(`Seeded ${games.length} catalog entries.`);
}

seedCatalog().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
