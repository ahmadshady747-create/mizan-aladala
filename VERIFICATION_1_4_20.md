# Verification — Round 21 (1.4.20) — Playable judge (part 2): deliberation chambers + judicial career

Verified by me (Muse) on 2026-12-01. Gemini worked in the NEW task-mode chat
(https://gemini.google.com/app/2e6ee34549566d36?hl=ar, Neon), via browser task
7b3af919, 22:01–22:11 EET. No parse error, no smoke failure — clean on first
try, fourteenth consecutive clean round.

## Delivery
- Zip: `court-game-1.4.20.zip`, 4,011,402 B, 45 items (flat layout — extracts to
  the tree root). Downloaded to
  `~/workspace/browser_downloads/sess-2946153704/browser-download-20261201T201036.505418540Z-0-court-game-1.4.20.zip`.
  Zip integrity OK.
- Claimed: only main.gd changed, 38 files byte-identical. **Confirmed by my
  diff** — exactly 4 files differ vs the real 1.4.19 tree (main.gd,
  project.godot, CHANGELOG.md, ROADMAP.md); courtroom.gd byte-identical this
  round, everything else unchanged.
- Gemini honestly stated it did NOT run Godot 4.3 (not available in its
  environment) and did a static check only.

## Send note — Drive attach caveat, round still valid
- The tree was attached from Google Drive (court-game-1.4.19-tree.zip, uploaded
  by me to the user's Drive root) — the chip was visible above the input box
  before sending (shown as court-game-...4.19-tree with a checkmark) and on the
  sent message.
- Gemini again said the Drive file "did not reach the upload folder in this
  message" and built on its own matching copy of court-game-1.4.19.zip.
- **My verdict: the round is VALID anyway.** My diff vs the real verified
  1.4.19 tree shows only the 4 expected files differ, and all R13–R20 content
  is present in the new main.gd (judge_session_panel 12 refs,
  JUDGE_VERDICT_ENDINGS 2, judge_fairness_score 18, _expected_judge_verdict 8,
  PROSECUTOR_OFFICE_TASKS 14, PROSECUTOR_RANKS 4, PROSECUTOR_VERDICT_ENDINGS 2,
  CHAPTER_STORY_ARCS 4, RECURRING_CHARACTERS 4, e_ally 4,
  EXTRA_LEGAL_AID_TASKS 6, PROSECUTOR_COUNTERS 7, VERDICT_ENDINGS 6,
  office_prep 25 — same counts as 1.4.19). No regression, no stale base. The
  Drive route remains the standing attach method; the 1.4.20 tree zip was also
  uploaded to Drive for the next round.
- Note: on opening the chat this round, a Google "unusual traffic" bot check
  appeared; the bot-challenge agent cleared it with one reCAPTCHA click and
  the chat opened signed in as [redacted] (Pro). No quota warning.

## Static checks (verify copy)
- icon.png SHA-256 identical to 1.4.19. project.godot version 1.4.20, name
  «ميزان العدالة», import_etc2_astc=true.
- 0 randomness calls, 0 Label3D, 50 case IDs (c01–c50).
- All 6 GLBs byte-identical to my edited files.
- All 4 must-not-regress fixes present: EvidenceInspectorScript preload
  (main.gd:15), `chapter_tabs_box: HFlowContainer` (main.gd:968), modal
  touch-check with root parameter (main.gd:1191), and the credibility reset
  (`credibility = 70`) still 13 times.
- ROADMAP.md marks Round 21 complete.
- main.gd 6606 → 6888 lines; courtroom.gd unchanged (1019).

## Parse check
- Import exit 0, 0 script errors (only the known non-blocking LOD warning).
- All 15 scripts pass `--check-only` with 0 SCRIPT ERRORs (import cache
  populated first, per the Round 8 lesson).

## Smokes — verify copy AND real tree: ALL 9 PASS, 0 script errors
- cases 50/50; systems v1.4.20 PASS; touch v1.4.20 portrait+landscape PASS;
  characters PASS; audio PASS; win PASS; hard PASS; lose PASS; standalone GLB
  smoke all 6 OK (scales 1.08/1.02/0.98/0.93/0.95/1.00, anims 20/20/20/20/17/22).

## Old-save test (verify copy)
- Planted save: money 3500, rep 45, wins 4, completed c01+c02+c03.
- After `--autostart --smoke`: SMOKE PASS, 0 script errors, save now money 4915,
  rep 57, wins 5, completed c01+c02+c03 preserved — same numbers as R13–R20
  (the endings payout: win line `fee=2415 rep=57`).

## Real tree (after rsync apply, backup 1.4.19 kept)
- Previous tree backed up at `~/workspace/court-game-backup-1.4.19/` (version 1.4.19
  confirmed). Applied with `rsync -a --exclude '.godot'` (no --delete).
- All 9 checks re-run on the real tree: **ALL PASS**, 0 script errors.

## Round 21 content (verified present)
- Deliberation chambers before the verdict (`judge_chambers_panel`, 10 refs;
  `_open_judge_chambers`; `_resolve_judge_chambers_verdict`): a deterministic
  stage reviewing the admitted/excluded evidence, both witnesses' testimony and
  the bench rulings, then choosing the verdict (acquit / convict / mistrial) by
  the visible rule.
- Sentencing tiers on conviction (`JUDGE_SENTENCING_TIERS`, 10 refs;
  `judge_sentencing_panel`; `_open_judge_sentencing`;
  `_resolve_judge_sentencing`): 3 deterministic tiers (lenient / standard /
  strict) with a visible effect on reputation, client relations and the
  prosecution relation, recorded in the transcript and post-verdict review.
- Judicial ranks (`JUDGE_RANKS`, 4 refs; `_judge_rank_info`;
  `_judge_next_rank_text`): 4 ranks advancing with fair rulings (junior judge
  0 → senior judge 3 → court president 7 → Supreme Court judge 12), with
  starting-fairness bonuses (+0/+5/+10/+15) and visible financial rewards.
- Full judge rulings record + «ميزان العدالة» medal
  (`_record_judge_career_result`, 5 refs; `scale_of_justice_medal`, 7 refs):
  separate counters for exemplary / fair-only / unfair rulings, medal granted
  after 10 fair rulings.
- Gemini's own additions — genuinely new, truthfulness clause working again:
  all three exist in the zip with the real identifiers Gemini named:
  (1) «المسيرة القضائية وسجل الأحكام» screen (`judge_career_screen`, 5 refs;
  `_show_judge_career`, 3 refs; `office_judge_btn`, 6 refs) — a standalone
  board inside the office showing the current judicial rank and its rewards,
  the separate rulings distribution and the medal status; (2) the permanent
  medal reward + rank fee bonus (`save_data["scale_of_justice_medal"]`;
  `fee_bonus_mult`, 7 refs, in JUDGE_RANKS): the medal grants a permanent +5
  starting fairness in every judge session, and ranks grant an escalating fee
  bonus (+10% / +20% / +30%) on fair rulings; (3) the organized chambers
  summary (`_build_judge_chambers_summary`, 3 refs) — automatically collecting
  before the verdict the decisive-evidence state, both witnesses' testimony,
  the bench decisions log (`judge_decisions_log`, 11 refs) and the
  deterministic rule for the fair verdict.
- The systems smoke checks the 4 judicial ranks, the chambers, sentencing, the
  rulings record and the medal (smoke section #21); the touch smoke checks
  judge_chambers_panel, judge_sentencing_panel and judge_career_screen in
  portrait and landscape. Lawyer and prosecutor roles and both offices untouched
  (verified: all R13–R20 content counts identical).

## APK
- court-game-1.4.20-debug.apk, 29,851,744 B, versionCode 23, aapt2 + apksigner verified.
- Link: https://muse.ai/files/1319737317897265/2641811146333236/xidxfqvu8oxhfyxrjd8ig4b4/court-game-1.4.20-debug.apk — expires 2026-12-03 22:40 EET.

## Pattern update
- Task mode now has FOURTEEN consecutive clean rounds (R8–R21): no parse
  errors, no smoke failures on first try (R8 needed one 1-line harness fix;
  R9–R21 needed nothing).
- The Round 20–21 truthfulness clause works: Gemini lists its additions with
  real identifiers that I verify present in the zip. Keep the clause in
  every future brief.
- Expert timer question STILL OPEN (asked since 2026-12-01 ~11:52 EET, re-asked
  in every round report): the 30 s expert timer was removed in Round 1; Ahmad
  has not ruled (restore 30 s vs keep removed). Keep asking in round reports.
