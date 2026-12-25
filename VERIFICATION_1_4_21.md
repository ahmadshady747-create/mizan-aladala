# Verification — Round 22 (1.4.21) — Playable judge (part 3): judicial prestige + appellate review

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
9e7e2ec5, 22:42–22:48 EET. No parse error, no smoke failure — clean on first
try, fifteenth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.21.zip`, 4,014,341 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-2946153704/browser-download-20261201T204752.447999293Z-1-court-game-1.4.21.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.20 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.20-tree.zip, uploaded
  by me to the user's Drive root) — the chip was visible above the input box
  before sending (confirmed in a screenshot) and on the sent message.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.20.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.20 tree shows only the 4 expected files differ, and all R13–R21 content
  is present in the new main.gd (judge_chambers_panel 12 refs,
  JUDGE_SENTENCING_TIERS 10, JUDGE_RANKS 4, scale_of_justice_medal 7,
  judge_fairness_score 20, judge_career_screen 5, PROSECUTOR_OFFICE_TASKS 14,
  PROSECUTOR_RANKS 4, PROSECUTOR_VERDICT_ENDINGS 2, CHAPTER_STORY_ARCS 4,
  RECURRING_CHARACTERS 4, e_ally 4, EXTRA_LEGAL_AID_TASKS 6,
  PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 6, office_prep 25 — same counts as
  1.4.20). No regression, no stale base. The Drive route remains the standing
  attach method; the 1.4.21 tree zip was also uploaded to Drive for the next
  round.
- Note: the browser report said one phrase in Gemini's reply appeared truncated
  in the page display («استبعاد…» cut off) — I resolved it directly from the
  code: the second appeal gap is «استبعاد دليل رسمي جوهري من ملف الجلسة»
  (main.gd:5172 `_evaluate_judge_appeal_review`, `not judge_evidence_admitted`).

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.20. project.godot version 1.4.21, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:975), modal
  touch-check with root parameter (main.gd:1202), and the credibility reset
  (`credibility = 70`) still 13 times.
- ROADMAP.md marks Round 22 complete.
- main.gd 6888 → 7054 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.21 PASS; touch v1.4.21 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R21
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.20 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.20/` (version 1.4.20
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 22 content (verified present)
- Bench prestige meter (`judge_prestige`, 32 refs; `_adjust_judge_prestige`,
  4 refs): a deterministic 0–100% meter starting at 60%, rising +12 on a
  correct objection ruling, admitting the decisive evidence, or a neutral
  clarifying question, and falling −22 on a violation or a biased question,
  shown live in the momentum bar during judge role.
- Courtroom warning system (`JUDGE_PRESTIGE_WARN_THRESHOLD`, 4 refs;
  `judge_prestige_warning_count`; `judge_prestige_warning_text`): below 40%
  prestige a clear warning appears at the top of the judge panel and is logged
  in the transcript; any further violation after that costs −10 from
  judge_fairness_score.
- Appellate review stage (`judge_appeal_review_panel`, 9 refs;
  `_evaluate_judge_appeal_review`, 4 refs; `_open_judge_appeal_review`;
  `_finish_judge_appeal_review`): a deterministic post-verdict stage showing
  «قابلة للاستئناف؟» and checking 4 specific gaps — an objection ruling
  against the rule, exclusion of decisive official evidence from the session
  file, a biased question (judge_question_biased), a final verdict
  contradicting the session facts (vs `_expected_judge_verdict`) — and stating
  the fair alternative verdict.
- «قاضٍ لا يُستأنف عليه» medal (`save_data["unappealable_judge_medal"]`,
  8 refs): granted after 5 consecutive fair rulings with no appeal flaw,
  granting a permanent +6 starting fairness in `_start_trial()`.
- Gemini's own additions — genuinely new, truthfulness clause working again:
  all three exist in the zip with the real identifiers Gemini named:
  (1) the unappealable-rulings streak
  (`save_data["judge_unappealable_streak"]`, 9 refs;
  `save_data["judge_best_unappealable_streak"]`, 2 refs) — a deterministic
  counter tracking consecutive rulings with no appeal flaw, showing progress
  toward the medal (X/5) on the career screen and in post-verdict review;
  (2) the extra prestige bonus for the medal (`unappealable_judge_medal` in
  `_start_trial`): the medal grants +5 starting bench prestige
  (judge_prestige) alongside the +6 starting fairness in every later judge
  session; (3) the detailed appeal-flaw record and fair alternative verdict
  (`judge_last_appeal_review`, 10 refs) — recording appealability, final bench
  prestige and the clean-rulings streak in the transcript and post-verdict
  review.
- The systems smoke checks bench prestige, the courtroom warning, the appeal
  report and the medal (smoke section #22); the touch smoke checks
  judge_appeal_review_panel in portrait and landscape. Lawyer and prosecutor
  roles and both offices untouched (verified: all R13–R21 content counts
  identical).

## APK
- court-game-1.4.21-debug.apk, 29,855,840 B, versionCode 24, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/1820845463377434/7mk0jm2io74vjsozh6m6wiik/court-game-1.4.21-debug.apk — expires 2026-12-03 23:14 EET.

## Pattern update
- Task mode now has FIFTEEN consecutive clean rounds (R8–R22): no parse
  errors, no smoke failures on first try (R8 needed one 1-line harness fix;
  R9–R22 needed nothing).
- The Round 20–22 truthfulness clause works: Gemini lists its additions with
  real identifiers that I verify present in the zip. Keep the clause in
  every future brief.
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
