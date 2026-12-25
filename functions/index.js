const { onRequest } = require("firebase-functions/v2/https");

const games = [
  { id: "gridset", title: "Gridset", status: "live" },
  { id: "letterline", title: "Letterline", status: "live" },
  { id: "switchback", title: "Switchback", status: "live" }
];

exports.catalog = onRequest({ cors: true }, (_request, response) => {
  response.json({ games, updatedAt: "2026-12-25" });
});
