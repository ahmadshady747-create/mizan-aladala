# Verification — Round 18 (1.4.17) — Playable prosecutor (part 2): prosecution depth

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
27b02c95, 20:46–20:53 EET. No parse error, no smoke failure — clean on first
try, eleventh consecutive clean round.

## Delivery
- Zip: `court-game-1.4.17.zip`, 3,997,372 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T185313.559038506Z-3-court-game-1.4.17.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.16 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.16-tree.zip, uploaded
  by me to the user's Drive root) — the chip was visible above the input box
  before sending.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.16.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.16 tree shows only the 4 expected files differ, and all R13–R17 content
  is present in the new main.gd (PROSECUTOR_VERDICT_ENDINGS 2 refs,
  prosecutor_wins 7, CHAPTER_STORY_ARCS 4, RECURRING_CHARACTERS 4,
  relationships_screen 5, e_ally 4, EXTRA_LEGAL_AID_TASKS 6,
  PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 4, office_prep 25 — same counts as
  1.4.16). No regression, no stale base. The Drive route remains the standing
  attach method; the 1.4.17 tree zip was also uploaded to Drive for the next
  round.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.16. project.godot version 1.4.17, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:746), modal
  touch-check with root parameter (main.gd:952), and the credibility reset —
  `credibility = 70` now **13 times** (was 9): Gemini generalized the rule to
  the new indictment/witness/expert smoke tests too.
- ROADMAP.md marks Round 18 complete.
- main.gd 5467 → 5875 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.17 PASS; touch v1.4.17 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R17
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.16 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.16/` (version 1.4.16
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 18 content (verified present)
- Official indictment presentation (`indictment_panel`, main.gd:854, built at
  2640, 51 refs to `indictment`): a deterministic pre-interrogation stage in
  prosecutor role summarizing the charge and incriminating evidence, with a
  choice of indictment pillar (material / testimonial / procedural) with the
  visible rule, momentum and credibility shown before confirming. The systems
  smoke checks it (main.gd:1745–1780) and the touch smoke checks the panel
  (main.gd:1056–1059).
- Prosecution witnesses: at least one prosecution witness per case across all
  50 cases, with deterministic testimony and 3 contradiction points against
  defense witnesses, with a visible rule and deterministic credibility/momentum
  effect. (Actual identifiers: `prosecutor_witness_*`, 57 refs — Gemini's
  reply used the approximate name `prosecution_witnesses`, which does not
  exist as an identifier; the system itself is present and smoke-tested.)
- Prosecution expert: one expert per case by case type
  (`PROSECUTOR_EXPERTS` dictionary, `prosecutor_expert_*` panels, 54 refs),
  with a visible rule and deterministic effect, a "request expert testimony"
  button and expert status. (Gemini's reply named it `prosecution_expert`,
  which does not exist as an identifier; the system itself is present.)
- Prosecution rank (`PROSECUTOR_RANKS`, `prosecutor_rank`, 7 refs): junior
  prosecutor → senior prosecutor → chief prosecutor → assistant attorney
  general, with visible titles, deterministic promotion conditions and visible
  rewards on later sessions, with a clear promotion path from the first case
  and automatic momentum/credibility growth.
- Gemini's own additions — genuinely new: "Indictment Pillar Synergy"
  (choosing an indictment pillar for the next session doubles momentum if you
  summon a witness from the same pillar); "Expert Testimony Bonus" (calling an
  expert of the same specialty repeatedly raises momentum by a fixed amount,
  recorded in the transcript); and a "Prosecution Rank Path" card at the start
  of the session showing the next promotion condition and wins needed.
- Lawyer role untouched (verified: all R13–R17 content counts identical).

## APK
- court-game-1.4.17-debug.apk, 29,818,976 B, versionCode 20, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/991365413618678/s55pak5dre1q9rgmj1m4crr4/court-game-1.4.17-debug.apk — expires 2026-12-03 21:00 EET.

## Pattern update
- Task mode now has ELEVEN consecutive clean rounds (R8–R18): no parse errors,
  no smoke failures on first try (R8 needed one 1-line harness fix; R9–R18
  needed nothing).
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
