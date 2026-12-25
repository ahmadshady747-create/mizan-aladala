# Verification — Round 10 (1.4.9) — Second witness + confrontation

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon). The round was sent
by the quota-resume cron after the cap renewed at 16:51 EET (the cron run
started 16:55, signed in as [redacted] via the login agent, no
2FA, and removed itself after sending). No parse error, no smoke failure —
clean on first try, third consecutive clean round.

## Delivery
- Zip: `court-game-1.4.9.zip`, 3,962,822 B, 45 items (flat layout — extracts to
  the tree root, NOT under a `court-game/` subdir). Zip integrity OK.
- Claimed: only main.gd + courtroom.gd changed (+ project.godot, CHANGELOG.md,
  ROADMAP.md), 37 files byte-identical. **Confirmed by my diff** — exactly those
  5 files differ vs the real 1.4.8 tree; nothing else.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.8. project.godot version 1.4.9, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:190), modal
  touch-check with root parameter (main.gd:367), and the credibility reset
  (`credibility = 70`) now appears FIVE times — Gemini keeps applying the rule
  to every new credibility-increase check.
- ROADMAP.md marks Round 10 complete.
- main.gd 3415 → 3719 lines; courtroom.gd 914 → 1019 lines.

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.9 PASS; touch v1.4.9 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4600,
  rep 55, wins 5, completed c01+c02+c03 preserved.

## Real tree (after rsync apply, backup 1.4.8 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.8/` (version 1.4.8
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 10 content (verified present)
- Second-witness summon (`witness2` speaker, 3D model on the stand,
  `confrontation` camera angle).
- Side-by-side confrontation panel: the two testimonies shown together, the
  player picks the contradiction point (3 deterministic comparison points via
  `_build_confrontation_points`), correct pick exposes the lie with a visible
  deterministic effect.
- Confrontation tone switch (`_cycle_confrontation_tone`) with synergy, linked
  to the closing-argument bonus, transcript and post-verdict review.

## APK
- court-game-1.4.9-debug.apk, 29,749,344 B, versionCode 12, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1193319506580754/qf7rj5rwj37stxkaqr912sve/court-game-1.4.9-debug.apk — expires 2026-12-03 17:31 EET.
- Note: the first upload attempt was interrupted by a service restart mid-upload (outcome unknown); the upload was retried once and completed. A duplicate copy from the interrupted attempt, if it landed, expires on its own.

## Pattern update
- Task mode now has THREE consecutive clean rounds (R8, R9, R10): no parse
  errors, no smoke failures on first try (R8 needed one 1-line harness fix;
  R9 and R10 needed nothing). The credibility-cap lesson is now self-applied
  by Gemini (3 → 5 occurrences).
- The quota-resume cron worked exactly as designed: first run 16:55 detected
  the renewal, sent Round 10, removed itself. No user intervention needed.
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
