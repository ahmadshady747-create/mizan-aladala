# Verification — Round 11 (1.4.10) — Motion to suppress evidence

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
a0503137, 17:32–17:39 EET. No parse error, no smoke failure — clean on first
try, fourth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.10.zip`, 3,966,308 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-1886464403/browser-download-20261201T153919.348923479Z-0-court-game-1.4.10.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.9 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.9. project.godot version 1.4.10, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:217), modal
  touch-check with root parameter (main.gd:399), and the credibility reset
  (`credibility = 70`) still 5 times.
- ROADMAP.md marks Round 11 complete.
- main.gd 3719 → 3945 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.10 PASS; touch v1.4.10 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4600,
  rep 55, wins 5, completed c01+c02+c03 preserved.

## Real tree (after rsync apply, backup 1.4.9 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.9/` (version 1.4.9
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 11 content (verified present)
- Pre-trial motion to suppress (`suppress_panel`, `_open_suppress_panel`):
  a «طعن بالاستبعاد» button next to every evidence item in the evidence hub,
  choosing one of 3 legal grounds (chain-of-custody defect, hearsay without the
  original witness, evidence gathered without a valid search warrant).
- Deterministic effect shown before confirming: success removes the evidence
  from `_current_evidence_list()` and the case file, +8 credibility / +10%
  momentum; failure costs −8 / −8% and the evidence stays.
- Gemini's own additions: core-evidence protection (anti-softlock — core
  evidence cannot be suppressed), the preliminary ruling announced by the judge
  at the session opening with immediate impression updates, and the suppressed
  evidence shown in the session-parties card with live impression/tension/jury
  updates. Smoke tests extended for suppress success and failure (main.gd:478–481,
  871–901).

## APK
- court-game-1.4.10-debug.apk, 29,757,536 B, versionCode 13, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/4740806992858256/qr4orv1kipwqu31zrf4nkvgk/court-game-1.4.10-debug.apk — expires 2026-12-03 17:45 EET.

## Pattern update
- Task mode now has FOUR consecutive clean rounds (R8, R9, R10, R11): no parse
  errors, no smoke failures on first try (R8 needed one 1-line harness fix;
  R9, R10 and R11 needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
