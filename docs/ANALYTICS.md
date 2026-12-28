# Riddaro analytics and diagnostics

Analytics events are consent-safe. Firebase Analytics collection and Crashlytics
collection remain disabled until the user approves their corresponding consent
preferences.

## Stable event names

- `game_selected`
- `game_started`
- `game_finished`
- `preference_changed`
- `ranking_submitted`
- `achievement_unlocked`
- `archive_opened`
- `app_error`

## Parameter allowlist

| Parameter | Allowed values / shape |
| --- | --- |
| `game_id` | Catalog game ID, for example `snake`, `gridset`, or `duelwing` |
| `difficulty` | Known difficulty name: `easy`, `medium`, `hard`, or `expert` |
| `achievement_id` | Stable catalog ID: `first_run`, `snake_sprinter`, `puzzle_solver`, or `cross_game_explorer` |
| `surface` | Short internal feature name: `ranking`, `achievement`, `archive`, or `game` |
| `preference` | Internal preference name |
| `value` | Non-sensitive preference value |

Do not send user names, email addresses, Firebase UID values, score payloads,
device identifiers, purchase receipts, or free-form text in analytics events.

Crash reports may include local stack traces and feature errors, but diagnostic
payloads must not include authentication secrets or personal data.
