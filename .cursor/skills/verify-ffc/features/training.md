# Training mode

Training opens a match with the round timer off and a dummy on the other side. Ring-outs reset the drill instead of spending a stock. The onboarding lesson skips that reset.

## Sub-features

- `training-open` reaches Training from the menu.
- `training-dummy` keeps P2 out of the CPU brain.
- `training-timer` leaves the round clock unchanged.

## How to get to it (user POV)

- On a fresh profile, choose Modern or Classic, then choose Training Mode.
- Guided Start also enters training. This file covers the Training button.

## Driving it with ffc.sh

Preconditions:

- `bash scripts/ffc.sh doctor` prints `ok=1`.

- **Open training.** Choose Modern, then Training Mode. Run `bash scripts/ffc.sh ui --press first-launch-modern --press training --out /tmp/ffc-training-ui.json`. `scene` is `Training`, `match_mode` is `training`, `timer_enabled` is false, and `p2_is_ai` is false. `p1_character` is `elon_mvsk` and `p2_character` is `steve_jobz`.
- **Dummy stands.** Run `bash scripts/ffc.sh run --seed 1 --mode training --frames 30 --out /tmp/ffc-training.jsonl`. Across the log, `timer_enabled` is false, `time_left` stays 60, both `is_ai` values are false, and `stock_count` is 3. P2 does not walk toward P1.

## Gotchas

- Training P2 is a dummy when its control stays idle. That is the default for `run --mode training`. `--p2-control cpu` turns the dummy off and sets `is_ai` true, so P2 chases and attacks. `mode cpu` loads the versus scene, not Training.
- The drill id `duel_core` is the free-practice drill. It is not a second ruleset.
- Stocks are still displayed. Leaving the stage resets the drill instead of spending a stock, except during the onboarding lesson.
- A fresh Training button starts that lesson. During the lesson, the fighter stays outside and `stock_count` stays 3. `run --mode training` turns onboarding off, so that run still resets. `--onboarding true` with `--setup-p1-x -200` leaves P1 at `x` -200 and `stock_count` 3.
- If a result banner were shown during training, the drawn chip would sit at x 470 to 850. The training panel stays at x 20 to 356. At the 1280-wide viewport those rectangles do not meet. Training does not show that banner today.
