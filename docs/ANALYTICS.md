# Riddaro analytics event taxonomy

Analytics and crash reporting remain opt-in. Collection is disabled until the
matching consent setting is enabled.

## Privacy rules

- Never send email addresses, display names, account IDs, tokens, free text,
  payment data, or exact location.
- Use stable game IDs, difficulty names, aggregate scores, and result codes.
- Keep new event names and parameters in the allowlist in
  `app/lib/telemetry.dart`.
- Crash reports may contain a stack trace but must be reviewed for accidental
  user content or secrets.

## Events

- `game_selected`: user opened a game; parameter `game_id`.
- `game_started`: game entered play; parameters `game_id`, optional mode/difficulty.
- `game_finished`: scored run completed; parameters `game_id`, score, elapsed time.
- `game_paused`: gameplay paused; parameter `game_id`.
- `game_restarted`: gameplay restarted; parameters `game_id`, mode.
- `preference_changed`: supported preference changed; parameter allowlisted preference.
- `auth_started`, `auth_completed`, `auth_failed`: provider action outcomes.
- `ranking_viewed`: rankings page and difficulty viewed.
- `ranking_submitted`: callable score submission accepted.
- `archive_opened`: archive game opened.
- `achievement_unlocked`: stable achievement ID unlocked.
- `route_opened`: top-level app route opened.

## Parameter allowlist

Supported parameters are:

- `game_id`
- `difficulty`
- `mode`
- `score`
- `elapsed_seconds`
- `hints_used`
- `preference`
- `value`
- `provider`
- `result`
- `achievement_id`
