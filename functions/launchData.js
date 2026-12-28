const difficultyLimits = Object.freeze({
  snake: Object.freeze(["easy", "medium", "hard"]),
  gridset: Object.freeze(["easy", "medium", "hard", "expert"]),
});

const gameScoreLimits = Object.freeze({
  snake: 1_000_000,
  gridset: 1_000_000,
});

function normalizeScoreSubmission(data) {
  if (!data || typeof data !== "object") {
    throw new Error("invalid-argument");
  }
  const game = data.game;
  const difficulty = data.difficulty;
  const score = data.score;
  const dailyKey = data.dailyKey ?? null;
  if (!difficultyLimits[game]?.includes(difficulty)) {
    throw new Error("invalid-argument");
  }
  if (!Number.isSafeInteger(score) || score <= 0 || score > gameScoreLimits[game]) {
    throw new Error("invalid-argument");
  }
  if (dailyKey !== null &&
      (typeof dailyKey !== "string" ||
       !/^\d{4}-\d{2}-\d{2}$/.test(dailyKey))) {
    throw new Error("invalid-argument");
  }
  return { game, difficulty, score, dailyKey };
}

function normalizeAchievementProgress(data) {
  if (!data || typeof data !== "object") {
    throw new Error("invalid-argument");
  }
  const normalized = {};
  for (const key of ["snakeRuns", "snakeBest", "gridsetCompleted"]) {
    const value = data[key];
    if (!Number.isSafeInteger(value) || value < 0 || value > 1_000_000) {
      throw new Error("invalid-argument");
    }
    normalized[key] = value;
  }
  return normalized;
}

function deriveAchievements(progress) {
  const snakeBest = progress.snakeBest;
  const crossGameCount =
    (progress.snakeRuns > 0 ? 1 : 0) +
    (progress.gridsetCompleted > 0 ? 1 : 0);
  return {
    first_run: progress.snakeRuns >= 1,
    snake_sprinter: snakeBest >= 25,
    puzzle_solver: progress.gridsetCompleted >= 1,
    cross_game_explorer: crossGameCount >= 2,
  };
}

module.exports = {
  deriveAchievements,
  normalizeAchievementProgress,
  normalizeScoreSubmission,
};
