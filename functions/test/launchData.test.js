const test = require("node:test");
const assert = require("node:assert/strict");

const {
  deriveAchievements,
  normalizeAchievementProgress,
  normalizeScoreSubmission,
} = require("../launchData");

test("normalizes valid snake scores", () => {
  assert.deepEqual(
    normalizeScoreSubmission({
      game: "snake",
      difficulty: "hard",
      score: 42,
      dailyKey: "2026-12-27",
    }),
    {
      game: "snake",
      difficulty: "hard",
      score: 42,
      dailyKey: "2026-12-27",
    },
  );
});

test("rejects invalid game, difficulty, and score values", () => {
  assert.throws(() =>
    normalizeScoreSubmission({
      game: "unknown",
      difficulty: "hard",
      score: 10,
    }),
  );
  assert.throws(() =>
    normalizeScoreSubmission({
      game: "snake",
      difficulty: "expert",
      score: 10,
    }),
  );
  assert.throws(() =>
    normalizeScoreSubmission({
      game: "snake",
      difficulty: "easy",
      score: -1,
    }),
  );
});

test("derives the stable achievement catalog", () => {
  assert.deepEqual(
    deriveAchievements({
      snakeRuns: 1,
      snakeBest: 25,
      gridsetCompleted: 1,
    }),
    {
      first_run: true,
      snake_sprinter: true,
      puzzle_solver: true,
      cross_game_explorer: true,
    },
  );
});

test("rejects unsafe achievement progress", () => {
  assert.throws(() =>
    normalizeAchievementProgress({
      snakeRuns: -1,
      snakeBest: 25,
      gridsetCompleted: 1,
    }),
  );
});
