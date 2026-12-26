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
    id: "letterline",
    title: "Letterline",
    description: "Turn letters into a bright idea.",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: false,
    rollout: 100,
    premium: false
  },
  {
    id: "switchback",
    title: "Switchback",
    description: "Untangle the route in fewer moves.",
    status: "live",
    schedule: {},
    platform: ["android", "ios", "web", "windows", "macos", "linux"],
    minimumAppVersion: "1.0.0",
    featured: false,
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
