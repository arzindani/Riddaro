const { onRequest } = require("firebase-functions/v2/https");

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
    id: "letterline",
    title: "Letterline",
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
