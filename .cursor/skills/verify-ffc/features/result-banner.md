# Result banner

When the match ends, a banner shows the winner under the timer and clear of the corner blocks. A finished Local VS or Versus CPU match shows Rematch and Back to Menu under that banner. A lost Story match shows the same buttons. Clearing the last Story rival shows them too. A Story win with a rival still waiting does not. The pause panel stays closed.

## Sub-features

- `banner-place` keeps the result chip below the corner blocks.
- `banner-show` shows the winner after the last stock.
- `banner-actions` offers Rematch and Back to Menu on a finished Local VS or Versus CPU match, on a lost Story match, and after clearing the last Story rival.
- `banner-shot` captures that banner from a virtual display.

## How to get to it (user POV)

- Finish a Local VS match. The winner line appears under the timer, with Rematch and Back to Menu under it.
- Lose a Story match. The same two buttons appear under the loss line. The pause panel stays closed. Rematch starts Story again at the first rival, at full time and the spawn points. Back to Menu returns to the main menu.
- Win a Story match before the last rival. The next-rival line appears, and those buttons stay hidden.
- Clear the last Story rival. Rematch and Back to Menu appear under the encore line. The pause panel stays closed. Rematch starts Story again at the first rival, at full time and the spawn points. Back to Menu returns to the main menu.
- This file ends a Local VS match by walking P2 off the stage on their last stock.
- This file ends a Story match as a loss by placing P1 off the left blast zone on one stock.

## Driving it with ffc.sh

Preconditions:

- `bash scripts/ffc.sh doctor` prints `ok=1`.
- Screenshot capture uses `--render xvfb`. `--render headless` does not write a PNG.

