# Menu and control style

The menu picks a control style, then a route. A fresh profile asks for Modern or Classic before the route buttons accept a click.

## Sub-features

- `menu-overlay` requires a first-launch control choice.
- `menu-routes` starts Local VS, Versus CPU, Story, Training, or Guided Start (Recommended) from that choice. Easy, Normal, and Hard set the Versus CPU difficulty.
- `menu-control-style` toggles Modern and Classic from Advanced Setup.

## How to get to it (user POV)

- Launch the game. The first screen that accepts a click is the control overlay: Modern or Classic.
- Then choose a route. The route buttons are Story (Auto Rival), Local VS, Versus CPU, and Training Mode, in that order, plus Guided Start (Recommended). Easy, Normal, and Hard choose the Versus CPU difficulty.
- Leave both fighter dropdowns untouched. P1 is Elon Mvsk and P2 is Steve Jobz.
- Local VS, Versus CPU, and Training store `elon_mvsk` and `steve_jobz`.
- Story's menu record stores that same pair. The fighter in the match is the ladder rival in `story.md`.
- A fresh profile disables Local VS, Versus CPU, Easy, Normal, Hard, Story (Auto Rival), Training Mode, and Guided Start until Modern or Classic is chosen.
- Choose Advanced Setup, then Control Style, to switch Modern and Classic.

## Driving it with ffc.sh

Preconditions:

- `bash scripts/ffc.sh doctor` prints `ok=1`.
- Each command is a new process. It starts from the overlay again when `XDG_DATA_HOME` is unset or is not an absolute path.

- **Overlay blocks Story.** Run `bash scripts/ffc.sh ui --press story --out /tmp/ffc-menu-blocked.json`. Exit code is 1. Stdout names `story` as disabled.
- **Choose Modern.** Run `bash scripts/ffc.sh ui --press first-launch-modern --out /tmp/ffc-menu-modern.json`. The step `button_text_before` is `Modern`. `scene` stays `Menu`.
- **Toggle control style.** Run `bash scripts/ffc.sh ui --press first-launch-modern --press advanced --press control-style --out /tmp/ffc-menu-style.json`. Steps show `Advanced Setup` becoming `Hide Advanced`, then `Control Style: Modern` becoming `Control Style: Classic`.
- **Route buttons.** After Modern, the route order is Story, Local VS, Versus CPU, then Training. Those presses are in `versus-cpu.md`, `story.md`, and `training.md`. Easy, Normal, and Hard are `cpu-easy`, `cpu-normal`, and `cpu-hard` in `versus-cpu.md`. The fresh-profile overlay disables those buttons too.
- **Default fighters.** The Local VS and Versus CPU commands in `versus-cpu.md` leave the dropdowns untouched. `p1_character` is `elon_mvsk` and `p2_character` is `steve_jobz`.
- **Chinese menu.** Run `bash scripts/ffc.sh ui --press first-launch-modern --press advanced --press lang-zh --press advanced --out /tmp/ffc-menu-zh.json`. The `lang-zh` step has `button_text_before` `Chinese` and `button_text_after` `中文`. The last step has `button_text_before` `收起高级`. `scene` stays `Menu`.

## Gotchas

- Control Style and the Chinese button stay disabled until Advanced Setup is open. Pressing either immediately after the overlay fails.
- The saved preset lives at `user://settings.cfg`. The next `ffc.sh` command shows the overlay again when `XDG_DATA_HOME` is unset or is not an absolute path. An absolute `XDG_DATA_HOME` keeps the preset, and a later Story press then succeeds.
- Button text is the proof. Do not infer the preset from the press name alone. The strings in this file are English. Locales `zh`, `zh_CN`, and `zh_TW` use `i18n/zh.tres`. A name such as `zho` still shows these English strings.
- The Guided Start button reads `Guided Start (Recommended)` until onboarding is completed. It then reads `Guided Start (Training)`.
- That button loads `scenes/Training.tscn` and sets the onboarding replay flag. `bash scripts/ffc.sh ui --press guided` exits 1 and prints `unknown --press 'guided'`.
- Enter that scene with the Training button in `training.md`.
