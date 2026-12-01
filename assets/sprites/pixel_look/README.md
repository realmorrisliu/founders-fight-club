# Pixel look

Review prototype for Elon Mvsk and Steve Jobz. One shared pixel-art language on a flat side-view stage. It is off unless `--character-style pixel` is set. F8 toggles the fighter sheets for every fighter. The stage stays the flat pixel stage for that match. The default path keeps the Look B presentation.

Canvas is **48×96**. `CharacterLook.SCALE_MULTIPLIER` is `0.85`. That is draw scale only. Hurtboxes, collision, and movement stay on the body size. The larger draw scale is there so the eyes read at match zoom. Feet sit on the bottom pixel row.

Authored clips are idle, walk, light, heavy, special, jump, hit, throw, block, hit_light, hit_heavy, fall, getup, and ko. A clip that is not in that list is still nearest-scaled up to this canvas.

Regenerate the fighters with `python3 scripts/tools/paint_pixel_look.py`. Regenerate the stage with `python3 scripts/tools/paint_flat_stage.py`.