- **End the match.** Run `bash scripts/ffc.sh run --seed 3 --mode local --stocks 1 --frames 140 --p2-control script --input scripts/driver/examples/walk-right.json --screenshots 112 --screenshot-dir /tmp/ffc-banner --out /tmp/ffc-banner.jsonl`. A frame has `phase` `ended` and `winner` `p1_win`.
- **Capture the banner.** Run `bash scripts/ffc.sh --render xvfb run --seed 3 --mode local --stocks 1 --frames 140 --p2-control script --input scripts/driver/examples/walk-right.json --screenshots 112 --screenshot-dir /tmp/ffc-banner --out /tmp/ffc-banner-shot.jsonl`. `/tmp/ffc-banner/frame_0112.png` exists and shows the winner line below the timer, with Rematch and Back to Menu under it. The pause panel is not open.
- **Rematch.** Add `--click rematch --result-out /tmp/ffc-banner-rematch.json` to that run. Before the click, `phase` is `ended`, `winner` is `p1_win`, `paused` is false, `pause_visible` is false, and both result buttons are visible. After the click, `scene` is `Main`, `phase` is `fight`, `time_left` is 60, both buttons are hidden, P1 `x` is 330, and P2 `x` is 570. The state log still ends on `phase` `ended`. Its hash for this command is `76beef6f9550fa7ac2b8091af0e520e1f3fdda7c5434afed896c78c81d890014`.
- **Back to Menu.** The same run with `--click menu` returns `scene` `Menu`.
- **Versus CPU.** Run `bash scripts/ffc.sh ui --press first-launch-modern --press cpu-easy --press versus-cpu --end --click rematch --out /tmp/ffc-cpu-easy-rematch.json`. Use `cpu-normal` or `cpu-hard` the same way. Before the click, P2 `is_ai` is true and `cpu_difficulty` matches the press. After the click, P2 is still AI at that difficulty, `time_left` is 60, and `match_mode` is `cpu`.
- **Story win.** Run `bash scripts/ffc.sh run --seed 3 --mode story --stocks 1 --frames 140 --p2-control script --input scripts/driver/examples/walk-right.json --result-out /tmp/ffc-story-win.json --out /tmp/ffc-story-win.jsonl`. `rematch_visible` is false, `result_text` contains `Next rival approaches...`, `story_round_transition_time` is above 0, and `story_session_index` is 1. P2 `character` is `mark_zuck`.
- **Last-rival clear.** Run `bash scripts/ffc.sh run --seed 3 --mode story --story-round 99 --stocks 1 --frames 140 --p2-control script --input scripts/driver/examples/walk-right.json --result-out /tmp/ffc-story-clear.json --out /tmp/ffc-story-clear.jsonl`. `winner` is `p1_win`, `paused` is false, `pause_visible` is false, `rematch_visible` is true, `menu_visible` is true, `result_text` contains `Story clear! Rematch for encore`, and `story_round_transition_time` is 0. `story_round_index` is 14. P1 `character` is `prototype_p1`. P2 `character` is `steve_jobz`. Frame 110 is the first `phase` `ended` frame, with `paused` false and `time_left` 58.1667. The state log hash is `bc8b6b94baf3cf12d288ad271ea6e615130ffe56db17416d64cb772523b376de`.
- **Capture a Story clear.** Run `bash scripts/ffc.sh --render xvfb run --seed 3 --mode story --story-round 99 --stocks 1 --frames 140 --p2-control script --input scripts/driver/examples/walk-right.json --screenshots 112 --screenshot-dir /tmp/ffc-story-clear-shot --out /tmp/ffc-story-clear-shot.jsonl`. `/tmp/ffc-story-clear-shot/frame_0112.png` shows `Story clear! Rematch for encore` with Rematch and Back to Menu under it. The pause panel is not open. The state log hash matches the last-rival clear run.
- **Clear rematch.** Add `--click rematch --result-out /tmp/ffc-story-clear-rematch.json` to the last-rival clear run. Before the click, both result buttons are visible and the pause panel is closed. After the click, `scene` is `Story`, `phase` is `fight`, `time_left` is 60, `story_round_index` is 0, `story_session_index` is 0, P2 `character` is `mark_zuck`, P2 `is_ai` is true, P1 `x` is 330, and both buttons are hidden.
- **Clear menu.** The same run with `--click menu` returns `scene` `Menu`.
- **Story loss.** Run `bash scripts/ffc.sh run --seed 3 --mode story --stocks 1 --frames 20 --setup-p1-x -200 --result-out /tmp/ffc-story-loss.json --out /tmp/ffc-story-loss.jsonl`. `winner` is `p2_win`, `paused` is false, `pause_visible` is false, `rematch_visible` is true, `menu_visible` is true, `result_text` contains `Story failed. Rematch to retry`, `story_round_transition_time` is 0, and `story_session_index` is -1. The state log hash is `5cfb74c6b59340271e450fad27692be5e34c44d42660337f560dbad3f9cfbbd4`.
- **Capture a Story loss.** Run `bash scripts/ffc.sh --render xvfb run --seed 3 --mode story --stocks 1 --frames 20 --setup-p1-x -200 --screenshots 19 --screenshot-dir /tmp/ffc-story-loss --out /tmp/ffc-story-loss-shot.jsonl`. `/tmp/ffc-story-loss/frame_0019.png` shows `Story failed. Rematch to retry` with Rematch and Back to Menu under it. The pause panel is not open. The state log hash matches the Story loss run.
- **Story loss rematch.** Add `--click rematch --result-out /tmp/ffc-story-rematch.json` to the Story loss run. Before the click, both result buttons are visible and the pause panel is closed. After the click, `scene` is `Story`, `phase` is `fight`, `time_left` is 60, `story_round_index` is 0, `story_session_index` is 0, P2 `character` is `mark_zuck`, P2 `is_ai` is true, P1 `x` is 330, and both buttons are hidden.
- **Story loss menu.** The same run with `--click menu` returns `scene` `Menu`.

## Gotchas

- The result chip is placed at y 168 to 214. The corner blocks end at y 140.
- On `Training.tscn` the training panel occupies x 20 to 356 and y 144 to 392. At the 1280-wide viewport the result chip control is x 470 to 810 and y 168 to 214. `frame_0112.png` draws that chip from x 470 to 850. The y bands overlap. The x ranges do not meet. Training does not show a match result today. `bash scripts/ffc.sh run --seed 11 --mode training --frames 30 --result-out /tmp/ffc-train.json --out /tmp/ffc-train.jsonl` stays `phase` `fight` with an empty result line and both result buttons hidden. Do not treat a training screenshot as the versus banner proof.
- A Story win before the last rival does not show Rematch or Back to Menu. The next-rival wait stays on the banner. Clearing the last rival shows those buttons, and the encore line contains `Story clear! Rematch for encore`. That clear does not start the next-rival wait. A Story loss shows those buttons and does not start the next-rival wait.
- Headless runs can still write the state log. They do not write the PNG.
