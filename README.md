# tiny_task_timer
A minimalist gamified task timer for tracking productivity: a speedrun split timer for kids.

Each player has quests (Homework) made of parts (Reading, Writing). During a run the
timer tracks every part, compares it with the best run, and saves the result for the stats.

## Running it
Open `godot/tiny-task-timer` in Godot 4.8 and press Play.

Tests: `godot --headless --path godot/tiny-task-timer --script tests/run_tests.gd`
(run `godot --headless --path godot/tiny-task-timer --import` once first on a fresh clone).

## Where things are
| Path | What |
|---|---|
| `scripts/session_tracker.gd` | The live split timer |
| `scripts/stats.gd` | Best runs, streaks, chart data |
| `scripts/rewards.gd` | XP, levels, badges, house decorations, and all their tuning numbers |
| `scripts/utils.gd`, `save_migration.gd` | Saving, loading, upgrading old saves |
| `scenes/v1/main.gd` | Owns the save and switches screens |
| `scenes/v1/task_map/House.tscn` | The house, avatar and work spots |
| `assets/ttt_theme.tres` | Look of buttons, panels and text |

## Credits
Art by [Kenney](https://kenney.nl). Font: Fredoka, SIL Open Font License (`assets/fonts/Fredoka-OFL.txt`).
