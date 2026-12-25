# Verification — Round 20 (1.4.19) — Playable judge (part 1)

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
20a6f4dc, 21:38–21:49 EET. No parse error, no smoke failure — clean on first
try, thirteenth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.19.zip`, 4,007,423 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-449099971/browser-download-20261201T194755.417807494Z-5-court-game-1.4.19.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.18 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.18-tree.zip, uploaded
  by me to the user's Drive root) — the chip was visible above the input box
  before sending and on the sent message.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.18.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.18 tree shows only the 4 expected files differ, and all R13–R19 content
  is present in the new main.gd (PROSECUTOR_OFFICE_TASKS 14 refs,
  PROSECUTOR_RANKS 4, prosecutor_witness 57, prosecutor_expert 54,
  PROSECUTOR_VERDICT_ENDINGS 2, CHAPTER_STORY_ARCS 4, RECURRING_CHARACTERS 4,
  e_ally 4, EXTRA_LEGAL_AID_TASKS 6, PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 6,
  office_prep 25 — same counts as 1.4.18). No regression, no stale base. The
  Drive route remains the standing attach method; the 1.4.19 tree zip was also
  uploaded to Drive for the next round.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.18. project.godot version 1.4.19, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:933), modal
  touch-check with root parameter (main.gd:1144), and the credibility reset
  (`credibility = 70`) still 13 times.
- ROADMAP.md marks Round 20 complete.
- main.gd 6303 → 6606 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.19 PASS; touch v1.4.19 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R19
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.18 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.18/` (version 1.4.18
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 20 content (verified present)
- Judge as a third playable role (`tc_role_judge_btn`, main.gd, 6 refs;
  `_is_judge_role`, 15 refs): a "judge role (manage the session and rule)"
  button (≥76px) on the title card screen next to lawyer (default) and
  prosecutor.
- Deterministic judge session flow (`judge_session_panel`, 11 refs;
  `_open_judge_stage`, 7 refs; `_resolve_judge_action`, 18 refs) across all
  50 cases in 4 sequential stages with visible rules before confirming:
  (1) rule on the objection (sustain / overrule), (2) admit or exclude the
  official evidence (admit / exclude, showing the 3D exhibit via
  courtroom.show_exhibit_prop on admission), (3) direct a court question to
  the witness (question_core / question_skip / question_biased), (4) deliver
  the final verdict (acquit / convict / mistrial).
- 3 deterministic judge endings (`JUDGE_VERDICT_ENDINGS`, 2 refs):
  judge_exemplary_ruling, judge_fair_ruling, judge_unfair_ruling — linked to
  the relationship board, story arcs, transcript and post-verdict review.
- Gemini's own additions — genuinely new, and this time the truthfulness
  clause WORKED: all three exist in the zip with the real identifiers Gemini
  named: (1) live "verdict fairness" meter (`judge_fairness_score`, 16 refs)
  shown in the momentum bar during judge role (0–100%, updating live after
  each of the 4 stages' decisions); (2) "fair judge rulings" record
  (`judge_fair_rulings`, 3 refs; `judge_fair_won`, 2 refs) with a [حكم عادل]
  badge on case cards decided fairly in judge role; (3) fair-verdict
  dependency on the evidence decision (`_expected_judge_verdict`, 6 refs;
  `judge_evidence_admitted`, 8 refs): admitting the decisive evidence makes
  acquittal the rule-matching fair verdict, while excluding it procedurally
  turns the consistent fair verdict into a mistrial.
- The systems smoke checks judge role selection, the 4 stages, the fair and
  unfair endings, and the mistrial dependency on evidence exclusion (smoke
  section #20); the touch smoke checks judge_session_panel in portrait and
  landscape. Lawyer and prosecutor roles and both offices untouched
  (verified: all R13–R19 content counts identical).

## APK
- court-game-1.4.19-debug.apk, 29,843,552 B, versionCode 22, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1719481256365856/1aogtovmd0rw3r9mszagh8rc/court-game-1.4.19-debug.apk — expires 2026-12-03 22:00 EET.

## Pattern update
- Task mode now has THIRTEEN consecutive clean rounds (R8–R20): no parse
  errors, no smoke failures on first try (R8 needed one 1-line harness fix;
  R9–R20 needed nothing).
- The Round 20 truthfulness clause worked: Gemini listed its additions with
  real identifiers that I verified present in the zip. Keep the clause in
  every future brief.
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
