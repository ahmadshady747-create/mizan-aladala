# Verification — Round 12 (1.4.11) — Wider objection grounds

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
ca58f498, 17:45–17:57 EET. No parse error, no smoke failure — clean on first
try, fifth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.11.zip`, 3,969,610 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-1886464403/browser-download-20261201T155715.124357313Z-1-court-game-1.4.11.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.10 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.10. project.godot version 1.4.11, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:272), modal
  touch-check with root parameter (main.gd:457), and the credibility reset
  (`credibility = 70`) now appears SEVEN times — Gemini keeps generalizing the
  rule to every new credibility-increase check.
- ROADMAP.md marks Round 12 complete.
- main.gd 3945 → 4160 lines; courtroom.gd unchanged (1019).
- Note: the static-check script's "files only in real tree" list displayed
  truncated this round (export_presets.cfg and icon.png.import were cut from
  the display); a direct `diff -rq` afterwards confirmed both files ARE in the
  real tree — no files lost.

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.11 PASS; touch v1.4.11 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4600,
  rep 55, wins 5, completed c01+c02+c03 preserved.

## Real tree (after rsync apply, backup 1.4.10 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.10/` (version 1.4.10
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 12 content (verified present)
- Objection grounds expanded to 6 deterministic grounds (`OBJECTION_GROUNDS`,
  main.gd:69): contradiction with official evidence, leading question, question
  outside the scope of cross-examination, opinion from a non-expert, repeated
  question, hypothetical question with no basis in the evidence.
- Each objection button in `objection_panel` (≥74px) shows the exact legal
  condition and the deterministic reward before confirming (+8 to +10
  credibility / +7% to +9% momentum, witness credibility reduced on accepted
  procedural grounds; wrong pick −8 credibility / −15 client trust with the
  closest ground explained).
- Gemini's own additions: the prosecutor's question shown above each witness
  line in direct examination (`_prosecutor_question_for_line`), objection-tone
  switch inside the objection panel with style synergy (+2 credibility), and
  accepted procedural objections strengthening the closing argument (+2
  credibility / +3 jury lean) and documented in the transcript and post-verdict
  review. Smoke tests extended for the new grounds (systems + touch).

## APK
- court-game-1.4.11-debug.apk, 29,761,632 B, versionCode 14, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1290219129975807/mysh1srj02nlivig90ch1fnq/court-game-1.4.11-debug.apk — expires 2026-12-03 18:13 EET.

## Pattern update
- Task mode now has FIVE consecutive clean rounds (R8–R12): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9, R10,
  R11 and R12 needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
