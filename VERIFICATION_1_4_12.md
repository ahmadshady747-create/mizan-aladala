# Verification — Round 13 (1.4.12) — Multiple verdict endings

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
0c6c7fc5, 18:14–18:22 EET. No parse error, no smoke failure — clean on first
try, sixth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.12.zip`, 3,973,096 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-1886464403/browser-download-20261201T162148.051445030Z-2-court-game-1.4.12.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.11 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.11. project.godot version 1.4.12, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:337), modal
  touch-check with root parameter (main.gd:522), and the credibility reset
  (`credibility = 70`) still 7 times.
- ROADMAP.md marks Round 13 complete.
- main.gd 4160 → 4357 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.12 PASS; touch v1.4.12 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved.
- **Numbers changed on purpose, not a regression**: the smoke win line now
  reads `fee=2415 rep=57` (was `fee=2100 rep=55` in R8–R12) — the new endings
  system pays the win through a different ending with different money/rep.
  The win still passes at 100/3 stars, and the save loads and increments
  correctly.

## Real tree (after rsync apply, backup 1.4.11 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.11/` (version 1.4.11
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 13 content (verified present)
- 5 deterministic verdict endings (`VERDICT_ENDINGS`, main.gd:120) evaluated by
  `_evaluate_verdict_ending` from credibility, momentum, jury lean, client
  trust, suppress-motion results, procedural objections, closing-argument
  build and confrontation: full acquittal, acquittal on reasonable doubt,
  mistrial for procedural error, reduced conviction, full conviction. Each has
  a visible condition, a different ending screen, and different money/rep
  outcomes. The systems smoke evaluates all 5 endings (main.gd:1081–1122).
- ROADMAP also records a genuinely new addition: a verdict-lean indicator
  before the closing argument.
- **Honest blemish (not a defect)**: the 3 "own additions" Gemini listed in
  its reply (prosecutor question above witness lines, Press note + objection
  tone, closing-argument strengthening) are word-for-word the R12 additions —
  `_prosecutor_question_for_line` (3 refs) and `objection_tone` (7 refs) were
  already in 1.4.11. Gemini recycled its R12 list; the endings system itself
  is genuinely new and fully tested. Worth telling Gemini in the Round 14
  brief to list only additions that are actually new in that round.

## APK
- court-game-1.4.12-debug.apk, 29,769,824 B, versionCode 15, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1478135487718712/xgwwytrm3fewoc9m2ay6zcv1/court-game-1.4.12-debug.apk — expires 2026-12-03 18:47 EET.

## Pattern update
- Task mode now has SIX consecutive clean rounds (R8–R13): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9–R13
  needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
