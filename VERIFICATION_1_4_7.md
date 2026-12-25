# Verification — Round 8 (1.4.7) — Interactive courtroom dialogue

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon, stayed Neon the whole
chat). Brief + correction sent as two separate messages; Gemini replied to the
correction with the full 1.4.7 package. No quota exhaustion (warning only).

## Delivery
- Zip: `court-game-1.4.7.zip`, 3,954,680 B, 45 items (flat layout — extracts to the
  tree root, NOT under a `court-game/` subdir).
- Claimed: only main.gd + courtroom.gd changed (+ project.godot, CHANGELOG.md,
  ROADMAP.md), 37 files byte-identical. **Confirmed by my diff** — exactly those
  5 files differ vs the real 1.4.6 tree; nothing else.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only. Task-mode activity log showed it
  unzipped the project, read project.godot/CHANGELOG/ROADMAP/courtroom.gd/
  test_smoke_characters.gd and parts of main.gd and save_manager.gd, then applied
  edits — a real improvement over conversation mode (file access + multi-step
  work), but still no Godot run and no browser tool visible.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.6. project.godot version 1.4.7, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 3 must-not-regress fixes present: EvidenceInspectorScript preload (main.gd:15),
  `chapter_tabs_box: HFlowContainer` (main.gd:179), modal touch-check with root
  parameter `_check_screen_touch(screen_name, root = ui_root)` (main.gd:341), and
  the interruption panel is checked with its own root (line 410).
- ROADMAP.md: Round 8 marked complete; the 4 new brainstorm ideas ARE present as
  «أفكار إضافية معتمدة (تُوزَّع بمرونة على الجولات القادمة دون تقييد برقم جولة)» —
  no round numbers, as instructed.
- main.gd 2718 → 3127 lines; courtroom.gd 739 → 861 lines.

## Parse check (the recurring failure mode)
- First `--check-only` on main.gd FAILED with exit 1 — but NOT a parse error:
  the verify copy had no `.godot` import cache yet, so the font/icon preloads
  could not load. After `--import`, all 15 scripts pass `--check-only` with
  0 SCRIPT ERRORs. Lesson: run `--import` before `--check-only` on a fresh
  extract, or the missing-cache errors mask the real result.
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).

## Smokes — verify copy (BEFORE fix)
- cases 50/50 PASS; touch v1.4.7 portrait+landscape PASS; characters PASS;
  audio PASS; win PASS; hard PASS; lose PASS; standalone GLB smoke all 6 OK.
- **systems FAIL: "SMOKE SYS FAIL: firm tone interruption resolution invalid"**
  (exit 1, 0 script errors).

## Defect found + fixed by me
- **Diagnosis (smoke-harness bug, NOT a game-logic bug):** the systems smoke
  expects credibility to strictly increase after `_resolve_interruption_tone("firm")`
  (+7 credibility). But credibility starts at 100 (`var credibility: int = 100`,
  main.gd:79) and nothing in the smoke before the tone checks lowers it, so
  `clampi(100 + 7, 0, 100) = 100` — no increase possible at the cap. I verified
  the other three conditions in that check hold: state IS set to
  "interruption_reply" (line 2623, and `_show_speaker_line` does not change
  state), the panel IS hidden, and `prosecutor_pressure` goes 0 → 22 via
  `adjust_courtroom_mood(4, 22)`. The game logic is correct; the test's
  expectation was impossible at the cap.
- **Fix (1 line, main.gd:704, in the smoke harness only):** `credibility = 70`
  inserted immediately before `var cred_before_int: int = credibility` — the
  same pattern Gemini already used for the dramatic test at line 720
  (`credibility = 60`). After the fix: **SMOKE SYSTEMS v1.4.7: PASS**,
  0 script errors. No game-logic file was touched by the fix.
- **Must NOT be regressed:** the smoke must reset credibility below the cap
  before asserting a strict increase. State this in the Round 9 brief.

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4600,
  rep 55, wins 5, completed c01+c02+c03 preserved.

## Real tree (after rsync apply, backup 1.4.6 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.6/` (version 1.4.6
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS** (cases 50/50, systems v1.4.7,
  touch v1.4.7 portrait+landscape, characters, audio, win, hard, lose, GLB all 6
  OK), 0 script errors.

## Round 8 content (verified present)
- Two-way instant interruptions (prosecutor after first contradiction, judge
  during closing, player «مقاطعة فورية!» button ≥72px, once per phase).
- Lawyer tone choices (calm / firm / dramatic), responsive tone panel
  (interruption_panel, buttons ≥76px), deterministic effect shown before
  confirming, dramatic rule visible (credibility ≥ 70).
- Live judge/prosecutor reactions linked to session-parties card, Defense
  Momentum, 3D scale tilt, courtroom camera (`trigger_tone_reaction`).
- Gemini's own 3 additions: Style-Tone Synergy (+2 credibility / +3% momentum),
  judge-impression + prosecutor-tension meter in the parties card, interruptions
  and tones logged in the transcript and post-verdict review.

## APK
- court-game-1.4.7-debug.apk, 29,728,864 B, versionCode 10, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1153269174157359/qobtgws4zctn6qpl4pb1asx2/court-game-1.4.7-debug.apk — expires 2026-12-03 15:01 EET.

## Pattern update
- 3 of 8 rounds shipped with a parse error that stopped the game entirely
  (R1 indentation, R5 missing preload, R7 wrong container type) — all caught by
  my `--check-only` step. Round 8 is the FIRST round with no parse error:
  task mode's file access let Gemini statically check identifiers/types before
  sending. The remaining failure mode is now test-harness expectations (R8
  credibility cap), not syntax.
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
