# Round 2 brief — version 1.4.1 (DRAFT, to send to Gemini after 1.4.0 APK is delivered)

## My verification of Round 1 (1.4.0) — read first
- I ran Godot 4.3 myself: import + all 8 smokes PASS (cases 50/50, systems, touch, characters, audio, win 100pts/3 stars, hard 100pts fee 5600, lose 50pts) with 0 script errors, after ONE fix by me.
- BLOCKING DEFECT you shipped: `scripts/main.gd` had a GDScript parse error — in `_advance_dialogue`, the `"testimony"` branch, the `press_btn` / `_start_cross()` lines lost their indentation and broke the whole `match` block, so the game could not run at all. I fixed it by re-indenting those 3 lines into the `else:` branch. Lesson for every future round: after editing any `match`/`if` block, re-read the edited hunk line by line and check indentation before delivering. Your Python static check does not catch GDScript indentation errors.
- Everything else in Round 1 verified as claimed: 50 cases (5×10, finales c11/c12/c18/c24/c30 last in each chapter), name «ميزان العدالة», icon.png (real logo, no Godot logo), sounds + mute toggle, procedural trial order, Press/Transcript/Precedents, CHANGELOG + ROADMAP present.
- NOTE: the expert timer (fixed 30s) was removed in Round 1. The player will decide whether it returns; do NOT restore it in this round unless told.

## Round 2 (1.4.1): import the real 3D human models
- Attached: 6 real CC0 rigged + animated humanoid .glb files (Quaternius, verified by me):
  - Characters_Shaun.glb, Characters_Matt.glb, Characters_Sam.glb, Characters_Lis.glb (each ~2.3 MB, 20 animation clips incl. Idle)
  - Casual_Female.glb (~1.7 MB, 17 clips incl. Idle)
  - Character.glb cyberpunk (~1.2 MB, 22 clips)
- Place them under `models/` in the tree and use your existing `load_glb_model` / `play_glb_anim` hooks in `scripts/human_character.gd` to make them the actual characters: judge, lawyer (player), prosecutor (per-chapter rival), witnesses, defendant, office staff.
- Assign each model a role with a reason; differentiate characters with material tints (skin, hair, clothes) and simple clothing overlays (judge robe, suits) — the models are casual-dressed, so the robe/suit treatment is your job.
- Use their Idle animation for standing/sitting; while a character speaks, add a small code-driven head movement so the talking is visible (these clips have no dedicated talking animation).
- Keep the code-built human as a FALLBACK if a .glb fails to load — the game must never crash on a missing model.
- Update `--smoke-characters` to verify: all 6 models load, each role has a model, Idle animation plays, fallback exists.
- Deliver the complete tree as 1.4.1 zip + update CHANGELOG.md and ROADMAP.md.
- Add 1–3 of YOUR OWN additions that deepen the game, and list them.
- Rules: no randomness, Arabic RTL, original fiction only, sounds allowed (light courtroom sounds + mute), say honestly whether you ran Godot or not.
