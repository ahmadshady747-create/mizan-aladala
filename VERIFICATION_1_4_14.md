# Verification — Round 15 (1.4.14) — Office tasks 6 → 20

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
145a0c97, 19:31–19:49 EET. No parse error, no smoke failure — clean on first
try, eighth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.14.zip`, 3,983,625 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T174749.575988035Z-0-court-game-1.4.14.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical (including
  save_manager.gd). **Confirmed by my diff** — exactly 4 files differ vs the
  real 1.4.13 tree (main.gd, project.godot, CHANGELOG.md, ROADMAP.md);
  courtroom.gd and save_manager.gd byte-identical this round, everything else
  unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.13. project.godot version 1.4.14, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:573), modal
  touch-check with root parameter (main.gd:764), and the credibility reset
  (`credibility = 70`) still 9 times. The touch smoke now also checks the new
  `_office_tasks_board` screen (main.gd:814).
- ROADMAP.md marks Round 15 complete.
- main.gd 4589 → 4966 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.14 PASS; touch v1.4.14 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13/R14
  (the endings payout: win line `fee=2415 rep=57`). The new office-preparation
  balance carry-over does not break old saves (no new keys required).

## Real tree (after rsync apply, backup 1.4.13 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.13/` (version 1.4.13
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 15 content (verified present)
- 14 new deterministic office tasks (`EXTRA_LEGAL_AID_TASKS`, main.gd:236),
  t07–t20 — exactly 14 distinct IDs confirmed — alongside the original t01–t06,
  for 20 tasks total: partnership-contract review, first-response memo,
  new-client interview, trainee mentoring, old-case archiving, urgent phone
  consultation, hearing-schedule preparation, legal article, invoice review,
  prison visit, expert coordination, document translation, appeal-file
  preparation, office-evidence inventory. Each has a visible unlock condition,
  completion condition and reward (money / reputation / guild / momentum /
  client trust) before accepting.
- The systems smoke checks the new tasks (`check_office_tasks_20`,
  `check_task_board_20`, main.gd:1425–1436), including the staff-efficiency fee
  (`_effective_task_fee`).
- Gemini's own additions — genuinely new: a dedicated office-tasks board
  screen (`office_tasks_board_screen`, main.gd:558, built at line 1839) listing
  all 20 tasks with a back button; staff-efficiency rewards (+15% assistant
  lawyer / +10% legal consultant on task fees); and an office-preparation
  balance carried to the next session on save load (implemented in main.gd;
  save_manager.gd untouched, byte-identical).

## APK
- court-game-1.4.14-debug.apk, 29,790,304 B, versionCode 17, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1172250805281928/jvcic16w72y1hirs1ks5kr6m/court-game-1.4.14-debug.apk — expires 2026-12-03 19:56 EET.

## Pattern update
- Task mode now has EIGHT consecutive clean rounds (R8–R15): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9–R15
  needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
