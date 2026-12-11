# Batch bot check, build progression phase 1 (2026-12-11)

12 seeded nights each for the skilled and oracle bots, same seeds, before (origin/main b9736c55) and after (this branch). Command: `tools/batch/run_batch.py --nights 12 --policies skilled,oracle`.

| | Deaths | Crashes | Wins | Mean act | Mean row | Mean level | Top killer |
|:-|:-|:-|:-|:-|:-|:-|:-|
| Before, skilled | 11 | 1 | 0 | 1.00 | 5.8 | 2.9 | Cellar Warden / Cellar Grunt (3 each) |
| After, skilled | 11 | 1 | 0 | 1.08 | 6.0 | 3.2 | Cellar Warden (4) |
| Before, oracle | 10 | 2 | 0 | 0.83 | 6.2 | 2.6 | Cellar Warden (7) |
| After, oracle | 11 | 1 | 0 | 0.92 | 6.9 | 2.8 | Cellar Warden (6) |

Reading: no script errors, and the win rate is unchanged (0 before and after), inside the spec's "no more than 10 points" limit. The bots still die in Act 1, where the crowd curve does nothing by design (factor 1.0), so the Act 3 hits-to-kill target cannot be measured by bots yet; it is covered by tests/unit/enemies/enemy_scaling_test.gd and needs hands-on play.

Fix made for this check: the bot had no script for the new opening story (PR 49) and soft-locked on it every night (all 24 baseline nights crashed at act 0). src/debug/autoplay_bot.gd now skips the prologue the way a player can.
